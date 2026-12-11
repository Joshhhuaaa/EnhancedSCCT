# DX12 path tracing in EnhancedSCCT

## Architecture

Path Tracing is an opt-in DX12 renderer for the main gameplay view. The Advanced display page saves the setting in `EnhancedSCCT.ini`, and a restart selects the graphics device. With path tracing off at startup, the game uses its native D3D9 renderer.

The DX12 path runs inside the 32-bit Windows D3D9On12 runtime (with automatic `Direct3DCreate9On12Ex` standby fallback) on the same adapter as the game, paired with a zero-copy 64-bit companion process (`EnhancedSCCT_Reconstruct64.exe`) over DX12 shared handles (`ID3D12Resource` + `ID3D12Fence`) so native 64-bit reconstruction SDKs run directly on the GPU without CPU readbacks.

| Stage | Implementation |
| --- | --- |
| Select the device | `pt_device.cpp` creates the D3D12 device and direct queue and supplies them to D3D9On12. `hdr_msaa.cpp` bypasses redundant MSAA while path tracing is active so FSR/DLSS handles AA. |
| Capture the world | `pt_capture.cpp` reads camera transforms, vertex declarations, skinned bone palettes, and exact D3D9 SM3 UV transform matrices (`c16`/`c17`). `pt_material.cpp` extracts SM3 material states (`Base`, `Normal`, `SpecularMask`, `Environment`, `WaterLevel`, `HDRMask`). `pt_lights.cpp` collects EPP and lightmap level lights plus `ZoneInfo` ambient/fog/sky via Unreal object reflection. |
| Build the ray-tracing scene | `pt_backend_scene.cpp` gathers vertices and triangle indices, builds BLAS/TLAS, retains persistent world-space meshes for offscreen rays, and packs a 12×12×12 spatial light grid. |
| 4-pass PBR path tracer | `pt_primary.hlsl` (jittered primary ray, ray-cone LOD, normal maps, PBR roughness/wetness/metallic, `ApproximateBRDF` specular albedo, octahedral normals, 2.5D motion vectors), `pt_direct.hlsl` (16-candidate RIS + soft area-light shadow rays), `pt_indirect_diffuse.hlsl` (multi-bounce diffuse GI + RTAO + sky dome), and `pt_indirect_specular.hlsl` (Heitz 2018 GGX VNDF multi-bounce reflections). |
| Denoising & upscaling | `pt_reconstruct_client.cpp` + `src/reconstructor/main.cpp` (`EnhancedSCCT_Reconstruct64.exe`) dispatch **AMD FSR Ray Regeneration 1.2.1 + AMD FSR 4 / 3.1 Upscaler** (AMD FidelityFX SDK 2.4.0) on AMD GPUs and **NVIDIA DLSS Ray Reconstruction + DLSS** (NVIDIA Streamline SDK 2.14.16) on NVIDIA GPUs. |
| Composite | `composite.hlsl` blends reconstructed linear HDR into SCCT's scene colour target with distance fog, depth testing, linear-to-SCCT-HDR transfer (preserving bloom without double-darkening), and full Night/Thermal/EMF vision mode support. |

## Building

1. Regenerate 32-bit path tracing shaders: `tools\pathtracing\compile.bat`
2. Build the 64-bit reconstructor helper: `tools\pathtracing\build_reconstructor.bat` (outputs `bin\Release\EnhancedSCCT_Reconstruct64.exe`)
3. Build `EnhancedSCCT.vcxproj` (`Release | Win32`, outputs `bin\Release\EnhancedSCCT.asi`)
4. Deploy `EnhancedSCCT.asi`, `EnhancedSCCT_Reconstruct64.exe`, AMD FidelityFX x64 DLLs (`amd_fidelityfx_loader_dx12.dll`, `amd_fidelityfx_denoiser_dx12.dll`, `amd_fidelityfx_upscaler_dx12.dll`), and NVIDIA Streamline x64 DLLs (`sl.interposer.dll`, `sl.common.dll`, `sl.dlss.dll`, `sl.dlss_d.dll`, `nvngx_dlss.dll`, `nvngx_dlssd.dll`) into `System\plugins\`.

## Player settings

Open **Settings → Display → Advanced → Path Tracing**, apply, then restart.

| Graphics INI key | Default | Meaning |
| --- | --- | --- |
| `PathTracing` | `0` | Enable the DX12 path tracer at startup |
| `PathTracingBounces` | `2` | Indirect GI and reflection bounces (`1`–`4`) |
| `PathTracingSamples` | `1` | Samples per pixel per frame (`1`–`8`) |
| `PathTracingDenoiser` | `1` | Enable AMD FSR Ray Regeneration / NVIDIA DLSS Ray Reconstruction |
| `PathTracingUpscaler` | `auto` | Reconstruction backend: `auto`, `fsr`, or `dlss` |
| `PathTracingUpscaleQuality` | `quality` | Render scale: `native`, `quality`, `balanced`, `performance`, or `ultra_performance` |
| `PathTracingSharpness` | `0.25` | Post-upscale sharpening strength (`0.0`–`1.0`) |
| `PathTracingExposure` | `1.0` | Exposure multiplier |
| `PathTracingLightScale` | `1.0` | Level light intensity multiplier |
| `PathTracingDebugView` | `0` | `0` final, `1` albedo, `2` normals, `3` direct, `4` indirect GI/reflections, `5` split screen, `6` roughness/specular/metallic, `9` own water's caustics (dark grey: no water above; red: under water but no strongest light; orange: its share 0; magenta: light below the water or out of reach; green: the caustic factor, 0.5 none; blue: the light's share) |
| `PathTracingDisplacement` | `0` | Trace surfaces with a height map as real relief |
| `PathTracingVirtualGeometry` | `0` | With displacement: trace the relief as diced triangles (below) instead of boxes |
| `PathTracingVirtualGeometryPixels` | `2.0` | Screen pixels a diced triangle spans (at most one triangle a texel) |
| `PathTracingVirtualGeometrySmooth` | `0` | PN smoothing of low-detail curved meshes (off by default: it also rounds flat walls with averaged normals) |
| `PathTracingGameLightLists` | `0` | `1`: surfaces lit by the lights the game lit each object with (its per-object lists, read from its raster layers); `0`: the tracer's light grid decides which lights reach a surface |
| `PathTracingVirtualGeometryCorners` | `1` | Outside corners between relief faces cut each other back, so the corner's outline shows the relief |
| `PathTracingVirtualGeometryTriangles` | `8` | Millions of diced triangles held at once (`1`–`24`) |
| `PathTracingVirtualGeometryJoin` | `1` | Where one relief mesh meets another, the seam becomes a joining strip (`vg.hlsl` `Partner`) |
| `PathTracingVirtualGeometrySectionPatches` | `64` | Patches one section (an acceleration structure of its own) holds; fewer, larger sections overlap less |
| `PathTracingVirtualGeometryOwnMarkers` | `1` | The flat markers of diced relief go in an acceleration structure of their own, which only the camera pass's `ReliefPassed` traces; `0` keeps them in the scene's, where every ray steps past them (about 0.4 ms at the lighthouse, balanced). Read once |
| `PathTracingVirtualGeometrySkipCrossing` | `1` | While no relief is traced as boxes, the camera pass skips `ReliefCrossing` |
| `PathTracingVirtualGeometryNoBoxPasses` | `1` | While no relief is traced as boxes, the camera, direct light and caustics passes run in their variant without the boxes' search (`PT_NO_BOX_RELIEF`): the direct pass drops from 256 to 192 registers (about 1 ms at the lighthouse, balanced) |
| `PathTracingVirtualGeometryOutOfViewCoarse` | `0` | `1`: a seen section's patches out of the view's cone (met only by bounces, shadows and reflections) are diced twice as wide. Off: full detail; it gained nothing measurable at the lighthouse |
| `PathTracingVirtualGeometryProbe` | `0` | Test bits for measuring what virtual geometry costs: `1` no `ReliefPassed` ray, `2` no flat markers, `4` no curtains, `8` no seen-section marks. Leave at `0` |
| `PathTracingLoadingHold` | `1` | With path tracing, a level's loading screen stays up at the end of the load, the level paused behind it, while the tracer prepares the level (relief maps, loose materials, the virtual geometry's first batch). A bar and a status line are drawn over the game's page (`coop_loading_ready.cpp`: a picture of the page taken at the load's last frame, put back at each `Present`); then the game asks for its key. In co-op the ready handshake waits for the same work. A quickload without a loading screen (F8) is not held |
| `PathTracingHdr` | `0` | `1`: HDR10 output under path tracing, while the game is in a window or borderless and its display is in Windows' HDR mode (this never changes that setting). See [HDR output](#hdr-output) |
| `PathTracingHdrPeakNits` | `0` | Nits of the brightest highlight. `0`: what the display reports |
| `PathTracingHdrPaperWhite` | `0` | Nits of the game's white. `0`: Windows' SDR content brightness for that display, so the game looks as it does in SDR |
| `PathTracingHdrUiNits` | `0` | Nits of the HUD and menus. `0`: the same as paper white |
| `PathTracingHdrHighlights` | `1.0` | How far the traced scene's bright parts are lifted towards the peak: `0` only what the game's clip cut off, `1` the full curve, up to `2` |
| `PathTracingHdrGamma22` | `0` | `1`: the game's frame decoded with gamma 2.2 (darker shadows); `0`: with the sRGB curve, as Windows shows SDR in HDR mode |
| `PathTracingHdrDebug` | `0` | Test bits: `1` shows red where the HUD or a menu drew and green where a highlight was added; `2` writes `pt_dump_hdr.bmp` (the PQ signal, 8 bit) and logs how much of the image went past paper white, at the 300th traced HDR frame; `4` logs the scene's brightness buckets, a 4×4 grid of output nits and how well the rebuilt final pass matches the game's frame, every 600 traced frames; `8` logs the game's exposure and its scene (before exposure and bloom) at seven places and over a 4×4 grid, every 120 final passes, HDR or not, traced or not |
| `PathTracingLightLevel` | `0` | `1`: the player's light level (the guards' sight, the light meter) comes from the traced lighting. Changes gameplay; read at start. See [Traced light level](#traced-light-level) |
| `PathTracingLightLevelScale` | `0.65` | Scales the traced light level to the game's 0-255 range |
| `PathTracingLightLevelLog` | `0` | Logs the game's light level next to the traced one once a second |
| `PathTracingLightLog` | `0` | Logs the 16 lights nearest the camera (colour, type, radius, position) every 5 seconds |
| `PathTracingDred` | `1` | D3D12's device removed extended data (DRED). When the GPU removes the device, the log gets the reason, the operation each unfinished command list stopped at, and the allocations at a page fault's address. Costs about 0.07 ms a frame (lighthouse start: the game's GPU work 0.1 ms longer, the tracer's unchanged). Read at start-up. Whether on or off, a lost device closes the game with a message instead of a crash |

## Virtual geometry

With `PathTracingVirtualGeometry = 1`, a relief mesh is traced as real triangles instead of the boxes of `relief.hlsli`.

* **Bake** (`pt_vg_bake.cpp`, a worker thread): once the level's relief meshes are built, they are read back from the arenas. Each mesh is welded, its edges are sorted into smooth edges and seams, and it is split into patches by conforming longest-edge bisection until no patch edge spans more than 256 texels of its relief map. The patches are grouped into sections of 64 (Morton order). The result goes to `EnhancedSCCT\VGCache\<map>.vgc` in the game's folder and is reused while the mesh and the bake settings are unchanged (`BakeVersion` in `pt_vg.hpp`). The level's first batch holds the game behind a progress screen (`pt_capture.cpp`); Lighthouse bakes in under a second and loads from the cache in 0.1 s.
* **Dicing** (`vg.hlsl`): each patch becomes a grid of N segments a side, and each edge gets its own factor, so two patches meet without cracks. The points are displaced by the relief map's mip that matches the segment size. Seams hang a curtain down to the relief's floor. Smooth meshes bulge as PN triangles, only where each corner normal is within 30° of its face (a box with averaged normals stays flat).
* **Level of detail** (`pt_backend_scene.cpp`, `VgUpdate`): per placement and section, triangles of `PathTracingVirtualGeometryPixels` pixels, at most one per `ReliefSmooth` texels (the level's value in `EnhancedSCCT_PathTracing.ini`, default 3: the relief maps' grain finer than that is smoothed out with a 3×3 median that keeps edges, when the maps are built in `pt_relief_map.cpp`; 0 keeps the maps as given and dices up to one triangle a texel). Relief under half a pixel deep leaves the placement flat. The primary rays record which sections they hit (`VG_SEEN` in the pick buffer, read back a few frames later): a section seen in the last 30 frames gets full detail; one inside the view cone but not seen (behind walls) gets triangles 4× wider; one out of view 8× wider. A section is diced again once its detail is an octave off, nearest first, at most 64 sections and about 2 M triangles a frame. Edges shared with a section that is not rebuilt keep their factor. A placement is traced as relief once all its sections are built. A placed mesh that moves (the game gives it a new instance each frame: its key holds its transform) keeps its place and its sections, which are in its object space; its seams are not joined to those beside it while it moves, and again once it has stood still for 60 frames. A bias, in octaves, keeps the sections between 12% and 85% of the room. A bias step rebuilds every section, and the next step waits until they are built. The baked meshes take up to 384 MB of GPU memory (Bank: 200 MB) and no 32-bit address space.
* **Tracing**: each section is a BLAS of its own in the TLAS, after the stand-ins. The VG table in the light grid buffer maps a hit back to the mesh's own triangle and its barycentrics (`pt_shared.hlsli` `VgResolve`), so shading is unchanged (the normal map on the original surface).

On Lighthouse (RX 9070 XT, 1706×960 internal) VG settles at 8 pixels a triangle, using 2 M of 8 M triangles. GPU time is 12.6 ms a frame against 14.2 ms with box relief.

Later: cluster-level acceleration structures (DXR CLAS) would let sections be rebuilt without full BLAS builds and share diced clusters between placements.

## HDR output

With `PathTracingHdr = 1` (`pt_hdr_output.cpp`, `hdr_output.hlsl`), the frame is shown in HDR10 (BT.2020, PQ). The game's D3D9 device keeps presenting its 8-bit sRGB frame; at its `Present`, after the HUD, menus and the loading screen's hold have drawn, that frame is mapped to paper white. The game's own final pass (an SM3 shader that `glow_resolution.cpp` hooks) multiplies the scene by its exposure (a 1×1 FP16 texture, about 1.5–2 in dark levels) and adds the bloom before the 8-bit clip. The hook hands both textures over, and the HDR pass rebuilds that sum from the scene colour target as the main view ended (`composite.hlsl` writes it there in its gamma-HDR encoding, which goes past 1). Where the game's frame is at white, what the rebuilt sum held past 1 is added back. Most of a dark scene never reaches the clip, so traced frames are also expanded: linear luminance above 0.35 of paper white is lifted on a curve towards the peak (`k + (1−k)·x·(1 + s·x·(peak/paper − 1))`, hue kept), with `s` = `PathTracingHdrHighlights`. At the Penthouse save (604-nit display, paper white 240) the brightest spot went from 238 to 598 nits with highlights at 100%, and the dark parts stayed as in SDR. Pixels the HUD or a menu drew on keep the game's frame, at the HUD brightness: the back buffer is copied as the page stack starts (`show_hud.cpp`), and what differs from it at `Present` was drawn by them. Each channel then rolls off from the higher of paper white and 60% of the peak towards the peak, so the brightest highlights go to white as the game's clip makes them.

The result is copied into a flip-model swap chain (R10G10B10A2) on the tracer's D3D12 queue, in a child window that covers the game's client area. The child is disabled and transparent to the mouse, so input still goes to the game's window. Vision modes, fades and the original renderer show the game's frame as it is, mapped to paper white; with path tracing off the child window is hidden. At Lighthouse (2560×1440) the pass and the copy cost about 0.4 ms a frame.

Not in exclusive full screen (`DisplayMode = 0`): the child window cannot cover it, and the game's frame shows as before.

The Enhanced tab has an **HDR** page (`enhanced_hdr.cpp`, `P_EnhancedHdr` in `options_PC.mgm`, next to General and Graphics): HDR on/off, peak brightness, scene brightness (paper white), HUD brightness and highlights. These are display settings, global for all levels, and take effect on SAVE. While the page is open the look previews at once, and with HDR ready a box below the rows is drawn at the peak setting with a symbol at 10000 nits: raise the peak until the symbol disappears. A line on the page says why HDR is not shown: path tracing off, exclusive full screen, or the display not in HDR mode.

## Traced light level

With `PathTracingLightLevel = 1` (`pt_light_level.cpp`), the player's light level is taken from the path tracer. The game measures it in the pawn's luminosity update (sample points round robin through `GetPointLuminosity`, averaged into `LuminosityFactor`, 0-255) and hands it out through `GetLuminosity`; both are hooked, for the player's pawn only, and give the traced value instead.

Every third frame the backend copies the box Sam covers on screen out of the tracer's diffuse lighting without the surfaces' colour (direct, which the tracer keeps in the game's units, turned linear, and indirect) and its view depth into a readback buffer. A ring of frames later each pixel is put back in the world: those inside the pawn's collision cylinder are Sam, those in a ring of three collision radii around him, from the floor to his height, are what is around him. The camera mostly sees Sam's back, so a lamp in front of him lights the floor and the walls around him more than what the camera sees of him: the brighter of the two averages counts. It is smoothed over about 0.3 s, a dark toe is taken off, and it is sRGB encoded and scaled (`PathTracingLightLevelScale`). At Lighthouse's start the traced value follows the game's (dark 0 against 0, at the first lamp about 118 against 120); next to a lit wall it reads somewhat brighter.

When Sam is not on screen (out of view, behind a wall, first person) or path tracing is off, the game's own value comes back after a second. The Enhanced tab's Graphics page has it as **TRACED LIGHT LEVEL**: turning it off takes effect on SAVE, turning it on at the next start of the game (the row shows RESTART until then). The measure costs about 0.3 ms of CPU every third frame.

## Reproducing the gameplay check

Run `splintercell3.exe 01_lighthouse -playtimedemo=01_lighthouse.dem` (or replace `01_lighthouse` with `03_Bank`, `04_Penthouse`, or `05_Displace01`) from the installed game's `System` directory. Both `System\plugins\EnhancedSCCT.log` and `System\plugins\EnhancedSCCT_Reconstruct64.log` report device selection, active FSR/DLSS providers, scene statistics, and composite status. Setting `PathTracingDumpFrame = 120` under `[Graphics]` saves the 120th composite to `System\plugins\pt_frame.bmp`.
