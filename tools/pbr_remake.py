"""Remake SCCT diffuse textures as modern PBR sets.

Codex image generation makes a de-lit albedo and a pixel-aligned height map
for each original diffuse; this script derives normal, roughness and
metalness and writes the loader layout:

  build/pbr_textures/<Package>/<Group...>/<Name>_{albedo,height,normal,roughness,metalness}.png
  build/pbr_textures/<Package>/<Group...>/<Name>.pbr.json

Steps (each restartable):
  python tools/pbr_remake.py plan                 # build build/pbr_raw/jobs.json
  python tools/pbr_remake.py run --workers 5      # Codex generation + finalize, resumes
  python tools/pbr_remake.py finalize [--all]     # re-derive maps from the raw store
  python tools/pbr_remake.py status

Raw Codex output is kept in build/pbr_raw/<job>/ so the derived maps can be
re-made (e.g. a different normal convention) without generating again.
"""
from __future__ import annotations

import argparse
import colorsys
import csv
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import threading
import time
import traceback
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "build" / "extracted_textures"
RAW = ROOT / "build" / "pbr_raw"
OUT = ROOT / "build" / "pbr_textures"
JOBS = RAW / "jobs.json"

# Single-player levels, in the order they are generated.
SP_LEVELS = ["01_Lighthouse", "02_CargoShip", "03_Bank", "04_Penthouse", "05_Displace01",
             "06_Hokkaido", "07_Battery", "08_SeoulOne", "09_SeoulTwo", "10_Bathhouse",
             "11_KokuboSosho"]
SKIP_CLASSES = {"SCX_particle_material", "SCX_glow_material", "Cubemap"}
BASE_SLOT = re.compile(r"^(?P<pre>(?:.*\.)?)Base(?:\.HiRes|\.Anim)*$")
CHAR_PKG = re.compile(r"NPC|Sam|VILAIN|Character|Heros", re.I)
TINY = 32          # long side <= this: procedural upscale, no generation
BATCH = 4          # textures per Codex session
MAX_TRIES = 3
ROUGHNESS = True     # every set gets one (user, 2026-12-09); the street sheen lost before was the shader dropping
                     # rain and reflection smoothing under the map (pt_shared.hlsli LooseSpecular, fixed)
METALNESS = True     # every set gets one, black where nothing is bare metal
FIT_HEIGHT = False   # off (user, 2026-12-09: "DO NOT DO ANY ADJUSTMENT ... generate maps as is"): the height map is
                     # Codex's as generated, only resized; no stretch, tile blend or fit to the normal map, no
                     # relief_depth (the ini's LooseReliefDepth x ReliefDepth set the depth). On: relief_height
MATCH_COLOUR = True  # pull the new albedo's mean colour toward the original's
NORMAL_DX = True
# Mean tilt (|xy| of the unit normal) of the height detail laid over the original normal map.
# The authored SCCT normal maps average about 0.03. Env PBR_DETAIL_SCALE scales all three (sweeps).
DETAIL_TILT = {k: v * float(os.environ.get("PBR_DETAIL_SCALE", "1"))
               for k, v in {"surface": 0.06, "prop": 0.035, "character": 0.025}.items()}
HEIGHT_BLUR = 0.8  # Gaussian sigma in texels at 512, before the slopes are taken   # DirectX (+Y down), what the loose-asset loader expects (docs/LooseAssetLoader.md)

log_lock = threading.Lock()
RUN_ID = time.strftime("%m%d%H%M%S")


def log(msg: str) -> None:
    line = time.strftime("%H:%M:%S ") + msg
    with log_lock:
        print(line, flush=True)
        with open(RAW / "run.log", "a", encoding="utf-8") as f:
            f.write(line + "\n")


# --------------------------------------------------------------------- plan

def seam_ratio(img: Image.Image) -> float:
    """Wrap-seam difference relative to interior neighbour difference (1 = seamless)."""
    a = np.asarray(img.convert("RGB"), dtype=np.float32)
    if a.shape[0] < 8 or a.shape[1] < 8:
        return 1.0
    inner_x = np.abs(np.diff(a, axis=1)).mean() + 1e-3
    inner_y = np.abs(np.diff(a, axis=0)).mean() + 1e-3
    sx = np.abs(a[:, 0] - a[:, -1]).mean() / inner_x
    sy = np.abs(a[0] - a[-1]).mean() / inner_y
    return float(max(sx, sy))


def describe(name: str, group: str, pkg: str, level: str) -> str:
    words = re.sub(r"(_LGH|_CRG|_BNK|_PEN|_DIS|_HOK|_BAT|_SEO|_SE2|_BTH|_KOK|_[A-Z]{3})?_?(D|HI|D_HI)$", "", name)
    words = re.sub(r"[_\-]+", " ", re.sub(r"([a-z])([A-Z])", r"\1 \2", words)).strip()
    grp = re.sub(r"^[A-Z]_", "", group).replace("_", " ")
    where = level.split("_", 1)[-1] if level != "_Shared" else "shared/characters"
    return f"'{words}' (group '{grp}', level '{where}')"


def plan(args) -> None:
    tex = {}
    with open(SRC / "all_textures.csv", encoding="utf-8") as f:
        for r in csv.DictReader(f):
            tex[r["full_name"]] = r
    uses: dict[str, dict] = {}
    for lv in SP_LEVELS:
        rows = list(csv.DictReader(open(SRC / lv / "mesh_textures.csv", encoding="utf-8")))
        by_mat: dict[str, dict[str, str]] = {}
        for r in rows:
            by_mat.setdefault(r["material_name"], {})[r["texture_slot"]] = r["texture_name"]
        for r in rows:
            m = BASE_SLOT.match(r["texture_slot"])
            if not m or r["material_class"] in SKIP_CLASSES:
                continue
            tn = r["texture_name"]
            t = tex.get(tn)
            if not t or t["texture_path"].startswith("_System_Other"):
                continue
            u = uses.setdefault(tn, {"levels": set(), "classes": set(), "mesh_types": set(),
                                      "meshes": set(), "spec": None, "normal": None, "height": None})
            u["levels"].add(lv)
            u["classes"].add(r["material_class"])
            u["mesh_types"].add(r["mesh_type"])
            if len(u["meshes"]) < 4:
                u["meshes"].add(r["mesh_name"].split(".")[-1])
            slots = by_mat.get(r["material_name"], {})
            pre = m.group("pre")
            for key, slot in (("spec", "SpecularMask"), ("normal", "Normal"), ("height", "HeightMap")):
                cand = slots.get(pre + slot + ".HiRes") or slots.get(pre + slot)
                if cand and cand in tex and not u[key]:
                    u[key] = tex[cand]["texture_path"]

    jobs: dict[str, dict] = {}
    for tn, u in uses.items():
        t = tex[tn]
        hi = t.get("linked_hires") or ""
        src_name = hi if hi in tex else tn
        src_path = tex[src_name]["texture_path"]
        data = (SRC / src_path).read_bytes()
        key = hashlib.sha1(data).hexdigest()[:16]
        j = jobs.get(key)
        if j is None:
            img = Image.open(SRC / src_path)
            w, h = img.size
            rgba = img.convert("RGBA")
            alpha = np.asarray(rgba)[..., 3]
            has_alpha = bool(alpha.min() < 250)
            st = tex[src_name]
            char = bool(CHAR_PKG.search(st["package"])) or "SkeletalMesh" in u["mesh_types"]
            ratio = seam_ratio(rgba)
            if char:
                kind = "character"
            elif ratio < 1.6 or ("LevelBSPOrActor" in u["mesh_types"] and ratio < 2.5):
                kind = "surface"
            else:
                kind = "prop"
            j = jobs[key] = {
                "key": key, "source": src_path, "source_name": src_name, "size": [w, h],
                "has_alpha": has_alpha, "kind": kind, "seam_ratio": round(ratio, 2),
                "tiny": max(w, h) <= TINY, "names": [], "levels": set(), "classes": set(),
                "meshes": set(), "spec": None, "normal": None, "height": None,
                "desc": describe(st["short_name"], st["group"], st["package"], st["level_folder"]),
            }
        for n in {tn, src_name}:
            if n not in j["names"]:
                j["names"].append(n)
        j["levels"] |= u["levels"]
        j["classes"] |= u["classes"]
        j["meshes"] |= u["meshes"]
        j["spec"] = j["spec"] or u["spec"]
        j["normal"] = j["normal"] or u["normal"]
        j["height"] = j["height"] or u["height"]

    def prio(j):
        lv = min((SP_LEVELS.index(l) for l in j["levels"]), default=99)
        if "01_Lighthouse" in j["levels"]:
            p = 0
        elif j["source"].startswith("_Shared/ESam_TEX"):
            p = 1
        else:
            p = 2 + lv
        return (p, -max(j["size"]), j["key"])

    out = []
    for j in sorted(jobs.values(), key=prio):
        j["priority"] = prio(j)[0]
        j["outputs"] = []
        for n in j["names"]:
            t = tex[n]
            out_dir = Path(t["package"], *t["group"].split(".")) if t["group"] else Path(t["package"])
            j["outputs"].append({"name": n, "dir": out_dir.as_posix(), "short": t["short_name"]})
        for k in ("levels", "classes", "meshes"):
            j[k] = sorted(j[k])
        out.append(j)
    RAW.mkdir(parents=True, exist_ok=True)
    JOBS.write_text(json.dumps(out, indent=1), encoding="utf-8")
    gen = sum(1 for j in out if not j["tiny"])
    print(f"{len(out)} jobs ({gen} to generate, {len(out) - gen} tiny), "
          f"{sum(len(j['names']) for j in out)} texture names -> {JOBS}")
    from collections import Counter
    print(Counter(j["kind"] for j in out), Counter(j["priority"] for j in out))


# ----------------------------------------------------------------- finalize

def target_size(w: int, h: int) -> tuple[int, int]:
    long_ = min(1024, max(512, 2 * max(w, h)))
    s = long_ / max(w, h)
    return max(1, round(w * s)), max(1, round(h * s))


def wrap_blend(a: np.ndarray, frac: float = 0.08) -> np.ndarray:
    """Make an image tile seamlessly by blending its edges with its half-rolled self."""
    h, w = a.shape[:2]
    r = np.roll(np.roll(a, h // 2, 0), w // 2, 1)

    def ramp(n):
        b = max(2, int(n * frac))
        t = np.ones(n, np.float32)
        x = np.arange(b, dtype=np.float32) / b
        s = 1 - (x * x * (3 - 2 * x))
        t = np.zeros(n, np.float32)
        t[:b] = s
        t[n - b:] = s[::-1]
        return t
    m = np.maximum(ramp(h)[:, None], ramp(w)[None, :])
    if a.ndim == 3:
        m = m[..., None]
    return a * (1 - m) + r * m


def gaussian(a: np.ndarray, sigma: float, mode: str) -> np.ndarray:
    """Separable Gaussian blur of a 2-D float array; mode 'wrap' or 'edge' at the borders."""
    if sigma <= 0.05:
        return a
    r = max(1, int(np.ceil(sigma * 3)))
    k = np.exp(-0.5 * (np.arange(-r, r + 1) / sigma) ** 2)
    k /= k.sum()
    p = np.pad(a, ((0, 0), (r, r)), mode=mode)
    a = sum(k[i] * p[:, i:i + a.shape[1]] for i in range(2 * r + 1))
    p = np.pad(a, ((r, r), (0, 0)), mode=mode)
    return sum(k[i] * p[i:i + a.shape[0], :] for i in range(2 * r + 1))


def stretch(h: np.ndarray) -> np.ndarray:
    """Centre on the median, stretch the 1..99 percentile range to 0..1."""
    lo, med, hi = np.percentile(h, [1, 50, 99])
    return np.clip(0.5 + (h - med) / max(hi - lo, 1e-6), 0, 1)


def game_height(j: dict, size) -> np.ndarray | None:
    """The material's own height map (its HeightMap slot), 0..1, from whichever of red or alpha carries it."""
    if not j.get("height") or not (SRC / j["height"]).exists():
        return None
    a = np.asarray(Image.open(SRC / j["height"]).convert("RGBA").resize(size, Image.BILINEAR), np.float32) / 255.0
    h = a[..., 0] if a[..., 0].std() >= a[..., 3].std() else a[..., 3]
    return h if h.std() > 1e-3 else None


def drop_long_waves(h: np.ndarray, longest: float = 32.0) -> np.ndarray:
    """Waves longer than `longest` texels faded out (halved at it): swells the shading never shows, which the
    relief would trace as blots in grazing light. The tracer did this itself before it took sets as given."""
    H, W = h.shape
    lam = (2 * np.pi / min(longest, max(W, H))) ** 2
    wx = 2 * np.pi * np.fft.fftfreq(W)
    wy = 2 * np.pi * np.fft.fftfreq(H)
    d2 = 4 * (np.sin(wx[None, :] / 2) ** 2 + np.sin(wy[:, None] / 2) ** 2)
    return np.real(np.fft.ifft2(np.fft.fft2(h) * (d2 / (d2 + lam)))).astype(np.float32)


def relief_height(j: dict, nd: np.ndarray, hs: np.ndarray, lum: np.ndarray, tw: int, th: int, mode: str):
    """The height map the traced relief reads, white the top, and its depth (relief_depth: black to white as a
    share of the map's size). The tracer takes a set's height as given (2026-12-09), so it must agree with the
    set's normal map here: the game's own height map where the material has one, the Codex height and the
    original diffuse's brightness at three scales, weighted by least squares so their slopes match the set
    normal's (read as DirectX, as its .pbr.json says); no normal-map integration. The weights are in texels
    of height, so the depth comes out of the fit. Returns (height 0..1, relief_depth, fit)."""
    nz = np.maximum(nd[..., 2], 0.1)
    P = np.clip(-nd[..., 0] / nz, -8, 8)
    Q = np.clip(-nd[..., 1] / nz, -8, 8)

    def grad(h):
        p = np.pad(h, 1, mode=mode)
        return (p[1:-1, 2:] - p[1:-1, :-2]) * 0.5, (p[2:, 1:-1] - p[:-2, 1:-1]) * 0.5

    bases = [hs]
    ho = game_height(j, (tw, th))
    if ho is not None:
        bases.append(ho)
    bases += [gaussian(lum, s * tw / 512.0, mode) for s in (0.7, 2.0, 6.0)]
    bases = [drop_long_waves(b - b.mean()) for b in bases]
    gs = [grad(b) for b in bases]
    A = np.concatenate([np.stack([g[0].ravel() for g in gs], 1), np.stack([g[1].ravel() for g in gs], 1)])
    b = np.concatenate([P.ravel(), Q.ravel()])
    w, *_ = np.linalg.lstsq(A, b, rcond=None)
    comb = sum(wi * bi for wi, bi in zip(w, bases))
    hx, hy = grad(comb)
    fit = float((P * hx + Q * hy).sum() / np.sqrt((P * P + Q * Q).sum() * (hx * hx + hy * hy).sum() + 1e-12))
    top = float(comb.max())
    low = float(np.percentile(comb, 0.2))
    if top - low < 1e-6:
        return np.zeros_like(comb), 0.0, fit
    h01 = np.clip((comb - low) / (top - low), 0.0, 1.0)
    return h01, (top - low) / float(np.sqrt(tw * th)), fit


def load_gray(p: Path, size) -> np.ndarray:
    return np.asarray(Image.open(p).convert("L").resize(size, Image.LANCZOS), np.float32) / 255.0


def metal_keyword(j) -> bool:
    text = " ".join(j["names"] + j["meshes"]).lower()
    return bool(re.search(r"metal|steel|iron|chrome|alu|pipe|rail|grate|grill|duct|tank|valve|vent|"
                          r"container|hull|rivet|bolt|cabinet|locker|gun|weapon", text))


def base_roughness(j) -> float:
    """The material's roughness by its kind: its texture names first, its meshes only where those say nothing."""
    table = ((r"glass", 0.05), (r"water|puddle", 0.1), (r"tile|ceramic|porcel|marble", 0.3),
             (r"chrome|mirror", 0.15), (r"metal|steel|iron|pipe|rail|alu", 0.45),
             (r"plastic|screen|monitor", 0.4), (r"wood|plank|floor", 0.65),
             (r"cloth|fabric|carpet|rug|sam|npc|suit|hair|skin|face|body", 0.8),
             (r"concrete|cement|stone|rock|brick|plaster|wall|ground|dirt|dust|sand|terrain|herbe|grass", 0.85))
    for text in (" ".join(j["names"]).lower(), " ".join(j["meshes"] + j["classes"]).lower()):
        for pat, r in table:
            if re.search(pat, text):
                return r
    return 0.7


def blank_source(j: dict) -> bool:
    """All channels zero: the extractor failed on it (seen on some AdSystem textures). No set at all,
    so the game's own texture stays; generating from it only invents content."""
    return int(np.asarray(Image.open(SRC / j["source"]).convert("RGBA")).max()) == 0


def finalize_job(j: dict, normal_dx: bool = NORMAL_DX) -> None:
    if blank_source(j):
        return
    w, h = j["size"]
    tw, th = target_size(w, h)
    src = Image.open(SRC / j["source"]).convert("RGBA")
    raw = RAW / j["key"]
    generated = (raw / "albedo.png").exists() and (raw / "height.png").exists()
    if generated:
        alb = np.asarray(Image.open(raw / "albedo.png").convert("RGB").resize((tw, th), Image.LANCZOS), np.float32)
        hgt = np.asarray(Image.open(raw / "height.png").convert("L").resize((tw, th), Image.LANCZOS), np.float32) / 255.0
        hgt_as_is = hgt.copy()
    else:  # tiny or failed: procedural upscale
        alb = np.asarray(src.convert("RGB").resize((tw, th), Image.LANCZOS), np.float32)
        lum = alb.mean(axis=2) / 255.0
        hgt = lum - np.asarray(Image.fromarray((lum * 255).astype(np.uint8)).filter(
            ImageFilter.GaussianBlur(max(2, tw // 64))), np.float32) / 255.0 + 0.5
        hgt_as_is = np.clip(hgt, 0.0, 1.0)
    tile = j["kind"] == "surface"
    if tile:
        alb = wrap_blend(alb)
        hgt = wrap_blend(hgt)
    if generated and MATCH_COLOUR:
        # keep the original's overall colour: de-lighting brightens, the game's look was tuned
        # for the original albedo. Per channel, in linear light, part of the way (baked shading
        # made the original a bit darker than its true albedo).
        o = np.asarray(src.resize((tw, th), Image.LANCZOS), np.float32)
        mask = o[..., 3] > 128 if j["has_alpha"] else np.ones((th, tw), bool)
        if mask.mean() > 0.02:
            lin = lambda c: (c / 255.0) ** 2.2
            mo = lin(o[..., :3][mask]).mean(0)
            mn = lin(alb[mask]).mean(0)
            ratio = np.clip((mo + 1e-4) / (mn + 1e-4), 0.35, 2.0) ** 0.8
            alb = 255.0 * np.clip(lin(alb) * ratio, 0, 1) ** (1 / 2.2)
    alb = np.clip(alb, 8, 243)

    # height: centre on the median, stretch the 1..99 percentile range
    lo, med, hi = np.percentile(hgt, [1, 50, 99])
    span = max(hi - lo, 1e-3)
    hgt = np.clip(0.5 + (hgt - med) / span, 0, 1)

    # normal from height (central differences, wrap for tiling surfaces). The generated height is
    # stretched to the full range whatever the material, so a fixed strength turned grain into
    # bumps 5x stronger than the authored normal maps (gravel on the Zodiac, 2026-12-09): scale
    # the slopes to a mean tilt per kind instead, after a light blur that drops pixel grain.
    mode = "wrap" if tile else "edge"
    hs = gaussian(hgt, HEIGHT_BLUR * tw / 512.0, mode)
    hp = np.pad(hs, 1, mode=mode)
    dx = (hp[1:-1, 2:] - hp[1:-1, :-2]) * 0.5
    dy = (hp[2:, 1:-1] - hp[:-2, 1:-1]) * 0.5  # +y = image down
    mean_slope = float(np.mean(np.hypot(dx, dy))) + 1e-6
    strength = DETAIL_TILT[j["kind"]] / mean_slope
    dx, dy = dx * strength, dy * strength
    nx, ny, nz = -dx, (dy if not normal_dx else -dy), np.ones_like(dx)
    inv = 1 / np.sqrt(nx * nx + ny * ny + nz * nz)
    nd = np.stack([nx * inv, ny * inv, nz * inv], -1)
    # the original normal map carries the authored shape (tube roundness, seams, panels): keep it
    # and lay the new detail over it (reoriented normal mapping). The game's maps are DirectX
    # (+Y down), X/Y in red/green, Z often stored flat: rebuilt from X/Y.
    if j.get("normal") and (SRC / j["normal"]).exists():
        on = np.asarray(Image.open(SRC / j["normal"]).convert("RGB").resize((tw, th), Image.BILINEAR), np.float32) / 255.0
        ox, oy = on[..., 0] * 2 - 1, on[..., 1] * 2 - 1
        if not normal_dx:
            oy = -oy
        oz = np.sqrt(np.clip(1 - ox * ox - oy * oy, 0.0, 1.0))
        t = np.stack([ox, oy, oz + 1.0], -1)
        u = nd * np.array([-1.0, -1.0, 1.0], np.float32)
        r = t * (np.sum(t * u, -1, keepdims=True) / t[..., 2:3]) - u
        nd = r / np.linalg.norm(r, axis=-1, keepdims=True)
    nrm = nd * 0.5 + 0.5
    src_lum = np.asarray(src.convert("RGB").resize((tw, th), Image.LANCZOS), np.float32) / 255.0 @         np.array([0.2126, 0.7152, 0.0722], np.float32)
    if FIT_HEIGHT:
        out_hgt, relief_depth, relief_fit = relief_height(j, nd, hs, src_lum, tw, th, mode)
    else:
        out_hgt, relief_depth, relief_fit = hgt_as_is, None, None

    # roughness: the material's own (its kind by name), glossier where the game's specular mask makes it shine,
    # rougher in cavities and grime, smoother on raised wear
    a01 = alb / 255.0
    lum = a01 @ np.array([0.2126, 0.7152, 0.0722], np.float32)
    mx, mn = a01.max(2), a01.min(2)
    sat = (mx - mn) / np.maximum(mx, 1e-3)
    base = base_roughness(j)
    hb = gaussian(out_hgt, 6.0 * tw / 512.0, mode)
    cavity = np.clip((hb - out_hgt) * 4.0, -1.0, 1.0)            # >0 below its surroundings
    lb = gaussian(lum, 8.0 * tw / 512.0, mode)
    grime = np.clip((lb - lum) / np.maximum(lb, 0.05), -1.0, 1.0)   # >0 darker than its surroundings
    rough = base + 0.12 * cavity + 0.10 * grime
    if j.get("spec") and (SRC / j["spec"]).exists():
        spec = load_gray(SRC / j["spec"], (tw, th))
        if tile:
            spec = wrap_blend(spec)
        # SCCT's mask is highlight strength, not gloss (stone walls 0.7): it shapes the roughness within the
        # material, about its kind's; a material the game gives no highlight it lights matte (ScctSpecular)
        shine = np.sqrt(np.clip(spec, 0.0, 1.0))
        rough = rough - 0.25 * (shine - float(shine.mean()))
        if float(spec.mean()) < 0.03:
            rough = np.maximum(rough, 0.8)
    rough = np.clip(rough, 0.06, 1.0)

    # metalness: bare metal on metal materials (by name): low saturation, not too dark; paint (saturated), rust
    # (orange) and grime stay dielectric
    if METALNESS and metal_keyword(j) and j["kind"] != "character":
        hue_rust = (a01[..., 0] > a01[..., 2] * 1.25) & (sat > 0.2)
        metal = np.clip((0.3 - sat) / 0.12, 0, 1) * np.clip((mx - 0.1) / 0.12, 0, 1) * np.clip(1.0 - grime * 2.0, 0, 1)
        metal = np.where(hue_rust, 0.0, metal)
        metal = gaussian(metal.astype(np.float32), 0.6 * tw / 512.0, mode)
        rough = np.where(metal > 0.5, np.minimum(rough, 0.55), rough)
    else:
        metal = np.zeros((th, tw), np.float32)

    out_alb = Image.fromarray(alb.astype(np.uint8), "RGB")
    if j["has_alpha"]:
        a = src.getchannel("A").resize((tw, th), Image.LANCZOS)
        out_alb.putalpha(a)
    imgs = {
        "albedo": out_alb,
        "height": Image.fromarray((out_hgt * 65535).astype(np.uint16)),
        "normal": Image.fromarray((nrm * 255 + 0.5).astype(np.uint8), "RGB"),
        "roughness": Image.fromarray((rough * 255 + 0.5).astype(np.uint8), "L"),
        "metalness": Image.fromarray((metal * 255 + 0.5).astype(np.uint8), "L"),
    }
    if not METALNESS:
        del imgs["metalness"]
    if not ROUGHNESS:
        del imgs["roughness"]
    meta_extra = {"relief_depth": round(relief_depth, 6), "relief_fit": round(relief_fit, 3)} if FIT_HEIGHT else {}
    meta_base = {
        "orig_size": [w, h], "size": [tw, th], "tileable": tile, "kind": j["kind"],
        "generated": generated, "maps": sorted(imgs), "normal_convention": "directx" if normal_dx else "opengl",
        "height_center": 0.5, "levels": j["levels"], "job": j["key"],
    }
    for o in j["outputs"]:
        d = OUT / o["dir"]
        d.mkdir(parents=True, exist_ok=True)
        for k, im in imgs.items():
            im.save(d / f"{o['short']}_{k}.png", optimize=False, compress_level=6)
        meta = dict(meta_base, **meta_extra, source=o["name"])
        (d / f"{o['short']}.pbr.json").write_text(json.dumps(meta, indent=1), encoding="utf-8")


# ---------------------------------------------------------------------- run

def edge_map(img: Image.Image, size) -> np.ndarray:
    g = np.asarray(img.convert("L").resize(size, Image.LANCZOS).filter(ImageFilter.GaussianBlur(2)), np.float32)
    e = np.hypot(np.diff(g, axis=1)[:-1], np.diff(g, axis=0)[:, :-1])
    return (e - e.mean()) / (e.std() + 1e-6)


def aligned(a: Image.Image, b: Image.Image, aspect: float) -> float:
    size = (256, max(8, int(256 / aspect)))
    ea, eb = edge_map(a, size), edge_map(b, size)
    return float((ea * eb).mean())


def height_check(ia: Image.Image, ih: Image.Image, aspect: float) -> tuple[float, float]:
    """Height edges vs albedo edges at their own position, and the best score at offset positions.
    Colour patterns (camo, stains) make the raw score low even when aligned, so the
    test is whether the own position beats the offsets."""
    size = (256, max(8, int(256 / aspect)))
    ea, eh = edge_map(ia, size), edge_map(ih, size)
    c0 = float((ea * eh).mean())
    H, W = ea.shape
    offs = [(H // 4, W // 4), (H // 2, 0), (0, W // 2), (H // 3, W // 5), (7, 0), (0, 7)]
    cs = max(float((ea * np.roll(np.roll(eh, dy, 0), dx, 1)).mean()) for dy, dx in offs)
    return c0, cs


def make_input(j: dict) -> Image.Image:
    src = Image.open(SRC / j["source"]).convert("RGBA")
    if j["has_alpha"]:
        rgb = Image.new("RGB", src.size, (0, 0, 0))
        rgb.paste(src.convert("RGB"), mask=src.getchannel("A").point(lambda a: 255 if a > 8 else 0))
    else:
        rgb = src.convert("RGB")
    return rgb.resize(gen_canvas(*src.size), Image.LANCZOS)


def gen_canvas(w: int, h: int) -> tuple[int, int]:
    r = w / h
    if 0.8 < r < 1.25:
        return 1024, 1024
    return (1536, 1024) if r > 1 else (1024, 1536)


PROMPT_HEAD = """You are remastering textures of a 2005 stealth game (Splinter Cell: Chaos Theory) into modern PBR textures. Use only your built-in image generation tool for the images (no scripts, no API CLI). Do not ask questions; finish every item.

For EACH item below:
1. Generate the ALBEDO: redraw the given input image as a high-detail, photoreal modern game albedo texture.
   - Keep the exact framing, layout, UV-island positions, shapes, proportions and colours of the input; every feature must stay at the same pixel position (it is mapped onto existing 3D geometry). Same aspect ratio as the input.
   - Remove all baked lighting: no shadows, no ambient occlusion, no highlights, no specular glints; flat even illumination, pure base colour.
   - Add believable fine material detail (grain, fibres, pores, scratches, wear) that fits the material.
   - Keep text, numbers and logos identical and legible. Flat black/blank areas of the input stay flat black.
   - kind "surface": the result must tile seamlessly in both directions. kind "character"/"prop": it is a UV atlas, keep every island exactly where it is.
2. Generate the HEIGHT map from your new albedo: a grayscale height/displacement map with identical framing, pixel-aligned with the albedo: white = raised, black = recessed, mid gray = base plane; no lighting, no colour.
3. Copy each generated image from where the tool saved it into the current directory as <key>_albedo.png and <key>_height.png.

Items (key, kind, input file, what it is):
"""
PROMPT_TAIL = """
When done, reply with one line per generated file: <file> <original path of the generated image>.
"""

QUOTA = re.compile(r"usage limit|rate limit|quota|429|too many requests|try again (in|later)", re.I)


class Runner:
    def __init__(self, jobs, workers, dry=False):
        self.jobs = {j["key"]: j for j in jobs}
        self.lock = threading.Lock()
        self.pause_until = 0.0
        self.workers = workers
        self.dry = dry
        self.state_path = RAW / "state.json"
        self.state = json.loads(self.state_path.read_text()) if self.state_path.exists() else {}
        self.queue = [k for k, j in self.jobs.items()
                      if not j["tiny"] and self.state.get(k, {}).get("status") not in ("done", "failed", "skipped")
                      and not blank_source(j)]
        self.active = set()
        self.batches = 0

    def save(self):
        tmp = self.state_path.with_suffix(".tmp")
        tmp.write_text(json.dumps(self.state, indent=0))
        os.replace(tmp, self.state_path)

    def take(self):
        with self.lock:
            batch = []
            for k in list(self.queue):
                if k not in self.active:
                    batch.append(k)
                    self.active.add(k)
                    self.queue.remove(k)
                if len(batch) == BATCH:
                    break
            self.batches += 1
            return batch, self.batches

    def finish(self, key, ok, note=""):
        with self.lock:
            st = self.state.setdefault(key, {"tries": 0})
            self.active.discard(key)
            if ok:
                st["status"] = "done"
            else:
                st["tries"] = st.get("tries", 0) + 1
                st["last"] = note[:200]
                if st["tries"] >= MAX_TRIES:
                    st["status"] = "failed"
                else:
                    self.queue.append(key)
            self.save()

    def requeue(self, keys):
        with self.lock:
            for k in keys:
                self.active.discard(k)
                self.queue.insert(0, k)

    def ingest(self, j, a: Path, h: Path, iin: Image.Image, tag: str, retry: bool = True) -> bool:
        k = j["key"]
        try:
            ia, ih = Image.open(a), Image.open(h)
            asp = j["size"][0] / j["size"][1]
            ca = aligned(iin, ia, asp)
            c0, cs = height_check(ia, ih, asp)
        except Exception as e:
            if retry:
                self.finish(k, False, f"bad image {e}")
            return False
        # an unrelated image scores ~0; flat materials score low but clearly above it
        min_in = 0.2 if max(j["size"]) >= 128 else 0.12
        if j["kind"] == "surface":
            min_in = 0.08   # tiling surfaces: fine grain dominates the edges; plank/tile lines still line up
        h_ok = c0 >= 0.04 or c0 > cs + 0.02  # mismatched pairs score ~0.00
        # the height is drawn from the albedo in the same session; when the albedo is clearly
        # aligned, so is the height (soft cloth folds and flat paint give weak height edges)
        if ca >= 0.4:
            h_ok = True
        # a flat height map (screens, decals, plain paint) has no edges to align: fine as is
        if np.asarray(ih.convert("L").resize((256, 256)), np.float32).std() < 5:
            h_ok = True
        # near-featureless sources (brushed metal, plain plastic): no edges to align, so
        # accept when the colour layout stays close to the original instead
        g = np.asarray(iin.convert("L").resize((128, 128)), np.float32)
        hp = g - np.asarray(Image.fromarray(g.astype(np.uint8)).filter(ImageFilter.GaussianBlur(4)), np.float32)
        if hp.std() < 3 or j["kind"] == "surface":
            ci = np.asarray(iin.convert("RGB").resize((8, 8), Image.BOX), np.float32)
            cg = np.asarray(ia.convert("RGB").resize((8, 8), Image.BOX), np.float32)
            if np.abs(ci - cg).mean() < 40:
                ca, h_ok = max(ca, min_in), True
        if ca < min_in or not h_ok:
            if retry:
                log(f"{tag} {j['source_name']} rejected: align in={ca:.2f} height={c0:.2f} (offset {cs:.2f})")
                keep = RAW / "_rejected" / f"{k}_{int(time.time())}"
                keep.mkdir(parents=True, exist_ok=True)
                shutil.copy(a, keep / "albedo.png"); shutil.copy(h, keep / "height.png")
                self.finish(k, False, f"align {ca:.2f}/{c0:.2f}/{cs:.2f}")
            return False
        dst = RAW / k
        dst.mkdir(parents=True, exist_ok=True)
        shutil.copy(a, dst / "albedo.png")
        shutil.copy(h, dst / "height.png")
        (dst / "check.json").write_text(json.dumps({"align_in": ca, "align_height": c0, "height_offset": cs, "from": tag}))
        try:
            finalize_job(j)
        except Exception:
            log(f"finalize {k} failed: {traceback.format_exc()}")
        self.finish(k, True)
        return True

    def harvest(self):
        """Take in finished output of killed sessions and earlier rejects that pass the current checks."""
        n = 0
        for kf in (RAW / "_work").glob("*/keys.json") if (RAW / "_work").exists() else []:
            work = kf.parent
            for i, k in enumerate(json.loads(kf.read_text())):
                key = "abcdefgh"[i]
                a, h = work / f"{key}_albedo.png", work / f"{key}_height.png"
                if k in self.jobs and k in self.queue and a.exists() and h.exists() and (work / f"{key}_in.png").exists():
                    if self.ingest(self.jobs[k], a, h, Image.open(work / f"{key}_in.png"), f"harvest {work.name}", retry=False):
                        self.queue.remove(k); n += 1
        rej = RAW / "_rejected"
        for d in sorted(rej.iterdir()) if rej.exists() else []:
            k = d.name.split("_")[0]
            if k in self.jobs and k in self.queue and (d / "albedo.png").exists():
                if self.ingest(self.jobs[k], d / "albedo.png", d / "height.png", make_input(self.jobs[k]), f"harvest {d.name}", retry=False):
                    self.queue.remove(k); n += 1
        log(f"harvest: took in {n}")

    def worker(self, wid):
        while True:
            wait = self.pause_until - time.time()
            if wait > 0:
                time.sleep(min(wait, 60))
                continue
            keys, bid = self.take()
            if not keys:
                return
            try:
                self.run_batch(wid, bid, keys)
            except Exception:
                log(f"w{wid} batch {bid} crashed: {traceback.format_exc()}")
                for k in keys:
                    self.finish(k, False, "crash")

    def run_batch(self, wid, bid, keys):
        work = RAW / "_work" / f"{RUN_ID}_b{bid:05d}"
        if work.exists():
            shutil.rmtree(work, ignore_errors=True)
        work.mkdir(parents=True)
        items, imgs = [], []
        letters = "abcdefgh"
        for n, k in enumerate(keys):
            j = self.jobs[k]
            src = Image.open(SRC / j["source"])
            cw, ch = gen_canvas(*src.size)
            key = letters[n]
            make_input(j).save(work / f"{key}_in.png")
            imgs.append(f"{key}_in.png")
            mat = ", ".join(c.replace("SCX_", "").replace("_material", "") for c in j["classes"])
            extra = " Black areas are transparent cut-outs; keep them black." if j["has_alpha"] else ""
            stretch = "" if (cw, ch) == (1024, 1024) and abs(src.size[0] / src.size[1] - 1) < 0.01 else \
                f" (original is {src.size[0]}x{src.size[1]}, stretched to this canvas; keep the stretched layout)"
            items.append(f"- {key}, {j['kind']}, {key}_in.png: {j['desc']}, {mat} material"
                         f"{', used on ' + ', '.join(j['meshes'][:3]) if j['meshes'] else ''}.{stretch}{extra}")
        prompt = PROMPT_HEAD + "\n".join(items) + "\n" + PROMPT_TAIL
        (work / "prompt.txt").write_text(prompt, encoding="utf-8")
        (work / "keys.json").write_text(json.dumps(keys))
        if self.dry:
            log(f"w{wid} b{bid} dry: {keys}")
            self.requeue(keys)
            return
        cmd = [shutil.which("codex") or "codex", "exec", "--skip-git-repo-check", "--sandbox", "workspace-write", "-C", str(work)]
        for i in imgs:
            cmd += ["-i", i]
        log(f"w{wid} b{bid} start {len(keys)}: " + " ".join(self.jobs[k]["source_name"] for k in keys))
        t0 = time.time()
        try:
            p = subprocess.run(cmd, input=prompt, capture_output=True, text=True, encoding="utf-8",
                               errors="replace", timeout=45 * 60, cwd=work)
            out = (p.stdout or "") + (p.stderr or "")
        except subprocess.TimeoutExpired as e:
            out = f"TIMEOUT {e}"
        (work / "codex.log").write_text(out, encoding="utf-8")
        produced = 0
        for n, k in enumerate(keys):
            key = letters[n]
            j = self.jobs[k]
            a, h = work / f"{key}_albedo.png", work / f"{key}_height.png"
            if not (a.exists() and h.exists()):
                self.finish(k, False, "missing output")
                continue
            produced += 1
            self.ingest(j, a, h, Image.open(work / f"{key}_in.png"), f"w{wid} b{bid}")
        # delete the Codex image-cache copies of this batch's images (only paths Codex reported)
        for m in re.finditer(r"[A-Za-z]:\\[^\s`'\"]*\\\.codex\\generated_images\\[^\s`'\"]+\.png", out):
            try:
                os.remove(m.group(0))
            except OSError:
                pass
        dt = time.time() - t0
        log(f"w{wid} b{bid} done {produced}/{len(keys)} in {dt:.0f}s; left {len(self.queue)}")
        if produced == 0 and QUOTA.search(out):
            with self.lock:
                self.pause_until = time.time() + 20 * 60
            log(f"w{wid} quota/rate limit seen, pausing all workers 20 min: "
                + QUOTA.search(out).group(0))
            # don't count quota failures as tries
            with self.lock:
                for k in keys:
                    st = self.state.get(k)
                    if st and st.get("last") == "missing output":
                        st["tries"] = max(0, st["tries"] - 1)
                self.save()
        elif produced == 0 and dt < 30:
            time.sleep(60)
        if produced == len(keys):
            shutil.rmtree(work, ignore_errors=True)

    def run(self):
        self.harvest()
        log(f"run: {len(self.queue)} jobs queued, {self.workers} workers")
        ts = []
        for i in range(self.workers):
            t = threading.Thread(target=self.worker, args=(i,), daemon=True)
            t.start()
            ts.append(t)
            time.sleep(5)
        for t in ts:
            t.join()
        log("run: finished")


def load_jobs():
    return json.loads(JOBS.read_text(encoding="utf-8"))


def cmd_run(args):
    jobs = load_jobs()
    if args.only:
        rx = re.compile(args.only, re.I)
        jobs = [j for j in jobs if any(rx.search(n) for n in j["names"])]
    if args.limit:
        gen = [j for j in jobs if not j["tiny"]][: args.limit]
        jobs = gen
    # tiny jobs first: procedural only, fast
    for j in jobs:
        if j["tiny"] and not (OUT / j["outputs"][0]["dir"] / f"{j['outputs'][0]['short']}.pbr.json").exists():
            finalize_job(j)
    Runner(jobs, args.workers, args.dry).run()


def cmd_finalize(args):
    state = json.loads((RAW / "state.json").read_text()) if (RAW / "state.json").exists() else {}
    global OUT
    if args.out:
        OUT = Path(args.out)
    only = re.compile(args.only) if args.only else None
    n = 0
    for j in load_jobs():
        st = state.get(j["key"], {}).get("status")
        if only and not any(only.search(nm) for nm in j["names"]):
            continue
        if args.level and args.level.lower() not in (lv.lower() for lv in j["levels"]):
            continue
        if j["tiny"] or st == "done" or (args.all and st == "failed"):
            finalize_job(j, args.normal_dx)
            n += 1
    print(f"finalized {n}")


def cmd_status(args):
    jobs = load_jobs()
    state = json.loads((RAW / "state.json").read_text()) if (RAW / "state.json").exists() else {}
    from collections import Counter
    c = Counter(state.get(j["key"], {}).get("status", "tiny" if j["tiny"] else "pending") for j in jobs)
    print(dict(c))


def main():
    ap = argparse.ArgumentParser()
    sp = ap.add_subparsers(dest="cmd", required=True)
    sp.add_parser("plan")
    r = sp.add_parser("run")
    r.add_argument("--workers", type=int, default=5)
    r.add_argument("--only", help="regex on texture names")
    r.add_argument("--limit", type=int, default=0)
    r.add_argument("--dry", action="store_true")
    f = sp.add_parser("finalize")
    f.add_argument("--all", action="store_true", help="also procedural sets for failed jobs")
    f.add_argument("--normal-gl", dest="normal_dx", action="store_false", default=True)
    f.add_argument("--out", help="write the sets here instead of build/pbr_textures (A/B packs)")
    f.add_argument("--only", help="regex on texture names")
    f.add_argument("--level", help="only the sets this level uses (as in jobs levels)")
    sp.add_parser("status")
    a = ap.parse_args()
    {"plan": plan, "run": cmd_run, "finalize": cmd_finalize, "status": cmd_status}[a.cmd](a)


if __name__ == "__main__":
    main()
