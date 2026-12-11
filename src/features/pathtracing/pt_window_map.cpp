#include "stdafx.h"
#include "pt_backend_internal.hpp"

#include <algorithm>
#include <array>
#include <climits>
#include <cstdint>
#include <cstring>
#include <map>

// The windows in a building wall's specular mask, found once per texture for the rooms behind them
// (pt_primary.hlsl InteriorRoom). A pane is a connected area of the mask over WindowThreshold. Panes next to each other
// join into one window across the bars between them (sash rails, mullions) when the bar is narrow at the wall's world
// scale, which only the shader knows: so the windows are worked out here for every count of the distinct gaps joined
// along each axis, all the panes a joined pane reaches in one window, and the shader picks the counts for its wall.

namespace
{
    // The mask over which the wall is glass: the shader's threshold, bias + 0.25 * scale, in the texture's own values
    constexpr float WindowThreshold = 0.25f;
    // The mip read: the first no larger than this on either side
    constexpr uint32_t WindowMapSize = 256;
    // Panes smaller than this on either side, in texels of that mip, are specks of the mask
    constexpr int MinPane = 2;
    // A neighbour faces a pane when they overlap across the gap by at least this share of the smaller one
    constexpr float MinOverlap = 0.5f;
    // Distinct gaps between panes kept along each axis, the smallest; wider ones never join
    constexpr size_t MaxGaps = 16;

    struct Rgba { float r, g, b, a; };

    Rgba Unpack565(uint16_t c)
    {
        return { ((c >> 11) & 31) / 31.0f, ((c >> 5) & 63) / 63.0f, (c & 31) / 31.0f, 1.0f };
    }

    float Snorm8(uint8_t b)
    {
        return std::max(static_cast<int8_t>(b) / 127.0f, -1.0f);
    }

    Rgba Mix(const Rgba& a, const Rgba& b, float t)
    {
        return { a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1.0f };
    }

    // A BC1 colour block's 16 texels; allowThree: DXT1's mode with transparent black when c0 <= c1
    void DecodeColourBlock(const uint8_t* block, bool allowThree, Rgba out[16])
    {
        uint16_t c0, c1;
        uint32_t bits;
        std::memcpy(&c0, block, 2);
        std::memcpy(&c1, block + 2, 2);
        std::memcpy(&bits, block + 4, 4);
        Rgba palette[4]{ Unpack565(c0), Unpack565(c1) };
        if (c0 > c1 || !allowThree)
        {
            palette[2] = Mix(palette[0], palette[1], 1.0f / 3.0f);
            palette[3] = Mix(palette[0], palette[1], 2.0f / 3.0f);
        }
        else
        {
            palette[2] = Mix(palette[0], palette[1], 0.5f);
            palette[3] = { 0, 0, 0, 0 };
        }
        for (int i = 0; i < 16; ++i)
            out[i] = palette[(bits >> (2 * i)) & 3];
    }

    void DecodeBc3Alpha(const uint8_t* block, Rgba out[16])
    {
        const float a0 = block[0] / 255.0f, a1 = block[1] / 255.0f;
        float palette[8]{ a0, a1 };
        if (block[0] > block[1])
            for (int i = 1; i < 7; ++i)
                palette[i + 1] = (a0 * (7 - i) + a1 * i) / 7.0f;
        else
        {
            for (int i = 1; i < 5; ++i)
                palette[i + 1] = (a0 * (5 - i) + a1 * i) / 5.0f;
            palette[6] = 0.0f;
            palette[7] = 1.0f;
        }
        uint64_t bits = 0;
        std::memcpy(&bits, block + 2, 6);
        for (int i = 0; i < 16; ++i)
            out[i].a = palette[(bits >> (3 * i)) & 7];
    }

    // One channel of a locked level as the tracer's data view reads it (pt_material_textures.cpp TextureMapping)
    bool DecodeChannelImpl(D3DFORMAT format, const D3DLOCKED_RECT& lr, uint32_t width, uint32_t height, uint32_t channel,
        std::vector<float>& out)
    {
        out.assign(static_cast<size_t>(width) * height, 0.0f);
        const auto* bytes = static_cast<const uint8_t*>(lr.pBits);
        auto pick = [channel](const Rgba& c) { return channel == 0 ? c.r : channel == 1 ? c.g : channel == 2 ? c.b : c.a; };
        if (format == D3DFMT_DXT1 || format == D3DFMT_DXT2 || format == D3DFMT_DXT3 || format == D3DFMT_DXT4 ||
            format == D3DFMT_DXT5)
        {
            const bool bc1 = format == D3DFMT_DXT1;
            const uint32_t blockBytes = bc1 ? 8 : 16;
            for (uint32_t by = 0; by < (height + 3) / 4; ++by)
                for (uint32_t bx = 0; bx < (width + 3) / 4; ++bx)
                {
                    const uint8_t* block = bytes + static_cast<size_t>(by) * lr.Pitch + static_cast<size_t>(bx) * blockBytes;
                    Rgba texels[16];
                    if (bc1)
                        DecodeColourBlock(block, true, texels);
                    else
                    {
                        DecodeColourBlock(block + 8, false, texels);
                        if (format == D3DFMT_DXT4 || format == D3DFMT_DXT5)
                            DecodeBc3Alpha(block, texels);
                        else
                            for (int i = 0; i < 16; ++i)
                                texels[i].a = ((block[i / 2] >> (4 * (i & 1))) & 15) / 15.0f;
                    }
                    for (uint32_t i = 0; i < 16; ++i)
                    {
                        const uint32_t x = bx * 4 + (i & 3), y = by * 4 + i / 4;
                        if (x < width && y < height)
                            out[static_cast<size_t>(y) * width + x] = pick(texels[i]);
                    }
                }
            return true;
        }
        for (uint32_t y = 0; y < height; ++y)
        {
            const uint8_t* row = bytes + static_cast<size_t>(y) * lr.Pitch;
            for (uint32_t x = 0; x < width; ++x)
            {
                Rgba c{ 0, 0, 0, 1 };
                switch (format)
                {
                case D3DFMT_A8R8G8B8:
                case D3DFMT_X8R8G8B8:
                    c = { row[x * 4 + 2] / 255.0f, row[x * 4 + 1] / 255.0f, row[x * 4] / 255.0f,
                          format == D3DFMT_A8R8G8B8 ? row[x * 4 + 3] / 255.0f : 1.0f };
                    break;
                case D3DFMT_A8B8G8R8:
                case D3DFMT_X8B8G8R8:
                    c = { row[x * 4] / 255.0f, row[x * 4 + 1] / 255.0f, row[x * 4 + 2] / 255.0f,
                          format == D3DFMT_A8B8G8R8 ? row[x * 4 + 3] / 255.0f : 1.0f };
                    break;
                case D3DFMT_L8:
                    c = { row[x] / 255.0f, row[x] / 255.0f, row[x] / 255.0f, 1.0f };
                    break;
                case D3DFMT_A8L8:
                    c = { row[x * 2] / 255.0f, row[x * 2] / 255.0f, row[x * 2] / 255.0f, row[x * 2 + 1] / 255.0f };
                    break;
                case D3DFMT_A8:
                    c = { 1.0f, 1.0f, 1.0f, row[x] / 255.0f };
                    break;
                // The signed bump formats, as their SNORM views read them (-128 is -1)
                case D3DFMT_V8U8:
                case D3DFMT_CxV8U8:
                    c = { Snorm8(row[x * 2]), Snorm8(row[x * 2 + 1]), 0.0f, 1.0f };
                    break;
                case D3DFMT_Q8W8V8U8:
                    c = { Snorm8(row[x * 4]), Snorm8(row[x * 4 + 1]), Snorm8(row[x * 4 + 2]), Snorm8(row[x * 4 + 3]) };
                    break;
                case D3DFMT_X8L8V8U8:
                    c = { Snorm8(row[x * 4]), Snorm8(row[x * 4 + 1]), Snorm8(row[x * 4 + 2]), 1.0f };
                    break;
                case D3DFMT_V16U16:
                {
                    int16_t u, v;
                    std::memcpy(&u, row + x * 4, 2);
                    std::memcpy(&v, row + x * 4 + 2, 2);
                    c = { std::max(u / 32767.0f, -1.0f), std::max(v / 32767.0f, -1.0f), 0.0f, 1.0f };
                    break;
                }
                default:
                    return false;
                }
                out[static_cast<size_t>(y) * width + x] = pick(c);
            }
        }
        return true;
    }

    struct Pane { int x0, y0, x1, y1; };   // texels of the mip read, the far ends excluded; may reach past the texture

    // Connected areas of glass, the texture's edges wrapping as the wall repeats it
    std::vector<Pane> FindPanes(const std::vector<float>& mask, int width, int height, std::vector<uint32_t>& label)
    {
        std::vector<Pane> panes;
        label.assign(mask.size(), 0);
        std::vector<int> seen(mask.size(), -1);
        std::vector<std::pair<int, int>> stack;   // unwrapped texel coordinates
        for (int start = 0; start < width * height; ++start)
        {
            if (seen[start] >= 0 || mask[start] < WindowThreshold)
                continue;
            const int id = static_cast<int>(panes.size());
            Pane p{ start % width, start / width, start % width + 1, start / width + 1 };
            std::vector<int> members;
            stack.clear();
            stack.push_back({ start % width, start / width });
            seen[start] = id;
            while (!stack.empty())
            {
                const auto [x, y] = stack.back();
                stack.pop_back();
                members.push_back(((y % height + height) % height) * width + ((x % width + width) % width));
                p.x0 = std::min(p.x0, x); p.x1 = std::max(p.x1, x + 1);
                p.y0 = std::min(p.y0, y); p.y1 = std::max(p.y1, y + 1);
                constexpr int dx[4]{ 1, -1, 0, 0 }, dy[4]{ 0, 0, 1, -1 };
                for (int d = 0; d < 4; ++d)
                {
                    const int nx = x + dx[d], ny = y + dy[d];
                    const int wrapped = ((ny % height + height) % height) * width + ((nx % width + width) % width);
                    if (seen[wrapped] >= 0 || mask[wrapped] < WindowThreshold)
                        continue;
                    seen[wrapped] = id;
                    stack.push_back({ nx, ny });
                }
            }
            // A pane running all the way round the texture: the whole of it
            if (p.x1 - p.x0 > width) { p.x0 = 0; p.x1 = width; }
            if (p.y1 - p.y0 > height) { p.y0 = 0; p.y1 = height; }
            if (p.x1 - p.x0 < MinPane || p.y1 - p.y0 < MinPane)
            {
                panes.push_back({ 0, 0, 0, 0 });   // keeps the ids in step; labelled none
                continue;
            }
            panes.push_back(p);
            for (const int m : members)
                label[m] = static_cast<uint32_t>(id + 1);
        }
        return panes;
    }

    struct Link { size_t b; int gap; int shift; };   // shift: the copy of b met, in tiles along the side's axis

    // The nearest pane facing pane a on side (0: +u, 1: -u, 2: +v, 3: -v), with copies of the texture around it as the wall
    // repeats it; b == SIZE_MAX: none
    Link Neighbour(const std::vector<Pane>& panes, size_t a, int side, int width, int height)
    {
        const Pane& p = panes[a];
        Link best{ SIZE_MAX, INT_MAX, 0 };
        for (size_t b = 0; b < panes.size(); ++b)
        {
            const Pane& q0 = panes[b];
            if (q0.x1 <= q0.x0)
                continue;
            for (int k = -1; k <= 1; ++k)
            {
                if (b == a && k == 0)
                    continue;
                const bool across = side < 2;
                Pane q = q0;
                if (across) { q.x0 += k * width; q.x1 += k * width; }
                else        { q.y0 += k * height; q.y1 += k * height; }
                int gap, overlap, smaller;
                if (across)
                {
                    gap = side == 0 ? q.x0 - p.x1 : p.x0 - q.x1;
                    overlap = std::min(p.y1, q.y1) - std::max(p.y0, q.y0);
                    smaller = std::min(p.y1 - p.y0, q.y1 - q.y0);
                }
                else
                {
                    gap = side == 2 ? q.y0 - p.y1 : p.y0 - q.y1;
                    overlap = std::min(p.x1, q.x1) - std::max(p.x0, q.x0);
                    smaller = std::min(p.x1 - p.x0, q.x1 - q.x0);
                }
                if (gap < 0 || overlap < MinOverlap * smaller || gap >= best.gap)
                    continue;
                best = { b, gap, k };
            }
        }
        return best;
    }

    struct Edge { size_t a, b; int gap; int dx, dy; };   // b's copy at (dx, dy) tiles from a's

    // The distinct gaps of the edges along one axis, smallest first, at most MaxGaps
    std::vector<int> DistinctGaps(const std::vector<Edge>& edges)
    {
        std::vector<int> gaps;
        for (const Edge& e : edges)
            gaps.push_back(e.gap);
        std::sort(gaps.begin(), gaps.end());
        gaps.erase(std::unique(gaps.begin(), gaps.end()), gaps.end());
        if (gaps.size() > MaxGaps)
            gaps.resize(MaxGaps);
        return gaps;
    }

    // Panes joined into windows, each pane's offset from its set's root in tiles kept along (a window may cross the
    // texture's edge)
    struct Joins
    {
        std::vector<size_t> parent;
        std::vector<std::pair<int, int>> offset;   // from the parent

        explicit Joins(size_t n) : parent(n), offset(n, { 0, 0 })
        {
            for (size_t i = 0; i < n; ++i)
                parent[i] = i;
        }

        std::pair<size_t, std::pair<int, int>> Find(size_t x) const
        {
            std::pair<int, int> o{ 0, 0 };
            while (parent[x] != x)
            {
                o.first += offset[x].first;
                o.second += offset[x].second;
                x = parent[x];
            }
            return { x, o };
        }

        void Join(const Edge& e)
        {
            const auto [ra, oa] = Find(e.a);
            const auto [rb, ob] = Find(e.b);
            const std::pair<int, int> rel{ oa.first + e.dx - ob.first, oa.second + e.dy - ob.second };
            if (ra == rb)
                return;   // already one window (or the window would run round the whole texture: left as it is)
            parent[rb] = ra;
            offset[rb] = rel;
        }
    };
}

// The map, as RGBA32F texels. Row 0 starts with its header: (width, height, panes, mip), then (gaps across, gaps up,
// windows, 0). Rows 1..height hold the pane under each texel of the mip read (index + 1 in r, 0: no pane). After them, as
// one run of texels: the distinct gaps between panes side by side (u), 4 to a texel, then those between panes above each
// other (v), MaxGaps each, unused ones huge; per pane and per count of each joined, (window index + 1, the pane's tile
// in the window's frame); the windows' rectangles (x0, y0, x1, y1 in texels, may reach past the texture). The shader
// counts the gaps within its own limits and reads the window, so all panes of a window get the same one.
bool pt::bk::BuildWindowMap(IDirect3DTexture9* texture, uint32_t channel, WindowMap& out)
{
    const DWORD levels = texture->GetLevelCount();
    D3DSURFACE_DESC level{};
    DWORD mip = 0;
    for (; mip < levels; ++mip)
    {
        if (FAILED(texture->GetLevelDesc(mip, &level)))
            return false;
        if (std::max(level.Width, level.Height) <= WindowMapSize || mip + 1 == levels)
            break;
    }
    if (level.Pool == D3DPOOL_DEFAULT && !(level.Usage & D3DUSAGE_DYNAMIC))
        return false;   // no copy in system memory to read
    if (level.Width < 4 || level.Height < 4)
        return false;
    const int width = static_cast<int>(level.Width), height = static_cast<int>(level.Height);
    D3DLOCKED_RECT lr{};
    if (FAILED(texture->LockRect(mip, &lr, nullptr, D3DLOCK_READONLY)))
        return false;
    std::vector<float> mask;
    const bool decoded = DecodeChannelImpl(level.Format, lr, level.Width, level.Height, channel, mask);
    texture->UnlockRect(mip);
    if (!decoded)
        return false;

    std::vector<uint32_t> label;
    const std::vector<Pane> panes = FindPanes(mask, width, height, label);

    // Each pane with its nearest neighbour on every side
    std::vector<Edge> acrossEdges, upEdges;
    for (size_t i = 0; i < panes.size(); ++i)
    {
        if (panes[i].x1 <= panes[i].x0)
            continue;
        for (int side = 0; side < 4; ++side)
        {
            const Link n = Neighbour(panes, i, side, width, height);
            if (n.b == SIZE_MAX)
                continue;
            if (side < 2)
                acrossEdges.push_back({ i, n.b, n.gap, n.shift, 0 });
            else
                upEdges.push_back({ i, n.b, n.gap, 0, n.shift });
        }
    }
    const std::vector<int> gapsU = DistinctGaps(acrossEdges), gapsV = DistinctGaps(upEdges);
    const size_t countsU = gapsU.size() + 1, countsV = gapsV.size() + 1;

    // The windows for every count of the gaps joined along each axis
    struct Window { size_t first; Pane rect; };
    std::vector<Window> windows;
    std::map<std::array<int, 5>, uint32_t> known;
    struct Entry { uint32_t window; int dx, dy; };
    std::vector<Entry> entries(panes.size() * countsU * countsV, { 0, 0, 0 });
    for (size_t iu = 0; iu < countsU; ++iu)
        for (size_t iv = 0; iv < countsV; ++iv)
        {
            Joins joins(panes.size());
            for (const Edge& e : acrossEdges)
                if (iu > 0 && e.gap <= gapsU[iu - 1])
                    joins.Join(e);
            for (const Edge& e : upEdges)
                if (iv > 0 && e.gap <= gapsV[iv - 1])
                    joins.Join(e);
            // Each set in the frame of its first pane
            std::vector<size_t> first(panes.size(), SIZE_MAX);
            std::vector<std::pair<int, int>> firstOffset(panes.size());
            for (size_t i = 0; i < panes.size(); ++i)
            {
                if (panes[i].x1 <= panes[i].x0)
                    continue;
                const auto [root, o] = joins.Find(i);
                if (first[root] == SIZE_MAX)
                {
                    first[root] = i;
                    firstOffset[root] = o;
                }
            }
            std::vector<Pane> rects(panes.size(), { INT_MAX, INT_MAX, INT_MIN, INT_MIN });
            std::vector<std::pair<int, int>> tileOf(panes.size());
            for (size_t i = 0; i < panes.size(); ++i)
            {
                if (panes[i].x1 <= panes[i].x0)
                    continue;
                const auto [root, o] = joins.Find(i);
                tileOf[i] = { o.first - firstOffset[root].first, o.second - firstOffset[root].second };
                const int sx = tileOf[i].first * width, sy = tileOf[i].second * height;
                Pane& r = rects[root];
                r.x0 = std::min(r.x0, panes[i].x0 + sx); r.x1 = std::max(r.x1, panes[i].x1 + sx);
                r.y0 = std::min(r.y0, panes[i].y0 + sy); r.y1 = std::max(r.y1, panes[i].y1 + sy);
            }
            for (size_t i = 0; i < panes.size(); ++i)
            {
                if (panes[i].x1 <= panes[i].x0)
                    continue;
                const size_t root = joins.Find(i).first;
                const Pane& r = rects[root];
                // The same window for another count of gaps: the same index
                const std::array<int, 5> key{ static_cast<int>(first[root]), r.x0, r.y0, r.x1, r.y1 };
                const auto [found, added] = known.try_emplace(key, static_cast<uint32_t>(windows.size()));
                if (added)
                    windows.push_back({ first[root], r });
                const uint32_t index = found->second;
                entries[(i * countsU + iu) * countsV + iv] = { index + 1, tileOf[i].first, tileOf[i].second };
            }
        }

    const uint32_t gapsAt = 0, entriesAt = 2 * (MaxGaps / 4);
    const uint32_t windowsAt = entriesAt + static_cast<uint32_t>(entries.size());
    const uint32_t tableTexels = windowsAt + static_cast<uint32_t>(windows.size());
    out.width = static_cast<uint32_t>(width);
    out.height = 1 + static_cast<uint32_t>(height) + (tableTexels + out.width - 1) / out.width;
    out.mip = mip;
    out.panes = 0;
    out.texels.assign(static_cast<size_t>(out.width) * out.height * 4, 0.0f);
    auto texel = [&](uint32_t x, uint32_t y) { return &out.texels[(static_cast<size_t>(y) * out.width + x) * 4]; };
    auto table = [&](uint32_t n) { return texel(n % out.width, 1 + height + n / out.width); };
    for (int y = 0; y < height; ++y)
        for (int x = 0; x < width; ++x)
            texel(x, y + 1)[0] = static_cast<float>(label[static_cast<size_t>(y) * width + x]);
    for (size_t k = 0; k < MaxGaps; ++k)
    {
        table(gapsAt + static_cast<uint32_t>(k / 4))[k % 4] = k < gapsU.size() ? static_cast<float>(gapsU[k]) : 1e9f;
        table(gapsAt + MaxGaps / 4 + static_cast<uint32_t>(k / 4))[k % 4] =
            k < gapsV.size() ? static_cast<float>(gapsV[k]) : 1e9f;
    }
    for (size_t n = 0; n < entries.size(); ++n)
    {
        float* t = table(entriesAt + static_cast<uint32_t>(n));
        t[0] = static_cast<float>(entries[n].window);
        t[1] = static_cast<float>(entries[n].dx);
        t[2] = static_cast<float>(entries[n].dy);
    }
    for (size_t n = 0; n < windows.size(); ++n)
    {
        float* t = table(windowsAt + static_cast<uint32_t>(n));
        const Pane& r = windows[n].rect;
        t[0] = static_cast<float>(r.x0); t[1] = static_cast<float>(r.y0);
        t[2] = static_cast<float>(r.x1); t[3] = static_cast<float>(r.y1);
    }
    for (const Pane& p : panes)
        out.panes += p.x1 > p.x0 ? 1u : 0u;
    float* header = texel(0, 0);
    header[0] = static_cast<float>(width);
    header[1] = static_cast<float>(height);
    header[2] = static_cast<float>(panes.size());
    header[3] = static_cast<float>(mip);
    header = texel(1, 0);
    header[0] = static_cast<float>(gapsU.size());
    header[1] = static_cast<float>(gapsV.size());
    header[2] = static_cast<float>(windows.size());
    return true;
}

bool pt::bk::DecodeChannel(D3DFORMAT format, const D3DLOCKED_RECT& lr, uint32_t width, uint32_t height, uint32_t channel,
    std::vector<float>& out)
{
    return DecodeChannelImpl(format, lr, width, height, channel, out);
}
