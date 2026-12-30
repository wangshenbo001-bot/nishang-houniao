#!/usr/bin/env python3
"""
v3.0.2 Battle Grounding & Floor Perspective Verification Tool.

1. Measures pixel-exact boot-sole alpha row (`alpha >= 48`) for EVERY unit PNG
   across assets/art/units, v3_flagship/units, v3_expansion/units, v3_expansion_b2/units.
2. Applies the exact `stage_atmosphere.gdshader` framing (`scale=0.965, bg_y_shift`)
   to EVERY unique battle backdrop PNG (29 backdrops) at 1920x1080.
3. Composites Hero 417 (`hero_417_battle_v3.png`) + representative small/medium/2-tile
   enemies at Row 0 (后排), Row 1 (中排), and Row 2 (前排) with dual-layer contact &
   cast shadows, 2.5D depth scaling (0.90x / 0.98x / 1.07x), ambient tint harmony,
   and HUD clearance guides (Top HUD y=0..185, Bottom Hand/Console y=726..1080).
4. Outputs composite proof images + JSON summary and enforces strict grounding invariants.

Usage:
  /usr/bin/python3 01-Godot工程/tools/verify_battle_grounding.py --out-dir <dir>
"""

import argparse
import glob
import json
import math
import os
import sys
from typing import Dict, List, Tuple

from PIL import Image, ImageDraw, ImageFilter

W_REF = 1920
H_REF = 1080
SHADER_ZOOM = 0.965
ROW_BOUNDS = [0.0, 0.30, 0.63, 1.0]
ROW_DEPTH_SCALES = [0.90, 0.98, 1.07]

# Authoritative 29-backdrop physical floor perspective calibration table.
# Synchronized 1:1 with ArtRegistry.BACKDROP_FLOOR_META and BattleStage.BG_GRID.
# raw_curb_y_norm = Y of guardrail base / deck rear edge / wall baseboard in the RAW image.
# bg_y_shift      = vertical UV shift in stage_atmosphere.gdshader (positive raises painted floor).
# tl/tr/bl/br     = screen-space normalized quad of the 6x3 battlefield floor AFTER bg_y_shift.
BACKDROP_CALIBRATION: Dict[str, dict] = {
    # --- Flagship v3 / v2 High-Curb Rail Decks ---
    "battle_deck_derelict_reactor": {
        "path": "assets/art/v3_flagship/maps/battle_deck_derelict_reactor.png",
        "raw_curb_y": 0.618, "bg_y_shift": 0.108, "is_rail_deck": True,
        "tl": (0.14, 0.525), "tr": (0.86, 0.525), "bl": (0.06, 0.672), "br": (0.94, 0.672),
        "ambient_tint": (255, 204, 158), "shadow_color": (12, 9, 14), "light_dir_x": 0.35,
    },
    "battle_deck_void_sanctum": {
        "path": "assets/art/v3_flagship/maps/battle_deck_void_sanctum.png",
        "raw_curb_y": 0.620, "bg_y_shift": 0.108, "is_rail_deck": True,
        "tl": (0.14, 0.528), "tr": (0.86, 0.528), "bl": (0.06, 0.672), "br": (0.94, 0.672),
        "ambient_tint": (214, 198, 255), "shadow_color": (9, 6, 20), "light_dir_x": 0.00,
    },
    "battle_deck_pink_crystal_abyss": {
        "path": "assets/art/v3_expansion/maps/battle_deck_pink_crystal_abyss.png",
        "raw_curb_y": 0.650, "bg_y_shift": 0.118, "is_rail_deck": True,
        "tl": (0.11, 0.546), "tr": (0.89, 0.546), "bl": (0.04, 0.672), "br": (0.96, 0.672),
        "ambient_tint": (245, 194, 240), "shadow_color": (18, 7, 24), "light_dir_x": -0.15,
    },
    "pink_planet_battle_deck": {
        "path": "assets/art/v2_commercial/pink_planet/pink_planet_battle_deck.png",
        "raw_curb_y": 0.618, "bg_y_shift": 0.105, "is_rail_deck": True,
        "tl": (0.14, 0.530), "tr": (0.86, 0.530), "bl": (0.06, 0.672), "br": (0.94, 0.672),
        "ambient_tint": (240, 198, 248), "shadow_color": (16, 8, 24), "light_dir_x": 0.10,
    },
    "bg_lhs_mine_2d": {
        "path": "assets/art/backgrounds/bg_lhs_mine_2d.png",
        "raw_curb_y": 0.615, "bg_y_shift": 0.098, "is_rail_deck": True,
        "tl": (0.11, 0.534), "tr": (0.89, 0.540), "bl": (0.04, 0.672), "br": (0.96, 0.672),
        "ambient_tint": (236, 184, 162), "shadow_color": (14, 9, 10), "light_dir_x": 0.25,
    },

    # --- CH05-CH14 Observation & Station Decks (rear deck edge at raw y ~ 0.502..0.518) ---
    "bg_teegarden_station_2d": {
        "path": "assets/art/backgrounds/bg_teegarden_station_2d.png",
        "raw_curb_y": 0.502, "bg_y_shift": 0.0, "is_rail_deck": True,
        "tl": (0.10, 0.525), "tr": (0.90, 0.525), "bl": (0.03, 0.672), "br": (0.97, 0.672),
        "ambient_tint": (250, 212, 178), "shadow_color": (16, 10, 8), "light_dir_x": 0.20,
    },
    "bg_trappist_relay_2d": {
        "path": "assets/art/backgrounds/bg_trappist_relay_2d.png",
        "raw_curb_y": 0.502, "bg_y_shift": 0.0, "is_rail_deck": True,
        "tl": (0.10, 0.525), "tr": (0.90, 0.525), "bl": (0.03, 0.672), "br": (0.97, 0.672),
        "ambient_tint": (196, 206, 250), "shadow_color": (10, 10, 20), "light_dir_x": -0.10,
    },
    "bg_toi700_tower_2d": {
        "path": "assets/art/backgrounds/bg_toi700_tower_2d.png",
        "raw_curb_y": 0.502, "bg_y_shift": 0.0, "is_rail_deck": True,
        "tl": (0.10, 0.525), "tr": (0.90, 0.525), "bl": (0.03, 0.672), "br": (0.97, 0.672),
        "ambient_tint": (182, 224, 248), "shadow_color": (8, 13, 22), "light_dir_x": -0.18,
    },
    "bg_k218b_lab_2d": {
        "path": "assets/art/backgrounds/bg_k218b_lab_2d.png",
        "raw_curb_y": 0.502, "bg_y_shift": 0.0, "is_rail_deck": True,
        "tl": (0.10, 0.525), "tr": (0.90, 0.525), "bl": (0.03, 0.672), "br": (0.97, 0.672),
        "ambient_tint": (166, 226, 242), "shadow_color": (6, 15, 22), "light_dir_x": 0.05,
    },
    "bg_k186_station_2d": {
        "path": "assets/art/backgrounds/bg_k186_station_2d.png",
        "raw_curb_y": 0.502, "bg_y_shift": 0.0, "is_rail_deck": True,
        "tl": (0.10, 0.525), "tr": (0.90, 0.525), "bl": (0.03, 0.672), "br": (0.97, 0.672),
        "ambient_tint": (188, 212, 242), "shadow_color": (9, 12, 20), "light_dir_x": -0.22,
    },
    "bg_k442_observatory_2d": {
        "path": "assets/art/backgrounds/bg_k442_observatory_2d.png",
        "raw_curb_y": 0.502, "bg_y_shift": 0.0, "is_rail_deck": True,
        "tl": (0.10, 0.525), "tr": (0.90, 0.525), "bl": (0.03, 0.672), "br": (0.97, 0.672),
        "ambient_tint": (244, 206, 178), "shadow_color": (14, 10, 14), "light_dir_x": 0.15,
    },
    "bg_k452_well_2d": {
        "path": "assets/art/backgrounds/bg_k452_well_2d.png",
        "raw_curb_y": 0.502, "bg_y_shift": 0.0, "is_rail_deck": True,
        "tl": (0.11, 0.525), "tr": (0.89, 0.525), "bl": (0.03, 0.672), "br": (0.97, 0.672),
        "ambient_tint": (246, 224, 188), "shadow_color": (15, 12, 10), "light_dir_x": 0.10,
    },
    "bg_earth_tower_2d": {
        "path": "assets/art/backgrounds/bg_earth_tower_2d.png",
        "raw_curb_y": 0.502, "bg_y_shift": 0.0, "is_rail_deck": True,
        "tl": (0.10, 0.525), "tr": (0.90, 0.525), "bl": (0.03, 0.672), "br": (0.97, 0.672),
        "ambient_tint": (212, 220, 232), "shadow_color": (10, 11, 15), "light_dir_x": 0.00,
    },
    "bg_earth_receiver_2d": {
        "path": "assets/art/backgrounds/bg_earth_receiver_2d.png",
        "raw_curb_y": 0.502, "bg_y_shift": 0.0, "is_rail_deck": True,
        "tl": (0.11, 0.525), "tr": (0.89, 0.525), "bl": (0.03, 0.672), "br": (0.97, 0.672),
        "ambient_tint": (248, 212, 170), "shadow_color": (14, 10, 12), "light_dir_x": 0.05,
    },
    "bg_home_tower_2d": {
        "path": "assets/art/backgrounds/bg_home_tower_2d.png",
        "raw_curb_y": 0.518, "bg_y_shift": 0.0, "is_rail_deck": True,
        "tl": (0.10, 0.536), "tr": (0.90, 0.536), "bl": (0.03, 0.672), "br": (0.97, 0.672),
        "ambient_tint": (250, 240, 214), "shadow_color": (22, 19, 14), "light_dir_x": 0.22,
    },

    # --- Zone 1-3 & CH02-CH04 Steel Floor Decks (floor starts at raw y ~ 0.415..0.462) ---
    "bg_zone1_dock_2d": {
        "path": "assets/art/backgrounds/bg_zone1_dock_2d.png",
        "raw_curb_y": 0.415, "bg_y_shift": 0.0, "is_rail_deck": False,
        "tl": (0.10, 0.512), "tr": (0.90, 0.512), "bl": (0.03, 0.670), "br": (0.97, 0.670),
        "ambient_tint": (242, 206, 168), "shadow_color": (14, 11, 9), "light_dir_x": 0.18,
    },
    "bg_zone2_smelter_2d": {
        "path": "assets/art/backgrounds/bg_zone2_smelter_2d.png",
        "raw_curb_y": 0.425, "bg_y_shift": 0.0, "is_rail_deck": False,
        "tl": (0.10, 0.515), "tr": (0.90, 0.515), "bl": (0.03, 0.670), "br": (0.97, 0.670),
        "ambient_tint": (255, 194, 146), "shadow_color": (18, 9, 6), "light_dir_x": -0.25,
    },
    "bg_zone2_gale_shaft_2d": {
        "path": "assets/art/backgrounds/bg_zone2_gale_shaft_2d.png",
        "raw_curb_y": 0.462, "bg_y_shift": 0.0, "is_rail_deck": True,
        "tl": (0.10, 0.515), "tr": (0.90, 0.515), "bl": (0.03, 0.670), "br": (0.97, 0.670),
        "ambient_tint": (186, 214, 240), "shadow_color": (8, 12, 18), "light_dir_x": 0.28,
    },
    "bg_zone3_arbiter_2d": {
        "path": "assets/art/backgrounds/bg_zone3_arbiter_2d.png",
        "raw_curb_y": 0.432, "bg_y_shift": 0.0, "is_rail_deck": False,
        "tl": (0.12, 0.515), "tr": (0.88, 0.515), "bl": (0.04, 0.670), "br": (0.96, 0.670),
        "ambient_tint": (244, 224, 186), "shadow_color": (14, 12, 18), "light_dir_x": 0.08,
    },
    "bg_venus_anchor_2d": {
        "path": "assets/art/backgrounds/bg_venus_anchor_2d.png",
        "raw_curb_y": 0.422, "bg_y_shift": 0.0, "is_rail_deck": False,
        "tl": (0.10, 0.515), "tr": (0.90, 0.515), "bl": (0.03, 0.672), "br": (0.97, 0.672),
        "ambient_tint": (255, 216, 160), "shadow_color": (18, 11, 6), "light_dir_x": 0.15,
    },
    "bg_proxima_base_2d": {
        "path": "assets/art/backgrounds/bg_proxima_base_2d.png",
        "raw_curb_y": 0.422, "bg_y_shift": 0.0, "is_rail_deck": False,
        "tl": (0.10, 0.515), "tr": (0.90, 0.515), "bl": (0.03, 0.672), "br": (0.97, 0.672),
        "ambient_tint": (224, 210, 228), "shadow_color": (12, 10, 16), "light_dir_x": 0.00,
    },
    "bg_tauceti_ring_2d": {
        "path": "assets/art/backgrounds/bg_tauceti_ring_2d.png",
        "raw_curb_y": 0.422, "bg_y_shift": 0.0, "is_rail_deck": False,
        "tl": (0.10, 0.515), "tr": (0.90, 0.515), "bl": (0.03, 0.672), "br": (0.97, 0.672),
        "ambient_tint": (246, 224, 186), "shadow_color": (14, 12, 10), "light_dir_x": 0.00,
    },

    # --- Prologue & Mars Exterior / Corridor Battle Backdrops ---
    "bg_mars_utopia": {
        "path": "assets/prologue/battle_bg/bg_mars_utopia.png",
        "raw_curb_y": 0.560, "bg_y_shift": 0.055, "is_rail_deck": False,
        "tl": (0.20, 0.555), "tr": (0.82, 0.555), "bl": (0.14, 0.672), "br": (0.88, 0.672),
        "ambient_tint": (250, 194, 154), "shadow_color": (22, 10, 7), "light_dir_x": -0.22,
    },
    "bg_mars_valles": {
        "path": "assets/prologue/battle_bg/bg_mars_valles.png",
        "raw_curb_y": 0.560, "bg_y_shift": 0.065, "is_rail_deck": False,
        "tl": (0.24, 0.535), "tr": (0.78, 0.535), "bl": (0.08, 0.672), "br": (0.92, 0.672),
        "ambient_tint": (245, 190, 158), "shadow_color": (18, 9, 8), "light_dir_x": -0.15,
    },
    "bg_mars_polar": {
        "path": "assets/prologue/battle_bg/bg_mars_polar.png",
        "raw_curb_y": 0.490, "bg_y_shift": 0.0, "is_rail_deck": False,
        "tl": (0.16, 0.528), "tr": (0.86, 0.528), "bl": (0.10, 0.672), "br": (0.94, 0.672),
        "ambient_tint": (204, 228, 248), "shadow_color": (12, 18, 28), "light_dir_x": -0.20,
    },
    "bg_prologue_p2_homes": {
        "path": "assets/prologue/battle_bg/bg_prologue_p2_homes.png",
        "raw_curb_y": 0.505, "bg_y_shift": 0.0, "is_rail_deck": True,
        "tl": (0.10, 0.525), "tr": (0.90, 0.525), "bl": (0.03, 0.672), "br": (0.97, 0.672),
        "ambient_tint": (182, 214, 232), "shadow_color": (7, 12, 18), "light_dir_x": -0.18,
    },
    "bg_prologue_p4_market": {
        "path": "assets/prologue/battle_bg/bg_prologue_p4_market.png",
        "raw_curb_y": 0.435, "bg_y_shift": 0.0, "is_rail_deck": False,
        "tl": (0.10, 0.512), "tr": (0.90, 0.512), "bl": (0.03, 0.670), "br": (0.97, 0.670),
        "ambient_tint": (244, 216, 174), "shadow_color": (14, 12, 10), "light_dir_x": 0.12,
    },
    "bg_prologue_p5_dock": {
        "path": "assets/prologue/battle_bg/bg_prologue_p5_dock.png",
        "raw_curb_y": 0.435, "bg_y_shift": 0.0, "is_rail_deck": False,
        "tl": (0.10, 0.512), "tr": (0.90, 0.512), "bl": (0.03, 0.670), "br": (0.97, 0.670),
        "ambient_tint": (184, 218, 236), "shadow_color": (7, 12, 18), "light_dir_x": 0.08,
    },
    "bg_prologue_p6_launch": {
        "path": "assets/prologue/battle_bg/bg_prologue_p6_launch.png",
        "raw_curb_y": 0.515, "bg_y_shift": 0.0, "is_rail_deck": True,
        "tl": (0.10, 0.532), "tr": (0.90, 0.532), "bl": (0.03, 0.672), "br": (0.97, 0.672),
        "ambient_tint": (190, 222, 238), "shadow_color": (8, 12, 18), "light_dir_x": 0.00,
    },
}


def measure_unit_foot(png_path: str, alpha_threshold: int = 48) -> dict:
    im = Image.open(png_path).convert("RGBA")
    w, h = im.size
    a = im.getchannel("A")
    pix = a.load()
    lowest = -1
    highest = h
    left = w
    right = -1
    for y in range(h - 1, -1, -1):
        row_has = False
        for x in range(w):
            if pix[x, y] >= alpha_threshold:
                row_has = True
                if x < left:
                    left = x
                if x > right:
                    right = x
        if row_has:
            if lowest == -1:
                lowest = y
            highest = y
    foot_row_norm = round((lowest + 1) / float(h), 4) if lowest >= 0 else 1.0
    stance_w_norm = round((right - left + 1) / float(w), 4) if right >= left else 0.6
    return {
        "width": w,
        "height": h,
        "aspect": round(w / float(h), 4),
        "lowest_opaque_y": lowest,
        "bottom_pad_px": (h - 1 - lowest) if lowest >= 0 else 0,
        "foot_row_norm": foot_row_norm,
        "stance_w_norm": stance_w_norm,
    }


def apply_shader_bg_framing(bg_img: Image.Image, bg_y_shift: float) -> Image.Image:
    """Reproduces exact stage_atmosphere.gdshader UV mapping:
       uv = (UV - 0.5) * 0.965 + 0.5 + (0, bg_y_shift) clamped to [0.002, 0.998].
    """
    src = bg_img.convert("RGB")
    sw, sh = src.size
    # First cover-fit into 1920x1080
    scale = max(W_REF / sw, H_REF / sh)
    dw, dh = int(round(sw * scale)), int(round(sh * scale))
    resized = src.resize((dw, dh), Image.LANCZOS)
    ox, oy = (dw - W_REF) // 2, (dh - H_REF) // 2
    cover = resized.crop((ox, oy, ox + W_REF, oy + H_REF))

    # Apply UV zoom 0.965 + bg_y_shift via affine/crop+resize
    u0 = (0.0 - 0.5) * SHADER_ZOOM + 0.5
    u1 = (1.0 - 0.5) * SHADER_ZOOM + 0.5
    v0 = (0.0 - 0.5) * SHADER_ZOOM + 0.5 + bg_y_shift
    v1 = (1.0 - 0.5) * SHADER_ZOOM + 0.5 + bg_y_shift

    # Sample row-by-row cleanly with clamp at bottom (matches GPU clamp(uv, 0.002, 0.998))
    x0 = int(round(max(0.002, u0) * W_REF))
    x1 = int(round(min(0.998, u1) * W_REF))
    y0_px = v0 * H_REF
    y1_px = v1 * H_REF

    if y1_px <= H_REF:
        crop = cover.crop((x0, int(round(max(0, y0_px))), x1, int(round(y1_px))))
        out = crop.resize((W_REF, H_REF), Image.LANCZOS)
    else:
        # Portion of output where v <= 0.998 maps smoothly; bottom portion clamps last line (covered by hand dock)
        out = Image.new("RGB", (W_REF, H_REF))
        frac_valid = (0.998 - v0) / (v1 - v0)
        valid_h = max(1, min(H_REF, int(round(frac_valid * H_REF))))
        crop = cover.crop((x0, int(round(max(0, y0_px))), x1, H_REF - 1))
        valid_band = crop.resize((W_REF, valid_h), Image.LANCZOS)
        out.paste(valid_band, (0, 0))
        if valid_h < H_REF:
            last_row = valid_band.crop((0, valid_h - 1, W_REF, valid_h)).resize((W_REF, H_REF - valid_h))
            out.paste(last_row, (0, valid_h))
    return out


def grid_point_px(cfg: dict, u: float, v: float) -> Tuple[float, float]:
    tl, tr, bl, br = cfg["tl"], cfg["tr"], cfg["bl"], cfg["br"]
    lx = tl[0] + (bl[0] - tl[0]) * v
    ly = tl[1] + (bl[1] - tl[1]) * v
    rx = tr[0] + (br[0] - tr[0]) * v
    ry = tr[1] + (br[1] - tr[1]) * v
    x = lx + (rx - lx) * u
    y = ly + (ry - ly) * u
    return (x * W_REF, y * H_REF)


def composite_unit(
    canvas: Image.Image,
    sprite_img: Image.Image,
    foot_meta: dict,
    foot_xy: Tuple[float, float],
    row_idx: int,
    unit_height_scale: float,
    cfg: dict,
    size_tiles: int = 1,
) -> dict:
    # Match BattleStage._body_h_for at 1080p (layout C: token_scale=0.80, body_frac=0.30, row_scale=0.90/0.98/1.07)
    base_h = min(290.0 * 1.5, max(150.0 * 1.5, H_REF * 0.30))
    row_scale = ROW_DEPTH_SCALES[row_idx]
    body_h = base_h * 0.80 * unit_height_scale * row_scale
    avail_h = max(60.0, body_h - 22.0)
    aspect = foot_meta["aspect"]
    foot_norm = foot_meta["foot_row_norm"]
    draw_h = int(round(avail_h))
    draw_w = int(round(draw_h * aspect))

    fx, fy = foot_xy
    # Draw dual-layer contact + cast shadow strictly centered at (fx, fy)
    shadow_layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    sdraw = ImageDraw.Draw(shadow_layer)
    sc = cfg["shadow_color"]
    ldir = cfg["light_dir_x"]
    foot_r = max(24.0, min(115.0, draw_w * 0.32)) * (1.28 if size_tiles >= 2 else 1.0)

    # Layer 2 (wide soft cast shadow offset along light_dir_x)
    cast_cx = fx + ldir * foot_r * 0.45
    cast_cy = fy + 4.0
    cast_rx = foot_r * 1.26
    cast_ry = foot_r * 0.25
    sdraw.ellipse([cast_cx - cast_rx, cast_cy - cast_ry, cast_cx + cast_rx, cast_cy + cast_ry], fill=(sc[0], sc[1], sc[2], 92))
    shadow_layer = shadow_layer.filter(ImageFilter.GaussianBlur(radius=7))

    # Layer 1 (tight high-opacity boot-sole AO contact shadow right under boots)
    ao_layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    adraw = ImageDraw.Draw(ao_layer)
    ao_rx = foot_r * 0.72
    ao_ry = max(6.0, min(12.0, foot_r * 0.14))
    adraw.ellipse([fx - ao_rx, fy - ao_ry * 0.85, fx + ao_rx, fy + ao_ry * 0.85], fill=(sc[0], sc[1], sc[2], 198))
    ao_layer = ao_layer.filter(ImageFilter.GaussianBlur(radius=2.5))

    canvas.alpha_composite(shadow_layer)
    canvas.alpha_composite(ao_layer)

    # Apply subtle 8% ambient tint + atmospheric depth to sprite
    spr = sprite_img.resize((draw_w, draw_h), Image.LANCZOS).convert("RGBA")
    amb = cfg["ambient_tint"]
    tint_strength = 0.10 if row_idx == 0 else (0.08 if row_idx == 1 else 0.06)
    r_ch, g_ch, b_ch, a_ch = spr.split()
    r_ch = r_ch.point(lambda p: int(p * (1.0 - tint_strength) + (p * amb[0] / 255.0) * tint_strength))
    g_ch = g_ch.point(lambda p: int(p * (1.0 - tint_strength) + (p * amb[1] / 255.0) * tint_strength))
    b_ch = b_ch.point(lambda p: int(p * (1.0 - tint_strength) + (p * amb[2] / 255.0) * tint_strength))
    spr = Image.merge("RGBA", (r_ch, g_ch, b_ch, a_ch))

    # Pixel-exact boot-sole anchor: lowest opaque pixel row at `foot_norm * draw_h` lands at `fy` (0.0px gap!)
    mx = int(round(fx - draw_w * 0.5))
    my = int(round(fy - draw_h * foot_norm))
    canvas.alpha_composite(spr, (mx, my))

    actual_boot_y = my + draw_h * foot_norm
    return {
        "row": row_idx,
        "foot_target_y": round(fy, 2),
        "actual_boot_y": round(actual_boot_y, 2),
        "air_gap_px": round(abs(actual_boot_y - fy), 2),
        "draw_h": draw_h,
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--project-dir", default="01-Godot工程")
    ap.add_argument("--out-dir", required=True)
    args = ap.parse_args()

    proj = os.path.abspath(args.project_dir)
    os.makedirs(args.out_dir, exist_ok=True)

    # 1. Measure ALL 73 unit PNGs
    unit_globs = [
        os.path.join(proj, "assets/art/units/*.png"),
        os.path.join(proj, "assets/art/v3_flagship/units/*.png"),
        os.path.join(proj, "assets/art/v3_expansion/units/*.png"),
        os.path.join(proj, "assets/art/v3_expansion_b2/units/*.png"),
    ]
    unit_paths: List[str] = []
    for g in unit_globs:
        unit_paths.extend(sorted(glob.glob(g)))
    unit_report: Dict[str, dict] = {}
    for up in unit_paths:
        stem = os.path.splitext(os.path.basename(up))[0]
        unit_report[stem] = measure_unit_foot(up)

    hero_path = os.path.join(proj, "assets/art/v3_flagship/units/hero_417_battle_v3.png")
    riot_path = os.path.join(proj, "assets/art/units/riot_unit.png")
    mars_warden_path = os.path.join(proj, "assets/art/v3_expansion/units/warden_mars_siege.png")
    pink_warden_path = os.path.join(proj, "assets/art/v3_expansion/units/warden_toi700_crystal_archon.png")

    hero_img = Image.open(hero_path).convert("RGBA")
    riot_img = Image.open(riot_path).convert("RGBA")
    mars_warden_img = Image.open(mars_warden_path).convert("RGBA")
    pink_warden_img = Image.open(pink_warden_path).convert("RGBA")

    hero_meta = unit_report["hero_417_battle_v3"]
    riot_meta = unit_report["riot_unit"]
    mars_w_meta = unit_report["warden_mars_siege"]
    pink_w_meta = unit_report["warden_toi700_crystal_archon"]

    # 2. Verify all 29 battle backdrops + render composites
    failures: List[str] = []
    backdrop_report: Dict[str, dict] = {}
    rendered_thumbs: List[Tuple[str, Image.Image]] = []
    flagship_keys = {
        "battle_deck_derelict_reactor",
        "battle_deck_void_sanctum",
        "battle_deck_pink_crystal_abyss",
        "bg_mars_utopia",
    }

    for key, cfg in BACKDROP_CALIBRATION.items():
        full_path = os.path.join(proj, cfg["path"])
        if not os.path.exists(full_path):
            failures.append(f"Missing backdrop file: {full_path}")
            continue

        # Exact screen-space curb Y after shader UV zoom 0.965 + bg_y_shift
        screen_curb_norm = 0.5 + (cfg["raw_curb_y"] - 0.5 - cfg["bg_y_shift"]) / SHADER_ZOOM
        rail_curb_y_1080 = round(screen_curb_norm * H_REF, 1)

        row0_v = (ROW_BOUNDS[0] + ROW_BOUNDS[1]) * 0.5
        row1_v = (ROW_BOUNDS[1] + ROW_BOUNDS[2]) * 0.5
        row2_v = (ROW_BOUNDS[2] + ROW_BOUNDS[3]) * 0.5

        _, y_r0 = grid_point_px(cfg, 0.5, row0_v)
        _, y_r1 = grid_point_px(cfg, 0.5, row1_v)
        _, y_r2 = grid_point_px(cfg, 0.5, row2_v)
        xl_back, _ = grid_point_px(cfg, 0.0, row0_v)
        xr_back, _ = grid_point_px(cfg, 1.0, row0_v)
        xl_front, _ = grid_point_px(cfg, 0.0, row2_v)
        xr_front, _ = grid_point_px(cfg, 1.0, row2_v)

        curb_clearance = round(y_r0 - rail_curb_y_1080, 1)
        if curb_clearance < 18.0:
            failures.append(f"{key}: Row 0 floor_y_back ({y_r0:.1f}) only {curb_clearance:.1f}px below curb ({rail_curb_y_1080:.1f}), need >= 18px")
        if cfg["is_rail_deck"] and y_r0 < 565.0:
            failures.append(f"{key}: rail-deck Row 0 floor_y_back ({y_r0:.1f}) < 565.0")
        if not (690.0 <= y_r2 <= 735.0):
            failures.append(f"{key}: Row 2 floor_y_front ({y_r2:.1f}) outside [690, 735]")
        if not (xl_front < xl_back and xr_front > xr_back):
            failures.append(f"{key}: invalid perspective trapezoid X")

        bg_raw = Image.open(full_path)
        framed = apply_shader_bg_framing(bg_raw, cfg["bg_y_shift"]).convert("RGBA")

        # Draw clean grounded units (NO permanent wireframe grid!) across Row 0, Row 1, Row 2
        # Row 0 (back): Riot Guard at col 4, Hero 417 ghost-check or col 0
        # Row 1 (mid):  Hero 417 at col 1, Sub-Boss Warden at col 4 (2-tile)
        # Row 2 (front): Riot Guard at col 3
        warden_im = pink_warden_img if "pink" in key else mars_warden_img
        warden_mt = pink_w_meta if "pink" in key else mars_w_meta

        placements = [
            (0, 0.5 / 6.0, hero_img, hero_meta, 0.94, 1),
            (0, 4.5 / 6.0, riot_img, riot_meta, 0.86, 1),
            (1, 1.5 / 6.0, hero_img, hero_meta, 0.94, 1),
            (1, 4.5 / 6.0, warden_im, warden_mt, 1.18, 2),
            (2, 2.5 / 6.0, hero_img, hero_meta, 0.94, 1),
            (2, 3.5 / 6.0, riot_img, riot_meta, 0.86, 1),
        ]
        # Draw back-to-front by row
        max_gap = 0.0
        for r_i, u_pos, sp_im, sp_mt, h_sc, szt in placements:
            rv = (ROW_BOUNDS[r_i] + ROW_BOUNDS[r_i + 1]) * 0.5
            fxy = grid_point_px(cfg, u_pos, rv)
            res = composite_unit(framed, sp_im, sp_mt, fxy, r_i, h_sc, cfg, szt)
            max_gap = max(max_gap, res["air_gap_px"])

        # Overlay subtle HUD clearance guides (Top HUD y=0..185, Bottom Hand/Console y=726..1080)
        ov = Image.new("RGBA", (W_REF, H_REF), (0, 0, 0, 0))
        od = ImageDraw.Draw(ov)
        od.rectangle([0, 0, W_REF, 66], fill=(8, 14, 24, 140))
        od.rectangle([15, 72, 573, 240], fill=(8, 18, 30, 120), outline=(60, 210, 255, 160), width=2)
        od.rectangle([W_REF - 573, 72, W_REF - 15, 240], fill=(18, 10, 24, 120), outline=(240, 100, 160, 160), width=2)
        od.rectangle([0, 726, W_REF, H_REF], fill=(6, 10, 16, 155))
        od.line([(0, 726), (W_REF, 726)], fill=(90, 220, 255, 180), width=2)
        # Subtle dashed curb line indicator (cyan) + Row 0/1/2 foot contact ticks on right margin
        od.line([(0, int(rail_curb_y_1080)), (120, int(rail_curb_y_1080))], fill=(255, 80, 80, 220), width=2)
        od.text((8, int(rail_curb_y_1080) - 14), f"CURB y={rail_curb_y_1080:.0f}", fill=(255, 120, 120, 255))
        for ri, ry in enumerate((y_r0, y_r1, y_r2)):
            od.line([(W_REF - 135, int(ry)), (W_REF, int(ry))], fill=(80, 255, 160, 220), width=2)
            od.text((W_REF - 130, int(ry) - 14), f"R{ri} y={ry:.0f}", fill=(120, 255, 180, 255))
        od.rectangle([600, 8, 1320, 44], fill=(0, 0, 0, 200))
        od.text(
            (612, 16),
            f"{key} | shift={cfg['bg_y_shift']:.3f} | curb={rail_curb_y_1080:.0f} | R0={y_r0:.0f} (+{curb_clearance:.0f}px) | R2={y_r2:.0f} | gap={max_gap:.1f}px",
            fill=(255, 240, 190, 255),
        )
        framed.alpha_composite(ov)

        if key in flagship_keys:
            framed.convert("RGB").save(os.path.join(args.out_dir, f"full_{key}.jpg"), quality=92)
        rendered_thumbs.append((key, framed.convert("RGB").resize((640, 360), Image.LANCZOS)))

        backdrop_report[key] = {
            "bg_y_shift": cfg["bg_y_shift"],
            "rail_curb_y": rail_curb_y_1080,
            "floor_y_back": round(y_r0, 1),
            "floor_y_mid": round(y_r1, 1),
            "floor_y_front": round(y_r2, 1),
            "curb_clearance_px": curb_clearance,
            "floor_x_left_back": round(xl_back, 1),
            "floor_x_right_back": round(xr_back, 1),
            "floor_x_left_front": round(xl_front, 1),
            "floor_x_right_front": round(xr_front, 1),
            "max_air_gap_px": max_gap,
        }

    # 3. Pack all 29 rendered composites into contact sheets (9 per sheet)
    per = 9
    for si in range(0, len(rendered_thumbs), per):
        batch = rendered_thumbs[si : si + per]
        sheet = Image.new("RGB", (640 * 3, 360 * 3), (10, 12, 18))
        for idx, (_k, im) in enumerate(batch):
            sheet.paste(im, ((idx % 3) * 640, (idx // 3) * 360))
        sheet.save(os.path.join(args.out_dir, f"verify_sheet_{si // per + 1}.jpg"), quality=90)

    summary = {
        "total_backdrops": len(backdrop_report),
        "total_units_measured": len(unit_report),
        "failures": failures,
        "backdrops": backdrop_report,
        "v3_unit_foot_norms": {
            k: v["foot_row_norm"]
            for k, v in unit_report.items()
            if k.startswith("warden_") or k == "hero_417_battle_v3"
        },
    }
    with open(os.path.join(args.out_dir, "grounding_report.json"), "w", encoding="utf-8") as f:
        json.dump(summary, f, indent=2, ensure_ascii=False)

    print(f"Verified {len(backdrop_report)}/29 battle backdrops & {len(unit_report)} unit PNGs.")
    if failures:
        print("FAILURES:")
        for fl in failures:
            print("  -", fl)
        return 1
    print("ALL 29 BATTLE BACKDROPS PASSED GROUNDING & PERSPECTIVE CHECKS (0 failures)!")
    return 0


if __name__ == "__main__":
    sys.exit(main())
