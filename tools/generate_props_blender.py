"""
Generate realistic low-poly UV-mapped 3D models & PBR textures for Wono Peteng (Godot 4.8 GL Compatibility):
1. Bima's Polhut tactical ranger backpack:
   - assets/models/bima_backpack.glb
   - assets/textures/bima_backpack.png
   - assets/textures/bima_backpack_normal.png
   Orientation: origin at bottom-center Y=0; padded shoulder straps face +Z; outer pockets & rain-flap face -Z.
2. Fuel jerrycan (20L weathered industrial crimson metal):
   - assets/models/fuel_jerrycan.glb
   - assets/textures/fuel_jerrycan.png
   - assets/textures/fuel_jerrycan_normal.png
   Orientation: origin at bottom-center Y=0; X-rib embossed wide panels face +Z/-Z; spout at +X top.
"""

import os
import math
import bpy
import bmesh
from mathutils import Vector, Matrix
import numpy as np

PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
TEX_DIR = os.path.join(PROJECT_ROOT, "assets", "textures")
MDL_DIR = os.path.join(PROJECT_ROOT, "assets", "models")
os.makedirs(TEX_DIR, exist_ok=True)
os.makedirs(MDL_DIR, exist_ok=True)


def save_rgba_png(arr_uint8, path):
    h, w, _ = arr_uint8.shape
    img = bpy.data.images.new(os.path.basename(path), width=w, height=h, alpha=True)
    # Blender expects bottom-to-top flat float32 RGBA
    flipped = np.flipud(arr_uint8).astype(np.float32) / 255.0
    img.pixels.foreach_set(flipped.ravel())
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    return img


def height_to_normal_uint8(height_map, strength=2.6):
    # Sobel-like central difference for seamless tangent-space normal map (OpenGL +Y up)
    dx = np.roll(height_map, -1, axis=1) - np.roll(height_map, 1, axis=1)
    dy = np.roll(height_map, -1, axis=0) - np.roll(height_map, 1, axis=0)
    # Note: image rows increase downward; invert dy for OpenGL +Y normal
    nx = -dx * strength
    ny = dy * strength
    nz = np.ones_like(height_map)
    length = np.sqrt(nx * nx + ny * ny + nz * nz) + 1e-8
    nx /= length
    ny /= length
    nz /= length
    out = np.zeros((height_map.shape[0], height_map.shape[1], 4), dtype=np.uint8)
    out[:, :, 0] = np.clip((nx * 0.5 + 0.5) * 255.0, 0, 255).astype(np.uint8)
    out[:, :, 1] = np.clip((ny * 0.5 + 0.5) * 255.0, 0, 255).astype(np.uint8)
    out[:, :, 2] = np.clip((nz * 0.5 + 0.5) * 255.0, 0, 255).astype(np.uint8)
    out[:, :, 3] = 255
    return out


def value_noise(h, w, scale, seed):
    rng = np.random.default_rng(seed)
    gh = max(2, h // scale)
    gw = max(2, w // scale)
    grid = rng.random((gh, gw), dtype=np.float32)
    yy = np.linspace(0, gh, h, endpoint=False)
    xx = np.linspace(0, gw, w, endpoint=False)
    yi = np.floor(yy).astype(np.int32)
    xi = np.floor(xx).astype(np.int32)
    yf = (yy - yi)[:, None]
    xf = (xx - xi)[None, :]
    y0 = yi[:, None] % gh
    y1 = (yi[:, None] + 1) % gh
    x0 = xi[None, :] % gw
    x1 = (xi[None, :] + 1) % gw
    v00 = grid[y0, x0]
    v10 = grid[y0, x1]
    v01 = grid[y1, x0]
    v11 = grid[y1, x1]
    # Smoothstep
    sy = yf * yf * (3.0 - 2.0 * yf)
    sx = xf * xf * (3.0 - 2.0 * xf)
    top = v00 * (1.0 - sx) + v10 * sx
    bot = v01 * (1.0 - sx) + v11 * sx
    return top * (1.0 - sy) + bot * sy


def draw_rect_mask(h, w, x0, y0, x1, y1):
    yy, xx = np.mgrid[0:h, 0:w]
    return (xx >= x0) & (xx < x1) & (yy >= y0) & (yy < y1)


def draw_dashed_line(height_map, color_rgb, y0, x0, y1, x1, dash=5, gap=4, col=(168, 152, 114), width=1):
    h, w, _ = color_rgb.shape
    steps = max(abs(x1 - x0), abs(y1 - y0), 1)
    for i in range(steps + 1):
        if (i // 1) % (dash + gap) >= dash:
            continue
        t = i / float(steps)
        px = int(round(x0 + (x1 - x0) * t))
        py = int(round(y0 + (y1 - y0) * t))
        for oy in range(-width // 2, width // 2 + 1):
            for ox in range(-width // 2, width // 2 + 1):
                xx = max(0, min(w - 1, px + ox))
                yy = max(0, min(h - 1, py + oy))
                color_rgb[yy, xx] = col
                height_map[yy, xx] = min(1.0, height_map[yy, xx] + 0.12)


# 5x7 crisp bitmap font for stencil "BENSIN 20L" & "POLHUT"
FONT_5X7 = {
    "A": ["01110", "10001", "10001", "11111", "10001", "10001", "10001"],
    "B": ["11110", "10001", "10001", "11110", "10001", "10001", "11110"],
    "C": ["01110", "10001", "10000", "10000", "10000", "10001", "01110"],
    "E": ["11111", "10000", "10000", "11110", "10000", "10000", "11111"],
    "H": ["10001", "10001", "10001", "11111", "10001", "10001", "10001"],
    "I": ["11111", "00100", "00100", "00100", "00100", "00100", "11111"],
    "L": ["10000", "10000", "10000", "10000", "10000", "10000", "11111"],
    "N": ["10001", "11001", "10101", "10011", "10001", "10001", "10001"],
    "O": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
    "P": ["11110", "10001", "10001", "11110", "10000", "10000", "10000"],
    "S": ["01111", "10000", "10000", "01110", "00001", "00001", "11110"],
    "T": ["11111", "00100", "00100", "00100", "00100", "00100", "00100"],
    "U": ["10001", "10001", "10001", "10001", "10001", "10001", "01110"],
    "0": ["01110", "10011", "10101", "10101", "11001", "10001", "01110"],
    "2": ["01110", "10001", "00001", "00110", "01000", "10000", "11111"],
    " ": ["00000", "00000", "00000", "00000", "00000", "00000", "00000"],
}


def stamp_text(rgb, text, x_start, y_start, scale, color, alpha=1.0):
    h, w, _ = rgb.shape
    cx = x_start
    for ch in text:
        glyph = FONT_5X7.get(ch.upper(), FONT_5X7[" "])
        for gy, row in enumerate(glyph):
            for gx, bit in enumerate(row):
                if bit == "1":
                    y0 = max(0, y_start + gy * scale)
                    y1 = min(h, y_start + (gy + 1) * scale)
                    x0 = max(0, cx + gx * scale)
                    x1 = min(w, cx + (gx + 1) * scale)
                    if y1 > y0 and x1 > x0:
                        rgb[y0:y1, x0:x1] = (
                            rgb[y0:y1, x0:x1] * (1.0 - alpha) + np.array(color, dtype=np.float32) * alpha
                        )
        cx += 6 * scale


# =====================================================================
# 1. TEXTURE ATLAS: BIMA POLHUT BACKPACK (512 x 512)
# Regions (in image pixel coords top-to-bottom, UV v = 1 - y/512):
#   Top half   y=[0..256],   x=[0..256]   -> Olive-drab ripstop canvas (body, flap, pockets)
#   Top right  y=[0..256],   x=[256..512] -> Flap / pocket panel with POLHUT patch & zipper seam
#   Bot left   y=[256..384], x=[0..256]   -> Dark reinforced cordura/leather base & bedroll tarp
#   Bot right  y=[256..384], x=[256..512] -> Ribbed charcoal nylon strap webbing
#   Bottom bar y=[384..512], x=[0..256]   -> Padded breathable mesh (back / shoulder pad inner)
#   Bottom rt  y=[384..512], x=[256..512] -> Brushed gunmetal buckles & zipper metal
# =====================================================================
def generate_backpack_textures():
    S = 512
    yy, xx = np.mgrid[0:S, 0:S]
    n_macro = value_noise(S, S, 64, 101)
    n_mid = value_noise(S, S, 16, 202)
    n_fine = value_noise(S, S, 4, 303)
    fbm = n_macro * 0.50 + n_mid * 0.32 + n_fine * 0.18

    # Ripstop woven grid micro-pattern
    warp = (np.sin(xx * (math.pi / 2.0)) * 0.5 + 0.5)
    weft = (np.sin(yy * (math.pi / 2.0)) * 0.5 + 0.5)
    rip_x = ((xx % 12) == 0).astype(np.float32)
    rip_y = ((yy % 12) == 0).astype(np.float32)
    ripstop = np.clip((warp * 0.5 + weft * 0.5) * 0.35 + (rip_x + rip_y) * 0.42, 0.0, 1.0)

    rgb = np.zeros((S, S, 3), dtype=np.float32)
    hmap = np.zeros((S, S), dtype=np.float32)

    # Region A: Main olive-drab ripstop canvas (#34422C)
    base_olive = np.array([54.0, 68.0, 44.0], dtype=np.float32)
    wear = (fbm - 0.5) * 26.0
    rgb[:, :] = base_olive[None, None, :] + wear[:, :, None] + (ripstop[:, :, None] - 0.25) * 10.0
    hmap[:, :] = 0.45 + ripstop * 0.22 + (n_fine - 0.5) * 0.08

    # Mud/rain weathering gradient along bottom of main canvas region
    mud_m = np.clip((yy - 165.0) / 90.0, 0.0, 1.0) * (np.clip(fbm * 1.4 - 0.2, 0.0, 1.0)) * (yy < 256)
    mud_col = np.array([46.0, 39.0, 30.0], dtype=np.float32)
    rgb = rgb * (1.0 - mud_m[:, :, None] * 0.58) + mud_col[None, None, :] * (mud_m[:, :, None] * 0.58)

    # Subtle stitched border seams on Region A
    draw_dashed_line(hmap, rgb, 14, 14, 14, 242, col=(142, 134, 98), width=1)
    draw_dashed_line(hmap, rgb, 242, 14, 242, 242, col=(142, 134, 98), width=1)
    draw_dashed_line(hmap, rgb, 14, 14, 242, 14, col=(142, 134, 98), width=1)
    draw_dashed_line(hmap, rgb, 14, 242, 242, 242, col=(142, 134, 98), width=1)

    # Region B: Front rain flap & utility pocket panel (x=256..512, y=0..256)
    # Slightly darker olive canvas + stitched perimeter + POLHUT ranger patch + zipper welt
    flap_m = draw_rect_mask(S, S, 256, 0, 512, 256)
    rgb[flap_m] = (base_olive * 0.90)[None, :] + (wear[flap_m, None]) + (ripstop[flap_m, None] - 0.25) * 9.0
    mud_b = np.clip((yy - 175.0) / 80.0, 0.0, 1.0) * fbm * flap_m
    rgb = rgb * (1.0 - mud_b[:, :, None] * 0.45) + mud_col[None, None, :] * (mud_b[:, :, None] * 0.45)

    # Subtle stitched seam frame on Region B
    draw_dashed_line(hmap, rgb, 18, 274, 18, 494, col=(150, 138, 98), width=1)
    draw_dashed_line(hmap, rgb, 238, 274, 238, 494, col=(150, 138, 98), width=1)
    draw_dashed_line(hmap, rgb, 18, 274, 238, 274, col=(150, 138, 98), width=1)
    draw_dashed_line(hmap, rgb, 18, 494, 238, 494, col=(150, 138, 98), width=1)

    # Olive-amber Polhut patch emblem centered near upper-middle of Region B (x=320..448, y=56..112)
    patch_border = draw_rect_mask(S, S, 316, 54, 452, 114)
    patch_inner = draw_rect_mask(S, S, 322, 60, 446, 108)
    rgb[patch_border] = np.array([138.0, 104.0, 46.0], dtype=np.float32)
    hmap[patch_border] = 0.72
    rgb[patch_inner] = np.array([42.0, 50.0, 34.0], dtype=np.float32) + (n_fine[patch_inner, None] - 0.5) * 14.0
    hmap[patch_inner] = 0.66
    stamp_text(rgb, "POLHUT", 332, 70, 3, (214, 180, 96), alpha=0.92)

    # Recessed zipper track band across lower third of Region B (y=170..190)
    zip_welt = draw_rect_mask(S, S, 276, 168, 492, 194)
    zip_teeth = draw_rect_mask(S, S, 280, 177, 488, 185)
    rgb[zip_welt] = np.array([28.0, 30.0, 26.0], dtype=np.float32)
    hmap[zip_welt] = 0.30
    teeth_pat = ((xx % 6) < 3)
    zt_m = zip_teeth & teeth_pat
    rgb[zt_m] = np.array([98.0, 96.0, 88.0], dtype=np.float32)
    hmap[zt_m] = 0.58

    # Region C: Dark reinforced cordura/leather base & poncho bedroll (x=0..256, y=256..384)
    base_m = draw_rect_mask(S, S, 0, 256, 256, 384)
    cordura = np.array([36.0, 30.0, 24.0], dtype=np.float32)
    pebble = value_noise(S, S, 4, 404)
    rgb[base_m] = cordura[None, :] + (fbm[base_m, None] - 0.5) * 18.0 + (pebble[base_m, None] - 0.5) * 10.0
    hmap[base_m] = 0.42 + pebble[base_m] * 0.25
    # Scuff marks
    scuff = (n_mid > 0.72) & base_m
    rgb[scuff] += np.array([18.0, 15.0, 11.0], dtype=np.float32)

    # Region D: Ribbed matte charcoal strap webbing (x=256..512, y=256..384)
    strap_m = draw_rect_mask(S, S, 256, 256, 512, 384)
    rib = (np.sin(yy * (math.pi / 2.2)) * 0.5 + 0.5)
    web_col = np.array([27.0, 28.0, 30.0], dtype=np.float32)
    rgb[strap_m] = web_col[None, :] + (rib[strap_m, None] - 0.5) * 14.0 + (n_fine[strap_m, None] - 0.5) * 8.0
    hmap[strap_m] = 0.38 + rib[strap_m] * 0.34
    # Edge binding stripes
    edge_d = strap_m & ((xx % 64 < 4) | (xx % 64 >= 60))
    rgb[edge_d] *= 1.35

    # Region E: Padded breathable mesh back panel (x=0..256, y=384..512)
    mesh_m = draw_rect_mask(S, S, 0, 384, 256, 512)
    hx = (xx % 8) - 4
    hy = ((yy + (xx // 8) * 4) % 8) - 4
    pores = ((hx * hx + hy * hy) < 6.0).astype(np.float32)
    rgb[mesh_m] = np.array([34.0, 36.0, 34.0], dtype=np.float32) * (1.0 - pores[mesh_m, None] * 0.45) + (n_fine[mesh_m, None] - 0.5) * 8.0
    hmap[mesh_m] = 0.60 - pores[mesh_m] * 0.35

    # Region F: Brushed gunmetal hardware (x=256..512, y=384..512)
    metal_m = draw_rect_mask(S, S, 256, 384, 512, 512)
    brushed = value_noise(S, S, 2, 505) * 0.3 + np.sin(xx * 0.55) * 0.08 + 0.5
    gun_col = np.array([78.0, 80.0, 82.0], dtype=np.float32)
    rgb[metal_m] = gun_col[None, :] + (brushed[metal_m, None] - 0.5) * 32.0
    hmap[metal_m] = 0.50 + brushed[metal_m] * 0.14

    rgba = np.zeros((S, S, 4), dtype=np.uint8)
    rgba[:, :, :3] = np.clip(rgb, 0, 255).astype(np.uint8)
    rgba[:, :, 3] = 255
    normal_rgba = height_to_normal_uint8(hmap, strength=2.8)

    albedo_path = os.path.join(TEX_DIR, "bima_backpack.png")
    normal_path = os.path.join(TEX_DIR, "bima_backpack_normal.png")
    albedo_img = save_rgba_png(rgba, albedo_path)
    normal_img = save_rgba_png(normal_rgba, normal_path)
    return albedo_img, normal_img


# =====================================================================
# 2. TEXTURE ATLAS: FUEL JERRYCAN 20L (512 x 512)
# Regions (in image pixel coords top-to-bottom):
#   Left-Top   y=[0..384],   x=[0..256]   -> Wide face panel with weathered crimson paint, X-rib shadow, & "BENSIN 20L" warning band
#   Right-Top  y=[0..384],   x=[256..512] -> Plain weathered crimson painted metal (sides, back edge, handle, top)
#   Bottom     y=[384..512], x=[0..256]   -> Grimy dark soot/base wear metal
#   Bottom rt  y=[384..512], x=[256..512] -> Dark oxidized spout cap metal
# =====================================================================
def generate_jerrycan_textures():
    S = 512
    yy, xx = np.mgrid[0:S, 0:S]
    n_macro = value_noise(S, S, 64, 601)
    n_mid = value_noise(S, S, 16, 702)
    n_fine = value_noise(S, S, 4, 803)
    fbm = n_macro * 0.48 + n_mid * 0.34 + n_fine * 0.18

    rgb = np.zeros((S, S, 3), dtype=np.float32)
    hmap = np.full((S, S), 0.50, dtype=np.float32)

    # Base weathered industrial crimson paint (#8E1E17)
    base_red = np.array([142.0, 30.0, 23.0], dtype=np.float32)
    rgb[:, :] = base_red[None, None, :] + (fbm[:, :, None] - 0.5) * 34.0
    hmap[:, :] = 0.50 + (n_fine - 0.5) * 0.08 + (n_mid - 0.5) * 0.06

    # Scratches & bare steel edge wear (subtle, realistic)
    rng = np.random.default_rng(909)
    steel_col = np.array([124.0, 120.0, 114.0], dtype=np.float32)
    rust_col = np.array([68.0, 36.0, 24.0], dtype=np.float32)
    for _ in range(95):
        sx = int(rng.integers(0, S))
        sy = int(rng.integers(0, 384))
        ang = rng.uniform(-0.8, 0.8)
        ln = int(rng.integers(8, 34))
        for k in range(ln):
            px = (sx + int(round(math.cos(ang) * k))) % S
            py = max(0, min(383, sy + int(round(math.sin(ang) * k))))
            rgb[py, px] = rgb[py, px] * 0.35 + steel_col * 0.65
            hmap[py, px] = 0.38

    # Subtle rust patches near seams
    rust_m = np.clip((n_macro * 0.6 + n_mid * 0.4 - 0.62) * 3.2, 0.0, 1.0) * (yy < 384)
    rgb = rgb * (1.0 - rust_m[:, :, None] * 0.65) + rust_col[None, None, :] * (rust_m[:, :, None] * 0.65)

    # Wide side panel region (x=0..256, y=0..384): frame grime, warning band, & crisp "BENSIN 20L" stencil
    panel_m = draw_rect_mask(S, S, 0, 0, 256, 384)
    # Dark edge border vignette for welded seam depth
    dist_edge = np.minimum(np.minimum(xx, 255 - xx), np.minimum(yy, 383 - yy))
    seam_shade = np.clip(dist_edge / 26.0, 0.62, 1.0)
    rgb[panel_m] *= seam_shade[panel_m, None]

    # Yellow-amber industrial caution stripe band (y=46..118, x=18..238)
    band_m = draw_rect_mask(S, S, 18, 46, 238, 118)
    band_border = draw_rect_mask(S, S, 14, 42, 242, 122) & (~band_m)
    y_col = np.array([218.0, 172.0, 42.0], dtype=np.float32)
    d_col = np.array([34.0, 24.0, 20.0], dtype=np.float32)
    # Wear chips inside painted band
    band_alpha = np.clip(0.92 - np.clip((fbm - 0.64) * 2.5, 0.0, 0.55), 0.35, 0.94)
    rgb[band_border] = rgb[band_border] * 0.25 + d_col * 0.75
    rgb[band_m] = rgb[band_m] * (1.0 - band_alpha[band_m, None]) + y_col[None, :] * band_alpha[band_m, None]
    # Crisp dark stencil text
    stamp_text(rgb, "BENSIN", 42, 56, 4, (28, 22, 18), alpha=0.88)
    stamp_text(rgb, "20L", 94, 92, 3, (28, 22, 18), alpha=0.88)

    # Bottom grime & oil soot near lower seam of wide face
    soot_p = np.clip((yy - 270.0) / 114.0, 0.0, 1.0) * fbm * panel_m
    soot_col = np.array([26.0, 20.0, 18.0], dtype=np.float32)
    rgb = rgb * (1.0 - soot_p[:, :, None] * 0.68) + soot_col[None, None, :] * (soot_p[:, :, None] * 0.68)

    # Embossed X-rib normal hint on wide panel (matches 3D X-ribs)
    cx = (xx - 128.0) / 100.0
    cy = (yy - 245.0) / 115.0
    in_x_zone = panel_m & (np.abs(cx) < 0.85) & (np.abs(cy) < 0.85)
    d1 = np.abs(cx - cy)
    d2 = np.abs(cx + cy)
    rib_x = np.clip(1.0 - np.minimum(d1, d2) / 0.14, 0.0, 1.0) * in_x_zone
    hmap -= rib_x * 0.20

    # Oil grime around spout neck on Region B (x=256..512, y=0..90)
    oil_m = np.clip(1.0 - (yy / 90.0), 0.0, 1.0) * (xx >= 256) * fbm
    rgb = rgb * (1.0 - oil_m[:, :, None] * 0.45) + soot_col[None, None, :] * (oil_m[:, :, None] * 0.45)

    # Region C: Heavily scuffed/grimy base steel (x=0..256, y=384..512)
    base_m = draw_rect_mask(S, S, 0, 384, 256, 512)
    rgb[base_m] = np.array([46.0, 24.0, 20.0], dtype=np.float32) + (fbm[base_m, None] - 0.5) * 26.0
    hmap[base_m] = 0.44 + (n_fine[base_m] - 0.5) * 0.18

    # Region D: Dark oxidized cap & clasp metal (x=256..512, y=384..512)
    cap_m = draw_rect_mask(S, S, 256, 384, 512, 512)
    cap_rib = (np.sin(xx * (math.pi / 4.0)) * 0.5 + 0.5)
    rgb[cap_m] = np.array([48.0, 50.0, 52.0], dtype=np.float32) + (cap_rib[cap_m, None] - 0.5) * 20.0 + (n_fine[cap_m, None] - 0.5) * 10.0
    hmap[cap_m] = 0.42 + cap_rib[cap_m] * 0.28

    rgba = np.zeros((S, S, 4), dtype=np.uint8)
    rgba[:, :, :3] = np.clip(rgb, 0, 255).astype(np.uint8)
    rgba[:, :, 3] = 255
    normal_rgba = height_to_normal_uint8(hmap, strength=2.6)

    albedo_path = os.path.join(TEX_DIR, "fuel_jerrycan.png")
    normal_path = os.path.join(TEX_DIR, "fuel_jerrycan_normal.png")
    albedo_img = save_rgba_png(rgba, albedo_path)
    normal_img = save_rgba_png(normal_rgba, normal_path)
    return albedo_img, normal_img


# =====================================================================
# Blender helpers
# =====================================================================
def reset_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def make_pbr_mat(name, albedo_img, normal_img, roughness=0.85, metallic=0.0, normal_strength=0.9):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metallic

    tex_c = nt.nodes.new("ShaderNodeTexImage")
    tex_c.image = albedo_img
    nt.links.new(tex_c.outputs["Color"], bsdf.inputs["Base Color"])

    tex_n = nt.nodes.new("ShaderNodeTexImage")
    tex_n.image = normal_img
    normal_img.colorspace_settings.name = "Non-Color"
    nrm = nt.nodes.new("ShaderNodeNormalMap")
    nrm.inputs["Strength"].default_value = normal_strength
    nt.links.new(tex_n.outputs["Color"], nrm.inputs["Color"])
    nt.links.new(nrm.outputs["Normal"], bsdf.inputs["Normal"])

    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return mat


def map_object_uv_rect(obj, u0, v0, u1, v1):
    # Note: image row 0 is top (UV v=1); callers pass bottom-to-top UV (0..1)
    mesh = obj.data
    bm = bmesh.new()
    bm.from_mesh(mesh)
    uv_layer = bm.loops.layers.uv.verify()
    # Compute local bounds for clean planar box projection per face normal
    xs = [v.co.x for v in bm.verts]
    ys = [v.co.y for v in bm.verts]
    zs = [v.co.z for v in bm.verts]
    min_x, max_x = min(xs), max(xs)
    min_y, max_y = min(ys), max(ys)
    min_z, max_z = min(zs), max(zs)
    sx = max(max_x - min_x, 1e-4)
    sy = max(max_y - min_y, 1e-4)
    sz = max(max_z - min_z, 1e-4)
    for f in bm.faces:
        n = f.normal
        ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
        for loop in f.loops:
            co = loop.vert.co
            if az >= ax and az >= ay:
                tu = (co.x - min_x) / sx
                tv = (co.y - min_y) / sy
            elif ax >= ay:
                tu = (co.z - min_z) / sz
                tv = (co.y - min_y) / sy
            else:
                tu = (co.x - min_x) / sx
                tv = (co.z - min_z) / sz
            # Keep slight margin inside tile rect to avoid atlas bleeding
            m = 0.03
            tu = m + tu * (1.0 - 2.0 * m)
            tv = m + tv * (1.0 - 2.0 * m)
            loop[uv_layer].uv = (u0 + (u1 - u0) * tu, v0 + (v1 - v0) * tv)
    bm.to_mesh(mesh)
    bm.free()


def map_object_uv_rect_front_z(obj, u0, v0, u1, v1, front_side="Y"):
    """For Blender Z-up geometry where front/back wide faces lie on +-Y (exported as +-Z in glTF)."""
    mesh = obj.data
    bm = bmesh.new()
    bm.from_mesh(mesh)
    uv_layer = bm.loops.layers.uv.verify()
    xs = [v.co.x for v in bm.verts]
    ys = [v.co.y for v in bm.verts]
    zs = [v.co.z for v in bm.verts]
    min_x, max_x = min(xs), max(xs)
    min_y, max_y = min(ys), max(ys)
    min_z, max_z = min(zs), max(zs)
    sx = max(max_x - min_x, 1e-4)
    sy = max(max_y - min_y, 1e-4)
    sz = max(max_z - min_z, 1e-4)
    for f in bm.faces:
        n = f.normal
        ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
        for loop in f.loops:
            co = loop.vert.co
            if ay >= ax and ay >= az:
                tu = (co.x - min_x) / sx
                if n.y < 0:
                    tu = 1.0 - tu
                tv = (co.z - min_z) / sz
            elif ax >= az:
                tu = (co.y - min_y) / sy
                tv = (co.z - min_z) / sz
            else:
                tu = (co.x - min_x) / sx
                tv = (co.y - min_y) / sy
            m = 0.025
            tu = m + tu * (1.0 - 2.0 * m)
            tv = m + tv * (1.0 - 2.0 * m)
            loop[uv_layer].uv = (u0 + (u1 - u0) * tu, v0 + (v1 - v0) * tv)
    bm.to_mesh(mesh)
    bm.free()


def add_beveled_box(name, size, loc, bevel=0.015, segs=2, rot=(0.0, 0.0, 0.0), mat=None):
    # Note: Blender Z-up; glTF export maps (x, y, z)_Blender -> (x, z, -y)_Godot!
    # Therefore: Blender +Y becomes Godot -Z (outer pocket side behind wearer).
    #            Blender -Y becomes Godot +Z (padded shoulder straps hugging wearer's back).
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc, rotation=rot)
    obj = bpy.context.active_object
    obj.name = name
    obj.scale = size
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    if bevel > 0.0:
        mod = obj.modifiers.new(name="Bevel", type="BEVEL")
        mod.width = bevel
        mod.segments = segs
        mod.limit_method = "NONE"
        bpy.ops.object.modifier_apply(modifier=mod.name)
    bpy.ops.object.shade_smooth()
    if mat is not None:
        obj.data.materials.append(mat)
    return obj


def add_cylinder(name, radius, depth, loc, rot=(0.0, 0.0, 0.0), verts=14, mat=None):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=radius, depth=depth, location=loc, rotation=rot)
    obj = bpy.context.active_object
    obj.name = name
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    bpy.ops.object.shade_smooth()
    if mat is not None:
        obj.data.materials.append(mat)
    return obj


def join_and_export_glb(objs, out_path):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    joined = bpy.context.active_object
    joined.name = os.path.splitext(os.path.basename(out_path))[0]
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

    # Ensure origin sits cleanly at bottom center (Blender z=0 -> Godot y=0)
    min_z = min((joined.matrix_world @ v.co).z for v in joined.data.vertices)
    for v in joined.data.vertices:
        v.co.z -= min_z
    joined.data.update()

    bpy.ops.export_scene.gltf(
        filepath=out_path,
        export_format="GLB",
        use_selection=True,
        export_yup=True,
        export_apply=True,
        export_image_format="AUTO",
        export_normals=True,
        export_texcoords=True,
        export_materials="EXPORT",
    )
    tri_count = sum(max(1, len(p.vertices) - 2) for p in joined.data.polygons)
    print(f"[BLENDER] Exported {out_path} ({tri_count} tris)")


# =====================================================================
# BUILD 1: Bima's Polhut Tactical Backpack (bima_backpack.glb)
# Blender coords: X=width, Y=depth (+Y -> Godot -Z outer pockets, -Y -> Godot +Z shoulder straps), Z=height (up)
# =====================================================================
def build_backpack():
    reset_scene()
    albedo_img, normal_img = generate_backpack_textures()
    mat_canvas = make_pbr_mat("BackpackCanvas", albedo_img, normal_img, roughness=0.90, metallic=0.0, normal_strength=0.95)
    mat_metal = make_pbr_mat("BackpackMetal", albedo_img, normal_img, roughness=0.42, metallic=0.72, normal_strength=0.6)

    parts = []
    # UV rect helpers (image top-left origin converted to Blender bottom-left UV)
    # A (canvas):    x=0..256, y=0..256     -> u=0.0..0.5, v=0.5..1.0
    # B (flap/patch):x=256..512, y=0..256   -> u=0.5..1.0, v=0.5..1.0
    # C (cordura):   x=0..256, y=256..384   -> u=0.0..0.5, v=0.25..0.5
    # D (straps):    x=256..512, y=256..384 -> u=0.5..1.0, v=0.25..0.5
    # E (mesh pad):  x=0..256, y=384..512   -> u=0.0..0.5, v=0.0..0.25
    # F (gunmetal):  x=256..512, y=384..512 -> u=0.5..1.0, v=0.0..0.25

    # 1. Contoured main pack body (tapered slightly narrower at top)
    body = add_beveled_box("PackBody", (0.31, 0.165, 0.44), (0.0, 0.0, 0.235), bevel=0.032, segs=2, mat=mat_canvas)
    for v in body.data.vertices:
        if v.co.z > 0.26:
            t = (v.co.z - 0.26) / 0.20
            v.co.x *= (1.0 - 0.11 * t)
            v.co.y *= (1.0 - 0.14 * t)
    body.data.update()
    map_object_uv_rect_front_z(body, 0.0, 0.5, 0.5, 1.0)
    parts.append(body)

    # 2. Dark reinforced cordura bottom boot
    boot = add_beveled_box("PackBoot", (0.318, 0.172, 0.085), (0.0, 0.0, 0.045), bevel=0.020, segs=2, mat=mat_canvas)
    map_object_uv_rect_front_z(boot, 0.0, 0.25, 0.5, 0.5)
    parts.append(boot)

    # 3. Overhanging rain flap (outer side +Y) with Polhut patch & zipper seam
    flap = add_beveled_box("PackFlap", (0.295, 0.185, 0.14), (0.0, 0.015, 0.405), bevel=0.026, segs=2, rot=(-0.10, 0.0, 0.0), mat=mat_canvas)
    map_object_uv_rect_front_z(flap, 0.5, 0.5, 1.0, 1.0)
    parts.append(flap)

    # 4. Outer front zippered utility pocket (+Y)
    pocket = add_beveled_box("FrontPocket", (0.235, 0.068, 0.195), (0.0, 0.098, 0.175), bevel=0.020, segs=2, mat=mat_canvas)
    map_object_uv_rect_front_z(pocket, 0.5, 0.5, 1.0, 1.0)
    parts.append(pocket)

    # 5. Two side bottle pouches (+X / -X)
    for sx in (-1.0, 1.0):
        sp = add_beveled_box(f"SidePouch_{sx}", (0.056, 0.115, 0.165), (sx * 0.165, 0.005, 0.165), bevel=0.015, segs=1, mat=mat_canvas)
        map_object_uv_rect(sp, 0.0, 0.5, 0.5, 1.0)
        parts.append(sp)

    # 6. Rolled rain-poncho / bedroll strapped at bottom (+Y)
    roll = add_cylinder("Bedroll", 0.044, 0.275, (0.0, 0.088, 0.046), rot=(0.0, math.pi * 0.5, 0.0), verts=12, mat=mat_canvas)
    map_object_uv_rect(roll, 0.0, 0.25, 0.5, 0.5)
    parts.append(roll)

    # 7. Compression straps & gunmetal buckles (outer +Y)
    for sx in (-0.088, 0.088):
        st = add_beveled_box(f"CompStrap_{sx}", (0.026, 0.018, 0.30), (sx, 0.106, 0.265), bevel=0.003, segs=1, mat=mat_canvas)
        map_object_uv_rect(st, 0.5, 0.25, 1.0, 0.5)
        parts.append(st)
        bk = add_beveled_box(f"Buckle_{sx}", (0.036, 0.024, 0.030), (sx, 0.114, 0.285), bevel=0.004, segs=1, mat=mat_metal)
        map_object_uv_rect(bk, 0.5, 0.0, 1.0, 0.25)
        parts.append(bk)
        # Bottom bedroll strap loops
        bst = add_beveled_box(f"RollStrap_{sx}", (0.024, 0.098, 0.096), (sx, 0.088, 0.048), bevel=0.004, segs=1, mat=mat_canvas)
        map_object_uv_rect(bst, 0.5, 0.25, 1.0, 0.5)
        parts.append(bst)

    # 8. Top carry handle
    handle = add_beveled_box("TopHandle", (0.12, 0.026, 0.030), (0.0, -0.02, 0.486), bevel=0.008, segs=1, mat=mat_canvas)
    map_object_uv_rect(handle, 0.5, 0.25, 1.0, 0.5)
    parts.append(handle)

    # 9. Breathable padded back panel & lumbar pad (-Y -> Godot +Z facing wearer's back)
    back_pad = add_beveled_box("BackPad", (0.255, 0.028, 0.36), (0.0, -0.088, 0.235), bevel=0.012, segs=1, mat=mat_canvas)
    map_object_uv_rect(back_pad, 0.0, 0.0, 0.5, 0.25)
    parts.append(back_pad)

    # 10. Two contoured padded shoulder straps (-Y -> Godot +Z hugging wearer's back/shoulders)
    for sx in (-0.092, 0.092):
        ss = add_beveled_box(f"ShoulderStrap_{sx}", (0.056, 0.026, 0.35), (sx, -0.106, 0.255), bevel=0.009, segs=1, mat=mat_canvas)
        # Subtle bow outward in middle for ergonomic strap look
        for v in ss.data.vertices:
            tz = (v.co.z - 0.08) / 0.35
            v.co.y -= math.sin(max(0.0, min(1.0, tz)) * math.pi) * 0.018
        ss.data.update()
        map_object_uv_rect(ss, 0.5, 0.25, 1.0, 0.5)
        parts.append(ss)

    join_and_export_glb(parts, os.path.join(MDL_DIR, "bima_backpack.glb"))


# =====================================================================
# BUILD 2: Industrial 20L Fuel Jerrycan (fuel_jerrycan.glb)
# Blender coords: X=width (0.34), Y=depth (0.18), Z=height (0.47)
# =====================================================================
def build_jerrycan():
    reset_scene()
    albedo_img, normal_img = generate_jerrycan_textures()
    mat_paint = make_pbr_mat("JerrycanMetal", albedo_img, normal_img, roughness=0.46, metallic=0.38, normal_strength=0.9)
    mat_cap = make_pbr_mat("JerrycanCap", albedo_img, normal_img, roughness=0.52, metallic=0.68, normal_strength=0.75)

    parts = []
    # UV rects (image top-left origin -> Blender bottom-left UV)
    # Wide panel + BENSIN 20L band: x=0..256, y=0..384   -> u=0.0..0.5, v=0.25..1.0
    # Plain red metal:               x=256..512, y=0..384 -> u=0.5..1.0, v=0.25..1.0
    # Grimy base steel:              x=0..256, y=384..512 -> u=0.0..0.5, v=0.0..0.25
    # Cap oxidized metal:            x=256..512, y=384..512 -> u=0.5..1.0, v=0.0..0.25

    # 1. Main beveled jerrycan body with sloped shoulder near +X spout
    body = add_beveled_box("CanBody", (0.33, 0.165, 0.40), (0.0, 0.0, 0.20), bevel=0.022, segs=2, mat=mat_paint)
    for v in body.data.vertices:
        # Slope top-right corner slightly downward toward spout neck
        if v.co.z > 0.34 and v.co.x > 0.06:
            t = (v.co.x - 0.06) / 0.11
            v.co.z -= t * 0.048
    body.data.update()
    # Map front/back (+-Y) wide faces to warning panel, side/top faces to plain red metal
    bm = bmesh.new()
    bm.from_mesh(body.data)
    uv_layer = bm.loops.layers.uv.verify()
    for f in bm.faces:
        n = f.normal
        ay = abs(n.y)
        ax = abs(n.x)
        az = abs(n.z)
        if ay >= ax and ay >= az:
            u0, v0, u1, v1 = 0.0, 0.25, 0.5, 1.0
            for loop in f.loops:
                co = loop.vert.co
                tu = (co.x + 0.165) / 0.33
                if n.y > 0:
                    tu = 1.0 - tu
                tv = co.z / 0.40
                tu = 0.02 + max(0.0, min(1.0, tu)) * 0.96
                tv = 0.02 + max(0.0, min(1.0, tv)) * 0.96
                loop[uv_layer].uv = (u0 + (u1 - u0) * tu, v0 + (v1 - v0) * tv)
        elif n.z < -0.7:
            u0, v0, u1, v1 = 0.0, 0.0, 0.5, 0.25
            for loop in f.loops:
                co = loop.vert.co
                tu = (co.x + 0.165) / 0.33
                tv = (co.y + 0.0825) / 0.165
                loop[uv_layer].uv = (u0 + (u1 - u0) * tu, v0 + (v1 - v0) * tv)
        else:
            u0, v0, u1, v1 = 0.5, 0.25, 1.0, 1.0
            for loop in f.loops:
                co = loop.vert.co
                tu = (co.y + 0.0825) / 0.165
                tv = co.z / 0.40
                loop[uv_layer].uv = (u0 + (u1 - u0) * max(0.02, min(0.98, tu)), v0 + (v1 - v0) * max(0.02, min(0.98, tv)))
    bm.to_mesh(body.data)
    bm.free()
    parts.append(body)

    # 2. Structural X-ribs on both wide faces (+Y / -Y)
    for sy in (-1.0, 1.0):
        for ang in (0.76, -0.76):
            rib = add_beveled_box(f"XRib_{sy}_{ang}", (0.20, 0.016, 0.024), (0.0, sy * 0.082, 0.155), bevel=0.005, segs=1, rot=(0.0, ang, 0.0), mat=mat_paint)
            map_object_uv_rect(rib, 0.5, 0.25, 1.0, 1.0)
            parts.append(rib)

    # 3. Triple-bar carrying handle on top (-X side of top deck)
    for hy in (-0.052, 0.0, 0.052):
        bar = add_beveled_box(f"HandleBar_{hy}", (0.195, 0.018, 0.018), (-0.045, hy, 0.448), bevel=0.005, segs=1, mat=mat_paint)
        map_object_uv_rect(bar, 0.5, 0.25, 1.0, 1.0)
        parts.append(bar)
    for hx in (-0.132, 0.042):
        post = add_beveled_box(f"HandlePost_{hx}", (0.024, 0.125, 0.064), (hx, 0.0, 0.418), bevel=0.005, segs=1, mat=mat_paint)
        map_object_uv_rect(post, 0.5, 0.25, 1.0, 1.0)
        parts.append(post)

    # 4. Angled cylindrical pouring spout neck + oxidized ribbed cap + clasp
    neck = add_cylinder("SpoutNeck", 0.028, 0.065, (0.118, 0.0, 0.405), rot=(0.0, 0.36, 0.0), verts=14, mat=mat_paint)
    map_object_uv_rect(neck, 0.5, 0.25, 1.0, 1.0)
    parts.append(neck)

    cap = add_cylinder("SpoutCap", 0.036, 0.032, (0.132, 0.0, 0.436), rot=(0.0, 0.36, 0.0), verts=14, mat=mat_cap)
    map_object_uv_rect(cap, 0.5, 0.0, 1.0, 0.25)
    parts.append(cap)

    clasp = add_beveled_box("CapClasp", (0.022, 0.028, 0.055), (0.156, 0.0, 0.412), bevel=0.004, segs=1, rot=(0.0, 0.36, 0.0), mat=mat_cap)
    map_object_uv_rect(clasp, 0.5, 0.0, 1.0, 0.25)
    parts.append(clasp)

    join_and_export_glb(parts, os.path.join(MDL_DIR, "fuel_jerrycan.glb"))


if __name__ == "__main__":
    build_backpack()
    build_jerrycan()
    print("[BLENDER] All props generated successfully!")
