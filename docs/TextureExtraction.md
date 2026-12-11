# Extracting SCCT Textures and Mesh-to-Texture Mappings

This guide explains how to extract all textures from **Splinter Cell: Chaos Theory** with their original Unreal object names, organize them into per-level subfolders, and generate complete mesh-to-material-to-texture mappings for all StaticMeshes, SkeletalMeshes, and level BSP/actor surfaces.

## Quick start

### Requirements
- **Python 3.10+**
- **Pillow** (`pip install pillow`)
- A Splinter Cell: Chaos Theory installation (either `build/game-validation` in this repo or a retail/Steam install containing `System/dynamic-pc.umd` and `Data/Maps/*.scl`).

### Run the extractor
From the repository root:

```powershell
python tools\extract_textures.py
```

By default, the script auto-detects the game directory (`build\game-validation` first, then standard Steam paths) and writes all extracted PNGs and manifests to:

```text
build\extracted_textures\
```

### CLI options

| Flag | Default | Description |
| --- | --- | --- |
| `--game-dir <path>` | auto-detected | Path to the SCCT root folder containing `System/` and `Data/` |
| `--out-dir <path>` | `build\extracted_textures` | Destination folder for extracted PNGs and manifests |
| `--workers <N>` | CPU count (max 16) | Parallel worker threads for decoding and writing PNG files |
| `--skip-png` | off | Skip writing PNG images and only regenerate CSV/JSON manifests |

Example with explicit paths:

```powershell
python tools\extract_textures.py `
  --game-dir "D:\SteamLibrary\steamapps\common\Splintercell Chaos Theory" `
  --out-dir "D:\SCCT_Textures"
```

## Output folder layout

Textures are saved at full mip-0 resolution as PNG files, grouped into **level subfolders** (matching the 18 gameplay `.scl` maps) plus two cross-level folders:

```text
build\extracted_textures\
├── 00_Training_COOP\
│   ├── 00_Training_COOP_TEX\<Group>\<TextureName>.png
│   ├── 00_Training_NPC_TEX\<Group>\<TextureName>.png
│   ├── 00_Training_NPC_TEX_fb\<Group>\<TextureName>.png
│   ├── mesh_textures.csv
│   └── mesh_textures.json
├── 01_Lighthouse\
│   ├── 01_LightHouse_TEX\<Group>\<TextureName>.png
│   ├── 01_LightHouse_NPC_TEX\<Group>\<TextureName>.png
│   ├── 01_LightHouse_NPC_TEX_fb\<Group>\<TextureName>.png
│   ├── mesh_textures.csv
│   └── mesh_textures.json
├── 01_Panama\
├── 02_CargoShip\
├── 02_seoulthree\
├── 03_Bank\
├── 03_ChemBunker\
├── 04_GCS\
├── 04_Penthouse\
├── 05_Displace01\
├── 05_NuclearPlant\
├── 06_Hokkaido\
├── 07_Battery\
├── 07_UNhq\
├── 08_SeoulOne\
├── 09_SeoulTwo\
├── 10_Bathhouse\
├── 11_KokuboSosho\
├── _Shared\              # Cross-level packages (ESam_TEX, NPC_TEX, Ingredients_Tex, SFX_Tex, etc.)
├── _System_Other\        # Editor/UI/test/gym packages (Editor_Tex, UWindowFonts, .u script textures, etc.)
├── all_textures.csv      # Master index of all 12,124 extracted textures
├── all_mesh_textures.csv # Complete mesh -> material -> texture mapping for all 13,657 meshes
└── summary.json          # Per-level and format counts
```

### Naming convention
Every texture preserves its exact Unreal package, group, and object name:

- Unreal name: `Package.Group.TextureName` (e.g. `03_Bank_Tex.03_Walls.03_Wall_02_BNK_D`)
- File path: `<LevelFolder>/<Package>/<Group>/<TextureName>.png` (e.g. `03_Bank/03_Bank_Tex/03_Walls/03_Wall_02_BNK_D.png`)

Keeping `<Package>/<Group>/` prevents collisions between textures that share a short name across different groups inside the same `.utx` package.

Common SCCT texture suffixes:
- `_D` — Diffuse / albedo color map
- `_N` — Tangent-space normal map
- `_S` — Specular / roughness mask
- `_H` — Height / parallax map
- `_E` — Emissive / HDR mask
- `_HI` — Linked high-resolution character texture (`LinkedHiResTexture`)
- `_fb` — Fallback (low-spec / SM1.1) package or material variant

## Mesh-to-texture manifests

Because levels share common meshes and materials (such as Sam Fisher in `ESam_TEX`, interactive props in `Ingredients_Tex`, generic NPCs in `NPC_TEX`, and occasional cross-level static meshes), each texture image is stored once in its owning folder while every level subfolder includes:

- **`mesh_textures.csv`** — Flat table of every mesh used in that level (`StaticMesh`, `SkeletalMesh`, and `LevelBSPOrActor` direct BSP/actor/skin/decal materials), linking:
  `level, mesh_type, mesh_name, material_slot, material_class, material_name, texture_slot, texture_name, texture_short_name, texture_format, width, height, texture_path`
- **`mesh_textures.json`** — Nested dictionary keyed by `mesh_name` → `materials` → `textures` for programmatic lookup.

At the output root:
- **`all_textures.csv`** — Lists all 12,124 textures with dimensions, format, mip count, `linked_hires`, `used_in_levels`, `mesh_count`, and `texture_path`.
- **`all_mesh_textures.csv`** — Lists all 13,657 cataloged StaticMeshes and SkeletalMeshes across all `.usx`, `.ukx`, `.scl`, and `.u` packages with their resolved materials and texture paths.

## How it works under the hood

1. **Direct UMD archive reading (with loose-file override)**:
   Splinter Cell: Chaos Theory packs `.utx` (textures), `.usx` (static meshes), and `.ukx` (skeletal meshes) inside `System/dynamic-pc.umd` (footer magic `0x9FE3C5A3`). The script reads these packages directly from `dynamic-pc.umd` without modifying the game install. If loose files have already been unpacked (e.g. via `splintercell3.exe -extractumd` or UnrealEd), loose files on disk take priority over `dynamic-pc.umd`.
2. **SCCT Unreal Engine 2.5 package parsing**:
   SCCT ships packages saved across multiple internal editor revisions (`ver=100..483`, `lic=22..124`). The parser detects both header variants using the SCCT header sentinel `0x0FF0ADDE`:
   - **40-byte SCCT header** (`lic >= 93`, extra `uint32` at `+0x08`): `FName` table strings store length without the null terminator (`n + 1` bytes).
   - **36-byte older UE2 header** (`lic <= 77`, e.g. `02_CargoShip_Custom.utx`, `GymJFTex.utx`, `TestMaterial.utx`, `UWindowFonts.utx`): `FName` table strings store length including the null terminator (`n` bytes).
3. **Material graph resolution**:
   Each `StaticMesh` (`Materials` property) and `SkeletalMesh` (primary + fallback `TArray<UMaterial*>` arrays) references SCCT material classes (`SCX_basic_material`, `SCX_glass_material`, `SCX_glow_material`, `SCX_state_material`, `SCX_combine_material`, `SCX_water_material`, `SCX_reflection_material`, `SCX_unlit_material`, `Cubemap`, `RainDropShader`, etc.). The extractor traverses all material object properties (`Base`, `Normal`, `SpecularMask`, `HeightMap`, `HDRMask`, `Environment`, `RainNormal`, `Faces[0..5]`, `Default`/`Off`/`Damaged`, `Materials[*]`, plus `LinkedHiResTexture` and `AnimNext` on `Texture`).
4. **Texture decoding (all 7 formats used in SCCT)**:
   - `TEXF_DXT1` (3), `TEXF_DXT3` (7), `TEXF_DXT5` (8): Wrapped in an in-memory DDS header and decoded via Pillow's C DDS decoder.
   - `TEXF_RGBA8` (5): Decoded from D3D9 `A8R8G8B8` (`BGRA`). Textures whose alpha channel is all zeros (opaque `X8R8G8B8` normal/diffuse maps) are saved as `RGB` so image viewers display them properly.
   - `TEXF_P8` (0): Decoded through the referenced `Palette` export (256 UE2 `FColor` entries), applying index-0 transparency when `bMasked` is set.
   - `TEXF_DUDV16` (12): Handles both unsigned 128-centered 2-channel normal maps (`NPC_TEX`, reconstructing tangent-space `Z`) and signed 0-centered `V8U8` distortion maps (`PixelShaderMaterial`, biasing to `[0..255]`).
   - `TEXF_RGB16` (2): Saved as 16-bit grayscale PNG (`I;16`, used by `PixelShaderMaterial.General.DepthMap`).

## Alternative / related methods

- **Unpacking raw packages with EnhancedSCCT**: Running `splintercell3.exe -extractumd` from `System/` (or launching `UnrealEd.exe` and accepting the prompt) unpacks all raw `.utx`, `.usx`, `.ukx`, and Magma UI `.dds`/`.tga` files from `dynamic-pc.umd` into `Data/`.
- **Manual inspection in UnrealEd**: EnhancedSCCT includes a rebuilt `UnrealEd.exe` in `System/`, where you can open individual `.utx` packages in the Texture Browser and export single textures (`Right-click → Export to File...`) as `.dds`, `.pcx`, or `.bmp`.
- **Menu / HUD UI textures**: Separate from 3D mesh `.utx` packages, SCCT's Magma menu system stores 217 `.dds` and 28 `.tga` UI assets under `Data\Magma\DataPC\` inside `dynamic-pc.umd`; use `splintercell3.exe -extractumd` if you also need those UI files.
