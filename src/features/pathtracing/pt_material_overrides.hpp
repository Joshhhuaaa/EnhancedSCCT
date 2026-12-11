#pragma once

#include <d3d9.h>
#include <cstdint>
#include <string>

namespace pt
{
    struct MaterialOverride
    {
        std::string name;
        int   reflectMode       = 0;      // 0=Auto, 1=Reflective, 2=Mirror/Chrome, 3=Matte
        float roughness         = -1.0f;  // <0 = Auto, else 0.01..1.0
        float metallic          = -1.0f;  // <0 = Auto, else 0.0..1.0
        float envReflectivity   = -1.0f;  // <0 = Auto, else 0.0..1.0
        float normalStrength    = 1.25f;  // 0.0..2.5
        float heightScale       = -1.0f;  // <0 = Auto, else 0.0..0.12
        float emissiveBoost     = 0.0f;   // 0.0..5.0
        int   alphaMode         = 0;      // 0=Auto, 1=Force Masked, 2=Force Opaque
    };

    struct PickedSurface
    {
        uint64_t    materialHash = 0;
        std::string materialName;
        bool        hasNormal = false;
        bool        hasHeight = false;
        bool        hasSpecMask = false;
        bool        hasCubemap = false;
        bool        isMasked = false;
        float       liveRoughness = 0.5f;
        float       liveMetallic = 0.0f;
        float       liveEnvRefl = 0.0f;
        float       liveHeightScale = 0.0f;
        // A loose PBR set on it (pt_loose_assets.cpp): its name, its maps ("ANRHM": albedo, normal, roughness, height,
        // metalness, '-' where it has none) and, live at the picked pixel, how it is shaded and from what
        std::string looseSet;
        std::string looseMaps;
        uint32_t    livePbrFlags = 0;     // 1: the PBR variant, 2: a loose set, 4: the game's raster layers
        uint32_t    liveBaseColour = 0;   // sRGB bytes, r in the low byte
        float       liveSpecMask = 0.0f;  // the SCX specular mask and exponent a derived roughness comes from
        float       liveSpecExponent = 0.0f;
        bool        valid = false;
    };

    namespace MaterialOverrides
    {
        void Load();
        bool Save();
        const MaterialOverride* Find(uint64_t materialHash);
        bool PickerActive();
        bool PickerLocked();
        bool RendererBypassed();
        bool SplitViewActive();
        bool ConsumeHistoryReset();
        bool ConsumeDumpRequest();   // F11 pressed since the last call
        bool GlassSwapped();         // End: glass and water the other way than PathTracingNativeWaterGlass
        bool AmbientOff();           // Pause: the game's ambient (baked) lighting left out (the default)
        void UpdatePicked(const PickedSurface& surface);
        void PollInput();
        void DrawOverlay(IDirect3DDevice9* device);
        void DrawProgress(IDirect3DDevice9* device, std::string_view title, float fraction, std::string_view status);
        // A line of the overlay's font (8 pixels a character times scale) at x, y on the current target
        void DrawTextLine(IDirect3DDevice9* device, float x, float y, float scale, uint32_t color, std::string_view text);
        void OnDeviceLost();
    }
}
