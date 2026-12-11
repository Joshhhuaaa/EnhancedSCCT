#!/usr/bin/env python3
"""
Splinter Cell: Chaos Theory (SCCT) Texture & Mesh-Material Extractor.

Extracts all Texture assets from SCCT's Unreal Engine 2.5 packages (.utx and .u),
reading directly from System/dynamic-pc.umd (with loose-file priority if unpacked),
decodes all 7 SCCT texture formats to PNG at full mip-0 resolution, organizes them
into per-level subfolders (plus _Shared and _System_Other), and traces every
StaticMesh (.usx / .scl), SkeletalMesh (.ukx), and level BSP/actor reference (.scl)
through SCCT's material graph to produce per-level and global mesh-to-texture maps.

Requirements:
    Python 3.10+ and Pillow (`pip install pillow`)
"""

from __future__ import annotations

import argparse
import collections
import concurrent.futures
import csv
import io
import json
import math
import os
import re
import struct
import sys
import time
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any

from PIL import Image

# SCCT ETextureFormat (UnrealScript/Engine/Classes/BitmapMaterial.uc)
TEXTURE_FORMATS: dict[int, str] = {
    0: "TEXF_P8",
    1: "TEXF_RGBA7",
    2: "TEXF_RGB16",
    3: "TEXF_DXT1",
    4: "TEXF_RGB8",
    5: "TEXF_RGBA8",
    6: "TEXF_NODATA",
    7: "TEXF_DXT3",
    8: "TEXF_DXT5",
    9: "TEXF_G8",
    10: "TEXF_G16",
    11: "TEXF_RRRGGGBBB",
    12: "TEXF_DUDV16",
    13: "TEXF_P4",
    14: "TEXT_RGBA32_4",
    15: "TEXT_RGBA32_8",
}

# Map canonical level folder names to package-name prefixes (case-insensitive)
LEVEL_PREFIX_RULES: list[tuple[str, str]] = [
    ("00_training", "00_Training_COOP"),
    ("01_lighthouse", "01_Lighthouse"),
    ("01_panama", "01_Panama"),
    ("02_cargoship", "02_CargoShip"),
    ("02_seoulthree", "02_seoulthree"),
    ("03_bank", "03_Bank"),
    ("03_chembunker", "03_ChemBunker"),
    ("04_gcs", "04_GCS"),
    ("04_penthouse", "04_Penthouse"),
    ("05_displace", "05_Displace01"),
    ("05_nuclearplant", "05_NuclearPlant"),
    ("06_hokkaido", "06_Hokkaido"),
    ("07_battery", "07_Battery"),
    ("07_unhq", "07_UNhq"),
    ("08_seoul", "08_SeoulOne"),
    ("09_seoul", "09_SeoulTwo"),
    ("10_bath", "10_Bathhouse"),
    ("11_kokubo", "11_KokuboSosho"),
]

SYSTEM_OTHER_PACKAGES: set[str] = {
    "editor_tex",
    "gymdavidtex",
    "gymjftex",
    "gym_adclient_tex",
    "testmaterial",
    "uwindowfonts",
    "pixelshadermaterial",
    "renderer_tex",
}

# Material property names that point to sub-materials or textures (not transforms/palettes)
NON_TEXTURE_OBJ_PROPS: set[str] = {
    "Palette",
    "BaseTransform",
    "NormalTransform",
    "SpecularTransform",
    "GlowTransform",
    "VolumeTransform",
    "MaskTransform",
    "Shader",
    "CPUTexture",
}

UMD_MAGIC = 0x9FE3C5A3
UPKG_MAGIC = 0x9E2A83C1
SCCT_HEADER_MARKER = 0x0FF0ADDE

INVALID_PATH_CHARS = re.compile(r'[<>:"/\\|?*\x00-\x1f]')


def sanitize_segment(name: str) -> str:
    cleaned = INVALID_PATH_CHARS.sub("_", name.strip())
    cleaned = cleaned.rstrip(". ")
    return cleaned or "_"


def read_compact_index(buf: io.BytesIO) -> int:
    b0 = buf.read(1)[0]
    neg = b0 & 0x80
    val = b0 & 0x3F
    if b0 & 0x40:
        b1 = buf.read(1)[0]
        val |= (b1 & 0x7F) << 6
        if b1 & 0x80:
            b2 = buf.read(1)[0]
            val |= (b2 & 0x7F) << 13
            if b2 & 0x80:
                b3 = buf.read(1)[0]
                val |= (b3 & 0x7F) << 20
                if b3 & 0x80:
                    b4 = buf.read(1)[0]
                    val |= b4 << 27
    return -val if neg else val


def classify_package_folder(pkg_name: str, ext: str) -> str:
    low = pkg_name.lower()
    if ext == ".u":
        return "_System_Other"
    for prefix, folder in LEVEL_PREFIX_RULES:
        if low.startswith(prefix):
            return folder
    if low in SYSTEM_OTHER_PACKAGES:
        return "_System_Other"
    return "_Shared"


@dataclass
class UmdArchive:
    path: Path
    entries: dict[str, tuple[int, int]] = field(default_factory=dict)

    @classmethod
    def open(cls, path: Path) -> "UmdArchive":
        arc = cls(path=path)
        with path.open("rb") as f:
            f.seek(-20, os.SEEK_END)
            magic, dir_off, _file_sz, _ver, _unk = struct.unpack("<5I", f.read(20))
            if magic != UMD_MAGIC:
                raise ValueError(f"Unexpected UMD magic {magic:#x} in {path}")
            f.seek(dir_off)
            count = read_compact_index(f)
            for _ in range(count):
                slen = read_compact_index(f)
                raw_name = f.read(slen).rstrip(b"\x00").decode("latin1")
                off, sz, _flags = struct.unpack("<3I", f.read(12))
                arc.entries[raw_name.replace("/", "\\")] = (off, sz)
        return arc

    def read_entry(self, rel_path: str) -> bytes:
        off, sz = self.entries[rel_path]
        with self.path.open("rb") as f:
            f.seek(off)
            return f.read(sz)


@dataclass
class ExportEntry:
    index: int  # 1-based Unreal export index
    class_name: str
    outer_idx: int
    name: str
    flags: int
    serial_size: int
    serial_offset: int


@dataclass
class ImportEntry:
    index: int  # negative 1-based Unreal import index (-1, -2, ...)
    class_pkg: str
    class_name: str
    outer_idx: int
    name: str


@dataclass
class UnrealPackage:
    pkg_name: str
    source_path: str
    ext: str
    version: int
    licensee: int
    names: list[str]
    imports: list[ImportEntry]
    exports: list[ExportEntry]
    data: bytes

    def export_group(self, exp: ExportEntry) -> str:
        parts: list[str] = []
        cur = exp.outer_idx
        while cur > 0:
            parent = self.exports[cur - 1]
            parts.append(parent.name)
            cur = parent.outer_idx
        return ".".join(reversed(parts))

    def export_full_name(self, exp: ExportEntry) -> str:
        grp = self.export_group(exp)
        return f"{self.pkg_name}.{grp}.{exp.name}" if grp else f"{self.pkg_name}.{exp.name}"

    def import_full_name(self, imp: ImportEntry) -> str:
        parts: list[str] = [imp.name]
        cur = imp.outer_idx
        while cur < 0:
            parent = self.imports[-cur - 1]
            parts.append(parent.name)
            cur = parent.outer_idx
        return ".".join(reversed(parts))

    def resolve_ref(self, ref_idx: int) -> tuple[str, str] | None:
        """Returns (class_name, full_unreal_name) or None."""
        if ref_idx == 0:
            return None
        if ref_idx < 0:
            i = -ref_idx - 1
            if i >= len(self.imports):
                return None
            imp = self.imports[i]
            return (imp.class_name, self.import_full_name(imp))
        i = ref_idx - 1
        if i >= len(self.exports):
            return None
        exp = self.exports[i]
        return (exp.class_name, self.export_full_name(exp))


def parse_unreal_package(pkg_name: str, source_path: str, ext: str, data: bytes) -> UnrealPackage | None:
    buf = io.BytesIO(data)
    if len(data) < 48:
        return None
    sig, ver, lic = struct.unpack("<IHH", buf.read(8))
    if sig != UPKG_MAGIC:
        return None
    u32s = struct.unpack("<10I", buf.read(40))
    if u32s[8] == SCCT_HEADER_MARKER:
        is_scct40 = True
        _flags, ncnt, noff, ecnt, eoff, icnt, ioff = u32s[1:8]
    elif u32s[7] == SCCT_HEADER_MARKER:
        is_scct40 = False
        _flags, ncnt, noff, ecnt, eoff, icnt, ioff = u32s[0:7]
    else:
        return None

    buf.seek(noff)
    names: list[str] = []
    for _ in range(ncnt):
        n = buf.read(1)[0]
        raw = buf.read(n + 1) if is_scct40 else buf.read(n)
        names.append(raw.rstrip(b"\x00").decode("latin1", errors="replace"))
        buf.read(4)

    buf.seek(ioff)
    imports: list[ImportEntry] = []
    for idx in range(icnt):
        cpkg = read_compact_index(buf)
        cname = read_compact_index(buf)
        outer = struct.unpack("<i", buf.read(4))[0]
        oname = read_compact_index(buf)
        imports.append(
            ImportEntry(
                index=-(idx + 1),
                class_pkg=names[cpkg],
                class_name=names[cname],
                outer_idx=outer,
                name=names[oname],
            )
        )

    buf.seek(eoff)
    exports: list[ExportEntry] = []
    for idx in range(ecnt):
        cidx = read_compact_index(buf)
        _sidx = read_compact_index(buf)
        outer = struct.unpack("<i", buf.read(4))[0]
        oname = read_compact_index(buf)
        oflags = struct.unpack("<I", buf.read(4))[0]
        ssz = read_compact_index(buf)
        soff = read_compact_index(buf) if ssz > 0 else 0
        if cidx == 0:
            cname = "Class"
        elif cidx < 0:
            cname = imports[-cidx - 1].name
        else:
            cname = f"Export#{cidx}"
        exports.append(
            ExportEntry(
                index=idx + 1,
                class_name=cname,
                outer_idx=outer,
                name=names[oname],
                flags=oflags,
                serial_size=ssz,
                serial_offset=soff,
            )
        )

    return UnrealPackage(
        pkg_name=pkg_name,
        source_path=source_path,
        ext=ext,
        version=ver,
        licensee=lic,
        names=names,
        imports=imports,
        exports=exports,
        data=data,
    )


def parse_property_stream(buf: io.BytesIO, end: int, names: list[str]) -> list[tuple[str, int, str | None, int, Any]] | None:
    props: list[tuple[str, int, str | None, int, Any]] = []
    size_map = {0: 1, 1: 2, 2: 4, 3: 12, 4: 16}
    while buf.tell() < end:
        ni = read_compact_index(buf)
        if ni < 0 or ni >= len(names):
            return None
        pname = names[ni]
        if pname == "None":
            return props
        info = buf.read(1)[0]
        ptype = info & 0x0F
        psize_bits = (info >> 4) & 0x07
        is_arr = (info >> 7) & 1
        sname = names[read_compact_index(buf)] if ptype == 10 else None
        if psize_bits in size_map:
            psz = size_map[psize_bits]
        elif psize_bits == 5:
            psz = buf.read(1)[0]
        elif psize_bits == 6:
            psz = struct.unpack("<H", buf.read(2))[0]
        else:
            psz = struct.unpack("<I", buf.read(4))[0]

        if ptype == 3:  # BoolProperty: size byte still present (0), is_arr holds bool value
            if psz > 0:
                buf.read(psz)
            props.append((pname, ptype, sname, 0, bool(is_arr)))
            continue

        arr_idx = 0
        if is_arr:
            b = buf.read(1)[0]
            if b < 128:
                arr_idx = b
            elif b < 192:
                arr_idx = ((b & 0x3F) << 8) | buf.read(1)[0]
            else:
                arr_idx = (
                    ((b & 0x3F) << 24)
                    | (buf.read(1)[0] << 16)
                    | (buf.read(1)[0] << 8)
                    | buf.read(1)[0]
                )
        pdata = buf.read(psz)
        props.append((pname, ptype, sname, arr_idx, pdata))
    return None


def parse_object_properties(pkg: UnrealPackage, exp: ExportEntry) -> tuple[list[tuple[str, int, str | None, int, Any]] | None, int]:
    buf = io.BytesIO(pkg.data[exp.serial_offset : exp.serial_offset + exp.serial_size])
    if exp.flags & 0x02000000:  # RF_HasStack
        read_compact_index(buf)
        read_compact_index(buf)
        buf.read(12)
        read_compact_index(buf)
    props = parse_property_stream(buf, exp.serial_size, pkg.names)
    return props, buf.tell()


def build_dds_bytes(w: int, h: int, fourcc: bytes, raw: bytes) -> bytes:
    hdr = bytearray(128)
    hdr[0:4] = b"DDS "
    struct.pack_into("<I", hdr, 4, 124)       # dwSize
    struct.pack_into("<I", hdr, 8, 0x1007)    # DDSD_CAPS | HEIGHT | WIDTH | PIXELFORMAT
    struct.pack_into("<I", hdr, 12, h)
    struct.pack_into("<I", hdr, 16, w)
    struct.pack_into("<I", hdr, 76, 32)       # ddspf.dwSize
    struct.pack_into("<I", hdr, 80, 0x4)      # DDPF_FOURCC
    hdr[84:88] = fourcc
    struct.pack_into("<I", hdr, 108, 0x1000)  # DDSCAPS_TEXTURE
    return bytes(hdr) + raw


def decode_texture_to_image(
    fmt: int,
    w: int,
    h: int,
    raw: bytes,
    palette: bytes | None,
    b_masked: bool,
    b_alpha: bool,
) -> Image.Image:
    if fmt == 3:  # TEXF_DXT1
        img = Image.open(io.BytesIO(build_dds_bytes(w, h, b"DXT1", raw)))
        img.load()
        return img
    if fmt == 7:  # TEXF_DXT3
        img = Image.open(io.BytesIO(build_dds_bytes(w, h, b"DXT3", raw)))
        img.load()
        return img
    if fmt == 8:  # TEXF_DXT5
        img = Image.open(io.BytesIO(build_dds_bytes(w, h, b"DXT5", raw)))
        img.load()
        return img
    if fmt == 5:  # TEXF_RGBA8 (D3DFMT_A8R8G8B8 -> BGRA bytes)
        has_nonzero_alpha = any(raw[i] != 0 for i in range(3, len(raw), 4))
        if has_nonzero_alpha or b_alpha:
            return Image.frombytes("RGBA", (w, h), raw, "raw", "BGRA")
        # Opaque BGRX (212 SCCT normal/diffuse textures store 0x00 in the unused X byte)
        return Image.frombytes("RGB", (w, h), raw, "raw", "BGRX")
    if fmt == 0:  # TEXF_P8 (palettized 8-bit)
        if palette is None:
            return Image.frombytes("L", (w, h), raw)
        # UE2 UPalette stores 256 FColor entries (R, G, B, A) with A=0 unused
        pal_rgb = bytearray()
        for i in range(256):
            off = i * 4
            if off + 3 < len(palette):
                pal_rgb.extend(palette[off : off + 3])
            else:
                pal_rgb.extend(b"\x00\x00\x00")
        img = Image.frombytes("P", (w, h), raw)
        img.putpalette(bytes(pal_rgb))
        if b_masked:
            rgba = img.convert("RGBA")
            px = bytearray(rgba.tobytes())
            for idx, p_idx in enumerate(raw):
                if p_idx == 0:
                    px[idx * 4 + 3] = 0
            return Image.frombytes("RGBA", (w, h), bytes(px))
        return img.convert("RGB")
    if fmt == 12:  # TEXF_DUDV16 (2-channel normal or signed V8U8 distortion map)
        # SCCT uses TEXF_DUDV16 for both unsigned 128-centered 2-channel normal maps (NPC_TEX)
        # and signed 0-centered V8U8 screen-space distortion maps (PixelShaderMaterial).
        near_zero = sum(1 for b in raw if b < 16 or b > 240)
        near_mid = sum(1 for b in raw if 112 <= b <= 144)
        is_signed = near_zero > near_mid
        rgb = bytearray(w * h * 3)
        for i in range(w * h):
            u = raw[i * 2]
            v = raw[i * 2 + 1]
            if is_signed:
                r = (struct.unpack_from("<b", raw, i * 2)[0] + 128) & 0xFF
                g = (struct.unpack_from("<b", raw, i * 2 + 1)[0] + 128) & 0xFF
                b = 255
            else:
                r = u
                g = v
                nx = (u / 127.5) - 1.0
                ny = (v / 127.5) - 1.0
                nz = math.sqrt(max(0.0, 1.0 - nx * nx - ny * ny))
                b = int(round((nz * 0.5 + 0.5) * 255.0))
            rgb[i * 3] = r
            rgb[i * 3 + 1] = g
            rgb[i * 3 + 2] = b
        return Image.frombytes("RGB", (w, h), bytes(rgb))
    if fmt == 2:  # TEXF_RGB16 (SCCT DepthMap is 16-bit unsigned linear ramp)
        return Image.frombytes("I;16", (w, h), raw)
    if fmt == 9:  # TEXF_G8
        return Image.frombytes("L", (w, h), raw)
    if fmt == 10:  # TEXF_G16
        return Image.frombytes("I;16", (w, h), raw)
    raise ValueError(f"Unsupported SCCT texture format {fmt} ({TEXTURE_FORMATS.get(fmt, 'UNKNOWN')})")


@dataclass
class TextureRecord:
    full_name: str
    short_name: str
    package: str
    group: str
    level_folder: str
    fmt: int
    fmt_name: str
    width: int
    height: int
    mip_count: int
    rel_png_path: str
    linked_hires: str | None = None
    anim_next: str | None = None
    b_masked: bool = False
    b_alpha: bool = False


def extract_palette_map(pkg: UnrealPackage) -> dict[int, bytes]:
    palettes: dict[int, bytes] = {}
    for exp in pkg.exports:
        if exp.class_name != "Palette":
            continue
        _props, rel = parse_object_properties(pkg, exp)
        buf = io.BytesIO(pkg.data[exp.serial_offset + rel : exp.serial_offset + exp.serial_size])
        count = read_compact_index(buf)
        palettes[exp.index] = buf.read(count * 4)
    return palettes


def decode_and_write_one(task: tuple[int, int, int, bytes, bytes | None, bool, bool, Path]) -> str | None:
    fmt, w, h, raw, palette, b_masked, b_alpha, dest = task
    try:
        img = decode_texture_to_image(fmt, w, h, raw, palette, b_masked, b_alpha)
        dest.parent.mkdir(parents=True, exist_ok=True)
        img.save(dest, format="PNG")
        return None
    except Exception as exc:
        return f"{dest}: {exc}"


def discover_game_dir(cli_game_dir: str | None) -> Path:
    if cli_game_dir:
        p = Path(cli_game_dir)
        if not (p / "System").is_dir():
            raise SystemExit(f"Invalid --game-dir (missing System/): {p}")
        return p

    repo_root = Path(__file__).resolve().parent.parent
    candidates = [
        repo_root / "build" / "game-validation",
        Path(r"D:\SteamLibrary\steamapps\common\Splintercell Chaos Theory"),
        Path(r"C:\Program Files (x86)\Steam\steamapps\common\Splintercell Chaos Theory"),
    ]
    for cand in candidates:
        if (cand / "System" / "dynamic-pc.umd").is_file() or (cand / "Data" / "Textures").is_dir():
            return cand
    raise SystemExit("Could not locate Splinter Cell: Chaos Theory installation. Pass --game-dir <path>.")


def load_all_packages(game_dir: Path) -> list[UnrealPackage]:
    """Loads all .utx, .usx, .ukx, .scl, and .u packages (loose files override dynamic-pc.umd)."""
    loaded: list[UnrealPackage] = []
    seen_rel_lower: set[str] = set()

    # 1. Loose files on disk first (matching EnhancedSCCT loose-first behavior)
    loose_globs = [
        ("Data/Textures", ".utx"),
        ("Data/StaticMeshes", ".usx"),
        ("Data/Animations", ".ukx"),
        ("Data/Maps", ".scl"),
        ("System", ".u"),
    ]
    for sub, ext in loose_globs:
        folder = game_dir / sub
        if not folder.is_dir():
            continue
        for fp in sorted(folder.iterdir()):
            if not fp.is_file() or fp.suffix.lower() != ext:
                continue
            rel = str(fp.relative_to(game_dir)).replace("/", "\\")
            seen_rel_lower.add(rel.lower())
            pkg = parse_unreal_package(fp.stem, rel, ext, fp.read_bytes())
            if pkg:
                loaded.append(pkg)

    # 2. Remaining packages from System/dynamic-pc.umd
    umd_path = game_dir / "System" / "dynamic-pc.umd"
    if umd_path.is_file():
        arc = UmdArchive.open(umd_path)
        for rel, (off, sz) in sorted(arc.entries.items()):
            ext = Path(rel).suffix.lower()
            if ext not in (".utx", ".usx", ".ukx"):
                continue
            if rel.lower() in seen_rel_lower:
                continue
            data = arc.read_entry(rel)
            pkg = parse_unreal_package(Path(rel).stem, f"dynamic-pc.umd::{rel}", ext, data)
            if pkg:
                loaded.append(pkg)

    return loaded


def parse_static_mesh_materials(pkg: UnrealPackage, exp: ExportEntry) -> list[tuple[int, str, str]]:
    """Returns list of (slot_index, material_class, full_material_name)."""
    props, _rel = parse_object_properties(pkg, exp)
    if not props:
        return []
    result: list[tuple[int, str, str]] = []
    for pname, ptype, _sname, _arr_idx, pdata in props:
        if pname == "Materials" and ptype == 9:
            mp = io.BytesIO(pdata)
            mcnt = read_compact_index(mp)
            for slot in range(mcnt):
                sprops = parse_property_stream(mp, len(pdata), pkg.names)
                if not sprops:
                    continue
                for sp in sprops:
                    if sp[0] == "Material" and sp[1] == 5:
                        ref = read_compact_index(io.BytesIO(sp[4]))
                        resolved = pkg.resolve_ref(ref)
                        if resolved:
                            result.append((slot, resolved[0], resolved[1]))
    return result


def parse_skeletal_mesh_materials(pkg: UnrealPackage, exp: ExportEntry) -> list[tuple[int, str, str]]:
    """Returns list of (slot_index, material_class, full_material_name) from main + fallback arrays."""
    _props, rel = parse_object_properties(pkg, exp)
    buf = io.BytesIO(pkg.data[exp.serial_offset + rel : exp.serial_offset + exp.serial_size])
    # UPrimitive: BoundingBox (25 bytes) + BoundingSphere (16 bytes) = 41 bytes
    # SCCT ULodMesh header: version(4) + unk(4) + unk(2) = 10 bytes
    if exp.serial_size - rel < 52:
        return []
    buf.seek(51)
    result: list[tuple[int, str, str]] = []
    seen_slots: set[tuple[int, str]] = set()
    for array_idx in range(2):  # 0 = primary materials, 1 = fallback (_fb) materials
        try:
            count = read_compact_index(buf)
            if count < 0 or count > 256:
                break
            for slot in range(count):
                ref = read_compact_index(buf)
                resolved = pkg.resolve_ref(ref)
                if resolved:
                    key = (slot, resolved[1].lower())
                    if key not in seen_slots:
                        seen_slots.add(key)
                        slot_num = slot if array_idx == 0 else slot + 1000
                        result.append((slot_num, resolved[0], resolved[1]))
        except Exception:
            break
    return result


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Extract all SCCT textures grouped by level and map every mesh to its materials and textures."
    )
    parser.add_argument("--game-dir", default=None, help="Path to SCCT game root (contains System/ and Data/)")
    parser.add_argument(
        "--out-dir",
        default=str(Path(__file__).resolve().parent.parent / "build" / "extracted_textures"),
        help="Destination folder for extracted PNG textures and CSV/JSON manifests",
    )
    parser.add_argument(
        "--workers",
        type=int,
        default=max(1, min(16, (os.cpu_count() or 4))),
        help="Number of parallel worker threads for PNG decoding/encoding",
    )
    parser.add_argument(
        "--skip-png",
        action="store_true",
        help="Skip writing PNG files and only regenerate CSV/JSON manifests",
    )
    args = parser.parse_args()

    t0 = time.perf_counter()
    game_dir = discover_game_dir(args.game_dir)
    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)

    print(f"Game directory : {game_dir}")
    print(f"Output folder  : {out_dir}")
    print("Loading SCCT packages...")
    packages = load_all_packages(game_dir)
    print(f"Loaded {len(packages)} Unreal packages in {time.perf_counter() - t0:.2f}s")

    # -------------------------------------------------------------------------
    # Pass 1: Extract all Textures & build Material -> (slot, target) graph
    # -------------------------------------------------------------------------
    textures_by_lower: dict[str, TextureRecord] = {}
    # material_edges[mat_lower] = (mat_full_name, mat_class, [(slot_name, target_lower)])
    material_edges: dict[str, tuple[str, str, list[tuple[str, str]]]] = {}
    decode_tasks: list[tuple[int, int, int, bytes, bytes | None, bool, bool, Path]] = []

    for pkg in packages:
        if pkg.ext not in (".utx", ".u"):
            continue
        level_folder = classify_package_folder(pkg.pkg_name, pkg.ext)
        palettes = extract_palette_map(pkg)

        for exp in pkg.exports:
            full_name = pkg.export_full_name(exp)
            low_name = full_name.lower()

            if exp.class_name == "Texture":
                props, rel = parse_object_properties(pkg, exp)
                if props is None:
                    continue
                pdict: dict[str, Any] = {}
                for pname, _ptype, _sname, _arr_idx, pval in props:
                    pdict[pname] = pval

                fmt = pdict["Format"][0] if "Format" in pdict else 0
                b_masked = bool(pdict.get("bMasked", False))
                b_alpha = bool(pdict.get("bAlphaTexture", False))

                pal_bytes: bytes | None = None
                if fmt == 0 and "Palette" in pdict:
                    pal_ref = read_compact_index(io.BytesIO(pdict["Palette"]))
                    pal_bytes = palettes.get(pal_ref)

                linked_hires: str | None = None
                if "LinkedHiResTexture" in pdict:
                    r = pkg.resolve_ref(read_compact_index(io.BytesIO(pdict["LinkedHiResTexture"])))
                    if r:
                        linked_hires = r[1]

                anim_next: str | None = None
                if "AnimNext" in pdict:
                    r = pkg.resolve_ref(read_compact_index(io.BytesIO(pdict["AnimNext"])))
                    if r:
                        anim_next = r[1]

                buf = io.BytesIO(pkg.data[exp.serial_offset + rel : exp.serial_offset + exp.serial_size])
                mip_count = read_compact_index(buf) if rel < exp.serial_size else 0
                if mip_count <= 0:
                    continue
                _skip_off = struct.unpack("<I", buf.read(4))[0]
                dsz = read_compact_index(buf)
                raw = buf.read(dsz)
                w, h = struct.unpack("<II", buf.read(8))

                group = pkg.export_group(exp)
                rel_parts = [sanitize_segment(level_folder), sanitize_segment(pkg.pkg_name)]
                if group:
                    rel_parts.extend(sanitize_segment(seg) for seg in group.split("."))
                rel_parts.append(f"{sanitize_segment(exp.name)}.png")
                rel_png = Path(*rel_parts)

                rec = TextureRecord(
                    full_name=full_name,
                    short_name=exp.name,
                    package=pkg.pkg_name,
                    group=group,
                    level_folder=level_folder,
                    fmt=fmt,
                    fmt_name=TEXTURE_FORMATS.get(fmt, f"UNKNOWN_{fmt}"),
                    width=w,
                    height=h,
                    mip_count=mip_count,
                    rel_png_path=rel_png.as_posix(),
                    linked_hires=linked_hires,
                    anim_next=anim_next,
                    b_masked=b_masked,
                    b_alpha=b_alpha,
                )
                textures_by_lower[low_name] = rec
                if not args.skip_png:
                    decode_tasks.append((fmt, w, h, raw, pal_bytes, b_masked, b_alpha, out_dir / rel_png))

            elif exp.class_name not in ("Palette", "Package", "Class", "Struct", "Function", "State"):
                props, _rel = parse_object_properties(pkg, exp)
                if not props:
                    continue
                edges: list[tuple[str, str]] = []
                for pname, ptype, _sname, arr_idx, pval in props:
                    if ptype == 5 and pname not in NON_TEXTURE_OBJ_PROPS:
                        ref = read_compact_index(io.BytesIO(pval))
                        resolved = pkg.resolve_ref(ref)
                        if resolved:
                            slot_label = f"{pname}[{arr_idx}]" if pname in ("Faces", "Materials") else pname
                            edges.append((slot_label, resolved[1].lower()))
                if edges:
                    material_edges[low_name] = (full_name, exp.class_name, edges)

    print(f"Discovered {len(textures_by_lower)} textures and {len(material_edges)} material definitions.")

    # Decode & write PNGs in parallel
    decode_errors: list[str] = []
    if decode_tasks:
        t_dec = time.perf_counter()
        print(f"Decoding and saving {len(decode_tasks)} PNG textures using {args.workers} threads...")
        with concurrent.futures.ThreadPoolExecutor(max_workers=args.workers) as pool:
            for err in pool.map(decode_and_write_one, decode_tasks):
                if err:
                    decode_errors.append(err)
        print(
            f"Saved {len(decode_tasks) - len(decode_errors)} PNGs "
            f"({len(decode_errors)} errors) in {time.perf_counter() - t_dec:.2f}s"
        )
        for e in decode_errors[:10]:
            print(f"  ERROR: {e}", file=sys.stderr)

    # -------------------------------------------------------------------------
    # Pass 2: Resolve Material -> Textures recursively (including LinkedHiRes & AnimNext)
    # -------------------------------------------------------------------------
    def resolve_material_textures(
        mat_lower: str,
        visited: set[str] | None = None,
        slot_prefix: str = "",
    ) -> list[tuple[str, TextureRecord]]:
        if visited is None:
            visited = set()
        if mat_lower in visited:
            return []
        visited.add(mat_lower)

        found: list[tuple[str, TextureRecord]] = []
        if mat_lower in textures_by_lower:
            tex = textures_by_lower[mat_lower]
            found.append((slot_prefix or "Texture", tex))
            if tex.linked_hires and tex.linked_hires.lower() in textures_by_lower:
                found.append((f"{slot_prefix or 'Texture'}.HiRes", textures_by_lower[tex.linked_hires.lower()]))
            if tex.anim_next and tex.anim_next.lower() not in visited:
                found.extend(resolve_material_textures(tex.anim_next.lower(), visited, f"{slot_prefix or 'Texture'}.Anim"))
            return found

        entry = material_edges.get(mat_lower)
        if not entry:
            return []
        _mfull, _mcls, edges = entry
        for slot_name, target_lower in edges:
            next_prefix = f"{slot_prefix}.{slot_name}" if slot_prefix else slot_name
            found.extend(resolve_material_textures(target_lower, visited, next_prefix))
        return found

    # -------------------------------------------------------------------------
    # Pass 3: Extract all Meshes (StaticMesh & SkeletalMesh) and their materials
    # -------------------------------------------------------------------------
    # mesh_catalog[mesh_lower] = (mesh_type, mesh_full_name, owning_folder, [(slot, mat_class, mat_full_name)])
    mesh_catalog: dict[str, tuple[str, str, str, list[tuple[int, str, str]]]] = {}
    for pkg in packages:
        if pkg.ext not in (".usx", ".ukx", ".scl", ".u"):
            continue
        owning = pkg.pkg_name if pkg.ext == ".scl" else classify_package_folder(pkg.pkg_name, pkg.ext)
        for exp in pkg.exports:
            if exp.class_name == "StaticMesh":
                mfull = pkg.export_full_name(exp)
                mats = parse_static_mesh_materials(pkg, exp)
                mesh_catalog[mfull.lower()] = ("StaticMesh", mfull, owning, mats)
            elif exp.class_name == "SkeletalMesh":
                mfull = pkg.export_full_name(exp)
                mats = parse_skeletal_mesh_materials(pkg, exp)
                mesh_catalog[mfull.lower()] = ("SkeletalMesh", mfull, owning, mats)

    print(f"Cataloged {len(mesh_catalog)} meshes (StaticMesh + SkeletalMesh).")

    # -------------------------------------------------------------------------
    # Pass 4: Map every Level (.scl) -> Meshes + BSP/Actor Materials -> Textures
    # -------------------------------------------------------------------------
    level_rows: dict[str, list[dict[str, Any]]] = collections.defaultdict(list)
    texture_used_by_meshes: dict[str, set[str]] = collections.defaultdict(set)
    texture_used_by_levels: dict[str, set[str]] = collections.defaultdict(set)

    # First record mesh->texture links for ALL cataloged meshes (even ones in shared/unreferenced packages)
    all_mesh_rows: list[dict[str, Any]] = []
    for mlow, (mtype, mfull, owning, mats) in sorted(mesh_catalog.items()):
        for slot_idx, mcls, mname in mats:
            tex_list = resolve_material_textures(mname.lower())
            for tslot, tex in tex_list:
                texture_used_by_meshes[tex.full_name.lower()].add(mfull)
                all_mesh_rows.append(
                    {
                        "owning_folder": owning,
                        "mesh_type": mtype,
                        "mesh_name": mfull,
                        "material_slot": slot_idx,
                        "material_class": mcls,
                        "material_name": mname,
                        "texture_slot": tslot,
                        "texture_name": tex.full_name,
                        "texture_short_name": tex.short_name,
                        "texture_format": tex.fmt_name,
                        "width": tex.width,
                        "height": tex.height,
                        "texture_path": tex.rel_png_path,
                    }
                )

    # Now trace each .scl level's imports & embedded StaticMeshes
    level_stats: dict[str, dict[str, Any]] = {}
    for pkg in sorted(packages, key=lambda p: p.pkg_name.lower()):
        if pkg.ext != ".scl" or pkg.pkg_name.lower() == "menu":
            continue
        lvl = pkg.pkg_name
        seen_row_keys: set[tuple[str, str, str, str]] = set()

        def add_level_mesh(mlow: str) -> None:
            item = mesh_catalog.get(mlow)
            if not item:
                return
            mtype, mfull, _owning, mats = item
            for slot_idx, mcls, mname in mats:
                for tslot, tex in resolve_material_textures(mname.lower()):
                    rkey = (mfull.lower(), mname.lower(), tslot, tex.full_name.lower())
                    if rkey in seen_row_keys:
                        continue
                    seen_row_keys.add(rkey)
                    texture_used_by_levels[tex.full_name.lower()].add(lvl)
                    level_rows[lvl].append(
                        {
                            "level": lvl,
                            "mesh_type": mtype,
                            "mesh_name": mfull,
                            "material_slot": slot_idx,
                            "material_class": mcls,
                            "material_name": mname,
                            "texture_slot": tslot,
                            "texture_name": tex.full_name,
                            "texture_short_name": tex.short_name,
                            "texture_format": tex.fmt_name,
                            "width": tex.width,
                            "height": tex.height,
                            "texture_path": tex.rel_png_path,
                        }
                    )

        # Embedded StaticMeshes in .scl
        for exp in pkg.exports:
            if exp.class_name == "StaticMesh":
                add_level_mesh(pkg.export_full_name(exp).lower())

        # Imported StaticMeshes, SkeletalMeshes, and direct Materials/Textures (BSP, Brushes, Actor Skins, Decals, Projectors)
        for imp in pkg.imports:
            ifull = pkg.import_full_name(imp)
            ilow = ifull.lower()
            if imp.class_name in ("StaticMesh", "SkeletalMesh"):
                add_level_mesh(ilow)
            elif ilow in material_edges or ilow in textures_by_lower:
                for tslot, tex in resolve_material_textures(ilow):
                    rkey = (f"{lvl}.LevelDirect", ilow, tslot, tex.full_name.lower())
                    if rkey in seen_row_keys:
                        continue
                    seen_row_keys.add(rkey)
                    texture_used_by_levels[tex.full_name.lower()].add(lvl)
                    level_rows[lvl].append(
                        {
                            "level": lvl,
                            "mesh_type": "LevelBSPOrActor",
                            "mesh_name": f"{lvl}.LevelDirect",
                            "material_slot": 0,
                            "material_class": imp.class_name,
                            "material_name": ifull,
                            "texture_slot": tslot,
                            "texture_name": tex.full_name,
                            "texture_short_name": tex.short_name,
                            "texture_format": tex.fmt_name,
                            "width": tex.width,
                            "height": tex.height,
                            "texture_path": tex.rel_png_path,
                        }
                    )

        # Write per-level mesh_textures.csv & mesh_textures.json inside each level subfolder
        lvl_dir = out_dir / sanitize_segment(lvl)
        lvl_dir.mkdir(parents=True, exist_ok=True)
        rows = level_rows[lvl]
        csv_path = lvl_dir / "mesh_textures.csv"
        fieldnames = [
            "level",
            "mesh_type",
            "mesh_name",
            "material_slot",
            "material_class",
            "material_name",
            "texture_slot",
            "texture_name",
            "texture_short_name",
            "texture_format",
            "width",
            "height",
            "texture_path",
        ]
        with csv_path.open("w", newline="", encoding="utf-8") as cf:
            writer = csv.DictWriter(cf, fieldnames=fieldnames)
            writer.writeheader()
            writer.writerows(rows)

        # Compact per-mesh JSON index for easy programmatic lookup
        meshes_json: dict[str, dict[str, Any]] = {}
        for r in rows:
            m = meshes_json.setdefault(
                r["mesh_name"],
                {"mesh_type": r["mesh_type"], "materials": {}},
            )
            mat_entry = m["materials"].setdefault(
                r["material_name"],
                {"material_class": r["material_class"], "textures": []},
            )
            mat_entry["textures"].append(
                {
                    "slot": r["texture_slot"],
                    "name": r["texture_name"],
                    "short_name": r["texture_short_name"],
                    "format": r["texture_format"],
                    "width": r["width"],
                    "height": r["height"],
                    "path": r["texture_path"],
                }
            )
        (lvl_dir / "mesh_textures.json").write_text(
            json.dumps(meshes_json, indent=2), encoding="utf-8"
        )

        own_tex_cnt = sum(1 for t in textures_by_lower.values() if t.level_folder == lvl)
        ref_tex_cnt = len({r["texture_name"].lower() for r in rows})
        level_stats[lvl] = {
            "owned_textures": own_tex_cnt,
            "referenced_textures_total": ref_tex_cnt,
            "meshes_with_textures": len(meshes_json),
            "mesh_texture_links": len(rows),
        }

    # -------------------------------------------------------------------------
    # Pass 5: Write global manifests at output root
    # -------------------------------------------------------------------------
    with (out_dir / "all_textures.csv").open("w", newline="", encoding="utf-8") as cf:
        fieldnames = [
            "full_name",
            "short_name",
            "package",
            "group",
            "level_folder",
            "format",
            "width",
            "height",
            "mip_count",
            "linked_hires",
            "used_in_levels",
            "mesh_count",
            "texture_path",
        ]
        writer = csv.DictWriter(cf, fieldnames=fieldnames)
        writer.writeheader()
        for tlow, tex in sorted(textures_by_lower.items()):
            writer.writerow(
                {
                    "full_name": tex.full_name,
                    "short_name": tex.short_name,
                    "package": tex.package,
                    "group": tex.group,
                    "level_folder": tex.level_folder,
                    "format": tex.fmt_name,
                    "width": tex.width,
                    "height": tex.height,
                    "mip_count": tex.mip_count,
                    "linked_hires": tex.linked_hires or "",
                    "used_in_levels": ";".join(sorted(texture_used_by_levels.get(tlow, set()))),
                    "mesh_count": len(texture_used_by_meshes.get(tlow, set())),
                    "texture_path": tex.rel_png_path,
                }
            )

    with (out_dir / "all_mesh_textures.csv").open("w", newline="", encoding="utf-8") as cf:
        fieldnames = [
            "owning_folder",
            "mesh_type",
            "mesh_name",
            "material_slot",
            "material_class",
            "material_name",
            "texture_slot",
            "texture_name",
            "texture_short_name",
            "texture_format",
            "width",
            "height",
            "texture_path",
        ]
        writer = csv.DictWriter(cf, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(all_mesh_rows)

    folder_counts = collections.Counter(t.level_folder for t in textures_by_lower.values())
    format_counts = collections.Counter(t.fmt_name for t in textures_by_lower.values())
    summary = {
        "game_dir": str(game_dir),
        "out_dir": str(out_dir),
        "total_packages_parsed": len(packages),
        "total_textures_extracted": len(textures_by_lower),
        "decode_errors": len(decode_errors),
        "total_meshes_cataloged": len(mesh_catalog),
        "total_mesh_texture_links": len(all_mesh_rows),
        "textures_by_format": dict(sorted(format_counts.items())),
        "textures_by_folder": dict(sorted(folder_counts.items())),
        "levels": level_stats,
    }
    (out_dir / "summary.json").write_text(json.dumps(summary, indent=2), encoding="utf-8")

    print(f"\nDone in {time.perf_counter() - t0:.2f}s!")
    print(f"  Total textures : {len(textures_by_lower)}")
    print(f"  Total meshes   : {len(mesh_catalog)}")
    print(f"  Mesh->Tex rows : {len(all_mesh_rows)}")
    print(f"  Decode errors  : {len(decode_errors)}")
    return 1 if decode_errors else 0


if __name__ == "__main__":
    raise SystemExit(main())
