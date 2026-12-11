#include "stdafx.h"
#include "pt_backend_internal.hpp"

#include <optional>

namespace
{
    using namespace pt::bk;

    struct Texture
    {
        ID3D12Resource* copy = nullptr;
        uint32_t        slot = NoTexture;
        uint32_t        dataSlot = NoTexture;
        uint32_t        mapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
        D3DFORMAT       d3dFormat = D3DFMT_UNKNOWN;
        bool            decodeSrgb = false;
        bool            signedNormal = false;
        bool            twoChannelNormal = false;
        // The windows in it, when a building wall uses it as its mask (EnsureWindowMap)
        ID3D12Resource* windowMap = nullptr;
        uint32_t        windowSlot = NoTexture;
        bool            windowTried = false;
        // A render target the game redraws every frame (a puddle's ripples): copied again each frame it is used
        bool            rendered = false;
        uint32_t        copiedFrame = 0;
    };

    std::unordered_map<void*, Texture> textures;
    std::vector<uint32_t> freeSlots;
    uint32_t nextSlot = 0;
    uint32_t textureFrame = 1;

    std::optional<uint32_t> TextureMapping(D3DFORMAT format, DXGI_FORMAT dxgi, bool allowBump)
    {
        constexpr uint32_t R = D3D12_SHADER_COMPONENT_MAPPING_FROM_MEMORY_COMPONENT_0;
        constexpr uint32_t G = D3D12_SHADER_COMPONENT_MAPPING_FROM_MEMORY_COMPONENT_1;
        constexpr uint32_t B = D3D12_SHADER_COMPONENT_MAPPING_FROM_MEMORY_COMPONENT_2;
        constexpr uint32_t A = D3D12_SHADER_COMPONENT_MAPPING_FROM_MEMORY_COMPONENT_3;
        constexpr uint32_t Zero = D3D12_SHADER_COMPONENT_MAPPING_FORCE_VALUE_0;
        constexpr uint32_t One = D3D12_SHADER_COMPONENT_MAPPING_FORCE_VALUE_1;

        switch (format)
        {
        case D3DFMT_L8:
        case D3DFMT_L16:
            return D3D12_ENCODE_SHADER_4_COMPONENT_MAPPING(R, R, R, One);
        case D3DFMT_A8L8:
            return D3D12_ENCODE_SHADER_4_COMPONENT_MAPPING(R, R, R, G);
        case D3DFMT_A8:
            return dxgi == DXGI_FORMAT_A8_UNORM ? D3D12_ENCODE_SHADER_4_COMPONENT_MAPPING(One, One, One, A)
                                                : D3D12_ENCODE_SHADER_4_COMPONENT_MAPPING(One, One, One, R);
        case D3DFMT_X8R8G8B8:
        case D3DFMT_X8B8G8R8:
        case D3DFMT_R5G6B5:
        case D3DFMT_X1R5G5B5:
        case D3DFMT_X4R4G4B4:
            return D3D12_ENCODE_SHADER_4_COMPONENT_MAPPING(R, G, B, One);
        case D3DFMT_V8U8:
        case D3DFMT_V16U16:
        case D3DFMT_CxV8U8:
            if (!allowBump)
                return std::nullopt;
            return D3D12_ENCODE_SHADER_4_COMPONENT_MAPPING(R, G, Zero, One);
        case D3DFMT_Q8W8V8U8:
            if (!allowBump)
                return std::nullopt;
            return D3D12_ENCODE_SHADER_4_COMPONENT_MAPPING(R, G, B, A);
        case D3DFMT_X8L8V8U8:
            if (!allowBump)
                return std::nullopt;
            return D3D12_ENCODE_SHADER_4_COMPONENT_MAPPING(R, G, B, One);
        case D3DFMT_L6V5U5:
        case D3DFMT_A2W10V10U10:
        case D3DFMT_P8:
        case D3DFMT_A8P8:
            return std::nullopt;   // unsupported packed bump and palette formats
        default:
            return D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
        }
    }

    bool IsSignedBumpFormat(D3DFORMAT format)
    {
        return format == D3DFMT_V8U8 || format == D3DFMT_Q8W8V8U8 || format == D3DFMT_V16U16 ||
               format == D3DFMT_X8L8V8U8 || format == D3DFMT_CxV8U8;
    }

    struct TextureFormats { DXGI_FORMAT resource, color, data; };

    TextureFormats Formats(DXGI_FORMAT format, bool signedBump = false)
    {
        if (signedBump)
        {
            switch (format)
            {
            case DXGI_FORMAT_R8G8_TYPELESS:
            case DXGI_FORMAT_R8G8_SNORM:
                return { DXGI_FORMAT_R8G8_TYPELESS, DXGI_FORMAT_R8G8_SNORM, DXGI_FORMAT_R8G8_SNORM };
            case DXGI_FORMAT_R8G8B8A8_TYPELESS:
            case DXGI_FORMAT_R8G8B8A8_SNORM:
                return { DXGI_FORMAT_R8G8B8A8_TYPELESS, DXGI_FORMAT_R8G8B8A8_SNORM, DXGI_FORMAT_R8G8B8A8_SNORM };
            case DXGI_FORMAT_R16G16_TYPELESS:
            case DXGI_FORMAT_R16G16_SNORM:
                return { DXGI_FORMAT_R16G16_TYPELESS, DXGI_FORMAT_R16G16_SNORM, DXGI_FORMAT_R16G16_SNORM };
            }
        }
        constexpr TextureFormats families[] = {
            { DXGI_FORMAT_BC1_TYPELESS, DXGI_FORMAT_BC1_UNORM_SRGB, DXGI_FORMAT_BC1_UNORM },
            { DXGI_FORMAT_BC2_TYPELESS, DXGI_FORMAT_BC2_UNORM_SRGB, DXGI_FORMAT_BC2_UNORM },
            { DXGI_FORMAT_BC3_TYPELESS, DXGI_FORMAT_BC3_UNORM_SRGB, DXGI_FORMAT_BC3_UNORM },
            { DXGI_FORMAT_B8G8R8A8_TYPELESS, DXGI_FORMAT_B8G8R8A8_UNORM_SRGB, DXGI_FORMAT_B8G8R8A8_UNORM },
            { DXGI_FORMAT_B8G8R8X8_TYPELESS, DXGI_FORMAT_B8G8R8X8_UNORM_SRGB, DXGI_FORMAT_B8G8R8X8_UNORM },
            { DXGI_FORMAT_R8G8B8A8_TYPELESS, DXGI_FORMAT_R8G8B8A8_UNORM_SRGB, DXGI_FORMAT_R8G8B8A8_UNORM }
        };
        for (auto family : families)
            if (format == family.resource || format == family.color || format == family.data)
                return family;
        switch (format)
        {
        case DXGI_FORMAT_R16G16B16A16_TYPELESS: format = DXGI_FORMAT_R16G16B16A16_FLOAT; break;
        case DXGI_FORMAT_R8_TYPELESS:           format = DXGI_FORMAT_R8_UNORM; break;
        case DXGI_FORMAT_R8G8_TYPELESS:         format = DXGI_FORMAT_R8G8_UNORM; break;
        case DXGI_FORMAT_R16_TYPELESS:          format = DXGI_FORMAT_R16_UNORM; break;
        case DXGI_FORMAT_R16G16_TYPELESS:       format = DXGI_FORMAT_R16G16_UNORM; break;
        }
        return { format, format, format };
    }

    uint32_t AllocateSlot()
    {
        if (!freeSlots.empty())
        {
            const uint32_t slot = freeSlots.back();
            freeSlots.pop_back();
            return slot;
        }
        return nextSlot < WaterFirstSlot ? nextSlot++ : NoTexture;   // the water's slots are never handed out
    }

    DXGI_FORMAT DxgiFormat(D3DFORMAT format)
    {
        switch (format)
        {
        case D3DFMT_DXT1:     return DXGI_FORMAT_BC1_UNORM;
        case D3DFMT_DXT2:
        case D3DFMT_DXT3:     return DXGI_FORMAT_BC2_UNORM;
        case D3DFMT_DXT4:
        case D3DFMT_DXT5:     return DXGI_FORMAT_BC3_UNORM;
        case D3DFMT_A8R8G8B8: return DXGI_FORMAT_B8G8R8A8_UNORM;
        case D3DFMT_X8R8G8B8: return DXGI_FORMAT_B8G8R8X8_UNORM;
        case D3DFMT_A8B8G8R8:
        case D3DFMT_X8B8G8R8: return DXGI_FORMAT_R8G8B8A8_UNORM;
        case D3DFMT_R5G6B5:   return DXGI_FORMAT_B5G6R5_UNORM;
        case D3DFMT_A1R5G5B5:
        case D3DFMT_X1R5G5B5: return DXGI_FORMAT_B5G5R5A1_UNORM;
        case D3DFMT_A4R4G4B4:
        case D3DFMT_X4R4G4B4: return DXGI_FORMAT_B4G4R4A4_UNORM;
        case D3DFMT_L8:       return DXGI_FORMAT_R8_UNORM;
        case D3DFMT_A8L8:     return DXGI_FORMAT_R8G8_UNORM;
        case D3DFMT_A8:       return DXGI_FORMAT_A8_UNORM;
        case D3DFMT_L16:      return DXGI_FORMAT_R16_UNORM;
        case D3DFMT_V8U8:
        case D3DFMT_CxV8U8:   return DXGI_FORMAT_R8G8_SNORM;
        case D3DFMT_Q8W8V8U8:
        case D3DFMT_X8L8V8U8: return DXGI_FORMAT_R8G8B8A8_SNORM;
        case D3DFMT_V16U16:   return DXGI_FORMAT_R16G16_SNORM;
        default:              return DXGI_FORMAT_UNKNOWN;
        }
    }

    ID3D12Resource* CreateTextureCopy(const D3D12_RESOURCE_DESC& desc)
    {
        D3D12_HEAP_PROPERTIES props{ D3D12_HEAP_TYPE_DEFAULT };
        ID3D12Resource* copy = nullptr;
        if (Fail(Dev()->CreateCommittedResource(&props, D3D12_HEAP_FLAG_NONE, &desc, D3D12_RESOURCE_STATE_COPY_DEST, nullptr,
                __uuidof(ID3D12Resource), reinterpret_cast<void**>(&copy)), "texture copy CreateCommittedResource"))
            return nullptr;
        return copy;
    }

    // Managed textures cannot be unwrapped: their system-memory levels are uploaded instead
    ID3D12Resource* UploadLockedTexture(List* list, IDirect3DTexture9* texture, const D3DSURFACE_DESC& level, D3D12_RESOURCE_DESC& desc)
    {
        const bool blocks = level.Format == D3DFMT_DXT1 || level.Format == D3DFMT_DXT2 || level.Format == D3DFMT_DXT3 ||
            level.Format == D3DFMT_DXT4 || level.Format == D3DFMT_DXT5;
        desc = {};
        desc.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
        desc.Width = level.Width;
        desc.Height = level.Height;
        desc.DepthOrArraySize = 1;
        desc.MipLevels = static_cast<UINT16>(std::min<DWORD>(texture->GetLevelCount(), 16));
        desc.Format = Formats(DxgiFormat(level.Format), IsSignedBumpFormat(level.Format)).resource;
        desc.SampleDesc.Count = 1;
        if ((level.Pool == D3DPOOL_DEFAULT && !(level.Usage & D3DUSAGE_DYNAMIC)) ||
            desc.Format == DXGI_FORMAT_UNKNOWN || (blocks && (level.Width % 4 || level.Height % 4)))
            return nullptr;

        D3D12_PLACED_SUBRESOURCE_FOOTPRINT footprints[16];
        UINT rows[16];
        UINT64 rowBytes[16];
        UINT64 total = 0;
        Dev()->GetCopyableFootprints(&desc, 0, desc.MipLevels, 0, footprints, rows, rowBytes, &total);

        Buffer upload;
        if (!CreateBuffer(upload, total, D3D12_HEAP_TYPE_UPLOAD, D3D12_RESOURCE_FLAG_NONE, "managed texture copy"))
            return nullptr;

        for (UINT mip = 0; mip < desc.MipLevels; mip++)
        {
            D3DLOCKED_RECT lr{};
            if (FAILED(texture->LockRect(mip, &lr, nullptr, D3DLOCK_READONLY)))
            {
                Release(upload);
                return nullptr;
            }
            const size_t bytes = static_cast<size_t>(std::min<UINT64>(rowBytes[mip], static_cast<UINT64>(lr.Pitch)));
            for (UINT r = 0; r < rows[mip]; r++)
                memcpy(upload.mapped + footprints[mip].Offset + static_cast<size_t>(r) * footprints[mip].Footprint.RowPitch,
                    static_cast<const uint8_t*>(lr.pBits) + static_cast<size_t>(r) * lr.Pitch, bytes);
            texture->UnlockRect(mip);
        }

        ID3D12Resource* copy = CreateTextureCopy(desc);
        if (copy)
        {
            for (UINT mip = 0; mip < desc.MipLevels; mip++)
            {
                D3D12_TEXTURE_COPY_LOCATION dst{ copy, D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX };
                dst.SubresourceIndex = mip;
                D3D12_TEXTURE_COPY_LOCATION src{ upload.resource, D3D12_TEXTURE_COPY_TYPE_PLACED_FOOTPRINT };
                src.PlacedFootprint = footprints[mip];
                list->CopyTextureRegion(&dst, 0, 0, 0, &src, nullptr);
            }
        }
        Release(upload);   // kept until this submission's fence
        return copy;
    }

    ID3D12Resource* CopyUnwrappedTexture(List* list, Unwrapper& unwrapper, IDirect3DTexture9* texture, D3DFORMAT levelFormat, D3D12_RESOURCE_DESC& desc)
    {
        ID3D12Resource* source = unwrapper.Get(list, texture, D3D12_RESOURCE_STATE_COPY_SOURCE);
        if (!source)
            return nullptr;

        desc = source->GetDesc();
        if (desc.Dimension != D3D12_RESOURCE_DIMENSION_TEXTURE2D || desc.SampleDesc.Count != 1)
            return nullptr;
        desc.Flags = D3D12_RESOURCE_FLAG_NONE;
        desc.Alignment = 0;
        desc.Layout = D3D12_TEXTURE_LAYOUT_UNKNOWN;
        desc.Format = Formats(desc.Format, IsSignedBumpFormat(levelFormat)).resource;
        ID3D12Resource* copy = CreateTextureCopy(desc);
        if (copy)
            list->CopyResource(copy, source);
        return copy;
    }

    // Copies a D3D9 texture into a resource of ours the first time a traced draw uses it. Render targets change every
    // frame and stay on the native rendering path, except those the capture marks as redrawn each frame (rendered):
    // those are copied again every frame (EnsureTexture).
    // Returns true when permanently unsupported (should cache as skipped), false on transient failure (retry later).
    bool CopyMaterialTexture(List* list, Unwrapper& unwrapper, IDirect3DBaseTexture9* base, Texture& entry, bool allowBump,
        bool rendered)
    {
        if (base->GetType() != D3DRTYPE_TEXTURE)
            return true;

        auto texture = static_cast<IDirect3DTexture9*>(base);
        D3DSURFACE_DESC level{};
        if (FAILED(texture->GetLevelDesc(0, &level)) || (level.Usage & D3DUSAGE_DEPTHSTENCIL) ||
            ((level.Usage & D3DUSAGE_RENDERTARGET) && !rendered) ||
            !TextureMapping(level.Format, DxgiFormat(level.Format), allowBump))
            return true;
        entry.rendered = (level.Usage & D3DUSAGE_RENDERTARGET) != 0;
        if (entry.rendered && level.Pool != D3DPOOL_DEFAULT)
            return true;

        D3D12_RESOURCE_DESC desc{};
        ID3D12Resource* copy = level.Pool == D3DPOOL_DEFAULT ? CopyUnwrappedTexture(list, unwrapper, texture, level.Format, desc) : nullptr;
        if (!copy)
            copy = UploadLockedTexture(list, texture, level, desc);
        if (!copy)
            return false; // transient failure: allow retry on a future frame
        Transition(list, copy, D3D12_RESOURCE_STATE_COPY_DEST, D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);

        entry.copy = copy;
        entry.d3dFormat = level.Format;
        entry.mapping = *TextureMapping(level.Format, desc.Format, allowBump);
        // These legacy packed and luminance formats have no hardware sRGB view.
        entry.decodeSrgb = desc.Format == DXGI_FORMAT_R8_UNORM || desc.Format == DXGI_FORMAT_R8G8_UNORM ||
            desc.Format == DXGI_FORMAT_R16_UNORM || desc.Format == DXGI_FORMAT_B5G6R5_UNORM ||
            desc.Format == DXGI_FORMAT_B5G5R5A1_UNORM || desc.Format == DXGI_FORMAT_B4G4R4A4_UNORM;
        return true;
    }
}

void pt::bk::NextTextureFrame()
{
    ++textureFrame;
}

void pt::bk::EnsureTexture(List* list, Unwrapper& unwrapper, IDirect3DBaseTexture9* base, uint32_t& budget, bool data, bool rendered)
{
    if (!base)
        return;
    auto it = textures.find(base);
    if (it == textures.end())
    {
        if (!budget || (nextSlot >= WaterFirstSlot && freeSlots.empty()))
            return;
        Texture entry{};
        const bool permanent = CopyMaterialTexture(list, unwrapper, base, entry, data, rendered);
        if (!entry.copy && !permanent)
            return;
        entry.copiedFrame = textureFrame;
        it = textures.emplace(base, entry).first;
        if (it->second.copy)
        {
            --budget;
            if (entry.rendered)
            {
                const auto desc = entry.copy->GetDesc();
                spdlog::info("PathTracing: a rendered normal map ({}x{}, format {}) is copied every frame", desc.Width, desc.Height,
                    static_cast<int>(desc.Format));
            }
        }
    }
    auto& entry = it->second;
    // What the game rendered into it since: its latest contents, once a frame
    if (entry.rendered && entry.copy && entry.copiedFrame != textureFrame)
    {
        ID3D12Resource* source = unwrapper.Get(list, static_cast<IDirect3DTexture9*>(base), D3D12_RESOURCE_STATE_COPY_SOURCE);
        if (source)
        {
            Transition(list, entry.copy, D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE, D3D12_RESOURCE_STATE_COPY_DEST);
            list->CopyResource(entry.copy, source);
            Transition(list, entry.copy, D3D12_RESOURCE_STATE_COPY_DEST, D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
            entry.copiedFrame = textureFrame;
        }
    }
    uint32_t& slot = data ? entry.dataSlot : entry.slot;
    if (!entry.copy || slot != NoTexture)
        return;
    slot = AllocateSlot();
    if (slot == NoTexture)
        return;
    const auto desc = entry.copy->GetDesc();
    const bool signedBump = IsSignedBumpFormat(entry.d3dFormat);
    const auto formats = Formats(desc.Format, signedBump);
    D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
    srv.Format = data ? formats.data : formats.color;
    srv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
    srv.Shader4ComponentMapping = entry.mapping;
    srv.Texture2D.MipLevels = desc.MipLevels;
    if (data)
    {
        entry.signedNormal = srv.Format == DXGI_FORMAT_R8G8_SNORM || srv.Format == DXGI_FORMAT_R8G8B8A8_SNORM ||
            srv.Format == DXGI_FORMAT_R16G16_SNORM;
        entry.twoChannelNormal = srv.Format == DXGI_FORMAT_R8G8_SNORM || srv.Format == DXGI_FORMAT_R8G8_UNORM ||
            srv.Format == DXGI_FORMAT_R16G16_SNORM || srv.Format == DXGI_FORMAT_R16G16_UNORM;
    }
    Dev()->CreateShaderResourceView(entry.copy, &srv, CpuHandle(TextureBase + slot));
}

void pt::bk::EnsureWindowMap(List* list, IDirect3DBaseTexture9* mask, uint32_t channel, const std::string& material)
{
    if (!mask || mask->GetType() != D3DRTYPE_TEXTURE)
        return;
    const auto it = textures.find(mask);
    if (it == textures.end() || it->second.windowTried)
        return;
    Texture& entry = it->second;
    entry.windowTried = true;

    WindowMap map;
    if (!BuildWindowMap(static_cast<IDirect3DTexture9*>(mask), channel, map))
    {
        spdlog::info("PathTracing: no window map for {}: its mask cannot be read", material);
        return;
    }

    D3D12_RESOURCE_DESC desc{};
    desc.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
    desc.Width = map.width;
    desc.Height = map.height;
    desc.DepthOrArraySize = 1;
    desc.MipLevels = 1;
    desc.Format = DXGI_FORMAT_R32G32B32A32_FLOAT;
    desc.SampleDesc.Count = 1;
    D3D12_PLACED_SUBRESOURCE_FOOTPRINT footprint{};
    UINT rows = 0;
    UINT64 rowBytes = 0, total = 0;
    Dev()->GetCopyableFootprints(&desc, 0, 1, 0, &footprint, &rows, &rowBytes, &total);
    Buffer upload;
    if (!CreateBuffer(upload, total, D3D12_HEAP_TYPE_UPLOAD, D3D12_RESOURCE_FLAG_NONE, "window map upload"))
        return;
    for (UINT r = 0; r < rows; ++r)
        memcpy(upload.mapped + footprint.Offset + static_cast<size_t>(r) * footprint.Footprint.RowPitch,
            map.texels.data() + static_cast<size_t>(r) * map.width * 4, static_cast<size_t>(map.width) * 16);
    ID3D12Resource* copy = CreateTextureCopy(desc);
    if (!copy)
    {
        Release(upload);
        return;
    }
    D3D12_TEXTURE_COPY_LOCATION dst{ copy, D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX };
    D3D12_TEXTURE_COPY_LOCATION src{ upload.resource, D3D12_TEXTURE_COPY_TYPE_PLACED_FOOTPRINT };
    src.PlacedFootprint = footprint;
    list->CopyTextureRegion(&dst, 0, 0, 0, &src, nullptr);
    Release(upload);   // kept until this submission's fence
    Transition(list, copy, D3D12_RESOURCE_STATE_COPY_DEST, D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);

    const uint32_t slot = AllocateSlot();
    if (slot == NoTexture)
    {
        DeferRelease(copy);
        return;
    }
    D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
    srv.Format = desc.Format;
    srv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
    srv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
    srv.Texture2D.MipLevels = 1;
    Dev()->CreateShaderResourceView(copy, &srv, CpuHandle(TextureBase + slot));
    entry.windowMap = copy;
    entry.windowSlot = slot;
    spdlog::info("PathTracing: window map for {}: {} panes in its mask's mip {}", material, map.panes, map.mip);
}

uint32_t pt::bk::AllocateTextureSlot()
{
    return AllocateSlot();
}

uint32_t pt::bk::WindowMapSlot(IDirect3DBaseTexture9* mask)
{
    const auto it = textures.find(mask);
    return it == textures.end() ? NoTexture : it->second.windowSlot;
}

pt::bk::MaterialTextureSlots pt::bk::TextureSlots(IDirect3DBaseTexture9* texture)
{
    const auto it = textures.find(texture);
    if (it == textures.end())
        return {};
    return { it->second.slot, it->second.dataSlot, it->second.decodeSrgb, it->second.signedNormal, it->second.twoChannelNormal };
}

std::pair<size_t, size_t> pt::bk::TextureCounts()
{
    const size_t copied = std::count_if(textures.begin(), textures.end(),
        [](const auto& entry) { return entry.second.copy != nullptr; });
    return { textures.size(), copied };
}

void pt::bk::SceneFreeTextureSlot(uint32_t slot)
{
    freeSlots.push_back(slot);
}

bool pt::bk::EvictTexture(void* texture)
{
    ForgetReliefMaps(texture);
    auto it = textures.find(texture);
    if (it == textures.end())
        return false;
    DeferRelease(it->second.copy, it->second.slot);
    DeferRelease(nullptr, it->second.dataSlot);
    DeferRelease(it->second.windowMap, it->second.windowSlot);
    textures.erase(it);
    return true;
}

void pt::bk::ResetTextureCache()
{
    ResetReliefMaps();
    LooseReset();   // the loose sets' textures and slots, after the relief maps made from them
    for (auto& [pointer, texture] : textures)
    {
        DeferRelease(texture.copy, texture.slot);
        DeferRelease(nullptr, texture.dataSlot);
        DeferRelease(texture.windowMap, texture.windowSlot);
    }
    textures.clear();
    WaitIdle();
    freeSlots.clear();
    nextSlot = 0;
}
