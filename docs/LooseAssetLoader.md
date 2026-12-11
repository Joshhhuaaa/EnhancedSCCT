# Loose asset loader (path tracer)

**Normal maps: DirectX convention (+Y down the image, green = +V).** The path tracer builds its tangent frame with the
bitangent along +v (`BuildTangentFrame`: bitangent = dP/dv), and its own height-to-normal code uses
`ts.y = h(v) - h(v+1)`, which is the DirectX convention, the same as the game's own normal maps. The generator should
write DirectX normal maps (flip green if it produces OpenGL ones). A set may instead say
`"normal_convention": "opengl"` in its `.pbr.json` (or the ini may set `LooseNormalConvention = opengl` for sets without
one): the loader then flips green on load, for PNG and DDS (BC5/BC3/RGBA/RG8) alike. glTF normal textures are OpenGL by
the glTF spec and are always flipped on load.

The loader feeds the path tracer only. With the tracer off the game renders as always; there is no raster (hybrid) path.

Code: `src/features/pathtracing/pt_loose_assets.cpp` (settings, names, workers, GPU upload, meshes),
`pt_loose_image.cpp` (PNG via WIC, DDS, mips, relief readers, JSON), `pt_loose_gltf.cpp` (glTF via cgltf),
`pt_loose_internal.hpp`, `pt_loose_assets.hpp`. Hooks: `pt_material.cpp`, `pt_lights.cpp`, `pt_backend_scene.cpp`,
`pt_material_textures.cpp`, `pt_relief_map.cpp`, shaders `common.hlsli`, `pt_shared.hlsli`, `pt_primary.hlsl`,
`pt_bounce.hlsli`. Vendored: `external/cgltf/cgltf.h` (cgltf 1.14, MIT, single header).

## 1. Folder layout and file contract

Root: `<GameDir>\EnhancedSCCT\PBR\` by default (`LoosePath`, see section 6). A texture's Unreal name
`Package.Group.Name` (any number of groups) maps to a folder path:

```
<root>/<Package>/<Group...>/<Name>_albedo.png      sRGB RGB or RGBA; alpha = the original's alpha (cut-outs, decals)
<root>/<Package>/<Group...>/<Name>_normal.png      DirectX tangent-space normal (see the top)
<root>/<Package>/<Group...>/<Name>_height.png      8- or 16-bit grey, 0.5 = the reference plane, higher = outwards
<root>/<Package>/<Group...>/<Name>_roughness.png   linear grey (perceptual roughness)
<root>/<Package>/<Group...>/<Name>_metalness.png   linear grey
<root>/<Package>/<Group...>/<Name>.pbr.json        optional
```

* Every map is optional. A slot without a map keeps what the tracer does today for that slot.
* Each map may also be a `.dds` of the same base name, which is preferred over the PNG: BC7/BC1/BC2/BC3 (albedo, sRGB or
  not), BC5 (normal), BC4 (height, roughness, metalness), and uncompressed R8, R8G8, R16, RGBA8/BGRA8, L8/L16 (legacy
  headers and DX10 headers). Mips in the file are used; a top level larger than `LooseMaxSize` is skipped down the chain.
  PNG maps get their mips made on load (linear light for albedo, renormalised for normals).
* Other WIC formats (JPEG, TGA with a codec, ...) are read too, but only `.png` and `.dds` are looked for.
* Sizes: anything up to 8192, but larger than `LooseMaxSize` (1024) is halved on load. 512..1024 is the intended range.

`<Name>.pbr.json` keys read (others are ignored):

| key | effect |
|---|---|
| `maps` | array of `"albedo"`, `"normal"`, `"height"`, `"roughness"`, `"metalness"`: only these are looked for |
| `roughness_scale`, `metalness_scale` | multiply the PNG map on load (not applied to DDS, logged) |
| `relief_depth` | the traced relief's depth from black to white, as a share of the map's size (geometric mean of its sides); instead of `LooseReliefDepth` |
| `height_scale` | the depth of this set's height map over the uv tile, for its bump where the set and the surface have no normal map (instead of `LooseHeightScale`) |
| `normal_strength` | the instance's normal strength (0..2.5, as the material overrides) |
| `normal_convention` | `"opengl"`: flip green on load. Anything else: DirectX |
| `source` | logged if it differs from the name the set was found under |

`orig_size`, `size`, `tileable` and any other key are accepted and ignored.

Tool: `tools/loose_assets_to_dds.ps1 -Root <folder>` converts the PNGs to DDS beside them with texconv (albedo BC7 sRGB,
normal BC5, the rest BC4, full mips). Optional; PNG works as is.

## 2. Name resolution

When the capture first sees a material's base texture (`pt_material.cpp`, `Loose::NoteBaseTexture`) it reads the texture
object's full name by walking `Outer` (+0x18) and `Name` (+0x20) up to the package, with readability checks, and asks the
workers to look, in order, for:

1. `Package.Group.Name` itself,
2. its high-resolution twin: `Name_HI` for `Name`, or `Name` for `Name_HI`,
3. the texture its `Texture.LinkedHiResTexture` property points at (found by reflection), if that is another name.

The first name with at least one map wins. Two names that resolve to the same files (`X` and `X_HI`) share one set on
the GPU (the second becomes an alias). Generators should therefore write a set under one of the two names only.

Texture objects are noted only from the materials the tracer uses as base colour (the Basic material path with the draw's
albedo, and the Reflection path). Glass and water are not noted: they keep the game's maps.

## 3. Where a set goes in (SCX slots to PBR)

`pt_backend_scene.cpp WriteInstance` looks the instance's base texture up (`LooseByTexture`) and, when its set is on the
GPU, writes it into the instance record:

| PBR map | instance record | replaces |
|---|---|---|
| albedo | `texture` (+ `decodeSrgb`) | the game's base texture. Kept as the game's if the material is alpha-tested or a decal and the set's albedo has no alpha |
| normal | `normalTexture` (+ signed / two-channel flags), placed by the albedo's uv transform | the game's normal map and its height map. The game's normal map moves to the specular slot where its alpha is the specular mask (`specularChannel == 3`), so mask and exponent stay the game's |
| height | `heightTexture`, `heightScale` (+ `INST_FLAG_LOOSE_HEIGHT`) only where neither the set nor the surface has a normal map: a bump at the height's own slope, no parallax, no darkening. With the set's own normal map the height goes only to the traced relief (`LooseRelief = 1`): that normal map carries the detail already | the game's height map (it goes with the game's normal map, so a set normal map drops it) |
| roughness | `pbrTextures` low 16 bits | the roughness `ScctSpecular` derives from the game's mask and exponent |
| metalness | `pbrTextures` high 16 bits | metallic 0; F0 = lerp(the game's F0, albedo, metalness) |

Each slot is replaced only where the set has that map. The instance gets `INST_FLAG_LOOSE` (8192), and how it is lit
depends on `LooseShading` (section 3a).

`pbrTextures` reuses the record's former padding word (the record stays 452 bytes). Slots are bindless indices into the
texture range, as the game's copies are (`AllocateTextureSlot`, `CpuHandle(TextureBase + slot)`); single-channel maps
(R8, R16, BC4) are viewed as (r, r, r, 1). RGA: the four ray passes still use no scratch memory.

Not replaced: glass/water (translucent), window facades, the sky zone, emissive maps, the game's specular map (other
than through `pbrTextures`). Mirrors (`SCX_reflection_material`) take sets only with `LooseShading = pbr`.

## 3a. Shading: the PBR variants of the SCX materials

### `LooseShading = pbr` (default)

Every instance with a set (and every replacement mesh) gets `INST_FLAG_PBR` (bit 21) and is shaded by a physically based
variant of its SCX material, on camera hits and on bounces, lit by the tracer's own lights. Nothing of the game's surface
response from its raster layers is used for it: no game specular mask/exponent from the layers, no layer reflection, no
layer normal, no layer lighting. What it takes of the game is the light the level's lights deliver (below).

**BRDF** (`pt_shared.hlsli`: `PbrBrdf`, `GgxD`, `SmithGgxVisibility`, `PbrF0`):

* specular: GGX / Trowbridge-Reitz D with alpha = roughness^2 (roughness is perceptual, clamped to alpha >= 0.002),
  height-correlated Smith G2 (Heitz 2014) as the visibility term G2 / (4 N.L N.V), Schlick Fresnel on V.H;
* F0 = lerp(0.04, albedo, metallic);
* diffuse: Lambert, times (1 - F(V.H)) per light and (1 - metallic) (the diffuse albedo the G-buffer carries is
  albedo * (1 - metallic));
* importance sampling: unchanged and consistent with it. The indirect specular pass samples GGX VNDF (Heitz 2018) and
  weights with F * G2/G1 over the split-sum specular albedo (`ApproximateBRDF(F0, alpha, N.V)`), the indirect diffuse pass
  samples the cosine hemisphere. Both read F0, roughness and the albedos from the G-buffer the PBR variant writes.

**Light** (`pt_direct.hlsl`, `pt_bounce.hlsli DirectLightAtBounce`, `pt_shared.hlsli PbrLightWith`): the same RIS
pick and soft ray-traced shadows as the rest of the frame. Which lights: where the game drew the surface, the lights the
game lit that object with, in the colours it gave them for it, with the omni range term as the game interpolates it
between the vertices (the receiver's light list; `LooseLightLists = 1` with `PathTracingGameLightLists = 1`, flag
`INST_FLAG_PBR_LIGHT_LISTS`); by default, elsewhere and on bounces the light grid's: the tracer decides which lights reach
a surface. A light's arriving
light is its colour times its fall-off, spot shape or projected texture exactly as the game forms it, turned linear.

Specular: arriving * pi * D * Vis * F * N.L in linear light, summed in linear light.

Diffuse (`LooseLightResponse`, flag `INST_FLAG_PBR_GAME_RESPONSE`):

* `game` (default): the light as the game's lights deliver it. Per light the game's diffuse term in gamma units, the
  light times N.L' (L' the light vector with its component along the vertex normal halved, as the game's shaders
  have it), times the share 1 - F(V.H) leaves to the diffuse (as the gamma-unit scale (1 - F)^(1/2.2)); summed with the
  ambient in gamma, then GameToLinear(albedo * sum), as the game sums it. The level's lights were set for that response:
  its linear fall-off is about (N.L')^2.2, which at 45 degrees is 0.17 where a linear Lambert N.L gives 0.71, while at
  normal incidence the two agree. Lambert in linear light lit surfaces 25-45 % brighter than the game with the same
  inputs.
* `physical`: Lambert in linear light, arriving * N.L * (1 - F) * diffuse albedo, plus the linear ambient.

The moon (physical sky) adds Lambert diffuse as before. Ambient: the zone's (`LooseAmbient = zone`), or the game's
ambient layer where the game drew the surface (`LooseAmbient = game`), diffuse only. Bounces: PBR hits are lit by the
same terms with the light grid's lights (made linear per light under `game`, as the game's own surfaces at bounces) and
pass on their linear diffuse albedo.

**The SCX materials:**

| SCX material | PBR variant |
|---|---|
| basic (`SCX_basic_material`, the SM3 world shader) | the BRDF above. Alpha test from the set's albedo alpha when it has one (else the game's albedo stays, see the table above), two-sided as before (`TRIANGLE_CULL_DISABLE`, the normal turned to the viewer) |
| combine / state | the tracer has no code of its own for them: their draws reach it as the SM3 world shader's (basic) or the unlit shader's passes (`pt_capture.cpp` keeps the lit pass an object shows), with that pass's base texture, and take those variants |
| unlit (the game's unlit shader: tubes, bulbs) | unchanged meaning: emissive = base colour (the set's albedo) times the unlit colour, no lighting, lights nothing it bounces onto |
| reflection (`SCX_reflection_material`, mirrors) | the BRDF; derived roughness 0.03 and metallic = its reflectivity (the mirror branch of `ScctSpecular`), the set's maps over them |
| glass, water | not varied: no sets are looked up for them (their textures are not noted), they keep the game's layered glass and water shading and transmission |
| facades (window rooms) | not varied: they keep the game's (they need the game's window mask) |

**Maps the set lacks** are derived from the original material, still through the PBR BRDF:

* roughness: from the SCX specular mask and exponent of the material (not the raster layers): the game's Phong exponent n
  as GGX alpha = sqrt(2 / (n + 2)), roughness = sqrt(alpha); where the mask (times the specular colour) is under 0.25 it
  goes towards 0.9 (the game shows no highlight there); an environment-reflective material goes towards 0.03 by its
  reflectivity; wetness lowers it towards 0.24 (`ScctSpecular`). The mask and exponent are read from the game's maps:
  where the game keeps them in its normal map's alpha, that map is bound in the specular slot (`WriteInstance`);
* metalness: 0, except a mirror's (its reflectivity);
* normal: the game's normal map (and its placement);
* height: the game's height map where the set has no normal map (it goes with the game's normal map); a set's own
  height map never adds bump or parallax over a normal map (section 2, height row).

No AO map is read yet (the generator writes none, and the record has no free slot for it).

**Overrides**: the material picker's roughness/metallic overrides win over maps and derived values;
`LooseDebugRoughness` / `LooseDebugMetallic` (per level, >= 0) force them on every loose surface, for sweeps.

**F8 picker**: shows `SET: <name> [ANRHM]` (the set's maps: albedo, normal, roughness, height, metalness; `-` missing)
and `SHADING: PBR | GAME+SET | GAME | TRACED  RGB r g b  MASK m EXP e` at the picked pixel: the shading, the base colour
used (sRGB bytes), and the SCX mask and exponent a derived roughness comes from. Its ROUGHNESS and METALLIC rows show the
live values the shader used.

### `LooseShading = game` (kept behind the switch)

The set's albedo and normal (and roughness/metalness maps where present, through `LooseSpecular`) with the game's lighting
otherwise: the raster layers give the game's lights, ambient, specular mask/exponent and environment reflection at the
pixel; `pt_direct.hlsl` lights the pixel about the set's normal (`RECEIVER_LOOSE`, the sign of the packed receiver
value). Replacement meshes (`INST_FLAG_LOOSE_MESH`) never use the raster layers.

### Relief

With `LooseRelief = 1` and the set having both a normal and a height map, the instance's relief
(`PathTracingDisplacement`, `pt_relief_map.cpp`) is built from the set's files: the relief worker reads them again
(`ReliefSource` reader: the first normal-map level no larger than 1024, the height map resampled onto it) and traces
them as given: white the top, the depth `relief_depth` from the set's .pbr.json (else `LooseReliefDepth`), times the
level's `ReliefDepth`. Nothing is dropped, flipped or filtered (but for the level's `ReliefSmooth`, which takes the
grain out of every relief map, the game's and the sets', when it is above 0): what looks wrong (heights against the normal map, a
poor fit, a green that looks the other way round from `normal_convention`, normals too steep for a surface) is a
`relief of ...` warning in the log. Matching a set's height to its normal map is the job of whoever makes the set
(`tools/pbr_remake.py` fits it and writes `relief_depth`). The game's own maps are still fitted as before. The relief keys are addresses inside the set (never dereferenced). A set with a normal map and no height
map is traced flat (no relief from normal maps alone). While a set is still loading its instance gets no relief, so no
relief is built from the game's maps only to be replaced. `ReliefLoad` stays inside the `h.relief` branch: nothing in
the shaders changed there.

## 4. Loading, streaming, caching, memory

* Lazy: a set is looked for only when the tracer sees its texture in the current level. Meshes are looked for when the
  level's StaticMeshActors are mapped (once per level) and only with `LooseMeshes = 1`.
* Two worker threads (COM MTA, WIC) find files, parse JSON and decode. At most 3 sets/meshes are decoded and waiting at
  once (about 14 MB each for a full PNG set at 1024: albedo 5.6, normal 2.8, height up to 2.8, roughness 1.4,
  metalness 1.4), so CPU memory for decoding stays under ~50 MB in the 32-bit process.
* The render thread uploads finished sets at the start of `SceneBuild` (`LooseUpdate`), up to 24 MB a frame (at least
  one set), each map into its own committed texture through its own upload buffer, which is released at the frame's
  fence. The decoded CPU copy is freed right after.
* GPU budget: `LooseBudgetMB` (default 2048). A set found once the budget is used is not loaded (one log line). A full
  PNG-decoded set takes ~13 MB of video memory; a BC set (BC7 + BC5 + 3 x BC4) ~5 MB; 300 sets at 1024 are 1.5..4 GB.
* Upload buffers are mapped into the 32-bit address space only for one frame (at most ~24 MB at a time).
* Released with the texture cache: on level change and device reset (`ResetTextureCache` -> `LooseReset`): all textures
  and slots are deferred-released, all tables cleared, and decodes in flight are discarded (generation counter).
* A D3D9 texture freed and another made at its address forgets its set mapping (`ForgetTexture` -> `LooseForget`).
* No LRU eviction inside a level (see section 9).
* Replacement meshes keep their vertices and indices on the CPU for the level (≤ 128 MB in total, ≤ 64 MB per mesh,
  ≤ 16 MB per uploaded part), since every section that uses a part is copied when first seen.

## 5. Failure handling

Silent fallback with one log line: a set or map that cannot be read, a DDS of a format not handled, a mip that does not
fit, a budget exceeded, a glTF that does not parse or validate: the slot (or set, or mesh) keeps the original and one
`PathTracing: loose ...` line goes to the log. Sets found are logged once with their maps, formats and size. `LooseLog = 1`
also logs every name looked for and not found. Nothing a loose file contains can stop the tracer: GPU allocations for
loose assets do not go through `CreateBuffer`'s fail-and-disable path.

## 6. Settings (EnhancedSCCT_PathTracing.ini)

Read like every other per-level PT value (`LevelSettings`: the map's section over `[Default]`, re-read when the file
changes). No new ini. Documented in `data/System/plugins/EnhancedSCCT_PathTracing.ini`.

| key | default | |
|---|---|---|
| `LooseAssets` | `auto` | `auto`: on when the `LoosePath` folder exists. `0`: off, the tracer behaves exactly as without the loader. `1`: on (still needs the folder) |
| `LoosePath` | `EnhancedSCCT\PBR` | relative to the game folder (parent of `System`) or absolute |
| `LooseTextures` | 1 | texture sets |
| `LooseMeshes` | 0 | glTF mesh replacement (experimental) |
| `LooseRelief` | 1 | relief from a set's normal + height maps |
| `LooseReliefDepth` | 0.003 | relief depth of a set without `relief_depth` (share of the map's size) |
| `LooseHeightScale` | 0.03 | depth of a set's height map without `height_scale` (0..0.12), for its bump where there is no normal map at all |
| `LooseBudgetMB` | 2048 | video memory for sets |
| `LooseMaxSize` | 1024 | long side; larger maps load at a smaller mip |
| `LooseNormalConvention` | `directx` | `opengl` flips green for sets whose json does not say |
| `LooseMeshScale` | 1 | multiplies glTF sizes |
| `LooseLog` | 0 | log names not found |
| `LooseShading` | `pbr` | `pbr`: the PBR variants (section 3a). `game`: the set's maps with the game's lighting |
| `LooseAmbient` | `zone` | ambient of PBR surfaces: the zone's, or `game`: the game's ambient layer where it drew them |
| `LooseLightLists` | 0 | PBR surfaces lit by the light grid's lights; 1: the game's per-object light lists and colours where it drew them (needs `PathTracingGameLightLists = 1`) |
| `LooseLightResponse` | `game` | diffuse light of PBR surfaces as the game's lights deliver it (gamma-space N.L' sum); `physical`: linear Lambert |
| `LooseDebugRoughness` | -1 | >= 0: every loose surface's roughness (0..1) |
| `LooseDebugMetallic` | -1 | >= 0: every loose surface's metalness (0..1) |

Off means off: with `LooseAssets = 0` (or no folder) nothing is noted or queued, no thread is started, `LooseFor` returns
nothing, records carry no loose flag, relief and geometry follow the original code path. The shader changes are inert
without `INST_FLAG_LOOSE`.

## 7. glTF static meshes

File: `<root>/<Package>/<Group...>/<MeshName>.glb` or `.gltf` for the static mesh `Package.Group.MeshName` (the name a
StaticMeshActor's `StaticMesh` property gives). `.glb` is preferred.

How a mesh is found in the scene: when the level is mapped (`pt_lights.cpp MapMeshZones`), each StaticMeshActor's mesh
name is recorded by where it stands (`MeshZones::meshNames`, the same position key the zones use; a place where meshes
of two names stand is left out). When the tracer gathers a static section for the first time (`AddFrameDraws`), the
section's transform origin finds the mesh name; the replacement then serves every instance of that section (geometry is
cached by the section's geometry key).

Contract:

* glTF 2.0, triangles only (`mode` 4), `POSITION` required; `NORMAL` (computed, area-weighted, if missing) and
  `TEXCOORD_0`. Indices any type. The default scene (or all root nodes) with node transforms applied.
* Units and axes: 1 glTF unit = 1 Unreal unit, times `asset.extras.scct_scale` and `LooseMeshScale`. glTF +Y is up:
  Unreal (x, y, z) = glTF (x, z, y), winding swapped to stay front-facing. Exporting from an Unreal-unit scene with
  Y-up in Blender's default glTF exporter gives this.
* Mesh origin = the StaticMesh's local origin (the actor's transform is applied by the tracer).
* One part per glTF material. Each original section (by its material name, compared case-insensitively on the last
  `.` component) takes the part whose glTF material has that name. A part named `*`, unnamed, or the mesh's only part
  goes to the first section without a part of its own. A section with no part is left out of the traced scene.
* Materials: metallic-roughness. `baseColorTexture` -> albedo (sRGB), `metallicRoughnessTexture` -> roughness (G) and
  metalness (B) times the factors, `normalTexture` -> normal (green flipped). Without an MR texture,
  `roughnessFactor`/`metallicFactor` become the instance's overrides. Images from the `.glb` buffer, data URIs or files
  beside the `.gltf`.
* The replaced section's own maps (game normal, height, specular, emissive) are dropped: their uvs do not fit.

Limitations:

* What the camera sees directly is traced from the replacement, but the game's depth and raster layers are still the
  original mesh: where silhouettes differ, the composite's depth tests and the game's own passes (rain ripples, decals
  on it) follow the original. Keep replacement silhouettes close to the original.
* Sections stay untraced until their mesh has loaded (they are skipped, not traced from the original, so nothing has to
  be swapped later). Meshes are queued at level start, so this is the first moments of a level.
* Skinned/skeletal meshes are not replaced (draws with a palette are skipped).
* No `baseColorFactor`, `emissive`, `KHR_texture_transform`, `KHR_materials_*`, `TEXCOORD_1`, sparse accessors,
  morph targets.

### Skeletal meshes (not implemented): plan

Skinned draws are gathered per frame with the bone palette the game uploads (`gather.hlsl SkinVertex`, rows indexed by
`BLENDINDICES * 768`). A replacement would need: the glTF `skin` with joints mapped by name to the game's bone order, its
inverse bind matrices folded into the palette mapping, `JOINTS_0`/`WEIGHTS_0` uploaded once into a static buffer, and a
gather variant that reads those instead of the game's vertex streams (the palette is per draw and stays). Section
matching as for static meshes.

## 8. Implemented vs. left

Implemented (built, not run in game):

1. Texture sets: name resolution (own, `_HI` twin, `LinkedHiResTexture`), PNG + DDS, `.pbr.json`, DirectX/OpenGL
   normals, workers, budgeted upload, bindless slots, release on level change.
2. Albedo/normal/height/roughness/metalness into the instance records; `INST_FLAG_LOOSE` raster bypass;
   `LooseSpecular` in primary and bounce.
3. Relief from a set's normal + height maps.
4. Static glTF replacement (behind `LooseMeshes = 1`): load, part per material, section matching, copy into the
   static arenas, BLAS, glTF materials as sets.
5. Ini switches; `tools/loose_assets_to_dds.ps1`.
6. PBR variants of the SCX materials for loose surfaces (`LooseShading = pbr`, section 3a), the game-lit path kept
   behind `LooseShading = game`; debug roughness/metalness overrides; PBR inputs in the F8 picker.
7. PBR light calibrated to the game's (`LooseLightLists`, `LooseLightResponse`); a set's height map no longer bumps over
   its own normal map (relief only).

Left, in order:

1. Verify in game: a set on a lighthouse wall (log line, F8 picker shows `roughness`/`metallic` from the maps), DirectX
   normal direction against the game's normal map, relief from a set, level change release (log line), budget.
2. An AO map (`_ao`), which needs a record slot.
3. LRU eviction of sets not seen for a while (instead of only per level).
4. Glass/water sets (their own shading path; today kept as the game's).
5. glTF `baseColorFactor`, emissive, `KHR_texture_transform`; meshes in the composite's depth (silhouettes).
6. Skeletal mesh replacement (plan above).
7. A set for the game's specular map by name (today only the base texture's name is looked up).
