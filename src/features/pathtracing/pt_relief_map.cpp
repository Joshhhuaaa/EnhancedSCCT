#include "stdafx.h"
#include "pt_backend_internal.hpp"

#include <algorithm>
#include <cfloat>
#include <cmath>
#include <cstring>
#include <complex>
#include <condition_variable>
#include <deque>
#include <mutex>
#include <thread>
#include <unordered_map>

#include "pt_level_settings.hpp"

// Real relief's maps (relief.hlsli, Graphics.PathTracingDisplacement): per normal map (and the height map the material
// pairs with it) the heights the normal map shows, in texels, so that the relief traced lies where the shading says it
// does: the material's height map scaled to fit the normal map's slopes (its sign too: some height maps are inverted
// against their normal maps). A material without a height map, or with one that does not match, gets none: heights
// integrated from the normal map alone were too weak to be worth their cost. Only waves up to LongestWave texels: longer
// ones are swells the shading never shows (DropLongWaves). A map too steep on the whole for a surface's relief gets none
// (MaxRmsSlope). The slopes' y axis follows the texture's v; a normal map whose green runs the other way
// is found by its curl (a height field's slopes have none) and read flipped. The top of the relief is 0, the rest below
// it: the surface is carved, never raised into what stands on it. Per texel of every mip the height, the mean of its
// mip-0 texels (R16F).
// The textures are read on the frame's thread (Lock), the heights worked out on a thread of their own, the map uploaded
// on the frame's thread when it is done.

namespace
{
    using namespace pt::bk;

    constexpr uint32_t MaxReliefSide   = 1024;    // the first mip of the normal map no larger is read
    constexpr float    FlatTexels      = 0.25f;   // a relief shallower than this many texels is none
    constexpr float    MinFit          = 0.3f;    // a height map whose slopes correlate less with the normal map's is not used
    constexpr float    MaxSlope        = 8.0f;    // texels of height per texel: steeper normals are walls
    // Waves longer than this many texels are swells the shading never shows, not relief (DropLongWaves)
    constexpr float    LongestWave     = 32.0f;
    // A normal map whose slopes are steeper than this on the whole (rms) maps no surface's relief: an object space map,
    // or a model's baked shape (a cap's at 3.7, a rifle's at 1.0; roof tiles, the steepest surface, at 0.86)
    constexpr float    MaxRmsSlope     = 0.9f;
    constexpr float    FloorShare      = 0.002f;  // the lowest heights clamped up to this share of the texels: specks
    constexpr float    TopShare        = 0.002f;  // the highest heights clamped down to this share of the texels: specks
    constexpr uint32_t ReadsPerFrame   = 2;       // maps read per frame (the Lock and the decode are on the frame's thread)
    constexpr uint32_t MaxOutstanding  = 4;       // maps read and not yet built: the rest wait, their textures unread
    constexpr uint32_t UploadsPerFrame = 2;
    constexpr float    ReliefSmoothDefault = 3.0f;   // the level's ReliefSmooth where it gives none (SmoothGrain)

    struct Job
    {
        uint64_t    key;
        uint32_t    serial;      // of the entry that asked: a texture freed and another made at its address asks anew
        uint32_t    width, height;
        std::vector<float> nx, ny, nz;
        std::vector<float> heights;   // the height map on the normal map's grid
        std::string heightFormat, heightChannels;
        uint32_t    heightWidth = 0, heightHeight = 0;
        // Maps that are not the game's textures (EnsureReliefMapFrom): read on the worker, into the fields above
        ReliefReader read;
        std::string material;
        float       depth = -1.0f;   // ReliefSource::depth: >= 0, the maps as given
        std::string depthFrom;
        uint32_t    smooth = 0;      // the level's ReliefSmooth: passes of SmoothGrain
    };

    struct Result
    {
        uint64_t    key;
        uint32_t    serial;
        uint32_t    width = 0, height = 0, mips = 0;
        std::vector<uint16_t> texels;   // R16F, mip after mip
        float       floorHeight = 0;
        bool        relief = false;
        double      ms = 0;
        std::string material, how;
    };

    // ---- Work away from the frame

    void Fft(std::complex<float>* a, uint32_t n, bool inverse)
    {
        for (uint32_t i = 1, j = 0; i < n; ++i)
        {
            uint32_t bit = n >> 1;
            for (; j & bit; bit >>= 1)
                j ^= bit;
            j ^= bit;
            if (i < j)
                std::swap(a[i], a[j]);
        }
        for (uint32_t len = 2; len <= n; len <<= 1)
        {
            const double angle = 2.0 * 3.14159265358979323846 / len * (inverse ? 1.0 : -1.0);
            const std::complex<double> step(std::cos(angle), std::sin(angle));
            for (uint32_t i = 0; i < n; i += len)
            {
                std::complex<double> w(1.0, 0.0);
                for (uint32_t j = 0; j < len / 2; ++j)
                {
                    const std::complex<float> u = a[i + j];
                    const std::complex<float> v = a[i + j + len / 2] * std::complex<float>(w);
                    a[i + j] = u + v;
                    a[i + j + len / 2] = u - v;
                    w *= step;
                }
            }
        }
    }

    void Fft2d(std::vector<std::complex<float>>& a, uint32_t width, uint32_t height, bool inverse)
    {
        for (uint32_t y = 0; y < height; ++y)
            Fft(&a[static_cast<size_t>(y) * width], width, inverse);
        std::vector<std::complex<float>> column(height);
        for (uint32_t x = 0; x < width; ++x)
        {
            for (uint32_t y = 0; y < height; ++y)
                column[y] = a[static_cast<size_t>(y) * width + x];
            Fft(column.data(), height, inverse);
            for (uint32_t y = 0; y < height; ++y)
                a[static_cast<size_t>(y) * width + x] = column[y];
        }
    }

    bool PowerOfTwo(uint32_t v)
    {
        return v && !(v & (v - 1));
    }

    // DropLongWaves' lambda: it halves waves of LongestWave texels and fades longer ones out
    double LongWaveLambda(uint32_t width, uint32_t height)
    {
        const double pi = 3.14159265358979323846;
        return std::pow(2.0 * pi / std::min<double>(LongestWave, std::max(width, height)), 2.0);
    }

    // A height map's waves each times |D|^2 / (|D|^2 + lambda), D = 2i sin(w / 2) the difference across a texel: the waves
    // longer than LongestWave texels faded out. A door's height map held swells 4 texels deep that its normal map does
    // not show; in grazing light they shadowed it in hard-edged blots.
    void DropLongWaves(uint32_t width, uint32_t height, std::vector<float>& h)
    {
        const size_t n = static_cast<size_t>(width) * height;
        std::vector<std::complex<float>> z(n);
        for (size_t i = 0; i < n; ++i)
            z[i] = h[i];
        Fft2d(z, width, height, false);
        const double pi = 3.14159265358979323846;
        const double lambda = LongWaveLambda(width, height);
        for (uint32_t ky = 0; ky < height; ++ky)
            for (uint32_t kx = 0; kx < width; ++kx)
            {
                const double wx = 2.0 * pi * (kx < width / 2 ? static_cast<double>(kx) : static_cast<double>(kx) - width) / width;
                const double wy = 2.0 * pi * (ky < height / 2 ? static_cast<double>(ky) : static_cast<double>(ky) - height) / height;
                const double d2 = 4.0 * (std::sin(wx * 0.5) * std::sin(wx * 0.5) + std::sin(wy * 0.5) * std::sin(wy * 0.5));
                z[static_cast<size_t>(ky) * width + kx] *= static_cast<float>(d2 / (d2 + lambda));
            }
        Fft2d(z, width, height, true);
        for (size_t i = 0; i < n; ++i)
            h[i] = z[i].real() / static_cast<float>(n);
    }

    // Grain smoothed away, edges kept: `passes` times the median of each texel's 3x3 (wrapping, the maps tile). A median
    // keeps a step where it is (a brick's edge stays as sharp as it was) and a groove two texels wide or more (mortar),
    // and takes out what is narrower than its window: per pass the specks and the rims of blobs, so that a few passes
    // leave bumps a few texels across no more. The per-texel up and down of a map fitted to a normal map read as sand,
    // not as the brick or stone it is, and asked VG for a triangle a texel (ReliefSmooth).
    void SmoothGrain(uint32_t width, uint32_t height, std::vector<float>& h, uint32_t passes)
    {
        std::vector<float> next(h.size());
        for (uint32_t pass = 0; pass < passes; ++pass)
        {
            for (uint32_t y = 0; y < height; ++y)
            {
                const uint32_t rows[3] = { (y + height - 1) & (height - 1), y, (y + 1) & (height - 1) };
                for (uint32_t x = 0; x < width; ++x)
                {
                    const uint32_t cols[3] = { (x + width - 1) & (width - 1), x, (x + 1) & (width - 1) };
                    float v[9];
                    for (uint32_t k = 0; k < 9; ++k)
                        v[k] = h[static_cast<size_t>(rows[k / 3]) * width + cols[k % 3]];
                    std::nth_element(v, v + 4, v + 9);
                    next[static_cast<size_t>(y) * width + x] = v[4];
                }
            }
            h.swap(next);
        }
    }

    float reliefSmooth = -1.0f;   // the level's ReliefSmooth, read at its first relief map (ResetReliefMaps forgets it)

    uint16_t ToHalf(float f)
    {
        uint32_t bits;
        std::memcpy(&bits, &f, 4);
        const uint32_t sign = (bits >> 16) & 0x8000u;
        const int exponent = static_cast<int>((bits >> 23) & 0xFF) - 127 + 15;
        uint32_t mantissa = bits & 0x7FFFFFu;
        if (exponent <= 0)
        {
            if (exponent < -10)
                return static_cast<uint16_t>(sign);
            mantissa |= 0x800000u;
            const int shift = 14 - exponent;
            return static_cast<uint16_t>(sign | ((mantissa + (1u << (shift - 1))) >> shift));
        }
        if (exponent >= 31)
            return static_cast<uint16_t>(sign | 0x7BFFu);   // the largest finite
        const uint32_t half = sign | (static_cast<uint32_t>(exponent) << 10) | (mantissa >> 13);
        return static_cast<uint16_t>(half + ((mantissa >> 12) & 1u));   // round half up
    }

    void Build(const Job& job, Result& out)
    {
        out.key = job.key;
        out.serial = job.serial;
        out.material = job.material;
        const uint32_t w = job.width, h = job.height;
        const size_t n = static_cast<size_t>(w) * h;
        if (!PowerOfTwo(w) || !PowerOfTwo(h))
        {
            out.how = "none: its normal map's size is not a power of two";   // relief.hlsli WrapTexel
            return;
        }
        const auto at = [w, h](int x, int y)
        {
            x = (x % static_cast<int>(w) + static_cast<int>(w)) % static_cast<int>(w);
            y = (y % static_cast<int>(h) + static_cast<int>(h)) % static_cast<int>(h);
            return static_cast<size_t>(y) * w + x;
        };

        // The slopes the normal map gives: n ~ (-dh/dx, -dh/dy, 1)
        std::vector<float> p(n), q(n);
        double slopes = 0;
        for (size_t i = 0; i < n; ++i)
        {
            const float z = std::max(job.nz[i], 0.1f);
            p[i] = std::clamp(-job.nx[i] / z, -MaxSlope, MaxSlope);
            q[i] = std::clamp(-job.ny[i] / z, -MaxSlope, MaxSlope);
            slopes += static_cast<double>(p[i]) * p[i] + static_cast<double>(q[i]) * q[i];
        }
        const double rmsSlope = std::sqrt(slopes / static_cast<double>(n));
        // A loose set's maps are traced as they are: what looks wrong about them is said in the log, never dropped or
        // changed (whoever made them has to see what the tracer does with them)
        const bool asGiven = job.depth >= 0.0f;
        std::string warnings;
        const auto warn = [&](const std::string& what) { warnings += (warnings.empty() ? "" : "; ") + what; };
        if (asGiven && rmsSlope > MaxRmsSlope)
            warn(fmt::format("its normals lean too far for a surface's relief (rms slope {:.2f}): an object space map?", rmsSlope));
        else if (rmsSlope > MaxRmsSlope)
        {
            out.how = fmt::format("none: its normals lean too far for a surface's relief (rms slope {:.2f})", rmsSlope);
            return;
        }
        // Its green the other way: the slopes curl less read flipped
        double curlSame = 0, curlFlipped = 0;
        for (uint32_t y = 0; y < h; ++y)
            for (uint32_t x = 0; x < w; ++x)
            {
                const double dpdy = 0.5 * (p[at(x, y + 1)] - p[at(x, y - 1)]);
                const double dqdx = 0.5 * (q[at(x + 1, y)] - q[at(x - 1, y)]);
                curlSame += (dpdy - dqdx) * (dpdy - dqdx);
                curlFlipped += (dpdy + dqdx) * (dpdy + dqdx);
            }
        const bool flipped = !asGiven && curlFlipped < curlSame * 0.8;
        if (asGiven && curlFlipped < curlSame * 0.8)
            warn("its green looks the other way round from its normal_convention (the slopes curl less read flipped)");
        if (flipped)
            for (float& v : q)
                v = -v;

        if (job.heights.empty())
        {
            out.how = "none: its height map cannot be read";
            return;
        }
        // The height map's slopes against the normal map's: the scale (texels of height per unit of the map), its sign
        double sxy = 0, shh = 0, spp = 0;
        for (uint32_t y = 0; y < h; ++y)
            for (uint32_t x = 0; x < w; ++x)
            {
                const size_t i = at(x, y);
                const double hx = 0.5 * (job.heights[at(x + 1, y)] - job.heights[at(x - 1, y)]);
                const double hy = 0.5 * (job.heights[at(x, y + 1)] - job.heights[at(x, y - 1)]);
                sxy += p[i] * hx + q[i] * hy;
                shh += hx * hx + hy * hy;
                spp += static_cast<double>(p[i]) * p[i] + static_cast<double>(q[i]) * q[i];
            }
        const double fit = shh > 0 && spp > 0 ? sxy / std::sqrt(spp * shh) : 0.0;
        const double fitScale = shh > 0 ? sxy / shh : 0.0;
        const auto [lowest, highest] = std::minmax_element(job.heights.begin(), job.heights.end());
        out.how = fmt::format("its {} height map {}x{} ({}, {:.2f}..{:.2f}) ", job.heightFormat, job.heightWidth, job.heightHeight,
            job.heightChannels, *lowest, *highest);
        if (asGiven)
        {
            if (fit < 0.0)
                warn(fmt::format("its heights run against its normal map (fit {:.2f}): white should be the top", fit));
            else if (fit < MinFit)
                warn(fmt::format("its heights match its normal map poorly (fit {:.2f}): the relief and the shading will disagree", fit));
            if (*highest - *lowest < 1e-4f)
                warn("its height map is flat");
        }
        const double scale = asGiven ? job.depth * std::sqrt(static_cast<double>(w) * h) : fitScale;
        if (!asGiven && std::abs(fit) < MinFit)
        {
            out.how = fmt::format("none: {}does not match its normal map (fit {:.2f})", out.how, fit);
            return;
        }
        std::vector<float> heights(n);
        for (size_t i = 0; i < n; ++i)
            heights[i] = static_cast<float>(scale * job.heights[i]);
        if (asGiven)
            out.how += fmt::format("as given, {} {:.4f} ({:.2f} texels per unit; fit to its normal map {:.2f})", job.depthFrom,
                job.depth, scale, fit);
        else
        {
            DropLongWaves(w, h, heights);
            out.how += fmt::format("fitted to its normal map (fit {:.2f}, {:.2f} texels per unit{})", fit, scale,
                scale < 0 ? ", inverted" : "");
        }
        if (flipped)
            out.how += ", its green flipped";
        if (job.smooth > 0)
        {
            SmoothGrain(w, h, heights, job.smooth);
            out.how += fmt::format(", grain under {} texels smoothed", job.smooth);
        }

        // The top at 0, its specks clamped (a few bright texels would set the top and leave the rest shallow; also for
        // maps as given); the deepest specks clamped
        std::vector<float> sorted = heights;
        const size_t topSpeck = std::min(n - 1, static_cast<size_t>(static_cast<double>(n) * TopShare));
        std::nth_element(sorted.begin(), sorted.begin() + (n - 1 - topSpeck), sorted.end());
        const float top = sorted[n - 1 - topSpeck];
        for (float& v : heights)
            v = std::min(v, top) - top;
        sorted = heights;
        const size_t speck = asGiven ? 0 : std::min(n - 1, static_cast<size_t>(static_cast<double>(n) * FloorShare));
        std::nth_element(sorted.begin(), sorted.begin() + speck, sorted.end());
        const float floor = sorted[speck];
        for (float& v : heights)
            v = std::max(v, floor);
        out.floorHeight = floor;
        out.how += fmt::format(", {:.1f} texels deep", -floor);
        if (!warnings.empty())
            spdlog::warn("PathTracing: relief of {}: {}", job.material, warnings);
        if (-floor < (asGiven ? 1e-3f : FlatTexels))
        {
            out.how += ": flat";
            return;
        }

        // The mips: the mean of the texels below
        out.width = w;
        out.height = h;
        out.mips = 1;
        while ((std::max(w, h) >> out.mips) > 0)
            ++out.mips;
        std::vector<float> mean = heights;
        uint32_t mw = w, mh = h;
        for (uint32_t m = 0; m < out.mips; ++m)
        {
            if (m > 0)
            {
                const uint32_t pw = mw, ph = mh;
                mw = std::max(1u, w >> m);
                mh = std::max(1u, h >> m);
                std::vector<float> next(static_cast<size_t>(mw) * mh);
                for (uint32_t y = 0; y < mh; ++y)
                    for (uint32_t x = 0; x < mw; ++x)
                    {
                        float sum = 0;
                        for (uint32_t k = 0; k < 4; ++k)
                        {
                            const uint32_t cx = std::min(2 * x + (k & 1), pw - 1), cy = std::min(2 * y + (k >> 1), ph - 1);
                            sum += mean[static_cast<size_t>(cy) * pw + cx];
                        }
                        next[static_cast<size_t>(y) * mw + x] = sum * 0.25f;
                    }
                mean.swap(next);
            }
            for (const float v : mean)
                out.texels.push_back(ToHalf(v));
        }
        out.relief = true;
    }

    // A job's maps read by its reader (EnsureReliefMapFrom), on the worker
    bool ReadSource(Job& job)
    {
        ReliefSource source;
        if (!job.read(source) || source.width < 4 || source.height < 4)
            return false;
        const size_t n = static_cast<size_t>(source.width) * source.height;
        if (source.nx.size() != n || source.ny.size() != n || source.nz.size() != n || source.heights.size() != n)
            return false;
        job.width = source.width;
        job.height = source.height;
        job.nx = std::move(source.nx);
        job.ny = std::move(source.ny);
        job.nz = std::move(source.nz);
        job.heights = std::move(source.heights);
        job.heightFormat = source.heightFormat.empty() ? "loose" : source.heightFormat;
        job.heightChannels = "r";
        job.heightWidth = source.width;
        job.heightHeight = source.height;
        job.depth = source.depth;
        job.depthFrom = source.depthFrom;
        job.read = {};
        return true;
    }

    class Worker
    {
    public:
        Worker() : thread([this] { Run(); }) {}

        void Ask(Job&& job)
        {
            std::lock_guard lock(mutex);
            jobs.push_back(std::move(job));
            wake.notify_one();
        }

        std::vector<Result> Take()
        {
            std::lock_guard lock(mutex);
            return std::exchange(done, {});
        }

        uint32_t Outstanding()
        {
            std::lock_guard lock(mutex);
            return static_cast<uint32_t>(jobs.size()) + busy;
        }

        void Clear()
        {
            std::lock_guard lock(mutex);
            jobs.clear();
            done.clear();
        }

    private:
        void Run()
        {
            for (;;)
            {
                Job job;
                {
                    std::unique_lock lock(mutex);
                    wake.wait(lock, [this] { return !jobs.empty(); });
                    job = std::move(jobs.front());
                    jobs.pop_front();
                    busy = 1;
                }
                Result result;
                LARGE_INTEGER from{}, to{}, frequency{};
                QueryPerformanceCounter(&from);
                if (!job.read || ReadSource(job))
                    Build(job, result);
                else
                {
                    result.key = job.key;
                    result.serial = job.serial;
                    result.material = job.material;
                    result.how = "none: its loose maps cannot be read";
                }
                QueryPerformanceCounter(&to);
                QueryPerformanceFrequency(&frequency);
                result.ms = 1000.0 * static_cast<double>(to.QuadPart - from.QuadPart) / static_cast<double>(frequency.QuadPart);
                std::lock_guard lock(mutex);
                busy = 0;
                done.push_back(std::move(result));
            }
        }

        std::mutex mutex;
        std::condition_variable wake;
        std::deque<Job> jobs;
        std::vector<Result> done;
        uint32_t busy = 0;
        std::thread thread;
    };
    Worker* worker = nullptr;   // never destroyed: its thread waits for work to the process's end

    // ---- The frame's side

    enum class State { Building, Ready, None };
    struct Entry
    {
        State           state = State::Building;
        void*           normal = nullptr;
        void*           heightMap = nullptr;
        ID3D12Resource* resource = nullptr;
        ReliefMap       map;
        uint32_t        serial = 0;
    };
    std::unordered_map<uint64_t, Entry> maps;
    uint32_t serials = 0;
    uint32_t readsLeft = ReadsPerFrame;
    std::vector<Result> waiting;   // built, to upload next frame

    uint64_t MapKey(IDirect3DBaseTexture9* normal, IDirect3DBaseTexture9* height)
    {
        return static_cast<uint64_t>(reinterpret_cast<uintptr_t>(normal)) ^
            (static_cast<uint64_t>(reinterpret_cast<uintptr_t>(height)) * 0x9E3779B97F4A7C15ull);
    }

    // The first level no larger than MaxReliefSide on either side, readable on the CPU
    bool LockLevel(IDirect3DTexture9* texture, uint32_t minSide, D3DSURFACE_DESC& level, DWORD& mip, D3DLOCKED_RECT& lr)
    {
        const DWORD levels = texture->GetLevelCount();
        for (mip = 0; mip < levels; ++mip)
        {
            if (FAILED(texture->GetLevelDesc(mip, &level)))
                return false;
            if (std::max(level.Width, level.Height) <= std::max(MaxReliefSide, minSide) || mip + 1 == levels)
                break;
        }
        if (level.Pool == D3DPOOL_DEFAULT && !(level.Usage & D3DUSAGE_DYNAMIC))
            return false;   // no copy in system memory to read
        return SUCCEEDED(texture->LockRect(mip, &lr, nullptr, D3DLOCK_READONLY));
    }

    std::string FormatName(D3DFORMAT format)
    {
        switch (format)
        {
        case D3DFMT_DXT1: return "DXT1";
        case D3DFMT_DXT3: return "DXT3";
        case D3DFMT_DXT5: return "DXT5";
        case D3DFMT_A8R8G8B8: return "A8R8G8B8";
        case D3DFMT_X8R8G8B8: return "X8R8G8B8";
        case D3DFMT_L8: return "L8";
        case D3DFMT_A8L8: return "A8L8";
        case D3DFMT_A8: return "A8";
        case D3DFMT_V8U8: return "V8U8";
        default: return fmt::format("format {}", static_cast<uint32_t>(format));
        }
    }

    // The normal map as the tracer reads it (pt_primary.hlsl ShadingNormal)
    bool ReadNormals(IDirect3DTexture9* texture, bool signedNormal, bool twoChannel, Job& job)
    {
        D3DSURFACE_DESC level{};
        DWORD mip = 0;
        D3DLOCKED_RECT lr{};
        if (!LockLevel(texture, 0, level, mip, lr))
            return false;
        std::vector<float> r, g, b;
        const bool decoded = DecodeChannel(level.Format, lr, level.Width, level.Height, 0, r) &&
            DecodeChannel(level.Format, lr, level.Width, level.Height, 1, g) &&
            DecodeChannel(level.Format, lr, level.Width, level.Height, 2, b);
        texture->UnlockRect(mip);
        if (!decoded || level.Width < 4 || level.Height < 4)
            return false;
        job.width = level.Width;
        job.height = level.Height;
        const size_t n = r.size();
        job.nx.resize(n);
        job.ny.resize(n);
        job.nz.resize(n);
        for (size_t i = 0; i < n; ++i)
        {
            float x = signedNormal ? r[i] : r[i] * 2.0f - 1.0f;
            float y = signedNormal ? g[i] : g[i] * 2.0f - 1.0f;
            float z = signedNormal ? b[i] : b[i] * 2.0f - 1.0f;
            if (twoChannel || std::abs(z) < 1e-4f)
                z = std::sqrt(std::max(0.0f, 1.0f - x * x - y * y));
            job.nx[i] = x;
            job.ny[i] = y;
            job.nz[i] = z;
        }
        return true;
    }

    // The height map as the tracer reads it (pt_primary.hlsl SampleHeight: min(r, a)), on the normal map's grid
    bool ReadHeights(IDirect3DTexture9* texture, Job& job)
    {
        D3DSURFACE_DESC level{};
        DWORD mip = 0;
        D3DLOCKED_RECT lr{};
        if (!LockLevel(texture, std::max(job.width, job.height), level, mip, lr))
            return false;
        std::vector<float> r, a;
        const bool decoded = DecodeChannel(level.Format, lr, level.Width, level.Height, 0, r) &&
            DecodeChannel(level.Format, lr, level.Width, level.Height, 3, a);
        texture->UnlockRect(mip);
        if (!decoded)
            return false;
        // The channel that holds the heights: the game's height maps keep them in rgb with alpha 0 (A8R8G8B8), or in alpha
        // with rgb white (A8): the one that varies, the lower of the two where both do
        const auto [r0, r1] = std::minmax_element(r.begin(), r.end());
        const auto [a0, a1] = std::minmax_element(a.begin(), a.end());
        const bool rVaries = *r1 - *r0 > 2.0f / 255.0f, aVaries = *a1 - *a0 > 2.0f / 255.0f;
        job.heightChannels = rVaries && aVaries ? "the lower of r and a" : aVaries ? "a" : "r";
        job.heightFormat = FormatName(level.Format);
        job.heightWidth = level.Width;
        job.heightHeight = level.Height;
        const int sw = static_cast<int>(level.Width), sh = static_cast<int>(level.Height);
        const auto value = [&](int x, int y)
        {
            const size_t i = static_cast<size_t>((y % sh + sh) % sh) * sw + (x % sw + sw) % sw;
            return rVaries && aVaries ? std::min(r[i], a[i]) : aVaries ? a[i] : r[i];
        };
        job.heights.resize(static_cast<size_t>(job.width) * job.height);
        for (uint32_t y = 0; y < job.height; ++y)
            for (uint32_t x = 0; x < job.width; ++x)
            {
                // Bilinear at this texel's centre, wrapping
                const float u = (x + 0.5f) * sw / job.width - 0.5f, v = (y + 0.5f) * sh / job.height - 0.5f;
                const int x0 = static_cast<int>(std::floor(u)), y0 = static_cast<int>(std::floor(v));
                const float fx = u - x0, fy = v - y0;
                job.heights[static_cast<size_t>(y) * job.width + x] =
                    (value(x0, y0) * (1 - fx) + value(x0 + 1, y0) * fx) * (1 - fy) +
                    (value(x0, y0 + 1) * (1 - fx) + value(x0 + 1, y0 + 1) * fx) * fy;
            }
        return true;
    }

    void Upload(List* list, Entry& entry, const Result& result)
    {
        D3D12_RESOURCE_DESC desc{};
        desc.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
        desc.Width = result.width;
        desc.Height = result.height;
        desc.DepthOrArraySize = 1;
        desc.MipLevels = static_cast<UINT16>(result.mips);
        desc.Format = DXGI_FORMAT_R16_FLOAT;
        desc.SampleDesc.Count = 1;
        std::vector<D3D12_PLACED_SUBRESOURCE_FOOTPRINT> footprints(result.mips);
        std::vector<UINT> rows(result.mips);
        std::vector<UINT64> rowBytes(result.mips);
        UINT64 total = 0;
        Dev()->GetCopyableFootprints(&desc, 0, result.mips, 0, footprints.data(), rows.data(), rowBytes.data(), &total);
        Buffer upload;
        if (!CreateBuffer(upload, total, D3D12_HEAP_TYPE_UPLOAD, D3D12_RESOURCE_FLAG_NONE, "relief map upload"))
            return;
        size_t texel = 0;
        for (uint32_t m = 0; m < result.mips; ++m)
        {
            const uint32_t mw = std::max(1u, result.width >> m), mh = std::max(1u, result.height >> m);
            for (uint32_t y = 0; y < mh; ++y)
                std::memcpy(upload.mapped + footprints[m].Offset + static_cast<size_t>(y) * footprints[m].Footprint.RowPitch,
                    &result.texels[texel + static_cast<size_t>(y) * mw], static_cast<size_t>(mw) * sizeof(uint16_t));
            texel += static_cast<size_t>(mw) * mh;
        }
        D3D12_HEAP_PROPERTIES heap{ D3D12_HEAP_TYPE_DEFAULT };
        ID3D12Resource* resource = nullptr;
        const HRESULT created = Dev()->CreateCommittedResource(&heap, D3D12_HEAP_FLAG_NONE, &desc, D3D12_RESOURCE_STATE_COPY_DEST,
            nullptr, __uuidof(ID3D12Resource), reinterpret_cast<void**>(&resource));
        if (FAILED(created))
        {
            spdlog::warn("PathTracing: relief map {}x{} not created ({:08x})", result.width, result.height, static_cast<uint32_t>(created));
            Release(upload);
            return;
        }
        for (uint32_t m = 0; m < result.mips; ++m)
        {
            D3D12_TEXTURE_COPY_LOCATION dst{ resource, D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX };
            dst.SubresourceIndex = m;
            D3D12_TEXTURE_COPY_LOCATION src{ upload.resource, D3D12_TEXTURE_COPY_TYPE_PLACED_FOOTPRINT };
            src.PlacedFootprint = footprints[m];
            list->CopyTextureRegion(&dst, 0, 0, 0, &src, nullptr);
        }
        Release(upload);   // kept until this submission's fence
        Transition(list, resource, D3D12_RESOURCE_STATE_COPY_DEST, D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
        const uint32_t slot = AllocateTextureSlot();
        if (slot == NoTexture)
        {
            DeferRelease(resource);
            return;
        }
        D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
        srv.Format = desc.Format;
        srv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
        srv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
        srv.Texture2D.MipLevels = result.mips;
        Dev()->CreateShaderResourceView(resource, &srv, CpuHandle(TextureBase + slot));
        entry.resource = resource;
        entry.map = { slot, result.width, result.height, result.floorHeight };
        entry.state = State::Ready;
    }
}

void pt::bk::UpdateReliefMaps(List* list)
{
    readsLeft = ReadsPerFrame;
    if (!worker)
        return;
    // Those left last frame first
    std::vector<Result> results = std::exchange(waiting, {});
    for (Result& result : worker->Take())
        results.push_back(std::move(result));
    uint32_t uploads = 0;
    for (Result& result : results)
    {
        const auto it = maps.find(result.key);
        if (it == maps.end() || it->second.serial != result.serial || it->second.state != State::Building)
            continue;
        if (!result.relief)
        {
            it->second.state = State::None;
            spdlog::info("PathTracing: relief of {}: {}; {:.0f} ms", result.material, result.how, result.ms);
            continue;
        }
        if (uploads == UploadsPerFrame)
        {
            waiting.push_back(std::move(result));
            continue;
        }
        ++uploads;
        Upload(list, it->second, result);
        if (it->second.state != State::Ready)
            it->second.state = State::None;
        spdlog::info("PathTracing: relief of {}: {}x{}, {}; {:.0f} ms", result.material, result.width, result.height, result.how, result.ms);
    }
}

void pt::bk::EnsureReliefMap(IDirect3DBaseTexture9* normalMap, IDirect3DBaseTexture9* heightMap, const std::string& material)
{
    if (!normalMap || !heightMap || normalMap->GetType() != D3DRTYPE_TEXTURE || heightMap->GetType() != D3DRTYPE_TEXTURE)
        return;
    const uint64_t key = MapKey(normalMap, heightMap);
    if (maps.count(key) || readsLeft == 0 || (worker && worker->Outstanding() + waiting.size() >= MaxOutstanding))
        return;
    const MaterialTextureSlots slots = TextureSlots(normalMap);
    if (slots.data == NoTexture)
        return;   // its copy for the tracer first: how it reads it
    --readsLeft;
    Entry& entry = maps[key];
    entry.normal = normalMap;
    entry.heightMap = heightMap;
    entry.serial = ++serials;
    Job job;
    job.key = key;
    job.serial = entry.serial;
    job.material = material;
    job.smooth = static_cast<uint32_t>(ReliefSmooth() + 0.5f);
    if (!ReadNormals(static_cast<IDirect3DTexture9*>(normalMap), slots.signedNormal, slots.twoChannelNormal, job))
    {
        entry.state = State::None;
        spdlog::info("PathTracing: no relief for {}: its normal map cannot be read", material);
        return;
    }
    if (!ReadHeights(static_cast<IDirect3DTexture9*>(heightMap), job))
    {
        entry.state = State::None;
        spdlog::info("PathTracing: no relief for {}: its height map cannot be read", material);
        return;
    }
    if (!worker)
        worker = new Worker();
    worker->Ask(std::move(job));
}

void pt::bk::EnsureReliefMapFrom(const void* normalKey, const void* heightKey, const ReliefReader& read, const std::string& material)
{
    if (!normalKey || !heightKey || !read)
        return;
    auto* normal = static_cast<IDirect3DBaseTexture9*>(const_cast<void*>(normalKey));
    auto* height = static_cast<IDirect3DBaseTexture9*>(const_cast<void*>(heightKey));
    const uint64_t key = MapKey(normal, height);
    if (maps.count(key) || readsLeft == 0 || (worker && worker->Outstanding() + waiting.size() >= MaxOutstanding))
        return;
    --readsLeft;
    Entry& entry = maps[key];
    entry.normal = normal;
    entry.heightMap = height;
    entry.serial = ++serials;
    Job job;
    job.key = key;
    job.serial = entry.serial;
    job.material = material;
    job.smooth = static_cast<uint32_t>(ReliefSmooth() + 0.5f);
    job.read = read;
    if (!worker)
        worker = new Worker();
    worker->Ask(std::move(job));
}

pt::bk::ReliefMap pt::bk::FindReliefMap(IDirect3DBaseTexture9* normalMap, IDirect3DBaseTexture9* heightMap)
{
    const auto it = maps.find(MapKey(normalMap, heightMap));
    return it != maps.end() && it->second.state == State::Ready ? it->second.map : ReliefMap{};
}

uint32_t pt::bk::ReliefMapsPending()
{
    uint32_t pending = (worker ? worker->Outstanding() : 0u) + static_cast<uint32_t>(waiting.size());
    for (const auto& [key, entry] : maps)
        pending += entry.state == State::Building ? 1u : 0u;
    return pending;
}

void pt::bk::ForgetReliefMaps(void* texture)
{
    std::erase_if(maps, [&](auto& item)
    {
        Entry& entry = item.second;
        if (entry.normal != texture && entry.heightMap != texture)
            return false;
        DeferRelease(entry.resource, entry.map.slot);
        return true;
    });
}

float pt::bk::ReliefSmooth()
{
    if (reliefSmooth < 0.0f)
    {
        reliefSmooth = std::clamp(LevelSettings::Float("ReliefSmooth").value_or(ReliefSmoothDefault), 0.0f, 16.0f);
        spdlog::info("PathTracing: relief grain under {:.0f} texels smoothed", reliefSmooth);
    }
    return reliefSmooth;
}

void pt::bk::ResetReliefMaps()
{
    reliefSmooth = -1.0f;
    for (auto& [key, entry] : maps)
        DeferRelease(entry.resource, entry.map.slot);
    maps.clear();
    waiting.clear();
    if (worker)
        worker->Clear();
}
