#include "stdafx.h"
#include "pt_loose_internal.hpp"

#include <objbase.h>
#include <wincodec.h>
#include <wrl/client.h>

#include <array>
#include <cctype>
#include <cmath>
#include <cstring>
#include <cwctype>

#pragma comment(lib, "windowscodecs.lib")

// The loose asset loader's images (pt_loose_assets.cpp): DDS read as stored, everything else decoded through WIC with a
// mip chain made here, and the small JSON reader the sets' .pbr.json files need. Worker threads only.

using Microsoft::WRL::ComPtr;

namespace
{
    using namespace pt::loose;

    constexpr uint32_t MaxDecodeSide = 8192;   // a larger image is no texture of this game's

    // ---- WIC

    IWICImagingFactory* Factory()
    {
        thread_local ComPtr<IWICImagingFactory> factory;
        if (!factory)
        {
            EnsureCom();
            CoCreateInstance(CLSID_WICImagingFactory, nullptr, CLSCTX_INPROC_SERVER, IID_PPV_ARGS(&factory));
        }
        return factory.Get();
    }

    struct Pixels
    {
        uint32_t width = 0, height = 0;
        bool sixteen = false;         // the source holds 16 bits a channel
        bool alphaChannel = false;    // the source has an alpha channel
        std::vector<uint8_t> rgba;    // RGBA8, when asked for colour
        std::vector<uint16_t> grey16; // 16-bit grey, when asked for it
        std::vector<uint8_t> grey8;   // 8-bit grey, when asked for it
    };

    enum class Want { Rgba, Grey8, Grey16 };

    bool Decode(IWICBitmapDecoder* decoder, Want want, Pixels& out, std::string& error)
    {
        IWICImagingFactory* factory = Factory();
        ComPtr<IWICBitmapFrameDecode> frame;
        if (!factory || FAILED(decoder->GetFrame(0, &frame)))
        {
            error = "no image in it";
            return false;
        }
        UINT w = 0, h = 0;
        frame->GetSize(&w, &h);
        if (w == 0 || h == 0 || w > MaxDecodeSide || h > MaxDecodeSide)
        {
            error = fmt::format("its size {}x{} is out of range", w, h);
            return false;
        }
        WICPixelFormatGUID format{};
        frame->GetPixelFormat(&format);
        ComPtr<IWICComponentInfo> info;
        ComPtr<IWICPixelFormatInfo> formatInfo;
        UINT bits = 0, channels = 0;
        if (SUCCEEDED(factory->CreateComponentInfo(format, &info)) && SUCCEEDED(info.As(&formatInfo)))
        {
            formatInfo->GetBitsPerPixel(&bits);
            formatInfo->GetChannelCount(&channels);
        }
        out.width = w;
        out.height = h;
        out.sixteen = channels > 0 && bits / channels >= 16;
        out.alphaChannel = channels == 2 || channels == 4;

        const WICPixelFormatGUID target = want == Want::Rgba ? GUID_WICPixelFormat32bppRGBA
                                        : want == Want::Grey16 ? GUID_WICPixelFormat16bppGray : GUID_WICPixelFormat8bppGray;
        const UINT pixelBytes = want == Want::Rgba ? 4 : want == Want::Grey16 ? 2 : 1;
        ComPtr<IWICFormatConverter> converter;
        if (FAILED(factory->CreateFormatConverter(&converter)) ||
            FAILED(converter->Initialize(frame.Get(), target, WICBitmapDitherTypeNone, nullptr, 0.0, WICBitmapPaletteTypeCustom)))
        {
            error = "WIC cannot convert its pixels";
            return false;
        }
        const UINT stride = w * pixelBytes;
        const UINT bytes = stride * h;
        void* destination = nullptr;
        if (want == Want::Rgba)
            destination = (out.rgba.resize(bytes), out.rgba.data());
        else if (want == Want::Grey16)
            destination = (out.grey16.resize(static_cast<size_t>(w) * h), out.grey16.data());
        else
            destination = (out.grey8.resize(bytes), out.grey8.data());
        if (FAILED(converter->CopyPixels(nullptr, stride, bytes, static_cast<BYTE*>(destination))))
        {
            error = "WIC cannot decode it";
            return false;
        }
        return true;
    }

    bool DecodeFile(const std::filesystem::path& file, Want want, Pixels& out, std::string& error)
    {
        IWICImagingFactory* factory = Factory();
        ComPtr<IWICBitmapDecoder> decoder;
        if (!factory || FAILED(factory->CreateDecoderFromFilename(file.c_str(), nullptr, GENERIC_READ,
                WICDecodeMetadataCacheOnDemand, &decoder)))
        {
            error = "WIC cannot open it";
            return false;
        }
        return Decode(decoder.Get(), want, out, error);
    }

    bool DecodeMemory(const void* bytes, size_t size, Want want, Pixels& out, std::string& error)
    {
        IWICImagingFactory* factory = Factory();
        ComPtr<IWICStream> stream;
        ComPtr<IWICBitmapDecoder> decoder;
        if (!factory || size == 0 || size > 0x7fffffff || FAILED(factory->CreateStream(&stream)) ||
            FAILED(stream->InitializeFromMemory(static_cast<BYTE*>(const_cast<void*>(bytes)), static_cast<DWORD>(size))) ||
            FAILED(factory->CreateDecoderFromStream(stream.Get(), nullptr, WICDecodeMetadataCacheOnDemand, &decoder)))
        {
            error = "WIC cannot read the image";
            return false;
        }
        return Decode(decoder.Get(), want, out, error);
    }

    // ---- Mip chains, made in float a level at a time

    float SrgbToLinear(float c)
    {
        return c <= 0.04045f ? c / 12.92f : std::pow((c + 0.055f) / 1.055f, 2.4f);
    }

    float LinearToSrgb(float c)
    {
        c = std::clamp(c, 0.0f, 1.0f);
        return c <= 0.0031308f ? c * 12.92f : 1.055f * std::pow(c, 1.0f / 2.4f) - 0.055f;
    }

    const std::array<float, 256>& SrgbTable()
    {
        static const std::array<float, 256> table = [] {
            std::array<float, 256> t{};
            for (int i = 0; i < 256; ++i)
                t[i] = SrgbToLinear(i / 255.0f);
            return t;
        }();
        return table;
    }

    uint8_t Unorm8(float v)
    {
        return static_cast<uint8_t>(std::clamp(v, 0.0f, 1.0f) * 255.0f + 0.5f);
    }

    uint16_t Unorm16(float v)
    {
        return static_cast<uint16_t>(std::clamp(v, 0.0f, 1.0f) * 65535.0f + 0.5f);
    }

    // A level of `channels` floats a texel
    struct Level
    {
        uint32_t width = 0, height = 0, channels = 0;
        std::vector<float> v;
        float* At(uint32_t x, uint32_t y) { return &v[(static_cast<size_t>(y) * width + x) * channels]; }
    };

    Level Halve(Level& src, bool renormalize)
    {
        Level dst;
        dst.width = std::max(1u, src.width / 2);
        dst.height = std::max(1u, src.height / 2);
        dst.channels = src.channels;
        dst.v.resize(static_cast<size_t>(dst.width) * dst.height * dst.channels);
        for (uint32_t y = 0; y < dst.height; ++y)
            for (uint32_t x = 0; x < dst.width; ++x)
            {
                float* out = dst.At(x, y);
                for (uint32_t k = 0; k < 4; ++k)
                {
                    const uint32_t sx = std::min(2 * x + (k & 1), src.width - 1), sy = std::min(2 * y + (k >> 1), src.height - 1);
                    const float* in = src.At(sx, sy);
                    for (uint32_t c = 0; c < dst.channels; ++c)
                        out[c] += in[c] * 0.25f;
                }
                if (renormalize)
                {
                    const float len = std::sqrt(out[0] * out[0] + out[1] * out[1] + out[2] * out[2]);
                    if (len > 1e-6f)
                        for (uint32_t c = 0; c < 3; ++c)
                            out[c] /= len;
                    else
                        out[0] = out[1] = 0.0f, out[2] = 1.0f;
                }
            }
        return dst;
    }

    // Writes level after level of `top` into out (format already set), skipping those larger than maxSize
    template <typename Quantize>
    void BuildChain(Level top, Image& out, uint32_t maxSize, uint32_t texelBytes, bool renormalize, Quantize quantize)
    {
        out.data.clear();
        out.offsets.clear();
        out.rowBytes.clear();
        out.rows.clear();
        Level level = std::move(top);
        bool first = true;
        for (;;)
        {
            if (std::max(level.width, level.height) <= std::max(maxSize, 1u) || (level.width == 1 && level.height == 1))
            {
                if (first)
                {
                    out.width = level.width;
                    out.height = level.height;
                    first = false;
                }
                out.offsets.push_back(out.data.size());
                out.rowBytes.push_back(level.width * texelBytes);
                out.rows.push_back(level.height);
                const size_t at = out.data.size();
                out.data.resize(at + static_cast<size_t>(level.width) * level.height * texelBytes);
                uint8_t* dst = out.data.data() + at;
                for (size_t i = 0, n = static_cast<size_t>(level.width) * level.height; i < n; ++i)
                    quantize(&level.v[i * level.channels], dst + i * texelBytes);
            }
            if (level.width == 1 && level.height == 1)
                break;
            level = Halve(level, renormalize);
        }
        out.mips = static_cast<uint32_t>(out.offsets.size());
    }

    bool BuildFromPixels(const Pixels& px, const DecodeOptions& o, Image& out, std::string& error)
    {
        const uint32_t w = px.width, h = px.height;
        const size_t n = static_cast<size_t>(w) * h;
        Level top;
        top.width = w;
        top.height = h;
        switch (o.kind)
        {
        case MapKind::Albedo:
        {
            const auto& lut = SrgbTable();
            top.channels = 4;
            top.v.resize(n * 4);
            uint8_t lowest = 255;
            for (size_t i = 0; i < n; ++i)
            {
                const uint8_t* s = &px.rgba[i * 4];
                top.v[i * 4 + 0] = lut[s[0]];
                top.v[i * 4 + 1] = lut[s[1]];
                top.v[i * 4 + 2] = lut[s[2]];
                top.v[i * 4 + 3] = s[3] / 255.0f;
                lowest = std::min(lowest, s[3]);
            }
            out.format = DXGI_FORMAT_R8G8B8A8_UNORM_SRGB;
            out.hasAlpha = px.alphaChannel && lowest < 250;
            BuildChain(std::move(top), out, o.maxSize, 4, false, [](const float* v, uint8_t* d) {
                d[0] = Unorm8(LinearToSrgb(v[0]));
                d[1] = Unorm8(LinearToSrgb(v[1]));
                d[2] = Unorm8(LinearToSrgb(v[2]));
                d[3] = Unorm8(v[3]);
            });
            return true;
        }
        case MapKind::Normal:
        {
            top.channels = 3;
            top.v.resize(n * 3);
            for (size_t i = 0; i < n; ++i)
            {
                const uint8_t* s = &px.rgba[i * 4];
                const float x = s[0] / 127.5f - 1.0f;
                float y = s[1] / 127.5f - 1.0f;
                if (o.flipGreen)
                    y = -y;
                const float z = std::sqrt(std::max(0.0f, 1.0f - x * x - y * y));
                const float len = std::sqrt(x * x + y * y + z * z);
                top.v[i * 3 + 0] = len > 1e-6f ? x / len : 0.0f;
                top.v[i * 3 + 1] = len > 1e-6f ? y / len : 0.0f;
                top.v[i * 3 + 2] = len > 1e-6f ? z / len : 1.0f;
            }
            out.format = DXGI_FORMAT_R8G8_UNORM;
            out.twoChannel = true;
            BuildChain(std::move(top), out, o.maxSize, 2, true, [](const float* v, uint8_t* d) {
                d[0] = Unorm8(v[0] * 0.5f + 0.5f);
                d[1] = Unorm8(v[1] * 0.5f + 0.5f);
            });
            return true;
        }
        case MapKind::Height:
        {
            top.channels = 1;
            top.v.resize(n);
            if (!px.grey16.empty())
                for (size_t i = 0; i < n; ++i)
                    top.v[i] = px.grey16[i] / 65535.0f;
            else
                for (size_t i = 0; i < n; ++i)
                    top.v[i] = px.grey8[i] / 255.0f;
            if (px.sixteen && !px.grey16.empty())
            {
                out.format = DXGI_FORMAT_R16_UNORM;
                BuildChain(std::move(top), out, o.maxSize, 2, false, [](const float* v, uint8_t* d) {
                    const uint16_t u = Unorm16(v[0]);
                    std::memcpy(d, &u, 2);
                });
            }
            else
            {
                out.format = DXGI_FORMAT_R8_UNORM;
                BuildChain(std::move(top), out, o.maxSize, 1, false, [](const float* v, uint8_t* d) { d[0] = Unorm8(v[0]); });
            }
            return true;
        }
        case MapKind::Roughness:
        case MapKind::Metalness:
        {
            top.channels = 1;
            top.v.resize(n);
            const float scale = std::isfinite(o.scale) ? std::max(o.scale, 0.0f) : 1.0f;
            if (o.channel >= 0 && o.channel < 4 && !px.rgba.empty())
                for (size_t i = 0; i < n; ++i)
                    top.v[i] = std::min(px.rgba[i * 4 + o.channel] / 255.0f * scale, 1.0f);
            else if (!px.grey8.empty())
                for (size_t i = 0; i < n; ++i)
                    top.v[i] = std::min(px.grey8[i] / 255.0f * scale, 1.0f);
            else
            {
                error = "no grey pixels";
                return false;
            }
            out.format = DXGI_FORMAT_R8_UNORM;
            BuildChain(std::move(top), out, o.maxSize, 1, false, [](const float* v, uint8_t* d) { d[0] = Unorm8(v[0]); });
            return true;
        }
        default:
            error = "unknown map";
            return false;
        }
    }

    Want WantFor(const DecodeOptions& o)
    {
        switch (o.kind)
        {
        case MapKind::Albedo:
        case MapKind::Normal:
            return Want::Rgba;
        case MapKind::Height:
            return Want::Grey16;
        default:
            return o.channel >= 0 ? Want::Rgba : Want::Grey8;
        }
    }

    // ---- DDS

    constexpr uint32_t FourCC(char a, char b, char c, char d)
    {
        return static_cast<uint32_t>(static_cast<uint8_t>(a)) | (static_cast<uint32_t>(static_cast<uint8_t>(b)) << 8) |
            (static_cast<uint32_t>(static_cast<uint8_t>(c)) << 16) | (static_cast<uint32_t>(static_cast<uint8_t>(d)) << 24);
    }

#pragma pack(push, 1)
    struct DdsPixelFormat
    {
        uint32_t size, flags, fourCC, rgbBits, rMask, gMask, bMask, aMask;
    };
    struct DdsHeader
    {
        uint32_t size, flags, height, width, pitchOrLinearSize, depth, mipMapCount;
        uint32_t reserved1[11];
        DdsPixelFormat format;
        uint32_t caps, caps2, caps3, caps4, reserved2;
    };
    struct DdsHeader10
    {
        uint32_t dxgiFormat, resourceDimension, miscFlag, arraySize, miscFlags2;
    };
#pragma pack(pop)
    static_assert(sizeof(DdsHeader) == 124 && sizeof(DdsHeader10) == 20);

    constexpr uint32_t DdpfAlphaPixels = 0x1, DdpfFourCC = 0x4, DdpfRgb = 0x40, DdpfLuminance = 0x20000;
    constexpr uint32_t Caps2Cubemap = 0x200, Caps2Volume = 0x200000;

    bool IsBlock(DXGI_FORMAT f)
    {
        return (f >= DXGI_FORMAT_BC1_TYPELESS && f <= DXGI_FORMAT_BC5_SNORM) || (f >= DXGI_FORMAT_BC7_TYPELESS && f <= DXGI_FORMAT_BC7_UNORM_SRGB);
    }

    // Bytes of a 4x4 block, or of a texel when not block compressed; 0 for a format the loader does not take
    uint32_t FormatBytes(DXGI_FORMAT f)
    {
        switch (f)
        {
        case DXGI_FORMAT_BC1_UNORM: case DXGI_FORMAT_BC1_UNORM_SRGB: case DXGI_FORMAT_BC4_UNORM: case DXGI_FORMAT_BC4_SNORM:
            return 8;
        case DXGI_FORMAT_BC2_UNORM: case DXGI_FORMAT_BC2_UNORM_SRGB: case DXGI_FORMAT_BC3_UNORM: case DXGI_FORMAT_BC3_UNORM_SRGB:
        case DXGI_FORMAT_BC5_UNORM: case DXGI_FORMAT_BC5_SNORM: case DXGI_FORMAT_BC7_UNORM: case DXGI_FORMAT_BC7_UNORM_SRGB:
            return 16;
        case DXGI_FORMAT_R8_UNORM:
            return 1;
        case DXGI_FORMAT_R8G8_UNORM: case DXGI_FORMAT_R16_UNORM:
            return 2;
        case DXGI_FORMAT_R8G8B8A8_UNORM: case DXGI_FORMAT_R8G8B8A8_UNORM_SRGB: case DXGI_FORMAT_B8G8R8A8_UNORM:
        case DXGI_FORMAT_B8G8R8A8_UNORM_SRGB: case DXGI_FORMAT_B8G8R8X8_UNORM: case DXGI_FORMAT_B8G8R8X8_UNORM_SRGB:
            return 4;
        default:
            return 0;
        }
    }

    DXGI_FORMAT Typed(DXGI_FORMAT f)
    {
        switch (f)
        {
        case DXGI_FORMAT_BC1_TYPELESS: return DXGI_FORMAT_BC1_UNORM;
        case DXGI_FORMAT_BC2_TYPELESS: return DXGI_FORMAT_BC2_UNORM;
        case DXGI_FORMAT_BC3_TYPELESS: return DXGI_FORMAT_BC3_UNORM;
        case DXGI_FORMAT_BC4_TYPELESS: return DXGI_FORMAT_BC4_UNORM;
        case DXGI_FORMAT_BC5_TYPELESS: return DXGI_FORMAT_BC5_UNORM;
        case DXGI_FORMAT_BC7_TYPELESS: return DXGI_FORMAT_BC7_UNORM;
        case DXGI_FORMAT_R8G8B8A8_TYPELESS: return DXGI_FORMAT_R8G8B8A8_UNORM;
        case DXGI_FORMAT_B8G8R8A8_TYPELESS: return DXGI_FORMAT_B8G8R8A8_UNORM;
        case DXGI_FORMAT_R8_TYPELESS: return DXGI_FORMAT_R8_UNORM;
        case DXGI_FORMAT_R8G8_TYPELESS: return DXGI_FORMAT_R8G8_UNORM;
        case DXGI_FORMAT_R16_TYPELESS: return DXGI_FORMAT_R16_UNORM;
        default: return f;
        }
    }

    DXGI_FORMAT Srgb(DXGI_FORMAT f)
    {
        switch (f)
        {
        case DXGI_FORMAT_BC1_UNORM: return DXGI_FORMAT_BC1_UNORM_SRGB;
        case DXGI_FORMAT_BC2_UNORM: return DXGI_FORMAT_BC2_UNORM_SRGB;
        case DXGI_FORMAT_BC3_UNORM: return DXGI_FORMAT_BC3_UNORM_SRGB;
        case DXGI_FORMAT_BC7_UNORM: return DXGI_FORMAT_BC7_UNORM_SRGB;
        case DXGI_FORMAT_R8G8B8A8_UNORM: return DXGI_FORMAT_R8G8B8A8_UNORM_SRGB;
        case DXGI_FORMAT_B8G8R8A8_UNORM: return DXGI_FORMAT_B8G8R8A8_UNORM_SRGB;
        case DXGI_FORMAT_B8G8R8X8_UNORM: return DXGI_FORMAT_B8G8R8X8_UNORM_SRGB;
        default: return f;
        }
    }

    DXGI_FORMAT Unsrgb(DXGI_FORMAT f)
    {
        switch (f)
        {
        case DXGI_FORMAT_BC1_UNORM_SRGB: return DXGI_FORMAT_BC1_UNORM;
        case DXGI_FORMAT_BC2_UNORM_SRGB: return DXGI_FORMAT_BC2_UNORM;
        case DXGI_FORMAT_BC3_UNORM_SRGB: return DXGI_FORMAT_BC3_UNORM;
        case DXGI_FORMAT_BC7_UNORM_SRGB: return DXGI_FORMAT_BC7_UNORM;
        case DXGI_FORMAT_R8G8B8A8_UNORM_SRGB: return DXGI_FORMAT_R8G8B8A8_UNORM;
        case DXGI_FORMAT_B8G8R8A8_UNORM_SRGB: return DXGI_FORMAT_B8G8R8A8_UNORM;
        case DXGI_FORMAT_B8G8R8X8_UNORM_SRGB: return DXGI_FORMAT_B8G8R8X8_UNORM;
        default: return f;
        }
    }

    bool HasSrgb(DXGI_FORMAT f)
    {
        return Srgb(f) != f || f == DXGI_FORMAT_BC1_UNORM_SRGB || f == DXGI_FORMAT_BC2_UNORM_SRGB || f == DXGI_FORMAT_BC3_UNORM_SRGB ||
            f == DXGI_FORMAT_BC7_UNORM_SRGB || f == DXGI_FORMAT_R8G8B8A8_UNORM_SRGB || f == DXGI_FORMAT_B8G8R8A8_UNORM_SRGB ||
            f == DXGI_FORMAT_B8G8R8X8_UNORM_SRGB;
    }

    const char* FormatName(DXGI_FORMAT f)
    {
        switch (f)
        {
        case DXGI_FORMAT_BC1_UNORM: case DXGI_FORMAT_BC1_UNORM_SRGB: return "BC1";
        case DXGI_FORMAT_BC2_UNORM: case DXGI_FORMAT_BC2_UNORM_SRGB: return "BC2";
        case DXGI_FORMAT_BC3_UNORM: case DXGI_FORMAT_BC3_UNORM_SRGB: return "BC3";
        case DXGI_FORMAT_BC4_UNORM: return "BC4";
        case DXGI_FORMAT_BC4_SNORM: return "BC4 signed";
        case DXGI_FORMAT_BC5_UNORM: return "BC5";
        case DXGI_FORMAT_BC5_SNORM: return "BC5 signed";
        case DXGI_FORMAT_BC7_UNORM: case DXGI_FORMAT_BC7_UNORM_SRGB: return "BC7";
        case DXGI_FORMAT_R8_UNORM: return "R8";
        case DXGI_FORMAT_R8G8_UNORM: return "R8G8";
        case DXGI_FORMAT_R16_UNORM: return "R16";
        case DXGI_FORMAT_R8G8B8A8_UNORM: case DXGI_FORMAT_R8G8B8A8_UNORM_SRGB: return "RGBA8";
        case DXGI_FORMAT_B8G8R8A8_UNORM: case DXGI_FORMAT_B8G8R8A8_UNORM_SRGB: return "BGRA8";
        case DXGI_FORMAT_B8G8R8X8_UNORM: case DXGI_FORMAT_B8G8R8X8_UNORM_SRGB: return "BGRX8";
        default: return "?";
        }
    }

    // The file's format; UNKNOWN for one the loader does not take
    DXGI_FORMAT DdsFormat(const DdsHeader& h, const DdsHeader10* h10)
    {
        if (h10)
            return FormatBytes(Typed(static_cast<DXGI_FORMAT>(h10->dxgiFormat))) ? Typed(static_cast<DXGI_FORMAT>(h10->dxgiFormat))
                                                                               : DXGI_FORMAT_UNKNOWN;
        const DdsPixelFormat& pf = h.format;
        if (pf.flags & DdpfFourCC)
        {
            switch (pf.fourCC)
            {
            case FourCC('D', 'X', 'T', '1'): return DXGI_FORMAT_BC1_UNORM;
            case FourCC('D', 'X', 'T', '2'): case FourCC('D', 'X', 'T', '3'): return DXGI_FORMAT_BC2_UNORM;
            case FourCC('D', 'X', 'T', '4'): case FourCC('D', 'X', 'T', '5'): return DXGI_FORMAT_BC3_UNORM;
            case FourCC('A', 'T', 'I', '1'): case FourCC('B', 'C', '4', 'U'): return DXGI_FORMAT_BC4_UNORM;
            case FourCC('B', 'C', '4', 'S'): return DXGI_FORMAT_BC4_SNORM;
            case FourCC('A', 'T', 'I', '2'): case FourCC('B', 'C', '5', 'U'): return DXGI_FORMAT_BC5_UNORM;
            case FourCC('B', 'C', '5', 'S'): return DXGI_FORMAT_BC5_SNORM;
            default: return DXGI_FORMAT_UNKNOWN;
            }
        }
        if ((pf.flags & DdpfRgb) && pf.rgbBits == 32)
        {
            if (pf.rMask == 0x00ff0000 && pf.gMask == 0x0000ff00 && pf.bMask == 0x000000ff)
                return (pf.flags & DdpfAlphaPixels) && pf.aMask == 0xff000000 ? DXGI_FORMAT_B8G8R8A8_UNORM : DXGI_FORMAT_B8G8R8X8_UNORM;
            if (pf.rMask == 0x000000ff && pf.gMask == 0x0000ff00 && pf.bMask == 0x00ff0000)
                return DXGI_FORMAT_R8G8B8A8_UNORM;
        }
        if (pf.flags & DdpfLuminance)
        {
            if (pf.rgbBits == 8 && pf.rMask == 0xff)
                return DXGI_FORMAT_R8_UNORM;
            if (pf.rgbBits == 16 && pf.rMask == 0xffff)
                return DXGI_FORMAT_R16_UNORM;
        }
        return DXGI_FORMAT_UNKNOWN;
    }

    std::vector<uint8_t> ReadWhole(const std::filesystem::path& file, std::string& error)
    {
        std::vector<uint8_t> bytes;
        HANDLE h = CreateFileW(file.c_str(), GENERIC_READ, FILE_SHARE_READ, nullptr, OPEN_EXISTING, FILE_FLAG_SEQUENTIAL_SCAN, nullptr);
        if (h == INVALID_HANDLE_VALUE)
        {
            error = "cannot be opened";
            return bytes;
        }
        LARGE_INTEGER size{};
        if (!GetFileSizeEx(h, &size) || size.QuadPart <= 0 || size.QuadPart > (256ll << 20))
        {
            CloseHandle(h);
            error = "its size is out of range";
            return bytes;
        }
        bytes.resize(static_cast<size_t>(size.QuadPart));
        DWORD read = 0;
        const BOOL ok = ::ReadFile(h, bytes.data(), static_cast<DWORD>(bytes.size()), &read, nullptr);
        CloseHandle(h);
        if (!ok || read != bytes.size())
        {
            bytes.clear();
            error = "cannot be read";
        }
        return bytes;
    }

    struct Dds
    {
        DXGI_FORMAT format = DXGI_FORMAT_UNKNOWN;
        uint32_t width = 0, height = 0, mips = 0;
        std::vector<uint8_t> bytes;
        size_t dataOffset = 0;
    };

    uint32_t MipRowBytes(DXGI_FORMAT f, uint32_t w)
    {
        return IsBlock(f) ? std::max(1u, (w + 3) / 4) * FormatBytes(f) : w * FormatBytes(f);
    }

    uint32_t MipRows(DXGI_FORMAT f, uint32_t h)
    {
        return IsBlock(f) ? std::max(1u, (h + 3) / 4) : h;
    }

    bool ParseDds(const std::filesystem::path& file, Dds& dds, std::string& error)
    {
        dds.bytes = ReadWhole(file, error);
        if (dds.bytes.empty())
            return false;
        if (dds.bytes.size() < 4 + sizeof(DdsHeader) || std::memcmp(dds.bytes.data(), "DDS ", 4) != 0)
        {
            error = "not a DDS file";
            return false;
        }
        DdsHeader h;
        std::memcpy(&h, dds.bytes.data() + 4, sizeof(h));
        size_t offset = 4 + sizeof(DdsHeader);
        DdsHeader10 h10{};
        const bool dx10 = (h.format.flags & DdpfFourCC) && h.format.fourCC == FourCC('D', 'X', '1', '0');
        if (dx10)
        {
            if (dds.bytes.size() < offset + sizeof(DdsHeader10))
            {
                error = "its DX10 header is cut off";
                return false;
            }
            std::memcpy(&h10, dds.bytes.data() + offset, sizeof(h10));
            offset += sizeof(DdsHeader10);
            if (h10.arraySize > 1 || h10.resourceDimension != 3 /* TEXTURE2D */ || (h10.miscFlag & 0x4) /* cube */)
            {
                error = "not a single 2D texture";
                return false;
            }
        }
        if ((h.caps2 & (Caps2Cubemap | Caps2Volume)) || h.width == 0 || h.height == 0 || h.width > MaxDecodeSide ||
            h.height > MaxDecodeSide)
        {
            error = "not a 2D texture of a usable size";
            return false;
        }
        dds.format = DdsFormat(h, dx10 ? &h10 : nullptr);
        if (dds.format == DXGI_FORMAT_UNKNOWN)
        {
            error = "its format is not one the loader takes (BC1-5, BC7, R8, R8G8, R16, RGBA8, BGRA8)";
            return false;
        }
        dds.width = h.width;
        dds.height = h.height;
        dds.mips = std::clamp(h.mipMapCount, 1u, 16u);
        dds.dataOffset = offset;
        // Every mip the header promises must be in the file
        size_t need = 0;
        for (uint32_t m = 0; m < dds.mips; ++m)
            need += static_cast<size_t>(MipRowBytes(dds.format, std::max(1u, h.width >> m))) * MipRows(dds.format, std::max(1u, h.height >> m));
        if (dds.bytes.size() < offset + need)
        {
            error = "it is shorter than its header says";
            return false;
        }
        return true;
    }

    // BC4 block (8 bytes) into 16 values, 0..1 (or -1..1 signed)
    void DecodeBc4(const uint8_t* block, bool isSigned, float out[16])
    {
        float p[8];
        if (isSigned)
        {
            const float r0 = std::max(static_cast<int8_t>(block[0]), int8_t(-127)) / 127.0f;
            const float r1 = std::max(static_cast<int8_t>(block[1]), int8_t(-127)) / 127.0f;
            p[0] = r0;
            p[1] = r1;
            if (static_cast<int8_t>(block[0]) > static_cast<int8_t>(block[1]))
                for (int i = 1; i <= 6; ++i)
                    p[i + 1] = ((7 - i) * r0 + i * r1) / 7.0f;
            else
            {
                for (int i = 1; i <= 4; ++i)
                    p[i + 1] = ((5 - i) * r0 + i * r1) / 5.0f;
                p[6] = -1.0f;
                p[7] = 1.0f;
            }
        }
        else
        {
            const float r0 = block[0] / 255.0f, r1 = block[1] / 255.0f;
            p[0] = r0;
            p[1] = r1;
            if (block[0] > block[1])
                for (int i = 1; i <= 6; ++i)
                    p[i + 1] = ((7 - i) * r0 + i * r1) / 7.0f;
            else
            {
                for (int i = 1; i <= 4; ++i)
                    p[i + 1] = ((5 - i) * r0 + i * r1) / 5.0f;
                p[6] = 0.0f;
                p[7] = 1.0f;
            }
        }
        uint64_t bits = 0;
        for (int i = 0; i < 6; ++i)
            bits |= static_cast<uint64_t>(block[2 + i]) << (8 * i);
        for (int t = 0; t < 16; ++t)
            out[t] = p[(bits >> (3 * t)) & 7];
    }

    // A BC4 block's values negated (1 - v unsigned, -v signed), losslessly: endpoints swapped and mirrored, indices
    // remapped onto the mirrored palette
    void FlipBc4(uint8_t* block, bool isSigned)
    {
        const bool eightValues = isSigned ? static_cast<int8_t>(block[0]) > static_cast<int8_t>(block[1]) : block[0] > block[1];
        if (isSigned)
        {
            const int8_t r0 = std::max(static_cast<int8_t>(block[0]), int8_t(-127));
            const int8_t r1 = std::max(static_cast<int8_t>(block[1]), int8_t(-127));
            block[0] = static_cast<uint8_t>(static_cast<int8_t>(-r1));
            block[1] = static_cast<uint8_t>(static_cast<int8_t>(-r0));
        }
        else
        {
            const uint8_t r0 = block[0], r1 = block[1];
            block[0] = static_cast<uint8_t>(255 - r1);
            block[1] = static_cast<uint8_t>(255 - r0);
        }
        static constexpr uint8_t remap8[8] = { 1, 0, 7, 6, 5, 4, 3, 2 };
        static constexpr uint8_t remap6[8] = { 1, 0, 5, 4, 3, 2, 7, 6 };
        const uint8_t* remap = eightValues ? remap8 : remap6;
        uint64_t bits = 0;
        for (int i = 0; i < 6; ++i)
            bits |= static_cast<uint64_t>(block[2 + i]) << (8 * i);
        uint64_t flipped = 0;
        for (int t = 0; t < 16; ++t)
            flipped |= static_cast<uint64_t>(remap[(bits >> (3 * t)) & 7]) << (3 * t);
        for (int i = 0; i < 6; ++i)
            block[2 + i] = static_cast<uint8_t>(flipped >> (8 * i));
    }

    // The normal map's green turned round in place; false for a format where that cannot be done without decoding
    bool FlipGreen(Image& image)
    {
        switch (image.format)
        {
        case DXGI_FORMAT_BC5_UNORM:
        case DXGI_FORMAT_BC5_SNORM:
            for (size_t at = 0; at + 16 <= image.data.size(); at += 16)
                FlipBc4(&image.data[at + 8], image.format == DXGI_FORMAT_BC5_SNORM);
            return true;
        case DXGI_FORMAT_R8G8_UNORM:
            for (size_t at = 1; at < image.data.size(); at += 2)
                image.data[at] = static_cast<uint8_t>(255 - image.data[at]);
            return true;
        case DXGI_FORMAT_R8G8B8A8_UNORM:
        case DXGI_FORMAT_B8G8R8A8_UNORM:
        case DXGI_FORMAT_B8G8R8X8_UNORM:
            for (size_t at = 1; at < image.data.size(); at += 4)
                image.data[at] = static_cast<uint8_t>(255 - image.data[at]);
            return true;
        default:
            return false;
        }
    }

    bool LoadDds(const std::filesystem::path& file, const DecodeOptions& o, Image& out, std::string& error)
    {
        Dds dds;
        if (!ParseDds(file, dds, error))
            return false;
        // The first mip that fits; a block-compressed top level must be whole blocks
        uint32_t first = 0;
        while (first + 1 < dds.mips && std::max(dds.width >> first, dds.height >> first) > std::max(o.maxSize, 1u))
            ++first;
        const uint32_t w0 = std::max(1u, dds.width >> first), h0 = std::max(1u, dds.height >> first);
        if (IsBlock(dds.format) && (w0 % 4 || h0 % 4))
        {
            error = fmt::format("its first level used ({}x{}) is not whole 4x4 blocks", w0, h0);
            return false;
        }
        size_t offset = dds.dataOffset;
        for (uint32_t m = 0; m < first; ++m)
            offset += static_cast<size_t>(MipRowBytes(dds.format, std::max(1u, dds.width >> m))) *
                MipRows(dds.format, std::max(1u, dds.height >> m));
        out = {};
        out.format = dds.format;
        out.width = w0;
        out.height = h0;
        for (uint32_t m = first; m < dds.mips; ++m)
        {
            const uint32_t rb = MipRowBytes(dds.format, std::max(1u, dds.width >> m));
            const uint32_t rows = MipRows(dds.format, std::max(1u, dds.height >> m));
            out.offsets.push_back(out.data.size());
            out.rowBytes.push_back(rb);
            out.rows.push_back(rows);
            out.data.insert(out.data.end(), dds.bytes.begin() + offset, dds.bytes.begin() + offset + static_cast<size_t>(rb) * rows);
            offset += static_cast<size_t>(rb) * rows;
        }
        out.mips = static_cast<uint32_t>(out.offsets.size());
        out.source = fmt::format("dds {} {}x{}, {} mips", FormatName(dds.format), w0, h0, out.mips);

        switch (o.kind)
        {
        case MapKind::Albedo:
            if (HasSrgb(out.format))
                out.format = Srgb(out.format);
            else
                out.decodeSrgb = true;
            out.hasAlpha = out.format != DXGI_FORMAT_BC1_UNORM_SRGB && out.format != DXGI_FORMAT_B8G8R8X8_UNORM_SRGB &&
                out.format != DXGI_FORMAT_R8_UNORM && out.format != DXGI_FORMAT_R16_UNORM;
            break;
        case MapKind::Normal:
            out.format = Unsrgb(out.format);
            out.twoChannel = out.format == DXGI_FORMAT_BC5_UNORM || out.format == DXGI_FORMAT_BC5_SNORM ||
                out.format == DXGI_FORMAT_R8G8_UNORM;
            out.signedNormal = out.format == DXGI_FORMAT_BC5_SNORM;
            if (o.flipGreen && !FlipGreen(out))
                out.source += ", green NOT flipped (convert it as BC5)";
            break;
        default:
            out.format = Unsrgb(out.format);   // data: never decoded as colour
            break;
        }
        return true;
    }

    // ---- Floats for relief

    bool DdsNormals(const Dds& dds, uint32_t mip, size_t offset, bool flipGreen, uint32_t& w, uint32_t& h,
        std::vector<float>& nx, std::vector<float>& ny, std::vector<float>& nz, std::string& error)
    {
        w = std::max(1u, dds.width >> mip);
        h = std::max(1u, dds.height >> mip);
        const size_t n = static_cast<size_t>(w) * h;
        nx.assign(n, 0.0f);
        ny.assign(n, 0.0f);
        nz.assign(n, 1.0f);
        const uint8_t* src = dds.bytes.data() + offset;
        const auto set = [&](uint32_t x, uint32_t y, float vx, float vy)
        {
            if (x >= w || y >= h)
                return;
            if (flipGreen)
                vy = -vy;
            const size_t i = static_cast<size_t>(y) * w + x;
            nx[i] = vx;
            ny[i] = vy;
            nz[i] = std::sqrt(std::max(0.0f, 1.0f - vx * vx - vy * vy));
        };
        switch (dds.format)
        {
        case DXGI_FORMAT_BC5_UNORM:
        case DXGI_FORMAT_BC5_SNORM:
        {
            const bool s = dds.format == DXGI_FORMAT_BC5_SNORM;
            const uint32_t bw = std::max(1u, (w + 3) / 4), bh = std::max(1u, (h + 3) / 4);
            for (uint32_t by = 0; by < bh; ++by)
                for (uint32_t bx = 0; bx < bw; ++bx)
                {
                    const uint8_t* block = src + (static_cast<size_t>(by) * bw + bx) * 16;
                    float r[16], g[16];
                    DecodeBc4(block, s, r);
                    DecodeBc4(block + 8, s, g);
                    for (uint32_t t = 0; t < 16; ++t)
                        set(bx * 4 + (t & 3), by * 4 + (t >> 2), s ? r[t] : r[t] * 2.0f - 1.0f, s ? g[t] : g[t] * 2.0f - 1.0f);
                }
            return true;
        }
        case DXGI_FORMAT_R8G8_UNORM:
            for (uint32_t y = 0; y < h; ++y)
                for (uint32_t x = 0; x < w; ++x)
                {
                    const uint8_t* t = src + (static_cast<size_t>(y) * w + x) * 2;
                    set(x, y, t[0] / 127.5f - 1.0f, t[1] / 127.5f - 1.0f);
                }
            return true;
        case DXGI_FORMAT_R8G8B8A8_UNORM:
        case DXGI_FORMAT_B8G8R8A8_UNORM:
        case DXGI_FORMAT_B8G8R8X8_UNORM:
        {
            const bool bgr = dds.format != DXGI_FORMAT_R8G8B8A8_UNORM;
            for (uint32_t y = 0; y < h; ++y)
                for (uint32_t x = 0; x < w; ++x)
                {
                    const uint8_t* t = src + (static_cast<size_t>(y) * w + x) * 4;
                    set(x, y, t[bgr ? 2 : 0] / 127.5f - 1.0f, t[1] / 127.5f - 1.0f);
                }
            return true;
        }
        default:
            error = fmt::format("relief reads BC5, R8G8 and RGBA8 normal maps, not {}", FormatName(dds.format));
            return false;
        }
    }

    bool DdsGrey(const Dds& dds, uint32_t mip, size_t offset, uint32_t& w, uint32_t& h, std::vector<float>& out, std::string& error)
    {
        w = std::max(1u, dds.width >> mip);
        h = std::max(1u, dds.height >> mip);
        out.assign(static_cast<size_t>(w) * h, 0.0f);
        const uint8_t* src = dds.bytes.data() + offset;
        switch (dds.format)
        {
        case DXGI_FORMAT_BC4_UNORM:
        {
            const uint32_t bw = std::max(1u, (w + 3) / 4), bh = std::max(1u, (h + 3) / 4);
            for (uint32_t by = 0; by < bh; ++by)
                for (uint32_t bx = 0; bx < bw; ++bx)
                {
                    float v[16];
                    DecodeBc4(src + (static_cast<size_t>(by) * bw + bx) * 8, false, v);
                    for (uint32_t t = 0; t < 16; ++t)
                    {
                        const uint32_t x = bx * 4 + (t & 3), y = by * 4 + (t >> 2);
                        if (x < w && y < h)
                            out[static_cast<size_t>(y) * w + x] = v[t];
                    }
                }
            return true;
        }
        case DXGI_FORMAT_R8_UNORM:
            for (size_t i = 0; i < out.size(); ++i)
                out[i] = src[i] / 255.0f;
            return true;
        case DXGI_FORMAT_R16_UNORM:
            for (size_t i = 0; i < out.size(); ++i)
            {
                uint16_t v;
                std::memcpy(&v, src + i * 2, 2);
                out[i] = v / 65535.0f;
            }
            return true;
        default:
            error = fmt::format("relief reads BC4, R8 and R16 height maps, not {}", FormatName(dds.format));
            return false;
        }
    }

    // The mip of a DDS no larger than maxSide (or its last) and where it starts
    uint32_t DdsMip(const Dds& dds, uint32_t maxSide, size_t& offset)
    {
        uint32_t mip = 0;
        offset = dds.dataOffset;
        while (mip + 1 < dds.mips && std::max(dds.width >> mip, dds.height >> mip) > maxSide)
        {
            offset += static_cast<size_t>(MipRowBytes(dds.format, std::max(1u, dds.width >> mip))) *
                MipRows(dds.format, std::max(1u, dds.height >> mip));
            ++mip;
        }
        return mip;
    }

    bool IsDds(const std::filesystem::path& file)
    {
        std::wstring ext = file.extension().wstring();
        for (auto& c : ext)
            c = static_cast<wchar_t>(towlower(c));
        return ext == L".dds";
    }

    // ---- JSON

    struct JsonReader
    {
        std::string_view s;
        size_t at = 0;
        std::string error;
        int depth = 0;

        void Space()
        {
            while (at < s.size() && (s[at] == ' ' || s[at] == '\t' || s[at] == '\n' || s[at] == '\r'))
                ++at;
        }

        bool Fail(const char* what)
        {
            if (error.empty())
                error = fmt::format("{} at byte {}", what, at);
            return false;
        }

        bool Literal(std::string_view word)
        {
            if (s.substr(at, word.size()) != word)
                return Fail("unknown word");
            at += word.size();
            return true;
        }

        bool String(std::string& out)
        {
            if (at >= s.size() || s[at] != '"')
                return Fail("expected a string");
            ++at;
            while (at < s.size() && s[at] != '"')
            {
                char c = s[at++];
                if (c != '\\')
                {
                    out.push_back(c);
                    continue;
                }
                if (at >= s.size())
                    return Fail("cut-off escape");
                c = s[at++];
                switch (c)
                {
                case 'n': out.push_back('\n'); break;
                case 't': out.push_back('\t'); break;
                case 'r': out.push_back('\r'); break;
                case 'b': out.push_back('\b'); break;
                case 'f': out.push_back('\f'); break;
                case 'u':
                {
                    if (at + 4 > s.size())
                        return Fail("cut-off \\u escape");
                    const uint32_t code = std::strtoul(std::string(s.substr(at, 4)).c_str(), nullptr, 16);
                    at += 4;
                    // UTF-8 (surrogate pairs are not joined: names here are ASCII)
                    if (code < 0x80)
                        out.push_back(static_cast<char>(code));
                    else if (code < 0x800)
                    {
                        out.push_back(static_cast<char>(0xC0 | (code >> 6)));
                        out.push_back(static_cast<char>(0x80 | (code & 0x3F)));
                    }
                    else
                    {
                        out.push_back(static_cast<char>(0xE0 | (code >> 12)));
                        out.push_back(static_cast<char>(0x80 | ((code >> 6) & 0x3F)));
                        out.push_back(static_cast<char>(0x80 | (code & 0x3F)));
                    }
                    break;
                }
                default: out.push_back(c); break;
                }
            }
            if (at >= s.size())
                return Fail("unterminated string");
            ++at;
            return true;
        }

        bool Value(Json& v)
        {
            if (++depth > 64)
                return Fail("nested too deep");
            Space();
            if (at >= s.size())
                return Fail("unexpected end");
            const char c = s[at];
            bool ok = true;
            if (c == '{')
            {
                v.type = Json::Type::Object;
                ++at;
                Space();
                if (at < s.size() && s[at] == '}')
                    ++at;
                else
                    for (;;)
                    {
                        Space();
                        std::pair<std::string, Json> member;
                        if (!String(member.first))
                            return false;
                        Space();
                        if (at >= s.size() || s[at] != ':')
                            return Fail("expected ':'");
                        ++at;
                        if (!Value(member.second))
                            return false;
                        v.members.push_back(std::move(member));
                        Space();
                        if (at < s.size() && s[at] == ',')
                        {
                            ++at;
                            continue;
                        }
                        if (at < s.size() && s[at] == '}')
                        {
                            ++at;
                            break;
                        }
                        return Fail("expected ',' or '}'");
                    }
            }
            else if (c == '[')
            {
                v.type = Json::Type::Array;
                ++at;
                Space();
                if (at < s.size() && s[at] == ']')
                    ++at;
                else
                    for (;;)
                    {
                        Json item;
                        if (!Value(item))
                            return false;
                        v.items.push_back(std::move(item));
                        Space();
                        if (at < s.size() && s[at] == ',')
                        {
                            ++at;
                            continue;
                        }
                        if (at < s.size() && s[at] == ']')
                        {
                            ++at;
                            break;
                        }
                        return Fail("expected ',' or ']'");
                    }
            }
            else if (c == '"')
            {
                v.type = Json::Type::String;
                ok = String(v.string);
            }
            else if (c == 't' || c == 'f')
            {
                v.type = Json::Type::Bool;
                v.boolean = c == 't';
                ok = Literal(c == 't' ? "true" : "false");
            }
            else if (c == 'n')
            {
                v.type = Json::Type::Null;
                ok = Literal("null");
            }
            else
            {
                const size_t begin = at;
                while (at < s.size() && (std::isdigit(static_cast<unsigned char>(s[at])) || s[at] == '-' || s[at] == '+' ||
                        s[at] == '.' || s[at] == 'e' || s[at] == 'E'))
                    ++at;
                if (begin == at)
                    return Fail("unexpected character");
                v.type = Json::Type::Number;
                v.number = std::strtod(std::string(s.substr(begin, at - begin)).c_str(), nullptr);
            }
            --depth;
            return ok;
        }
    };
}

const char* pt::loose::KindName(MapKind kind)
{
    switch (kind)
    {
    case MapKind::Albedo: return "albedo";
    case MapKind::Normal: return "normal";
    case MapKind::Height: return "height";
    case MapKind::Roughness: return "roughness";
    case MapKind::Metalness: return "metalness";
    default: return "?";
    }
}

void pt::loose::EnsureCom()
{
    thread_local bool done = false;
    if (!done)
    {
        done = true;
        CoInitializeEx(nullptr, COINIT_MULTITHREADED);   // RPC_E_CHANGED_MODE: an STA thread, where WIC works as well
    }
}

bool pt::loose::LoadMap(const std::filesystem::path& file, const DecodeOptions& options, Image& out, std::string& error)
{
    out = {};
    if (IsDds(file))
        return LoadDds(file, options, out, error);
    Pixels px;
    if (!DecodeFile(file, WantFor(options), px, error))
        return false;
    if (!BuildFromPixels(px, options, out, error))
        return false;
    out.source = fmt::format("{} {}x{}{}", file.extension().string(), px.width, px.height, px.sixteen ? " 16-bit" : "");
    return true;
}

bool pt::loose::LoadMapFromMemory(const void* bytes, size_t size, const DecodeOptions& options, Image& out, std::string& error)
{
    out = {};
    Pixels px;
    if (!DecodeMemory(bytes, size, WantFor(options), px, error))
        return false;
    if (!BuildFromPixels(px, options, out, error))
        return false;
    out.source = fmt::format("embedded {}x{}", px.width, px.height);
    return true;
}

bool pt::loose::ReadNormals(const std::filesystem::path& file, bool flipGreen, uint32_t maxSide, uint32_t& width, uint32_t& height,
    std::vector<float>& nx, std::vector<float>& ny, std::vector<float>& nz, std::string& error)
{
    EnsureCom();
    if (IsDds(file))
    {
        Dds dds;
        if (!ParseDds(file, dds, error))
            return false;
        size_t offset = 0;
        const uint32_t mip = DdsMip(dds, maxSide, offset);
        return DdsNormals(dds, mip, offset, flipGreen, width, height, nx, ny, nz, error);
    }
    Pixels px;
    if (!DecodeFile(file, Want::Rgba, px, error))
        return false;
    Level level;
    level.width = px.width;
    level.height = px.height;
    level.channels = 3;
    const size_t n = static_cast<size_t>(px.width) * px.height;
    level.v.resize(n * 3);
    for (size_t i = 0; i < n; ++i)
    {
        const float x = px.rgba[i * 4] / 127.5f - 1.0f;
        float y = px.rgba[i * 4 + 1] / 127.5f - 1.0f;
        if (flipGreen)
            y = -y;
        level.v[i * 3] = x;
        level.v[i * 3 + 1] = y;
        level.v[i * 3 + 2] = std::sqrt(std::max(0.0f, 1.0f - x * x - y * y));
    }
    px = {};
    while (std::max(level.width, level.height) > maxSide && (level.width > 1 || level.height > 1))
        level = Halve(level, true);
    width = level.width;
    height = level.height;
    const size_t m = static_cast<size_t>(width) * height;
    nx.resize(m);
    ny.resize(m);
    nz.resize(m);
    for (size_t i = 0; i < m; ++i)
    {
        nx[i] = level.v[i * 3];
        ny[i] = level.v[i * 3 + 1];
        nz[i] = level.v[i * 3 + 2];
    }
    return true;
}

bool pt::loose::ReadHeights(const std::filesystem::path& file, uint32_t width, uint32_t height, std::vector<float>& out,
    std::string& error)
{
    EnsureCom();
    std::vector<float> src;
    uint32_t sw = 0, sh = 0;
    if (IsDds(file))
    {
        Dds dds;
        if (!ParseDds(file, dds, error))
            return false;
        size_t offset = 0;
        const uint32_t mip = DdsMip(dds, std::max(width, height), offset);
        if (!DdsGrey(dds, mip, offset, sw, sh, src, error))
            return false;
    }
    else
    {
        Pixels px;
        if (!DecodeFile(file, Want::Grey16, px, error))
            return false;
        sw = px.width;
        sh = px.height;
        src.resize(px.grey16.size());
        for (size_t i = 0; i < src.size(); ++i)
            src[i] = px.grey16[i] / 65535.0f;
    }
    if (sw == 0 || sh == 0)
    {
        error = "empty";
        return false;
    }
    // Bilinear at each texel centre of the normal map's grid, wrapping (as pt_relief_map.cpp ReadHeights)
    const int iw = static_cast<int>(sw), ih = static_cast<int>(sh);
    const auto value = [&](int x, int y) { return src[static_cast<size_t>((y % ih + ih) % ih) * sw + (x % iw + iw) % iw]; };
    out.resize(static_cast<size_t>(width) * height);
    for (uint32_t y = 0; y < height; ++y)
        for (uint32_t x = 0; x < width; ++x)
        {
            const float u = (x + 0.5f) * sw / width - 0.5f, v = (y + 0.5f) * sh / height - 0.5f;
            const int x0 = static_cast<int>(std::floor(u)), y0 = static_cast<int>(std::floor(v));
            const float fx = u - x0, fy = v - y0;
            out[static_cast<size_t>(y) * width + x] = (value(x0, y0) * (1 - fx) + value(x0 + 1, y0) * fx) * (1 - fy) +
                (value(x0, y0 + 1) * (1 - fx) + value(x0 + 1, y0 + 1) * fx) * fy;
        }
    return true;
}

const pt::loose::Json* pt::loose::Json::Find(std::string_view key) const
{
    if (type != Type::Object)
        return nullptr;
    for (const auto& [name, value] : members)
        if (name == key)
            return &value;
    return nullptr;
}

std::optional<double> pt::loose::Json::Number(std::string_view key) const
{
    const Json* v = Find(key);
    return v && v->type == Type::Number && std::isfinite(v->number) ? std::optional<double>(v->number) : std::nullopt;
}

std::optional<std::string> pt::loose::Json::String(std::string_view key) const
{
    const Json* v = Find(key);
    return v && v->type == Type::String ? std::optional<std::string>(v->string) : std::nullopt;
}

std::optional<bool> pt::loose::Json::Bool(std::string_view key) const
{
    const Json* v = Find(key);
    return v && v->type == Type::Bool ? std::optional<bool>(v->boolean) : std::nullopt;
}

bool pt::loose::ParseJson(std::string_view text, Json& out, std::string& error)
{
    // A UTF-8 byte order mark is allowed
    if (text.size() >= 3 && static_cast<uint8_t>(text[0]) == 0xEF && static_cast<uint8_t>(text[1]) == 0xBB &&
        static_cast<uint8_t>(text[2]) == 0xBF)
        text.remove_prefix(3);
    JsonReader reader{ text };
    out = {};
    if (!reader.Value(out))
    {
        error = reader.error;
        return false;
    }
    reader.Space();
    if (reader.at != text.size())
    {
        error = fmt::format("text after the value at byte {}", reader.at);
        return false;
    }
    return true;
}
