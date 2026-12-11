#include "stdafx.h"
#include "pt_material.hpp"
#include "pt_loose_assets.hpp"
#include "scct_globals.hpp"
#include "ue_reflect.hpp"

#include <unordered_map>
#include <unordered_set>

namespace
{
    // UObject::Name (FName index) sits at +0x20 in SCCT's UObject header. Names never change once made, so each is read
    // from the name table once.
    std::string UObjectName(const void* obj)
    {
        if (!obj || !scct::IsReadable(obj, 0x28))
            return {};
        int32_t nameIdx = 0;
        std::memcpy(&nameIdx, static_cast<const uint8_t*>(obj) + 0x20, sizeof(nameIdx));
        if (nameIdx <= 0 || nameIdx >= scct::FNameNames.ArrayNum)
            return {};
        static std::unordered_map<int32_t, std::string> names;
        if (const auto known = names.find(nameIdx); known != names.end())
            return known->second;
        const char* s = scct::NameAnsi(nameIdx);
        if (!s || !scct::IsReadable(s, 1))
            return {};
        // Readability is checked again only where the name crosses into the next page
        constexpr uintptr_t PageSize = 0x1000;
        std::string out;
        out.reserve(48);
        for (int i = 0; i < 64 && s[i] != 0; ++i)
        {
            out.push_back(s[i]);
            if (((reinterpret_cast<uintptr_t>(s + i + 1)) & (PageSize - 1)) == 0 && !scct::IsReadable(s + i + 1, 1))
                break;
        }
        names.emplace(nameIdx, out);
        return out;
    }

    uint64_t HashName(std::string_view sv)
    {
        uint64_t h = 14695981039346656037ull;
        for (unsigned char c : sv)
            h = (h ^ c) * 1099511628211ull;
        return h;
    }

    int LookupHeightScaleOffset()
    {
        static int cached = -2;
        if (cached != -2)
            return cached;
        if (!ue::Validate())
            return -1;
        auto cls = ue::FindClass("Engine.SCX_basic_material");
        auto prop = ue::FindProperty(cls, "HeightScale", "ByteProperty");
        cached = prop.offset >= 0 ? prop.offset : -1;
        if (cached >= 0)
            spdlog::info("PathTracing: SCX_basic_material.HeightScale validated at +{:#x}", cached);
        return cached;
    }
    // SCX_basic_material and the texture cache fields used by its SM3 draw (sm3.asm at 10CAB2A0).
    struct TextureResource
    {
        uint8_t prefix[0x2c];
        IDirect3DBaseTexture9* d3d;
    };

    struct Texture
    {
        uint8_t prefix[0x64];
        TextureResource* cached;
        uint32_t cacheTag;
    };

    // Layout matches UnrealScript/Engine/Classes/SCX_basic_material.uc
    struct BasicMaterial
    {
        uint8_t  prefix[0x48];
        Texture* base;            // +0x48
        void*    baseTransform;   // +0x4C
        Texture* normal;          // +0x50
        void*    normalTransform; // +0x54
        Texture* mask;            // +0x58
        void*    maskTransform;   // +0x5C
        void*    environment;     // +0x60 (Cubemap)
        Texture* heightMap;       // +0x64
        Texture* hdrMask;         // +0x68
        int32_t  pad;             // +0x6C
        uint8_t  specularSource;  // +0x70 (0=SRed, 1=SGreen, 2=SBlue, 3=NAlpha)
        uint8_t  specExpFactor;   // +0x71
        uint8_t  specExpLevel;    // +0x72
        uint8_t  specMaskFactor;  // +0x73
        uint8_t  specMaskLevel;   // +0x74
        uint8_t  specFresnel;     // +0x75
        uint8_t  hdrMaskFactor;   // +0x76
        uint8_t  hdrMaskLevel;    // +0x77
    };

    // Parameter block passed to DrawBasicSM3 (10CAB2A0), verified from sm3.asm:
    // +0x04..+0x14: SCX_basic_material_state bytes
    // +0x18: Base Texture* (s0), +0x1C: Normal Texture* (s1), +0x20: RainNormal Texture* (s8),
    // +0x24: SpecularMask Texture* (s2), +0x28: Environment Cubemap*, +0x2C: HeightMap, +0x30: HDRMask Texture*
    struct BasicParameters
    {
        uint32_t pad;
        uint8_t  exponentFactor, exponentLevel, maskFactor, maskLevel;
        uint8_t  fresnel, translucency;
        uint8_t  specularBrightness, specularHue, specularSaturation;
        uint8_t  diffuseBrightness, diffuseHue, diffuseSaturation;
        uint8_t  envBrightness, envHue, envSaturation;
        uint8_t  punchThroughLevel, waterLevel;
        uint8_t  alignPad[3];
        Texture* base;            // +0x18
        Texture* normal;          // +0x1C
        Texture* rainNormal;      // +0x20
        Texture* mask;            // +0x24
        void*    environment;     // +0x28
        Texture* heightMap;       // +0x2C
        Texture* hdrMask;         // +0x30
    };
    static_assert(offsetof(BasicParameters, base) == 0x18);
    static_assert(offsetof(BasicParameters, normal) == 0x1C);
    static_assert(offsetof(BasicParameters, mask) == 0x24);
    static_assert(offsetof(BasicParameters, environment) == 0x28);
    static_assert(offsetof(BasicParameters, hdrMask) == 0x30);

    // Diagnostics (PT_DIAG_MATPROPS=<text>): every property of the first material drawn whose name contains the text, with
    // its value (MATPROPS), once per material: what the engine knows of it that the capture does not read
    void DiagMaterialProps(const void* material, const std::string& name)
    {
        static const std::string want = [] {
            char b[128]{};
            const DWORD n = GetEnvironmentVariableA("PT_DIAG_MATPROPS", b, sizeof(b));
            return n > 0 && n < sizeof(b) ? std::string(b, n) : std::string{};
        }();
        static std::unordered_set<std::string> logged;
        if (want.empty() || name.find(want) == std::string::npos || logged.size() >= 64 || !logged.insert(name).second)
            return;
        const auto view = ue::Reference(material).Open();
        std::string text;
        ue::ForEachProperty(material, [&](std::string_view field, std::string_view type, ue::Property p) {
            std::string value;
            if (type == "ByteProperty")
                value = std::to_string(ue::Read<uint8_t>(view, p).value_or(0));
            else if (type == "IntProperty")
                value = std::to_string(ue::Read<int32_t>(view, p).value_or(0));
            else if (type == "FloatProperty")
                value = fmt::format("{:.3f}", ue::Read<float>(view, p).value_or(0.0f));
            else if (type == "BoolProperty")
            {
                const auto b = ue::ReadBool(view, p);
                value = b ? (*b ? "true" : "false") : "?";
            }
            else if (type == "ObjectProperty" || type == "ClassProperty")
            {
                const void* o = ue::Read<const void*>(view, p).value_or(nullptr);
                value = o ? UObjectName(o) : "None";
            }
            else if (type == "NameProperty")
            {
                const int32_t n = ue::Read<int32_t>(view, p).value_or(-1);
                const char* str = n > 0 && n < scct::FNameNames.ArrayNum ? scct::NameAnsi(n) : nullptr;
                value = str ? str : "?";
            }
            else
                value = fmt::format("({} bytes)", int(p.elementSize) * p.arrayDim);
            text += fmt::format("{}:{}={} ", field, type.substr(0, type.size() > 8 ? type.size() - 8 : type.size()), value);
        });
        spdlog::info("MATPROPS {} class {}: {}", name, UObjectName(ue::Reference(material).type), text);
        static bool enumLogged = false;
        if (!std::exchange(enumLogged, true))
        {
            const auto names = ue::EnumNames(ue::Reference(material).type, "SurfaceType");
            std::string list;
            for (size_t i = 0; i < names.size(); ++i)
                list += fmt::format("{}={} ", i, names[i]);
            spdlog::info("MATPROPS SurfaceType: {}", list);
        }
    }

    // Engine.Material ESurfaceType values
    constexpr uint8_t SurfaceWaterPuddle = 11, SurfaceMediumWater = 16;

    SafetyHookInline basicPass{}, sm3Pass{}, glassPass{}, waterPass{}, reflPass{}, glowPass{}, particlePass{};
    const BasicMaterial* currentMaterial = nullptr;
    const BasicParameters* currentParameters = nullptr;
    const void* currentSpecialMaterial = nullptr;
    pt::Material::Kind currentSpecialKind = pt::Material::Kind::None;
    const uint8_t* currentInterface = nullptr;

    uint32_t diagSm3Calls = 0, diagNormals = 0, diagHeights = 0, diagSpecs = 0, diagEnvs = 0, diagHdr = 0, diagMasked = 0, diagAlbedoFixed = 0;
    uint32_t diagGlass = 0, diagWater = 0, diagRefl = 0;
    bool diagLogged = false;

    struct SpecialProps
    {
        bool resolved = false;
        ue::Property glassBase, glassNormal, glassHeight, glassAlpha, glassEnvBri, glassDiffBri, glassDiffHue, glassDiffSat, glassWater, glassHeightScale;
        ue::Property glassSurface;
        ue::Property waterRefr, waterBri, waterHue, waterSat, waterEnvBri, waterFresnel;
        ue::Property reflBase, reflVal, reflDiffBri, reflDiffHue, reflDiffSat;
        const ue::UClass* glowClass = nullptr;
        const ue::UClass* particleClass = nullptr;
        ue::Property glowBase, glowVolume, glowBri, glowHue, glowSat, glowRenderBase, glowSideFade, glowDistanceAmplify;
        ue::Property particleBase, particleStyle, particleBrightness;

        void Resolve()
        {
            if (resolved || !ue::Validate())
                return;
            resolved = true;
            if (auto cls = ue::FindClass("Engine.SCX_glass_material"))
            {
                glassBase        = ue::FindProperty(cls, "Base", "ObjectProperty");
                glassNormal      = ue::FindProperty(cls, "Normal", "ObjectProperty");
                glassHeight      = ue::FindProperty(cls, "HeightMap", "ObjectProperty");
                glassAlpha       = ue::FindProperty(cls, "Alpha", "ByteProperty");
                glassEnvBri      = ue::FindProperty(cls, "EnvironmentBrightness", "ByteProperty");
                glassDiffBri     = ue::FindProperty(cls, "DiffuseBrightness", "ByteProperty");
                glassDiffHue     = ue::FindProperty(cls, "DiffuseHue", "ByteProperty");
                glassDiffSat     = ue::FindProperty(cls, "DiffuseSaturation", "ByteProperty");
                glassWater       = ue::FindProperty(cls, "WaterLevel", "ByteProperty");
                glassHeightScale = ue::FindProperty(cls, "HeightScale", "ByteProperty");
                // Material.SurfaceType (ESurfaceType), what the game's footsteps and impacts go by
                glassSurface     = ue::FindProperty(cls, "SurfaceType", "ByteProperty");
            }
            if (auto cls = ue::FindClass("Engine.SCX_water_material"))
            {
                waterRefr    = ue::FindProperty(cls, "Refraction", "ObjectProperty");
                waterBri     = ue::FindProperty(cls, "WaterBrightness", "ByteProperty");
                waterHue     = ue::FindProperty(cls, "WaterHue", "ByteProperty");
                waterSat     = ue::FindProperty(cls, "WaterSaturation", "ByteProperty");
                waterEnvBri  = ue::FindProperty(cls, "EnvBrightness", "ByteProperty");
                waterFresnel = ue::FindProperty(cls, "Fresnel", "ByteProperty");
            }
            if (auto cls = ue::FindClass("Engine.SCX_reflection_material"))
            {
                reflBase    = ue::FindProperty(cls, "Base", "ObjectProperty");
                reflVal     = ue::FindProperty(cls, "Reflectivity", "ByteProperty");
                reflDiffBri = ue::FindProperty(cls, "DiffuseBrightness", "ByteProperty");
                reflDiffHue = ue::FindProperty(cls, "DiffuseHue", "ByteProperty");
                reflDiffSat = ue::FindProperty(cls, "DiffuseSaturation", "ByteProperty");
            }
            if (auto cls = ue::FindClass("Engine.SCX_glow_material"))
            {
                glowClass           = cls;
                glowBase            = ue::FindProperty(cls, "Base", "ObjectProperty");
                glowVolume          = ue::FindProperty(cls, "Volume", "ObjectProperty");
                glowBri             = ue::FindProperty(cls, "Brightness", "ByteProperty");
                glowHue             = ue::FindProperty(cls, "Hue", "ByteProperty");
                glowSat             = ue::FindProperty(cls, "Saturation", "ByteProperty");
                glowRenderBase      = ue::FindProperty(cls, "bRenderBase", "BoolProperty");
                glowSideFade        = ue::FindProperty(cls, "bSideFade", "BoolProperty");
                glowDistanceAmplify = ue::FindProperty(cls, "bDistanceAmplify", "BoolProperty");
            }
            if (auto cls = ue::FindClass("Engine.SCX_particle_material"))
            {
                particleClass      = cls;
                particleBase       = ue::FindProperty(cls, "Base", "ObjectProperty");
                particleStyle      = ue::FindProperty(cls, "DrawStyle", "ByteProperty");
                particleBrightness = ue::FindProperty(cls, "BrightnessFactor", "FloatProperty");
            }
        }
    } specialProps{};

    uint32_t __fastcall DrawBasic(uint8_t* ri, void*, const BasicMaterial* material, void* geometry)
    {
        const auto previous = std::exchange(currentMaterial, material);
        const auto result = basicPass.thiscall<uint32_t>(ri, material, geometry);
        currentMaterial = previous;
        return result;
    }

    uint32_t __fastcall DrawGlass(uint8_t* ri, void*, const void* material, void* geometry)
    {
        const auto prevMat = std::exchange(currentSpecialMaterial, material);
        const auto prevKind = std::exchange(currentSpecialKind, pt::Material::Kind::Glass);
        const auto prevRi = std::exchange(currentInterface, ri);
        const auto result = glassPass.thiscall<uint32_t>(ri, material, geometry);
        currentInterface = prevRi;
        currentSpecialKind = prevKind;
        currentSpecialMaterial = prevMat;
        return result;
    }

    uint32_t __fastcall DrawWater(uint8_t* ri, void*, const void* material, void* geometry)
    {
        const auto prevMat = std::exchange(currentSpecialMaterial, material);
        const auto prevKind = std::exchange(currentSpecialKind, pt::Material::Kind::Water);
        const auto prevRi = std::exchange(currentInterface, ri);
        const auto result = waterPass.thiscall<uint32_t>(ri, material, geometry);
        currentInterface = prevRi;
        currentSpecialKind = prevKind;
        currentSpecialMaterial = prevMat;
        return result;
    }

    uint32_t __fastcall DrawReflection(uint8_t* ri, void*, const void* material, void* geometry)
    {
        const auto prevMat = std::exchange(currentSpecialMaterial, material);
        const auto prevKind = std::exchange(currentSpecialKind, pt::Material::Kind::Reflection);
        const auto prevRi = std::exchange(currentInterface, ri);
        const auto result = reflPass.thiscall<uint32_t>(ri, material, geometry);
        currentInterface = prevRi;
        currentSpecialKind = prevKind;
        currentSpecialMaterial = prevMat;
        return result;
    }

    // The glow and particle materials' passes, only for an object of that class
    uint32_t DrawGlowing(SafetyHookInline& pass, pt::Material::Kind kind, uint8_t* ri, const void* material, void* geometry)
    {
        specialProps.Resolve();
        const ue::UClass* cls = kind == pt::Material::Kind::Glow ? specialProps.glowClass : specialProps.particleClass;
        if (!cls || !material || !ue::IsA(material, cls))
            return pass.thiscall<uint32_t>(ri, material, geometry);
        const auto prevMat = std::exchange(currentSpecialMaterial, material);
        const auto prevKind = std::exchange(currentSpecialKind, kind);
        const auto prevRi = std::exchange(currentInterface, ri);
        const auto result = pass.thiscall<uint32_t>(ri, material, geometry);
        currentInterface = prevRi;
        currentSpecialKind = prevKind;
        currentSpecialMaterial = prevMat;
        return result;
    }

    uint32_t __fastcall DrawGlow(uint8_t* ri, void*, const void* material, void* geometry)
    {
        return DrawGlowing(glowPass, pt::Material::Kind::Glow, ri, material, geometry);
    }

    uint32_t __fastcall DrawParticle(uint8_t* ri, void*, const void* material, void* geometry)
    {
        return DrawGlowing(particlePass, pt::Material::Kind::Particle, ri, material, geometry);
    }

    void __cdecl DrawBasicSM3(uint8_t* ri, void* geometry, const BasicParameters* parameters)
    {
        const auto previous = std::exchange(currentParameters, parameters);
        const auto previousInterface = std::exchange(currentInterface, ri);
        sm3Pass.ccall<void>(ri, geometry, parameters);
        currentInterface = previousInterface;
        currentParameters = previous;
    }

    IDirect3DBaseTexture9* CachedTexture(const Texture* texture, uint32_t tag)
    {
        if (!texture || !scct::IsReadable(texture, sizeof(Texture)) || texture->cacheTag != tag || !texture->cached)
            return nullptr;
        if (!scct::IsReadable(texture->cached, sizeof(TextureResource)))
            return nullptr;
        auto d3d = texture->cached->d3d;
        return d3d && d3d->GetType() == D3DRTYPE_TEXTURE ? d3d : nullptr;
    }

    bool IsDummyWhite(IDirect3DBaseTexture9* tex)
    {
        if (!tex || tex->GetType() != D3DRTYPE_TEXTURE)
            return true;
        D3DSURFACE_DESC desc{};
        if (FAILED(static_cast<IDirect3DTexture9*>(tex)->GetLevelDesc(0, &desc)))
            return true;
        // SCCT binds a small 8x8 or 4x4 fallback texture for missing normal/mask slots
        return desc.Width <= 8 && desc.Height <= 8;
    }

    // A colour slot's own texture can be tiny too (a flat colour with alpha: WaterBrown_LGH's 8x8 DXT3); only the
    // engine's uncompressed fallback stands for no texture there
    bool IsFallbackColour(IDirect3DBaseTexture9* tex)
    {
        if (!tex || tex->GetType() != D3DRTYPE_TEXTURE)
            return true;
        D3DSURFACE_DESC desc{};
        if (FAILED(static_cast<IDirect3DTexture9*>(tex)->GetLevelDesc(0, &desc)))
            return true;
        return desc.Width <= 8 && desc.Height <= 8 && (desc.Format == D3DFMT_A8R8G8B8 || desc.Format == D3DFMT_X8R8G8B8);
    }
}

pt::Material::Kind pt::Material::ActiveKind(const uint8_t* ri)
{
    if (ri != currentInterface)
        return Kind::None;
    if (currentSpecialKind != Kind::None && currentSpecialMaterial)
        return currentSpecialKind;
    if (currentParameters)
        return Kind::Basic;
    return Kind::None;
}

const void* pt::Material::ActiveObject(const uint8_t* ri)
{
    if (ri != currentInterface)
        return nullptr;
    if (currentSpecialKind != Kind::None && currentSpecialMaterial)
        return currentSpecialMaterial;
    return currentParameters ? static_cast<const void*>(currentMaterial) : nullptr;
}

// The game's interface: the OPSAT's 3D map (its package Opsatmap_TEX) and any HUD or menu package. The map's meshes lie in
// the level, far out of the way, drawn for the OPSAT's own view; traced, its glow lit the whole level as one large light
// (the bank's courtyard flat and even). By the material's outermost package (UObject::Outer at +0x18), its name looked
// at once.
bool pt::Material::MenuDraw(const uint8_t* ri)
{
    const uint8_t* o = static_cast<const uint8_t*>(ActiveObject(ri));
    if (!o)
        return false;
    for (int depth = 0; depth < 8; ++depth)
    {
        if (!scct::IsReadable(o, 0x28))
            return false;
        const uint8_t* outer = nullptr;
        std::memcpy(&outer, o + 0x18, sizeof(outer));
        if (!outer)
            break;
        o = outer;
    }
    if (!scct::IsReadable(o, 0x28))
        return false;
    int32_t nameIdx = 0;
    std::memcpy(&nameIdx, o + 0x20, sizeof(nameIdx));
    static std::unordered_map<int32_t, bool> menuPackages;
    auto known = menuPackages.find(nameIdx);
    if (known == menuPackages.end())
    {
        const std::string name = UObjectName(o);
        std::string lower(name);
        std::transform(lower.begin(), lower.end(), lower.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
        bool menu = false;
        for (const char* prefix : { "opsatmap", "hud", "shud", "menu", "gui" })
            menu = menu || lower.rfind(prefix, 0) == 0;
        if (menu)
            spdlog::info("PtCapture: package {} is the game's interface (the OPSAT's map, a HUD or menu): its meshes are left out", name);
        known = menuPackages.emplace(nameIdx, menu).first;
    }
    return known->second;
}

void pt::Material::Capture(DrawPacket& draw, const uint8_t* ri)
{
    if (draw.palette)
        draw.materialType = 1; // character material ID for FSR-RR

    if (ri != currentInterface)
        return;

    uint32_t tag = 0;
    std::memcpy(&tag, ri + 0x49c, sizeof(tag));

    // A glow or particle material: the light it gives (emissive lighting; without it, nothing is taken from it)
    if ((currentSpecialKind == Kind::Glow || currentSpecialKind == Kind::Particle) && currentSpecialMaterial)
    {
        if (!GlowLights(ri))
            return;
        specialProps.Resolve();
        auto view = ue::Reference(currentSpecialMaterial).Open();
        std::string matName = UObjectName(currentSpecialMaterial);
        if (!matName.empty())
        {
            draw.materialName = std::move(matName);
            draw.materialHash = HashName(draw.materialName);
        }
        draw.glow = true;
        if (currentSpecialKind == Kind::Glow)
        {
            const auto basePtr = ue::Read<const Texture*>(view, specialProps.glowBase).value_or(nullptr);
            if (auto* t = CachedTexture(basePtr, tag); t && !IsFallbackColour(t))
                draw.glowTexture = t;
            const uint8_t bri = ue::Read<uint8_t>(view, specialProps.glowBri).value_or(255);
            const uint8_t hue = ue::Read<uint8_t>(view, specialProps.glowHue).value_or(0);
            const uint8_t sat = ue::Read<uint8_t>(view, specialProps.glowSat).value_or(255);
            draw.glowColour = AuthoredColor(hue, sat, bri);
            draw.glowSideFade = ue::ReadBool(view, specialProps.glowSideFade).value_or(false);
        }
        else
        {
            draw.glowParticle = true;
            const auto basePtr = ue::Read<const Texture*>(view, specialProps.particleBase).value_or(nullptr);
            if (auto* t = CachedTexture(basePtr, tag); t && !IsFallbackColour(t))
                draw.glowTexture = t;
            const float brightness = ue::Read<float>(view, specialProps.particleBrightness).value_or(1.0f);
            const float b = std::isfinite(brightness) ? std::clamp(brightness, 0.0f, 16.0f) : 1.0f;
            draw.glowColour = { b, b, b };
        }
        return;
    }

    // Handle SCX_glass_material (bottles, windows), SCX_water_material (pools, ocean), SCX_reflection_material (mirrors)
    if (currentSpecialKind != Kind::None && currentSpecialMaterial)
    {
        specialProps.Resolve();
        auto view = ue::Reference(currentSpecialMaterial).Open();
        std::string matName = UObjectName(currentSpecialMaterial);
        if (matName.empty())
        {
            if (currentSpecialKind == Kind::Glass) matName = "SCX_GLASS";
            else if (currentSpecialKind == Kind::Water) matName = "SCX_WATER";
            else matName = "SCX_REFLECTION";
        }
        DiagMaterialProps(currentSpecialMaterial, matName);
        draw.materialName = std::move(matName);
        draw.materialHash = HashName(draw.materialName);
        draw.sm3Material = true;
        draw.materialType = 2;

        if (currentSpecialKind == Kind::Glass)
        {
            ++diagGlass;
            draw.blend = Blend::Translucent;
            draw.albedo = nullptr;
            const auto basePtr = ue::Read<const Texture*>(view, specialProps.glassBase).value_or(nullptr);
            if (auto* t = CachedTexture(basePtr, tag); t && !IsFallbackColour(t))
                draw.albedo = t;
            const auto normPtr = ue::Read<const Texture*>(view, specialProps.glassNormal).value_or(nullptr);
            if (auto* t = CachedTexture(normPtr, tag); t && !IsDummyWhite(t))
                draw.normalMap = t;
            const auto hmPtr = ue::Read<const Texture*>(view, specialProps.glassHeight).value_or(nullptr);
            if (auto* t = CachedTexture(hmPtr, tag); t && !IsDummyWhite(t))
            {
                draw.heightMap = t;
                const uint8_t hs = ue::Read<uint8_t>(view, specialProps.glassHeightScale).value_or(32);
                draw.heightScale = std::clamp((hs > 0 ? hs : 32.0f) * (0.045f / 32.0f), 0.01f, 0.08f);
            }
            const uint8_t alpha = ue::Read<uint8_t>(view, specialProps.glassAlpha).value_or(110);
            const uint8_t dBri = ue::Read<uint8_t>(view, specialProps.glassDiffBri).value_or(200);
            const uint8_t dHue = ue::Read<uint8_t>(view, specialProps.glassDiffHue).value_or(0);
            const uint8_t dSat = ue::Read<uint8_t>(view, specialProps.glassDiffSat).value_or(255);
            const Float3 c = AuthoredColor(dHue, dSat, dBri);
            // Until the game's base pass is seen (pt_capture.cpp GlassPass): its colour and opacity as the material's
            // bytes give them
            draw.tint = { c.x, c.y, c.z, alpha / 255.0f };
            const uint8_t envBri = ue::Read<uint8_t>(view, specialProps.glassEnvBri).value_or(180);
            draw.envReflectivity = std::max(envBri / 255.0f, 0.62f);
            // No reflection until the game's environment pass over the glass is seen (not every glass has one)
            draw.specularColor = { 0.0f, 0.0f, 0.0f };
            // That pass's mask (pt_capture.cpp GlassPass)
            draw.specularMaskScale = 0.0f;
            draw.specularExponentScale = 1.0f;
            draw.specularChannel = 2;
            draw.wetness = ue::Read<uint8_t>(view, specialProps.glassWater).value_or(0) / 255.0f;
            // Glass the game walks as water (its splashes): SURFACE_WaterPuddle (11) or SURFACE_MediumWater (16). The
            // cargo ship's puddles and the water over its hold's floor are glass materials with no water level.
            const uint8_t surface = ue::Read<uint8_t>(view, specialProps.glassSurface).value_or(0);
            if (surface == SurfaceWaterPuddle || surface == SurfaceMediumWater)
                draw.wetness = 1.0f;
            draw.deepWater = surface == SurfaceMediumWater;
            draw.specularStrength = 0.85f;
            draw.specularExponent = 148.0f;
        }
        else if (currentSpecialKind == Kind::Water)
        {
            ++diagWater;
            draw.blend = Blend::Translucent;
            draw.albedo = nullptr;
            const auto refrPtr = ue::Read<const Texture*>(view, specialProps.waterRefr).value_or(nullptr);
            if (auto* t = CachedTexture(refrPtr, tag); t && !IsDummyWhite(t))
                draw.normalMap = t;
            const uint8_t wBri = ue::Read<uint8_t>(view, specialProps.waterBri).value_or(90);
            const uint8_t wHue = ue::Read<uint8_t>(view, specialProps.waterHue).value_or(145);
            const uint8_t wSat = ue::Read<uint8_t>(view, specialProps.waterSat).value_or(160);
            const Float3 wc = AuthoredColor(wHue, wSat, std::max<uint8_t>(wBri, 80));
            draw.tint = { std::clamp(wc.x * 0.65f + 0.35f, 0.25f, 1.0f),
                          std::clamp(wc.y * 0.65f + 0.42f, 0.32f, 1.0f),
                          std::clamp(wc.z * 0.65f + 0.45f, 0.35f, 1.0f), 0.22f };
            const uint8_t envBri = ue::Read<uint8_t>(view, specialProps.waterEnvBri).value_or(200);
            draw.envReflectivity = std::max(envBri / 255.0f, 0.85f);
            draw.wetness = 1.0f;
            draw.specularStrength = 0.95f;
            draw.specularExponent = 160.0f;
        }
        else if (currentSpecialKind == Kind::Reflection)
        {
            ++diagRefl;
            draw.blend = Blend::Opaque;
            draw.mirror = true;
            draw.albedo = nullptr;
            const auto basePtr = ue::Read<const Texture*>(view, specialProps.reflBase).value_or(nullptr);
            if (auto* t = CachedTexture(basePtr, tag); t && !IsDummyWhite(t))
            {
                draw.albedo = t;
                Loose::NoteBaseTexture(t, basePtr);
            }
            const uint8_t dBri = ue::Read<uint8_t>(view, specialProps.reflDiffBri).value_or(255);
            const uint8_t dHue = ue::Read<uint8_t>(view, specialProps.reflDiffHue).value_or(0);
            const uint8_t dSat = ue::Read<uint8_t>(view, specialProps.reflDiffSat).value_or(255);
            const Float3 c = AuthoredColor(dHue, dSat, dBri);
            draw.tint = { c.x, c.y, c.z, 1.0f };
            const uint8_t refl = ue::Read<uint8_t>(view, specialProps.reflVal).value_or(200);
            draw.envReflectivity = std::max(refl / 255.0f, 0.82f);
            draw.specularStrength = 0.92f;
            draw.specularExponent = 156.0f;
        }
        return;
    }

    if (!currentParameters)
        return;
    if (!scct::IsReadable(currentParameters, sizeof(BasicParameters)))
        return;

    const auto& p = *currentParameters;
    draw.sm3Material = true;
    IDirect3DBaseTexture9* baseTex = CachedTexture(p.base, tag);
    if (baseTex && !IsDummyWhite(baseTex) && baseTex != draw.albedo)
    {
        draw.albedo = baseTex;
        ++diagAlbedoFixed;
    }
    // A loose PBR set for this base texture (pt_loose_assets.cpp): found by its name, applied where it is traced
    if (baseTex && baseTex == draw.albedo)
        Loose::NoteBaseTexture(baseTex, p.base);

    ++diagSm3Calls;

    // Punch-through alpha cutout (foliage, vines, grates, chain-link fences)
    if (p.punchThroughLevel > 0)
    {
        draw.blend = Blend::Masked;
        draw.alphaRef = std::clamp(p.punchThroughLevel / 255.0f, 1.0f / 255.0f, 0.98f);
        ++diagMasked;
    }

    // Diffuse tint from current material state (dry/wet/rain)
    if (p.diffuseBrightness > 0)
    {
        const Float3 diffTint = AuthoredSurfaceColor(p.diffuseHue, p.diffuseSaturation, p.diffuseBrightness);
        draw.tint = { diffTint.x, diffTint.y, diffTint.z, 1.0f };
    }

    // Specular reflectance & exponent (SCCT SM3 Blinn exponent reaches ~160 on glossy wet/metal surfaces)
    draw.specularColor = AuthoredColor(p.specularHue, p.specularSaturation, p.specularBrightness);
    draw.specularStrength = p.maskLevel / 255.0f;
    draw.specularExponent = p.exponentLevel * (160.0f / 255.0f);

    const bool hasMat = currentMaterial && scct::IsReadable(currentMaterial, sizeof(BasicMaterial));
    draw.specularChannel = (hasMat && currentMaterial->specularSource <= 3) ? currentMaterial->specularSource : 2u;

    // Extract stable Unreal material name & hash for the F8 Material Picker and persistent overrides
    std::string matName = hasMat ? UObjectName(currentMaterial) : std::string{};
    if (matName.empty() && p.base)
        matName = UObjectName(p.base);
    if (!matName.empty())
    {
        if (hasMat)
            DiagMaterialProps(currentMaterial, matName);
        draw.materialName = std::move(matName);
        draw.materialHash = HashName(draw.materialName);
    }

    // Capture normal map (including materials with NormalTransform so tiled/scaled normals are preserved)
    const Texture* normalSrc = p.normal ? p.normal : (hasMat ? currentMaterial->normal : nullptr);
    if (auto* normTex = CachedTexture(normalSrc, tag); normTex && !IsDummyWhite(normTex))
    {
        draw.normalMap = normTex;
        ++diagNormals;
    }

    // Capture heightmap & authored HeightScale for steep parallax relief + micro self-shadowing
    const Texture* heightSrc = p.heightMap ? p.heightMap : (hasMat ? currentMaterial->heightMap : nullptr);
    if (auto* hmTex = CachedTexture(heightSrc, tag); hmTex && !IsDummyWhite(hmTex))
    {
        draw.heightMap = hmTex;
        uint8_t rawScale = 32;
        const int hsOff = LookupHeightScaleOffset();
        if (hasMat && hsOff >= 0 && scct::IsReadable(reinterpret_cast<const uint8_t*>(currentMaterial) + hsOff, 1))
            rawScale = reinterpret_cast<const uint8_t*>(currentMaterial)[hsOff];
        draw.heightScale = std::clamp((rawScale > 0 ? rawScale : 32.0f) * (0.055f / 32.0f), 0.015f, 0.11f);
        ++diagHeights;
    }

    const bool maskOk = !hasMat || !currentMaterial->maskTransform || currentMaterial->maskTransform == currentMaterial->baseTransform;
    if (maskOk && p.maskFactor > 0)
    {
        const Texture* maskSrc = p.mask ? p.mask : (hasMat ? currentMaterial->mask : nullptr);
        if (auto* maskTex = CachedTexture(maskSrc, tag); maskTex && !IsDummyWhite(maskTex))
        {
            draw.specularMap = maskTex;
            ++diagSpecs;
        }
    }

    if (draw.normalMap)
        draw.specularExponentScale = p.exponentFactor * (160.0f / 255.0f);
    if (draw.specularMap)
        draw.specularMaskScale = p.maskFactor / 255.0f;
    else if (draw.specularChannel == 3 && draw.normalMap && p.maskFactor)
        draw.specularMaskScale = p.maskFactor / 255.0f;

    // Wetness (StateWet / StateRain WaterLevel) lowers roughness and boosts Fresnel reflections
    draw.wetness = p.waterLevel / 255.0f;

    // Environment cubemap: SCCT adds Cubemap * EnvBrightness on top of the lit surface. It is a reflection layer
    // strength, not metalness; most SM3 materials carry a faint one.
    const bool hasEnv = (p.environment != nullptr) || (hasMat && currentMaterial->environment != nullptr);
    if (hasEnv && p.envBrightness > 0)
    {
        const float envVal = std::clamp(p.envBrightness / 255.0f, 0.0f, 1.0f);
        draw.envReflectivity = std::max(draw.envReflectivity, envVal);
        if (draw.envReflectivity > 0.5f && draw.materialType == 0)
            draw.materialType = 2; // reflective material ID for FSR-RR
        ++diagEnvs;
    }

    // The HDR glow mask (s11) only sets the alpha the game's bloom reads (retail ps_3_0 0x1112a950: oC0.w = mask * c3.x
    // + c3.y); it adds nothing to the colour, so it is no light. What glows is drawn unlit (pt_capture.cpp CaptureDraw).
    if (p.hdrMask != nullptr && ((hasMat && currentMaterial->hdrMaskFactor > 0) || p.hdrMask != p.mask))
    {
        ++diagHdr;
    }

    if (!diagLogged && diagSm3Calls >= 200)
    {
        diagLogged = true;
        spdlog::info("PathTracing: SM3 material capture ({} calls: {} normal, {} height, {} spec-masked, {} env-reflective, {} HDR-masked, {} punch-through, {} albedo-corrected)",
            diagSm3Calls, diagNormals, diagHeights, diagSpecs, diagEnvs, diagHdr, diagMasked, diagAlbedoFixed);
    }
}

bool pt::Material::GlowLights(const uint8_t* ri)
{
    if (ri != currentInterface || !currentSpecialMaterial || !Lights::EmissiveLighting())
        return false;
    if (currentSpecialKind == Kind::Particle)
        return Lights::EmissiveParticles();
    if (currentSpecialKind != Kind::Glow)
        return false;
    if (Lights::EmissiveGlowCards())
        return true;
    // A glow drawn over its own base is a surface that glows (a bulb, a screen); without one it only paints light (a
    // beam, a halo card). Unread, it stays a light.
    specialProps.Resolve();
    auto view = ue::Reference(currentSpecialMaterial).Open();
    return ue::ReadBool(view, specialProps.glowRenderBase).value_or(true);
}

std::string pt::Material::GlowDetails(const uint8_t* ri)
{
    if (ri != currentInterface || !currentSpecialMaterial ||
        (currentSpecialKind != Kind::Glow && currentSpecialKind != Kind::Particle))
        return {};
    auto view = ue::Reference(currentSpecialMaterial).Open();
    if (currentSpecialKind == Kind::Glow)
    {
        const auto* volume = ue::Read<const void*>(view, specialProps.glowVolume).value_or(nullptr);
        return fmt::format("brightness {} hue {} saturation {}, render base {}, side fade {}, distance amplify {}, volume {}",
            ue::Read<uint8_t>(view, specialProps.glowBri).value_or(0), ue::Read<uint8_t>(view, specialProps.glowHue).value_or(0),
            ue::Read<uint8_t>(view, specialProps.glowSat).value_or(0),
            ue::ReadBool(view, specialProps.glowRenderBase).value_or(false), ue::ReadBool(view, specialProps.glowSideFade).value_or(false),
            ue::ReadBool(view, specialProps.glowDistanceAmplify).value_or(false), volume ? UObjectName(volume) : std::string("none"));
    }
    return fmt::format("draw style {}, brightness factor {:.3f}", ue::Read<uint8_t>(view, specialProps.particleStyle).value_or(0),
        ue::Read<float>(view, specialProps.particleBrightness).value_or(-1.0f));
}

void pt::Material::Install(const uintptr_t* vtable)
{
    auto basic = hook::pattern("83 EC 68 8B 44 24 70 8B 40 10 53 56 8B B1 A4 01 00 00");
    auto sm3 = hook::pattern("81 EC 70 04 00 00 8B 94 24 78 04 00 00 8B 42 08 53 55 8B AC 24 84 04 00 00 8A 4D 07");
    if (basic.size() == 1 && reinterpret_cast<uintptr_t>(basic.get_first()) == vtable[41])
        basicPass = safetyhook::create_inline(basic.get_first(), DrawBasic);
    if (vtable[35])
        glassPass = safetyhook::create_inline(reinterpret_cast<void*>(vtable[35]), DrawGlass);
    if (vtable[24])
        waterPass = safetyhook::create_inline(reinterpret_cast<void*>(vtable[24]), DrawWater);
    if (vtable[30])
        reflPass = safetyhook::create_inline(reinterpret_cast<void*>(vtable[30]), DrawReflection);
    // The glow (34) and particle (32) materials' passes: what they add is light (emissive lighting)
    if (vtable[34] && scct::IsExeCode(vtable[34]))
        glowPass = safetyhook::create_inline(reinterpret_cast<void*>(vtable[34]), DrawGlow);
    if (vtable[32] && scct::IsExeCode(vtable[32]) && vtable[32] != vtable[34])
        particlePass = safetyhook::create_inline(reinterpret_cast<void*>(vtable[32]), DrawParticle);
    if (sm3.size() == 1)
        sm3Pass = safetyhook::create_inline(sm3.get_first(), DrawBasicSM3);
    if (!sm3Pass)
    {
        basicPass = {};
        spdlog::warn("PtCapture: SM3 basic material parameters unavailable");
    }
    spdlog::info("PathTracing: material hooks installed (basic={}, glass={}, water={}, reflection={}, glow={}, particle={})",
        !!basicPass, !!glassPass, !!waterPass, !!reflPass, !!glowPass, !!particlePass);
}
