# EnhancedSCCT Path Tracing — Handoff & Original-Shader Architecture Plan

This document captures the current state of the DX12 Path Tracing renderer in `EnhancedSCCT`, all open issues from live testing, the technical blueprint for moving to an **Original-Shader Surface + Path-Traced Lighting/Reflections** architecture, and exact build/testing notes for the next agent.

---

## 1. Current Architecture & Hard Constraints

- **32-bit game + 64-bit reconstructor**: `splintercell3.exe` is 32-bit D3D9 running on **D3D9On12** (`Direct3DCreate9On12Ex` fallback). Path tracing runs in DX12 inside `EnhancedSCCT.asi`, sharing 13 DX12 textures + 1 DX12 fence zero-copy with `EnhancedSCCT_Reconstruct64.exe` (`src/reconstructor/main.cpp`).
- **Official denoisers & upscalers ONLY (hard constraint)**:
  - **AMD**: FidelityFX SDK 2.4.0 — **FSR Ray Regeneration 1.2.1** + **AMD FSR 4 / 3.1 Upscaler** (`amd_fidelityfx_loader_dx12.dll`, `amd_fidelityfx_denoiser_dx12.dll`, `amd_fidelityfx_upscaler_dx12.dll`).
  - **NVIDIA**: Streamline SDK 2.14.16 — **DLSS Ray Reconstruction** + **DLSS** (`sl.interposer.dll`, `sl.dlss_d.dll`, `sl.dlss.dll`, `nvngx_dlssd.dll`, `nvngx_dlss.dll`).
  - **Never** add custom denoisers or custom upscalers.
- **32-bit `amdxc32.dll` compiler memory limit**: Keep a **single** alpha-tested `RayQuery` call site per HLSL shader (`pt_primary.hlsl` uses a 2-layer `for` loop; `pt_direct.hlsl` uses a single shadow-ray loop). Duplicating non-opaque `RayQuery` sites in one shader causes `CreateComputePipelineState` to fail with `E_OUTOFMEMORY (0x8007000E)` on 32-bit AMD drivers.
- **Workspace hygiene**: Follow `C:\Users\domin\.gemini\AISLOP.md` — keep scratch scripts, temp captures, and build props out of `d:\git\EnhancedSCCT`.
- **Dual deployment**: Always sync rebuilt files to **both**:
  1. `D:\SteamLibrary\steamapps\common\Splintercell Chaos Theory\System\plugins\`
  2. `d:\git\EnhancedSCCT\build\game-validation\System\plugins\`
  (and keep `Enhanced\Data\Magma\DataPC\options_PC.mgm` and `Enhanced\Data\System\Localization\Enhanced.*` synced if UI changes).

### Key Source Files
| Area | Files |
| :--- | :--- |
| Capture & D3D9 hooks | `src/features/pathtracing/pt_capture.cpp`, `pt_material.cpp`, `pt_material.hpp`, `pt_lights.cpp` |
| Material picker & live hotkeys | `src/features/pathtracing/pt_material_overrides.hpp`, `pt_material_overrides.cpp` |
| DX12 backend & TLAS/BLAS | `src/features/pathtracing/pt_backend.cpp`, `pt_backend_scene.cpp`, `pt_backend_render.cpp`, `pt_backend_internal.hpp`, `pt_material_textures.cpp`, `pt_scene.hpp` |
| 32-bit ↔ 64-bit bridge | `src/features/pathtracing/pt_reconstruct_client.cpp`, `pt_reconstruct_ipc.hpp`, `src/reconstructor/main.cpp` |
| HLSL shaders | `tools/pathtracing/{common.hlsli,pt_shared.hlsli,pt_bounce.hlsli,gather.hlsl,pt_primary.hlsl,pt_direct.hlsl,pt_indirect_diffuse.hlsl,pt_indirect_specular.hlsl,composite.hlsl,reconstruct_compose.hlsl}` |
| Retail SM3 disassembly (ground truth) | `build/validation-dxr/{retail-ps3.asm,retail-vs3.asm,sm3.asm,basic.asm,light.asm,prepared.asm}` |

### Build Commands
1. **32-bit PT shaders** (`pt_shaders.h`): `cmd /c "d:\git\EnhancedSCCT\tools\pathtracing\compile.bat"`
2. **64-bit reconstructor** (`bin\Release\EnhancedSCCT_Reconstruct64.exe`): `cmd /c "d:\git\EnhancedSCCT\tools\pathtracing\build_reconstructor.bat"`
3. **32-bit ASI** (`bin\Release\EnhancedSCCT.asi`):
   ```powershell
   & "C:\Program Files\Microsoft Visual Studio\2022\Community\MSBuild\Current\Bin\MSBuild.exe" `
     "d:\git\EnhancedSCCT\EnhancedSCCT.vcxproj" /p:Configuration=Release /p:Platform=Win32 `
     /p:ForceImportAfterCppTargets="C:\Users\domin\.gemini\antigravity\brain\a1a86230-f9b6-426e-a0b0-c6be734369eb\scratch\z7.props" /m /v:minimal
   ```
   *(Passing `z7.props` avoids MSBuild PDB server `C1902` / `LNK1101` errors.)*

### Current In-Game Hotkeys (Verified Unbound in SCCT, QWERTZ & QWERTY Safe)
- `F6` — Live toggle **Path Tracing ↔ Original SCCT**
- `F10` — **Split-Screen** comparison (Original left | PT right)
- `F11` — **Diagnostic dump**: `plugins\pt_dump_orig.bmp`, `pt_dump_albedo.bmp`, `pt_dump_pt.bmp`
- `End` — **Glass and water: the game's or traced**, the other way than `PathTracingNativeWaterGlass` sets it (Full PT mode; Hybrid always draws the game's)
- `Pause` — **Ambient / baked light on/off** (off by default): leaves out the game's ambient term (lightmaps, vertex colour, zone ambient), to see the traced lights and bounces alone
- `F7` / `Insert` — **Material Picker** (`I`/`K`/`J`/`L` or `Numpad 8/2/4/6` edit, `U`/`Num5` lock, `H`/`Num+` save to `plugins\pt_materials.ini`, `Delete`/`Num0` reset)

---

## 2. Open Issues Observed in Live Testing

These are the exact problems reported by the user across `01_lighthouse`, `02_CargoShip`, `03_Bank`, and `06_Seoul`:

1. **Surface textures, UV sampling & material response mismatch original SCCT**:
   - Example: **Dumpster** texture sampling does not match the original at all (wrong UV matrix / wrong stream / wrong multi-texture blend or shader state).
   - **Stone, grass, and small puddles** (e.g. Bank courtyard) have wrong specular/roughness response compared to native SCCT, even after aligning the Blinn-Phong→GGX conversion.
   - **User's core requirement**: *"I don't want to change the overall look of surfaces. Use the original shader per surface and update the params we need for lighting and reflection."*
2. **Projector / Light-Cone Cookie Textures Ignored**:
   - SCCT's spotlights and projector lights (`b4..b6`, samplers `s5`, `s6`, `s7` in `retail-ps3.asm`, plus Unreal `Projector` actors / `ELight` projection textures) project detailed gobo/cone textures (window blinds, grates, dappled lantern light, sharp pools on wooden floors in Seoul and stone walkways in Bank).
   - Currently `pt_direct.hlsl` only evaluates a smooth radial cone (`smoothstep(cosOuter, cosInner, ...)`), completely losing all projected light textures, AND additive light-cone volumetric cards drawn in `DrawOpaque` are overwritten when Full PT composites over the opaque target.
3. **Water & Glass Still Broken in Multiple Places**:
   - **Bank pond water** neither reflects nor refracts properly.
   - **Beach water** (`01_lighthouse`) previously showed flat blue slabs where foreground terrain or water blends were missed (terrain texgen fix was added but not yet visually confirmed).
   - **Dome roof glass & tinted windows**: thin-shell refraction fix & opacity blend were added, but replacing SCCT's own glass/water shaders with our synthetic ray shader loses vertex alpha, animated ripple normal blending, dirt/frost overlays, and shoreline foam/fade.
4. **Decals (water puddles, dirt, grime, posters)**:
   - Alpha-blended decals (`SRCALPHA/INVSRCALPHA`) were recently routed into stochastic `Blend::Decal` tracing (slightly grainy, not yet visually verified); multiplicative (`DESTCOLOR/ZERO`) darkening decals (grime, scorch marks, shadows) are still dropped.
5. **Swinging Lamp Lights**:
   - In SCCT, physics moves the hanging lamp mesh (`EGameplayObjectLight` / rigid prop) when struck by a thrown object, while the Unreal `ELight` actor itself often stays fixed (or updates separately).
   - A recent heuristic in `pt_backend_scene.cpp` (`AttachLightsToMovers`) binds lights to nearby emissive meshes above them (tightened after an earlier pass accidentally attached a light to Sam's equipment!). A proper solution should inspect the actual Unreal actor attachment (`Actor.Base` / `EGameplayObjectLight` light reference via `ue::FindProperty`) instead of relying purely on proximity heuristics.

---

## 3. Target Architecture: Original-Shader G-Buffer + Path-Traced Lighting & Reflections

Instead of trying to re-implement every SCCT surface shader, UV generator, detail map, vertex color blend, decal, water plane, and glass material inside `pt_primary.hlsl`, **let SCCT's own D3D9 shaders render the exact primary surface attributes**, and let **DX12 Path Tracing supply the lighting, shadows, GI, and reflections**.

### 3.1 Verified Retail SM3 Shader Map (`build/validation-dxr/retail-ps3.asm`)

Inspection of all 25 retail `ps_3_0` shaders in `retail-ps3.asm` shows that SCCT's world rendering is concentrated in just **5 shaders**:

| Shader VA | Role | Instruction Slots | Samplers | Boolean Flags |
| :--- | :--- | :--- | :--- | :--- |
| `0x1112a950` | **Main SM3 world uber-shader** | 265 | `s0` Base, `s1` Normal, `s2` SpecMask, `s3` LightAttenCube, `s4` Falloff1D, `s5..s7` Spot Projectors, `s8` RainNormal, `s10` HeightMap, `s11` HDRMask | `b0..b3` omni lights 0–3, `b4..b6` projected/shadowed spots 0–2, `b7` spec-mask pass, `b8..b11` per-light spec, `b12` specular enable, `b13` fog, `b14` Fresnel, `b15` parallax |
| `0x1112d628` | **SM3 secondary/lightmap uber-shader** | 199 | Same + `s12` | Same `b0..b15` layout |
| `0x1112df80` | **SM3 emissive/self-illum uber-shader** | 260 | Same + `s9` | Same `b0..b15` layout (adds `r1 * c1.z` before fog) |
| `0x1112d158` | **Normal-mapped environment cubemap pass** | 57 | `s0` Normal, `s2` SpecMask, `s3` EnvCube, `s4` | `b0` parallax, `b1` mask channel (`s2.w` vs `s2.z`), `b2` Fresnel, `b3` fog |
| `0x1112d438` | **Smooth environment cubemap pass** | 40 | `s2` SpecMask, `s3` EnvCube | `b1` mask channel, `b2` Fresnel, `b3` fog |

The remaining 20 shaders in `retail-ps3.asm` are small 1–50 instruction utilities (bloom, DOF, blur, glass/water, HUD/sensor).

### 3.2 How the Unlit Surface + Reflection-Mask Capture Works

1. **Exact Original Unlit Albedo & Emissive Pass (D3D9 offscreen RT)**:
   - Allocate a full-resolution D3D9 offscreen render target `g_unlitAlbedoRT` (`A16B16G16R16F` or `A8R8G8B8`, matching the main viewport + sharing the game's depth-stencil surface).
   - During `DrawOpaque`, for every base pass draw (non-additive):
     - Let SCCT draw normally (or redirect the base pass into `g_unlitAlbedoRT`), **OR** issue a second draw into `g_unlitAlbedoRT` with:
       - Pixel shader booleans `b0..b6 = FALSE` (all direct lights off), `b12 = FALSE` (specular off), `b13 = FALSE` (fog off), keeping `b15` (parallax) intact!
       - Vertex shader base/ambient light constants overridden to pure white `(1, 1, 1, 1)` (in `retail-vs3.asm`, ambient/vertex-light color feeds `o8` -> `v9` via `c20` / `c22.y`; verify exact VS constant registers per VS variant in `retail-vs3.asm` and `sm3.asm`).
     - Result in `g_unlitAlbedoRT`:
       - `.rgb` = **100% pixel-exact original surface albedo** (exact UV transforms, texgen, parallax offset, detail textures, vertex colors, alpha-blended & multiplicative decals!).
       - `.a` = **exact HDR emissive mask** (`oC0.w` from `s11.z * c3.x + c3.y`).
   - **Important**: Because SCCT's decals (both `SRCALPHA/INVSRCALPHA` and multiplicative `DESTCOLOR/ZERO`) draw right on top of `g_unlitAlbedoRT` using SCCT's own D3D9 blend states and depth buffer, **every single decal works automatically with zero grain and zero z-fighting**.
2. **Exact Per-Pixel Reflection / Specular Mask Pass (`g_specMaskRT`)**:
   - When SCCT runs its environment cubemap pass (`0x1112d158` / `0x1112d438`, or `DrawBasicSM3` with `s2` bound):
     - Capture the exact per-pixel reflection weight (`r0.w * v8`) into `g_specMaskRT` (e.g., substituting a solid-white cubemap on `s3` during the capture draw!).
     - Suppress the old baked cubemap draw on the final scene target so RT reflections cleanly replace it without double-brightening.
   - This gives **exact per-pixel authored reflectivity** for wet stone, puddles, dumpsters, chrome, and marble—no guesswork!
3. **Additive Effects & Volumetric Light Cones (`g_additiveFxRT`)**:
   - In `DrawOpaque`, draws whose first/only pass is additive (`SRCBLEND=ONE, DESTBLEND=ONE` without a prior base pass: volumetric light cones, lamp halos, glow cards) are currently skipped from TLAS capture and then overwritten when Full PT composites over `SceneColor`.
   - Redirect/copy these additive-only effect draws into `g_additiveFxRT` (cleared to black each frame, depth-tested against SCCT's depth buffer) and add `g_additiveFxRT` back in `composite.hlsl`!
4. **Feeding Original Surface Data into Path Tracing & Reconstruction**:
   - Unwrap `g_unlitAlbedoRT` (and `g_specMaskRT`, `g_additiveFxRT`) via `IDirect3DDevice9On12::UnwrapUnderlyingResource`.
   - In `pt_primary.hlsl` (or a screen-space resolve / `reconstruct_compose.hlsl`):
     - Keep `pt_primary.hlsl` tracing primary rays for exact world position, geometric/shading normal, linear depth, motion vectors, and ray-hit validation (so ray origins, shadows, GI, reflections, and FSR-RR / DLSS-RR G-buffers stay 100% geometrically aligned).
     - Replace `diffuseAlbedo` (and optionally `specularAlbedo` / `emissive`) on primary hits with the linear-decoded sample from `g_unlitAlbedoRT` (using the unjittered/jittered screen coordinate matched to the raster depth), so the final remodulated image is:
       $$\text{Final} = \text{UnlitOriginalAlbedo} \times (\text{DirectDiff}_{PT} + \text{IndirectDiff}_{PT}) + \text{SpecAlbedo} \times (\text{DirectSpec}_{PT} + \text{IndirectSpec}_{PT}) + \text{Emissive} + \text{AdditiveFX}$$
     - Secondary GI and reflection bounces continue using `pt_bounce.hlsli` (fast, approximate textures in the bindless table are completely fine for offscreen bounce light).
5. **Projector / Light-Cone Cookie Textures**:
   - Capture the projector cookie texture (`s5`/`s6`/`s7` in `DrawBasicSM3`, or read the `Projector` / `ELight` projection texture property via `ue::FindProperty` in `pt_lights.cpp`) and its world-to-projector projection matrix.
   - Store a `uint32_t projectorTexture` slot + `float4x4 worldToProjector` (or light right/up/tanFov) in `LightRecord` (or a compact side buffer indexed by `light.projectorIndex`) and sample it in `pt_direct.hlsl` to multiply the spotlight radiance!
6. **Water & Glass (`SCX_water_material`, `SCX_glass_material`, `SCX_reflection_material`)**:
   - Instead of replacing SCCT's water/glass shaders with a synthetic 2-layer primary ray shader:
     - Let SCCT's native `DrawWater` / `DrawGlass` render in `DrawTranslucent` **after** Full PT composites the opaque world (so native refraction automatically reads the **path-traced** `SceneColor` behind the water/glass, preserving beach shoreline fade, pond ripples, foam, tinted glass, and dome windows!).
     - Feed our path-traced reflection buffer into water/glass (either by binding a screen-space RT reflection buffer or letting `pt_indirect_specular.hlsl` trace mirror reflections on water/glass pixels and compositing them cleanly over the native water/glass refraction while suppressing only SCCT's baked cubemap contribution).
7. **Swinging Lamp Lights (Actor-Driven)**:
   - Inspect `Echelon.ELight` and `EchelonGameObject.EGameplayObjectLight` properties via `ue::FindProperty` (check `Actor.Base`, `AttachTag`, `Light` / `ObjectLights` array on `EGameplayObjectLight`, and `Location`/`Rotation` of the parent swinging fixture actor) so `pt_lights.cpp` reads the exact live world transform of the swinging lamp directly from Unreal's actor hierarchy instead of heuristic mesh matching.

---

## 4. Automated Testing & Timedemo Notes

### Why the Harness Got Stuck in the Menu Recently
- Earlier in this session, `run_game_test.ps1` successfully launched `splintercell3.exe 03_Bank -playtimedemo=bank_validation.dem` and `01_lighthouse -playtimedemo=01_lighthouse.dem`.
- On the most recent runs, `splintercell3.exe` loaded `menu.scl` and stayed in the main menu (no `LevelLoadSetRes` into the map), likely because `C:\ProgramData\Ubisoft\Tom Clancy's Splinter Cell Chaos Theory\Profiles\DEFAULT\DEFAULT.enp` or `SplinterCell3.ini` state changed after the user's manual play session (e.g., profile selection screen or `SkipIntro` interaction).
- **User tip on `01_lighthouse.dem`**:
  - The built-in timedemo (`SplinterCell3.exe 01_lighthouse -playtimedemo=01_lighthouse.dem`) **does** load straight into `01_lighthouse` without user input, **but** in `EnhancedSCCT` it runs too fast and desyncs because framerate is uncapped (`FPSLimit = -1` / 240 Hz).
  - **Action for next agent**: Test setting `FPSLimit = 60` (or `FPSLimit = 30` with `UseVSync = 0`) in `EnhancedSCCT.ini` during timedemo runs to see if `01_lighthouse.dem` stays in sync, AND inspect why `run_game_test.ps1` stayed on `menu.scl` (check if passing `01_lighthouse` without Steam running vs with Steam, or check `SkipIntro` / `Profile` auto-login in `src/features/`).
- **Hidden Desktop Caveat**:
  - Commands run by the agent execute on a sandboxed hidden desktop (`exebox-...`). Any `splintercell3.exe` launched from the agent terminal works for headless `PathTracingDumpFrame` BMP captures, **but the user cannot see its window** (only WASAPI audio). Always let the user launch the game from Steam/Explorer for interactive testing, and **never** kill an already-running user `splintercell3.exe` process.
- **Recommended Diagnostic Hotkey**:
  - Add a hotkey (e.g. `F11`, verified unbound in SCCT) that saves a matched pair of frames to `System\plugins\`:
    1. `pt_dump_orig.bmp` (native SCCT frame)
    2. `pt_dump_albedo.bmp` (captured unlit original-shader albedo RT)
    3. `pt_dump_pt.bmp` (final path-traced frame)
  - This lets the user capture exact before/after/G-buffer pairs at any problem spot in 1 keypress.

---

## 5. Progress Log

### 2026-12-06 — Raster albedo (step 3/4 for albedo) + F11 dump + harness findings
- **Implemented `g_unlitAlbedoRT`** as `pt::Albedo` (`src/features/pathtracing/pt_albedo.{hpp,cpp}`), ini `[Graphics] PathTracingRasterAlbedo = 1`:
  - Every lit opaque-pass draw of the main view (Normal + Night vision) whose pixel shader is one of the 3 world uber-shaders is re-issued (`DrawPrimitive`/`DrawIndexedPrimitive` hook in `pt_capture.cpp`) into an offscreen RT matching the scene colour surface (`dev::SceneColor`, not RT0 at `BeginMain`, which is still the back buffer).
  - Shader identification is structural (sampler set s0,s1,s2,s3-cube,s4,s8,s11 + ≥120 instructions): `s12` → constant-ambient (`0x1112d628`), `s9` → lightmapped (`0x1112df80`), neither → vertex-ambient (`0x1112a950`).
  - Unlit state: PS `b0..b14 = FALSE` (keeps `b15` parallax); skips `b7` (spec-mask) draws. Ambient forced to white: vertex-ambient → VS `c123.xyz = 1, c125.xyz = 0` when the VS reads `dcl_color` (else `c125.xyz = 1`); constant-ambient → PS `c15.xyz = 1`; lightmapped → PS `c15.xyz = 1`, black 1×1 texture on `s9`, PS `c1.z = 0`. Opaque non-alpha-tested draws force `c3.xy = (0,1)` so alpha = coverage; alpha-tested draws keep `c3` (alpha passes the test → non-zero); SRCALPHA/INVSRCALPHA and DESTCOLOR/ZERO decals write RGB only. Redraw uses `ZWRITE off`, `LESS → LESSEQUAL`, stencil write mask 0; all state restored.
  - `D3DCREATE_PUREDEVICE` is stripped in `pt_device.cpp` so `Get*ShaderConstant*` work.
  - Backend: heap slot 17 = `S_RasterAlbedo` SRV (`TextureBase` moved to 18), PT root signature param 10 = `DescriptorTable(SRV(t0, space=4))`, `lightGridSide` bit 17 = `FLAG_RASTER_ALBEDO` (bit 16 `FLAG_HYBRID`; `pt_indirect_diffuse.hlsl` now masks the bit instead of `>> 16 != 0`).
  - `pt_primary.hlsl`: on first-layer hits (not behind water/glass) `albedo` = sRGB-decoded raster sample at `(pixel + 0.5 - jitter) / renderSize` when its alpha > 1/255. Specular, roughness, emissive still come from the traced material.
  - Verified in `01_lighthouse` and `02_CargoShip`: `pt_frame_albedo.bmp` shows the game's exact surfaces (parallax smear, decals, characters); DebugView 1 matches it on opaque surfaces; overall PT brightness unchanged (mean within 1%). ~52k redraws / 600 frames in lighthouse.
- **Dumps**: `PathTracingDumpFrame = N` now writes `pt_frame.bmp` (PT), `pt_frame_orig.bmp` (game's own opaque image right before PT replaces it) and `pt_frame_albedo.bmp`. **F11** writes the same set as `pt_dump_pt.bmp` / `pt_dump_orig.bmp` / `pt_dump_albedo.bmp` (toast confirms; not verifiable from the hidden desktop — needs an interactive check).
- **Harness**: `01_lighthouse -playtimedemo=01_lighthouse.dem` with `FPSLimit = 60` loads and plays deterministically (identical frames run-to-run). `01_lighthouse` and `02_CargoShip` also load from the command line *without* a demo. **`03_Bank` does not load from the command line at all** (with or without `bank_validation.dem`) — stays in the menu; cause not found yet.
- **Pre-existing, not caused by this change** (A/B with raster albedo off is identical): the Full-PT night-vision frame at demo frame 650 is black; distant crane/antenna geometry in `02_CargoShip` renders as flat bright silhouettes.
- **Open questions for the albedo pass**: whether SCCT vertex colours are baked light (currently kept in albedo); performance cost of the doubled opaque draws (RT switch per draw) is unmeasured.

### 2026-12-06 (later) — Raster layers, native water/glass, cookies, lamp attachment
- **`pt::Albedo` became `pt::Raster`** (`pt_raster.{hpp,cpp}`), four layers redrawn from the main view's opaque pass, all sharing the scene depth buffer:
  - `albedo` (as before). A multi-pass object (same mesh, range and transform: `Draw::geometryKey`) contributes its base, overlay or first additive light pass only.
  - `reflection`: the environment cubemap passes (`0x1112d158` normal-mapped, `0x1112d438` smooth; recognised structurally: cube on s3, s2+s3, samplers ⊆ {s0,s2,s3,s4}, < 120 instructions) redrawn additively with a white 1×1 cube on s3 and `b2` (Fresnel) / `b3` (fog) off: per-pixel reflection strength and tint. `pt_primary.hlsl` uses it as `envReflectivity` on raster hits and raises F0 to it.
  - `unlit`: opaque, depth-writing draws of non-world shaders (ps_1_1 `tex t0; mul r0,t0,c0` / `mov r0,c0`: lamp glass, signs). Composite shows them as the game drew them where no world pass covered them later (albedo alpha 0). Restores the Bank lanterns.
  - `effects`: additive / alpha-blended non-world draws among the opaque draws. **None exist** in lighthouse, cargo ship or Bank: light cones and halos are drawn in the translucent pass, after the composite, so the game draws them itself over the PT image. The layer is kept (empty, not bound when nothing was drawn).
  - Backend: slots 17–20 (`S_RasterAlbedo..S_RasterUnlit`, `TextureBase` = 21), `FLAG_RASTER_REFLECTION` (bit 18), composite flags `0x200` effects / `0x400` unlit.
- **Native water/glass** (`[Graphics] PathTracingNativeWaterGlass = 1`, `FLAG_GAME_TRANSLUCENCY` bit 19): the game's own translucent pass is no longer suppressed; it draws water, glass and reflective materials with its own refraction, ripples and tint over the traced image. Primary rays then skip translucent instances (`traceMask` 0x01 instead of 0x05).
- **Final dump**: `pt_frame_final.bmp` / `pt_dump_final.bmp` is the main view after the game's translucent pass (`pt_frame.bmp` is written before it). The harness can kill the game before the final dump is written; it is slower than the others.
- **Projected spot textures ("cookies")**: the lit world shader's projected spots `b4..b6` sample `s5..s7` with `texldp`; the VS builds the coordinates from `c103..c117`, five registers per spot (position, u, v, distance, w), in object space. `CaptureCookies` (`pt_capture.cpp`) reads them after each world draw, moves them to world space with the inverse of `LocalToWorld`, skips render-target textures, and adds one `SpotCookie` per light and frame (`Capture::AddCookie`). The backend matches a cookie to a light by where the game has the light (< 2 units), uploads the texture, and writes `cookieTexture/cookieSrgb/cookieU/V/W` into `LightRecord` (now 144 bytes). `SpotFactor` (`pt_shared.hlsli`) replaces the smoothstep cone with the projected texture in `pt_direct.hlsl` and `pt_bounce.hlsli` — the texture is the cone, as in the game. Bank: 12 cookies, all 12 matched (window-frame patterns on the courtyard floor); lighthouse: 5/5.
- **Lamp attachment from the actor hierarchy**: lights are based on their lamp (`Actor.Base` = `EGameplayObjectLight` / `ELantern`, light at `Base.Location + RelativeLocation`). The game never moves the Light actor itself. `FollowBase` (`pt_lights.cpp`) binds each light to its Base's frame (position and direction) while the light's own Location is unchanged and moves it with the Base's Location/Rotation from then on (`Light::followsActor`, `Light::toPlaced` so cookie projections follow). Lights more than 512 units from their Base are left alone (one in lighthouse). The mesh-matching heuristic (`AttachLightsToMovers`) now only handles lights without such a Base. Observed: the two lighthouse beacon lamps rotate continuously (yaw), so their four lights now turn with the beacon in PT (they stood still before).
- **Bank loads from the command line** in windowed mode (`DisplayMode = 2`). Fullscreen on the hidden test desktop loses focus and loops on device resets; `bank_validation.dem` never loads the level. Runs without a demo are not deterministic (camera drift), so compare orig/final from the same run.
- **Bank statue**: its base albedo is black and its look is the baked cubemap (reflection strength ~0.74). In PT it reflects the dark night scene and stays dark; inherent to replacing the cube with traced reflections.
- **Performance** (lighthouse demo, 2560×1440, frames 200–1400, FPS uncapped, two runs each): raster layers on 26.2 / 26.6 ms, off 25.9 / 25.7 ms → the redraws cost ~0.3–0.8 ms per frame (1–3 %).
- **Vertex colour**: the vertex-ambient shaders use `v2 * c123 + c125` (c123 = 0.29 in Bank, 0.5 in lighthouse). ~27 % (Bank) / ~4 % (lighthouse) of vertex-ambient redraws have colour input. Removing it changed no pixel of the lighthouse frame-60 albedo, and no visible Bank surface showed a lighting-like pattern, so it stays in the albedo. Still unproven either way; revisit if a surface looks double-shadowed. *Superseded (night entry): the shader adds the lights to this term, so it now stays out of the albedo.*

### 2026-12-06 (evening) — Game-exact normals and specular, raster coverage fix
- **Raster coverage was broken until now.** `rasterHit` reads the albedo layer's alpha, and the world base passes left it at 0 (the game blends them, so the target kept the cleared alpha). The trace therefore used its own materials almost everywhere (only the lighthouse top and a pole were raster hits), and `RasterAlbedo = 1` changed little. `RedrawAlbedo` now turns blending off for every non-overlay pass. Verified with a debug visualisation of the alpha: 1 on all world surfaces, 0 on the sky.
- **Two new layers, `normal` and `specular`** (slots 21–22, `TextureBase` = 23, `PT_RS` space4 has 6 descriptors, `FLAG_RASTER_SURFACE` bit 20). After each world albedo redraw, `RedrawSurface` draws the same mesh again with `raster_surface.hlsl` (ps_3_0, compiled with fxc by `compile.bat` into `pt_raster_shaders.h`) and the game's own vertex shader:
  - Same inputs as the retail world PS: parallax (b15, s10), normal map s1 at the offset UV, specular mask `sat(s2.z * c2.x + c2.y)`, exponent `s1.a * c2.z + c2.w`, b12 off → no specular.
  - World-space normal without touching the VS: the three projected spot slots (VS b4..b6, c103/c108/c113) are set far out along the rows of the inverse `LocalToWorld`, so their tangent-space light vectors (o3, o5, o7) are the world axes seen from the tangent frame; the PS dots the normal map with them. VS b0..b3 are forced off (the skinned VS reuses o5/o6 for SH lights).
  - RT0 = normal (rgb) + glow alpha (for the alpha test), RT1 = mask, exponent, coverage.
- `pt_primary.hlsl`: on raster hits the shading normal and the specular mask/exponent come from these layers (`ScctSpecular` takes them as before); the `F0 = max(F0, rasterRefl)` raise is gone.
- Verified (lighthouse demo): normals view differs from the trace-material run on 44 % of pixels (game normal maps, parallax); roughness view shows sand and rocks rougher, as the game's masks say; final frame 400: rock, boat and sand now look like the native textures instead of the noisy traced materials. Remaining difference to native is light level (native ambient/fill is brighter, the character and the boat hull are darker in PT). That is a lighting issue, not materials.
- Known: `pt_frame_normal.bmp` / `pt_frame_specular.bmp` are not written although the layers resolve (the other dumps are); not investigated.

### 2026-12-06 (night) — Direct light matches the game's shaders
Measured on the lighthouse demo frame 400 with `PathTracingParity = 1` (direct light only, traced shadows) against the native frame. Mean absolute difference per pixel (0–255): 4.86 at the start, 1.30 now with the native environment-cubemap pass left out of the comparison (1.83 with it). Overall brightness is 9.4 vs 9.3. The big cliff rock is within 0.1, and the object drawn twice is exact.
- **Per-object light lists** (`RecordReceiverLights`): SCCT lights each object with its own lights and scales their colours per draw. The raster `receiver` layer holds an object id per pixel. Each object's entries (light index plus the pass's PS colour, specular and VS ramp-plane constants) go after the light grid (`RECEIVER_BASE`). `pt_direct.hlsl` uses that list on game surfaces and falls back to the grid elsewhere. Each base pass replaces the object's earlier entries, and repeated identical light passes are recorded once (some objects are drawn twice).
- **Light model**: N·L and the specular use the light cube's vector L′ (component along the vertex normal halved). Spot lights are not cut at the vertex-normal plane; the game doesn't cut them there. Omni lights end where the cube alpha does.
- **Omni falloff layer** (`raster_falloff.hlsl`): the VS range term `1/x − 0.25/x²` of omnis b0..b3 is interpolated across each triangle the way the game's rasterizer does it, rather than evaluated per pixel. An entry's `ramp.x` is 1 + its channel in that layer.
- **Characters**: the skinned shader's b0..b3 are its four blended vertex lights, not omni lights. The ambient layer keeps b0/b1 on, so it holds c15 plus that blended diffuse, unshadowed as in the game. `RedrawCharacterSpecular` captures their specular (b2) into the `gameSpecular` layer, already multiplied by the mask. Spots stay in the lists and get traced shadows.
- **Normals**: the normal layer stores the normal map texel at its own length (the game doesn't normalise it), plus the interpolated vertex normal (`vertexNormal` layer, RT2), which is the frame the light vectors are halved in.
- **Vertex colour** is part of the ambient term (`v2 * c123 + c125`). The albedo redraw now leaves it out (scale 0, bias 1); it used to multiply the lights too.
- **What is still different, and why**:
  - The environment cubemap pass (`0x1112d158/0x1112d438`) adds about 10 % on wet rocks (a bluish sheen). The tracer reflects the actual scene with that pass's strength instead of the fixed cubemap. This is intended.
  - The tracer shadows omni lights; the game's base pass never does. This makes rock 27 about −0.8. Intended.
  - Sam is −0.2 to −0.7 (values around 2–4). The spot term on characters with b1 (ramp, c16..c18) is not modelled; none were active in this frame.
- Layers are now 11 SRVs in space4 (`ScreenCount`/`TextureBase` = 28): `rasterReceiver` t7, `rasterVertexNormal` t8, `rasterOmniFalloff` t9, `rasterGameSpecular` t10. The falloff layer is bound with the receivers; the game-specular layer is bound with the ambient layer.
- `bank_validation.dem` hangs while loading; use the lighthouse demo.

### 2026-12-06 (late night) — Timing, and the dynamic geometry stall
- **Bounce light** carries only direct light and glowing surfaces (`pt_indirect_diffuse.hlsl`). The game's ambient term already stands for all indirect light, and the direct pass adds it, so bouncing it again counted it twice. Reflections still add `albedo * ambient` at their hit points so reflected surfaces look as the game draws them.
- **`PathTracingTiming = 1`** (`pt_backend_timing.cpp`, `pt_timing.hpp`) logs every 300 frames: the frame time; GPU timestamps for scene build, water, primary, direct, caustics (own water's caustics and reflected light), indirect diffuse, indirect specular, fog, reconstruct (the handoff gap between the trace and composite submissions; the helper times its own steps, denoise, compose, upscale and finalize, and hands them back in the shared block) and composite; and CPU spans for raster redraws, capture, dynamic gathers (unwrap/copy), cookies, render, slot wait, scene, the reconstruct handoff and the glass laid over the sky zone. A frame is one the tracer traced, counted once (the sky pass used to count as a second frame, doubling the frame rate wherever the sky zone was drawn). Off, it creates nothing. **`PathTracingTiming = 2`** also shows them on screen, averaged over half a second, in a panel of the material picker's overlay (`pt_material_overrides.cpp` DrawOverlay), with a bar per line for its share of the GPU total or the frame.
- **Lighthouse, RX 9070 XT, 2560x1440 (FSR quality)**: 45 fps before, 90 fps after. The GPU passes take about 7.5 ms, of which FSR Ray Regeneration + FSR 4 take about 4.3 ms. The time went into copying dynamic vertex and index buffers, which D3D9On12 refuses to unwrap (about 50 copies a frame):
  - Each copy created its own committed upload resource (0.28 ms each). They now share one upload ring per frame slot (`UploadSpace`).
  - The read-only `Lock` of a `D3DUSAGE_DYNAMIC` buffer waited for the GPU (0.4 ms each). It now passes `D3DLOCK_NOOVERWRITE`, because the game has already written what the draw reads.
  - A dynamic buffer is copied only for the range the draw reads. The gather's offsets wrap round to the copy's start (`BufferData::base`). Managed buffers are copied whole, once per frame slot, and shared by every draw that uses them.
  - The image is unchanged (mean difference 0.15 against the previous capture, which is denoiser noise). Lighthouse is now GPU-bound: the CPU waits about 5 ms for the frame slot.

### 2026-12-06 (after midnight) — The level survey, and what the camera may hit
- **The survey** (`pt_capture.cpp` `Survey`): the engine draws only what the camera can see, by zone portals and the view frustum, so geometry off screen or behind a wall cast no shadow and showed in no bounce. Once a level has settled (30 frames; loading a save loads the level again) the main view's `RenderLevel` runs a second time first, the way the engine's precache render does: viewport `+0x198` (precaching) = 1 puts no frustum in the zone volumes, scene node `+0x228` (ViewZone) = 0 walks every zone with no portals and no backface skip. Its draws go through the engine under an empty scissor rect (the engine applies its state inside its draw call), are captured as `DrawPacket::surveyed` and are never composited on their own. Kokubo Sosho: 3559 draws (all its plants among them), about 60 ms, once. Lighthouse: 687 draws, 13 ms.
  - The survey skips dynamic and skinned geometry, translucent draws and nested views (the sky zone).
  - Hidden actors stay out, as in the precache render. Actors in zones the gather does not reach with ViewZone 0 could be missing (the research flagged `0x10afc9f0`); the counts so far show no gap.
- **Camera rays only hit what the game drew this frame.** Remembered geometry the game did not draw (culled, hidden from the camera like a beam over Sam, surveyed) gets instance masks `0x08` (opaque) / `0x10` (translucent) instead of `0x01` / `0x04`. Primary rays trace `0x05`, bounces `0x09`, reflections `0x1D`, shadows `0x02` as before.
- **Eviction** (`EvictGoneInstances`): a frame carrying the survey drops whatever neither it nor the view had. Otherwise the moved-mesh rule fires only for a placement not remembered before (it used to drop every identical mesh near a drawn one: rows of plants or barrels), and the in-view-but-not-drawn rule spares surveyed geometry except glowing meshes (a shot-out light still goes within 2 frames). Destroyed props can linger in shadows and bounces until the level is loaded again.
- **Ambient off by default, on `Pause`** (Home opens a menu). Night vision keeps the ambient: it amplifies what light there is. With the ambient off an interior zone's sky (its ambient, `pt_lights.cpp`) is zero too; it leaked through glass with nothing behind it and reflections into nothing.
- `UObjectName` checked readability once per character with `VirtualQuery`: names are now cached by FName index, which made material capture about three times faster for every draw.
- Open: the leaf shadows the game's shadow-mapped spot throws on the wall in Kokubo Sosho are still missing in the trace, though the plants are now in the scene.

### 2026-12-11 — The denoiser gets the direct light in the game's units
- **Symptom** (03_bank's monitor room, lamp colours about 3.4 in the game's units): bright blown patches on the walls that grew over a second or two and changed with the view, with or without HDR. The game's scene there reads 0.60 at the brightest place; the tracer gave 1.60. The game's exposure, pinned at its floor by the blown patches, darkened the rest.
- **Cause**: the direct pass demodulated linear radiance, `GameToLinear(albedo · light) / albedo`. That curve runs into a pole near 1.8 in the game's units, so the "light" of a bright texel came out many times that of a darker texel next to it under the same lamp, and the denoiser averaging them carried the bright texels' light onto the dark ones. Undenoised, the same frames match the game (0.66 against 0.60).
- **Fix**: the direct diffuse signal is the light itself in the game's units (ambient + the lights' sum, without the albedo, `pt_direct.hlsl`); `reconstruct_compose.hlsl` lays the albedo on after the denoiser and turns the sum linear, as the game sums it. The moon (linear) joins it as light; the PBR variant's linear sum goes in as `LinearToGame(sum)`. Own water's caustic factor now scales that light (its powers changed with it), and the reflected caustic reads `before` from it. The light-level probe turns it back linear (`pt_light_level.cpp`).
- **Result**: direct light only, denoised, bank: 0.595 0.343 0.535 0.563 0.219 against the game's 0.601 0.358 0.517 0.577 0.235. Lighthouse and the Penthouse start are unchanged to 0.001 (their light is far below the pole). With the bounce the bank's walls are about 1.4 times the game's: the traced bounce comes on top of the game's ambient.
- **Checked and ruled out on the way**: the Selective lights (they are the room's real lights), the bounce's light curve, loose assets, and an unnormalised cube vector. The cube read in game holds unit vectors, so L′ stays normalised.
- **Crash**: a mirror view the tracer skips (`SkippedNestedView`) left the scene node's render state (`+0x234`) null, and the nested-view callback (`0x10af8f20`) read through it (03_bank, access violation at RVA `0x1f90f6`). A skipped node now gets a zeroed stand-in state.

### 2026-12-11 — Crashes: freed resources of carried draws, and a lost device
- **Freed cube map** (03_bank, `pt::Capture::AddDraw` → `CCubeMap::AddRef` on a freed object): glass, water and sky draws are captured in one frame and added to the next (`nextTranslucentDraws`, `nextSkyDraws`). They held raw pointers, and the frame's end released the frame's own references before the re-add. `pt::Capture::Carry` now holds a reference on each buffer and texture of a carried draw until it is re-added (`ReleaseCarried` in `BeginMain`), or until a level change or a device reset.
- **Lost device** (twice while playing, 05:30 and 06:04): the HDR output's Present failed with 887A0005 (device removed). Windows logged no driver timeout (no event 4101, no LiveKernelReports), which points to a GPU fault rather than a hang. The game's Reset then failed (E_FAIL, cooperative level `D3DERR_DEVICENOTRESET`), recreating the device failed, and SetRes read the null device at `0x10c84164`. Both times a virtual geometry log line came last, about 10 s before; that is not proven to be related.
- **DRED** (`PathTracingDred`, on by default): it is turned on before our D3D12 device is created (`pt_device.cpp EnableDred`). D3D9On12 runs on that device, so it covers the game's command lists too. `pt::Device::ReportRemoval` logs the reason, each unfinished command list with the operations around the one it stopped at, and the live and recently freed allocations at a page fault's address. Our command lists, our queue and our buffers have names, so the report says which are ours. Cost at the lighthouse start: 16.88 against 16.82 ms a frame.
- **Clean close**: when the device is removed, every fence of it signals `UINT64_MAX`. A fence waited on for that value calls `pt::Device::CloseLostDevice` from the thread pool: report, a message box, end of the process. Without that, the game trips over the dead device a frame or two later, in its own code (a forced removal crashed at `0x10a26838`, a write through the null pointer of a failed buffer lock) before ever reaching Reset. A vectored handler sends an access violation while the device is removed the same way. With native D3D9, SetRes without a device closes the same way. A forced `RemoveDevice` was caught in 2 ms, logged, showed the message over the game, and left no crash dump.
- **Open**: what removes the device. The next lost device logs DRED's breadcrumbs and page fault.

### 2026-12-11 — The lighthouse sea past the end of its ground
- **Symptom**: off the lighthouse beach a piece of the sea looked missing: a dark band with a hard straight edge between the near water and the far sea, and bright rippled water around Sam where he wades out. The game shows one even grey sea there.
- **Not the cause** (measured): every sea and beach-wave draw is captured with its full index range, is in the scene and is traced; none is a hidden glass layer or a relief stand-in. Own water off and displacement off leave the band as it is, and a build from before the day has it too.
- **First fix, wrong** (9b7fdb3): taken for bent rays leaving the world and seeing the dark traced sky, a bent ray that met nothing was given the game's sky zone. That showed the sky zone's moving sea where the sea mesh belongs; the band stayed. Reverted.
- **Cause** (found by drawing the sky zone green): past the end of the ground the game has no solid surface of its own under the beach water, so its stencil is clear there and it draws its sky zone after our composite. The camera ray through the beach water (WaveBeach_Moss2, WaveBeachBase1_LGH, deep water) and the open sea under it (OceanWave_LGH, about 8 units lower) still reaches the sand below, bent: the pixel is traced glass in front of a surface. The pass after the sky zone (TransferGlassOverSky) lays again only glass with open sky behind it, so the sky zone stayed over the traced water: the whole band was the sky zone. The traced image there was right all along (about the game's brightness).
- **Fix** (`composite.hlsl`): the pass after the sky zone lays again every pixel with traced glass or water in front of a surface, as the pass before it laid it. The thin line left at the shore is the beach water with nothing under it over the sky zone, as the game draws it too.
- **Tried, not it**: shading the sea under the beach water from the unbent view (its Fresnel and mirror ray: Snell's law undone; the view kept in group memory spills 256 bytes, recomputed 688-944): the band did not change.

## 6. Recommended Implementation Sequence for the Next Agent

1. **Fix automated timedemo testing first** (`01_lighthouse -playtimedemo=01_lighthouse.dem` with `FPSLimit = 60`, investigate why `menu.scl` blocked map launch) + add the `F11` diagnostic dump hotkey.
2. **Map the vertex & pixel shader lighting toggles** in `build/validation-dxr/retail-vs3.asm`, `retail-ps3.asm`, and `sm3.asm` for the 3 world uber-shaders (`0x1112a950`, `0x1112d628`, `0x1112df80`) and 2 cubemap passes (`0x1112d158`, `0x1112d438`).
3. **Implement the Unlit Albedo RT (`g_unlitAlbedoRT`) + Reflection Mask RT (`g_specMaskRT`) + Additive FX RT (`g_additiveFxRT`)** in `pt_capture.cpp`, unwrap them in `pt_backend.cpp`, and verify `pt_dump_albedo.bmp` looks 100% identical to SCCT's surfaces (dumpster, grass, stone, decals, parallax) with lighting removed.
4. **Wire `g_unlitAlbedoRT`, `g_specMaskRT`, and `g_additiveFxRT` into `pt_primary.hlsl`, `reconstruct_compose.hlsl`, and `composite.hlsl`**, keeping FSR Ray Regeneration 1.2.1 + FSR 4 / DLSS-RR + DLSS intact.
5. **Restore native `DrawWater` / `DrawGlass` refraction over the PT `SceneColor`**, replacing only their cubemap reflection with path-traced specular reflections.
6. **Add spotlight projector cookie textures** (`s5`/`s6`/`s7` / Unreal projector actors) into `pt_lights.cpp` and `pt_direct.hlsl`.
7. **Replace heuristic lamp attachment** with real Unreal actor hierarchy lookup (`EGameplayObjectLight` → child `ELight` transform) in `pt_lights.cpp`.

Status after 2026-12-06: steps 1–7 are done (see the progress log). Steps 4–5 differ from the plan: the game's own translucent pass draws water/glass (with its cubemap reflection) over the PT image rather than PT reflections being fed into them. Open: Unreal `Projector` actors (decal-style projectors, not light cookies) are untouched; a swinging lamp knocked by a thrown object has not been checked in game; the character spot ramp term (see the night entry).
