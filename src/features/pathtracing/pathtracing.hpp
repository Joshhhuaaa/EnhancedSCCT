#pragma once

#include <cstdint>
#include <string>

// True when the current device can render a traced frame.
bool PathTracing_Enabled();

// The saved setting, which may differ from what is running until the game restarts.
bool PathTracing_Setting();

// Whether path tracing sets the game's own graphics settings at the start of the game and locks their menu rows
// (pathtracing.cpp ForcedSettings, advanced_page.cpp). Off: the player sets them in the game's menus.
bool PathTracing_ForcesGameSettings();

// Writes the renderer selection for the next launch.
// False if the GPU or OS cannot run it.
bool PathTracing_Set(bool on);

// Live path tracing quality & reconstruction settings (take effect immediately and persist to EnhancedSCCT.ini).
// Upscaler: 0=Auto, 1=FSR, 2=DLSS
uint32_t PathTracing_Upscaler();
bool     PathTracing_SetUpscaler(uint32_t mode);

// Upscale quality: 0=Native, 1=Quality, 2=Balanced, 3=Performance, 4=Ultra Performance
uint32_t PathTracing_UpscaleQuality();
bool     PathTracing_SetUpscaleQuality(uint32_t quality);

// Ray bounces: 1..4
uint32_t PathTracing_Bounces();
bool     PathTracing_SetBounces(uint32_t bounces);

// Official AI denoiser (FSR Ray Regeneration / DLSS Ray Reconstruction)
bool PathTracing_Denoiser();
bool PathTracing_SetDenoiser(bool on);

// Upscaler sharpening (0.0..1.0)
float PathTracing_Sharpness();
bool  PathTracing_SetSharpness(float sharpness);


// Real relief (Graphics.PathTracingDisplacement): the saved setting, and whether the running tracer has it (it is
// read when the tracer starts, so a change takes effect at the next start of the game)
bool PathTracing_Relief();
bool PathTracing_ReliefRunning();
bool PathTracing_SetRelief(bool on);

// Volumetric fog (Graphics.PathTracingFog), live
bool PathTracing_Fog();
bool PathTracing_SetFog(bool on);

// HDR10 output (Graphics.PathTracingHdr, pt_hdr_output.cpp), live
bool PathTracing_Hdr();
bool PathTracing_SetHdr(bool on);

// The HDR output's look (the Enhanced tab's HDR page, enhanced_hdr.cpp). Nits of 0: automatic (peak: what the display
// reports; paper: Windows' SDR content brightness; ui: the paper white). highlights: how much of what the game's frame
// clipped comes back (0..). calibrate draws the peak's calibration box at calRect (the menus' 640 x 480 page units: left,
// top, right, bottom).
struct PathTracingHdrLook
{
    bool  on = false;
    float peak = 0.0f;
    float paper = 0.0f;
    float ui = 0.0f;
    float highlights = 1.0f;
    bool  calibrate = false;
    float calRect[4] = {};
};
PathTracingHdrLook PathTracing_HdrSaved();
bool PathTracing_SetHdrLook(const PathTracingHdrLook& look);
// The page's values, shown in place of the saved ones for the next 0.3 s (the page calls it every tick it is on top)
void PathTracing_HdrPreview(const PathTracingHdrLook& look);
// Why HDR would not show now
enum class PathTracingHdrState { Ready, NoPathTracing, FullScreen, DisplayNotHdr, Failed };
PathTracingHdrState PathTracing_HdrState();
// What the display reports, 0 until known
float PathTracing_HdrDisplayPeak();
float PathTracing_HdrDisplayWhite();
// glow_resolution.cpp, at the game's final draw of a traced frame with its tone mapping: the exposure texture (null
// without tone mapping) and the bloom it adds
struct IDirect3DBaseTexture9;
void PathTracing_HdrFinalInputs(IDirect3DBaseTexture9* exposure, IDirect3DBaseTexture9* bloom, IDirect3DBaseTexture9* scene = nullptr);

// The player's light level from the traced lighting (Graphics.PathTracingLightLevel, pt_light_level.cpp): the saved
// setting, and whether the running game has it (its hooks go in at the start of the game)
bool PathTracing_LightLevel();
bool PathTracing_LightLevelRunning();
bool PathTracing_SetLightLevel(bool on);

// After a level load, the tracer's own preparation of the level (its survey of the level, relief maps, loose materials,
// the virtual geometry's bake and the sections in view) is not finished: its progress 0..1 and what it is doing. The
// loading screen holds the game until it is (coop_loading_ready.cpp). False without path tracing.
bool PathTracing_LevelPreparing(float& progress, std::string& status);

// A line of text in the tracer's overlay font (8 pixels a character times scale, uppercase ASCII) at x, y on the current
// render target, inside a scene (coop_loading_ready.cpp: the loading screen's status line)
struct IDirect3DDevice9;
void PathTracing_DrawText(IDirect3DDevice9* device, float x, float y, float scale, uint32_t argb, const std::string& text);

// The loading screen holds the game for the preparation: the tracer does not hold it behind its own progress screen
// (pt_capture.cpp HoldForVirtualGeometry), it works behind the loading screen
void PathTracing_SetLoadingHold(bool on);

// HDR output (pt_hdr_output.cpp): show_hud.cpp calls it as the page stack (HUD, menus) starts drawing, smaa.cpp as the
// device resets or is released
void PathTracing_HdrBeforeUi();
void PathTracing_HdrDeviceReset();
