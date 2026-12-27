#!/usr/bin/env python3
"""
Generate cohesive 16/32-bit pixel-art buildings, street props, and quest sprites
for Kota Unggul, and rebuild kota.png, thumb_kota.png, kota.json, and kota.props.json
without ugly beige building-lot boxes or mismatched cartoon clipart.
"""
import json
import math
import os
import random
import sys
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))
import maps_gen as mg

PROP_DIR = os.path.join(ROOT, "assets", "sprites", "props")
SPR_DIR = os.path.join(ROOT, "assets", "sprites")
MAP_DIR = os.path.join(ROOT, "assets", "maps")
os.makedirs(PROP_DIR, exist_ok=True)

OUTLINE = (28, 24, 30, 255)


def new_px(w: int, h: int):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)


def save_px(im: Image.Image, path: str, scale: int = 3):
    out = im.resize((im.width * scale, im.height * scale), Image.NEAREST)
    out.save(path)
    print(f"saved {os.path.basename(path)}: {out.size}")


def draw_window(d: ImageDraw.ImageDraw, x0: int, y0: int, w: int, h: int, frame=(92, 62, 38, 255), glow=True):
    d.rectangle([x0, y0, x0 + w - 1, y0 + h - 1], fill=frame, outline=OUTLINE)
    pane_hi = (255, 232, 152, 255) if glow else (138, 196, 224, 255)
    pane_lo = (230, 184, 96, 255) if glow else (88, 146, 182, 255)
    d.rectangle([x0 + 2, y0 + 2, x0 + w - 3, y0 + h - 3], fill=pane_lo)
    d.rectangle([x0 + 2, y0 + 2, x0 + w // 2 - 1, y0 + h // 2 - 1], fill=pane_hi)
    # Mullions
    mx = x0 + w // 2
    my = y0 + h // 2
    d.line([mx, y0 + 1, mx, y0 + h - 2], fill=frame)
    d.line([x0 + 1, my, x0 + w - 2, my], fill=frame)
    # Sill
    d.rectangle([x0 - 1, y0 + h - 1, x0 + w, y0 + h + 1], fill=(126, 88, 56, 255), outline=OUTLINE)


def draw_flowerbox(d: ImageDraw.ImageDraw, x0: int, y0: int, w: int):
    d.rectangle([x0, y0, x0 + w - 1, y0 + 4], fill=(134, 86, 48, 255), outline=OUTLINE)
    for x in range(x0 + 1, x0 + w - 1, 2):
        d.point((x, y0 - 1), fill=(58, 148, 72, 255))
        d.point((x + 1, y0 - 1), fill=(76, 174, 88, 255))
    flowers = [(238, 92, 104, 255), (250, 212, 84, 255), (242, 128, 182, 255)]
    for i, x in enumerate(range(x0 + 2, x0 + w - 2, 3)):
        d.point((x, y0 - 2), fill=flowers[i % len(flowers)])


def draw_pitched_roof(d: ImageDraw.ImageDraw, x0: int, y_top: int, x1: int, y_eave: int, c_dark, c_mid, c_light, trim):
    """Crisp 3/4 orthographic hipped roof filling rectangular width [x0..x1] cleanly."""
    inset = max(6, (x1 - x0) // 7)
    # Main roof slope trapezoid
    poly = [(x0 + inset, y_top), (x1 - inset, y_top), (x1, y_eave), (x0, y_eave)]
    d.polygon(poly, fill=c_mid, outline=OUTLINE)
    # Top ridge bar
    d.rectangle([x0 + inset - 1, y_top, x1 - inset + 1, y_top + 3], fill=c_light, outline=OUTLINE)
    # Horizontal shingle rows
    for ry in range(y_top + 5, y_eave - 2, 4):
        t = (ry - y_top) / max(1, (y_eave - y_top))
        lx = int(x0 + inset * (1.0 - t)) + 2
        rx = int(x1 - inset * (1.0 - t)) - 2
        d.line([lx, ry, rx, ry], fill=c_dark)
        for sx in range(lx + (ry % 3), rx, 6):
            d.point((sx, ry + 1), fill=c_light)
    # Eave fascia trim beam
    d.rectangle([x0, y_eave - 3, x1, y_eave + 1], fill=trim, outline=OUTLINE)


def gen_houses():
    # 1. kota_rumah_merah.png (76x70 -> 228x210): Cozy Terracotta Timber Cottage
    im, d = new_px(76, 70)
    # Chimney on right
    d.rectangle([54, 3, 63, 18], fill=(138, 132, 128, 255), outline=OUTLINE)
    d.rectangle([53, 2, 64, 5], fill=(168, 162, 156, 255), outline=OUTLINE)
    # Wall body (x=4..71, y=32..68)
    d.rectangle([4, 32, 71, 68], fill=(232, 218, 192, 255), outline=OUTLINE)
    # Stone foundation skirt
    d.rectangle([4, 58, 71, 68], fill=(132, 134, 140, 255), outline=OUTLINE)
    for bx in range(10, 70, 8):
        d.line([bx, 59, bx, 67], fill=(96, 98, 104, 255))
    d.line([5, 63, 70, 63], fill=(96, 98, 104, 255))
    # Half-timber beams
    timber = (112, 74, 44, 255)
    d.rectangle([4, 32, 8, 58], fill=timber, outline=OUTLINE)
    d.rectangle([67, 32, 71, 58], fill=timber, outline=OUTLINE)
    d.rectangle([4, 44, 71, 47], fill=timber, outline=OUTLINE)
    # Terracotta Roof (x=1..74, y=7..33)
    draw_pitched_roof(d, 1, 7, 74, 33,
                      c_dark=(136, 54, 42, 255), c_mid=(178, 76, 58, 255),
                      c_light=(214, 106, 82, 255), trim=(104, 66, 38, 255))
    # Central small gable above door
    d.polygon([(38, 18), (49, 33), (27, 33)], fill=(216, 200, 172, 255), outline=OUTLINE)
    d.line([26, 33, 38, 17, 50, 33], fill=(104, 66, 38, 255), width=2)
    d.ellipse([35, 23, 41, 29], fill=(252, 224, 142, 255), outline=OUTLINE)
    # Arched wooden front door
    d.rectangle([31, 47, 44, 68], fill=(122, 78, 44, 255), outline=OUTLINE)
    d.line([37, 48, 37, 67], fill=(86, 52, 28, 255))
    d.point((41, 58), fill=(246, 208, 92, 255))
    d.rectangle([29, 66, 46, 69], fill=(164, 162, 156, 255), outline=OUTLINE)
    # Windows + flowerboxes
    draw_window(d, 12, 39, 13, 13, glow=True)
    draw_flowerbox(d, 11, 53, 15)
    draw_window(d, 51, 39, 13, 13, glow=True)
    draw_flowerbox(d, 50, 53, 15)
    save_px(im, os.path.join(PROP_DIR, "kota_rumah_merah.png"), 3)

    # 2. kota_rumah_biru.png (76x70 -> 228x210): Slate-Blue Cottage with Wooden Porch Trim
    im, d = new_px(76, 70)
    d.rectangle([13, 3, 21, 18], fill=(124, 126, 134, 255), outline=OUTLINE)
    d.rectangle([12, 2, 22, 5], fill=(156, 158, 166, 255), outline=OUTLINE)
    d.rectangle([4, 32, 71, 68], fill=(224, 214, 196, 255), outline=OUTLINE)
    d.rectangle([4, 58, 71, 68], fill=(122, 128, 138, 255), outline=OUTLINE)
    for bx in range(9, 70, 8):
        d.line([bx, 59, bx, 67], fill=(88, 94, 104, 255))
    timber = (96, 68, 48, 255)
    d.rectangle([4, 32, 8, 58], fill=timber, outline=OUTLINE)
    d.rectangle([67, 32, 71, 58], fill=timber, outline=OUTLINE)
    draw_pitched_roof(d, 1, 7, 74, 33,
                      c_dark=(52, 68, 98, 255), c_mid=(74, 96, 134, 255),
                      c_light=(104, 132, 174, 255), trim=(88, 62, 42, 255))
    # Dormer window in roof
    d.polygon([(38, 13), (47, 25), (29, 25)], fill=(104, 132, 174, 255), outline=OUTLINE)
    d.rectangle([33, 19, 43, 28], fill=(216, 206, 188, 255), outline=OUTLINE)
    draw_window(d, 35, 20, 7, 7, glow=True)
    # Door & twin windows
    d.rectangle([31, 46, 44, 68], fill=(108, 70, 44, 255), outline=OUTLINE)
    d.rectangle([34, 49, 41, 55], fill=(250, 224, 144, 255), outline=OUTLINE)
    d.point((41, 59), fill=(246, 208, 92, 255))
    d.rectangle([29, 66, 46, 69], fill=(162, 164, 170, 255), outline=OUTLINE)
    draw_window(d, 12, 40, 13, 12, glow=False)
    draw_flowerbox(d, 11, 53, 15)
    draw_window(d, 51, 40, 13, 12, glow=False)
    draw_flowerbox(d, 50, 53, 15)
    save_px(im, os.path.join(PROP_DIR, "kota_rumah_biru.png"), 3)

    # 3. kota_balai.png (96x84 -> 288x252): Grand Balai Kota Unggul (Civic Town Hall)
    im, d = new_px(96, 84)
    # Main stone facade (x=4..91, y=36..82)
    d.rectangle([4, 36, 91, 82], fill=(222, 218, 210, 255), outline=OUTLINE)
    d.rectangle([4, 69, 91, 82], fill=(138, 140, 148, 255), outline=OUTLINE)
    # Four stone pilasters
    for px in (6, 28, 63, 85):
        d.rectangle([px, 36, px + 4, 80], fill=(184, 180, 174, 255), outline=OUTLINE)
    # Royal Navy-Slate Roof (x=1..94, y=10..37)
    draw_pitched_roof(d, 1, 10, 94, 37,
                      c_dark=(42, 56, 86, 255), c_mid=(62, 82, 122, 255),
                      c_light=(92, 118, 164, 255), trim=(204, 166, 78, 255))
    # Central Clock / Crest Pediment Tower
    d.rectangle([34, 20, 61, 42], fill=(234, 228, 216, 255), outline=OUTLINE)
    d.polygon([(47, 5), (64, 21), (31, 21)], fill=(74, 98, 142, 255), outline=OUTLINE)
    d.line([31, 21, 47, 5, 64, 21], fill=(228, 186, 86, 255), width=1)
    # Golden Town Clock / Crest
    d.ellipse([41, 23, 54, 36], fill=(252, 244, 214, 255), outline=(188, 142, 52, 255))
    d.line([47, 29, 47, 25], fill=OUTLINE)
    d.line([47, 29, 51, 29], fill=OUTLINE)
    # Grand Double Oak Doors + Red Welcome Steps
    d.rectangle([38, 52, 57, 81], fill=(116, 72, 42, 255), outline=OUTLINE)
    d.line([47, 53, 47, 80], fill=OUTLINE)
    d.point((45, 67), fill=(248, 212, 92, 255))
    d.point((50, 67), fill=(248, 212, 92, 255))
    # Civic gold banner above door
    d.rectangle([36, 44, 59, 50], fill=(48, 92, 146, 255), outline=(228, 186, 86, 255))
    d.rectangle([35, 79, 60, 83], fill=(176, 62, 58, 255), outline=OUTLINE)
    # Side tall windows
    draw_window(d, 13, 44, 13, 18, glow=True)
    draw_window(d, 70, 44, 13, 18, glow=True)
    save_px(im, os.path.join(PROP_DIR, "kota_balai.png"), 3)

    # 4. kota_toko.png (88x76 -> 264x228): Toko Komponen & Peralatan Kota Unggul
    im, d = new_px(88, 76)
    d.rectangle([4, 33, 83, 74], fill=(228, 206, 172, 255), outline=OUTLINE)
    d.rectangle([4, 63, 83, 74], fill=(128, 122, 116, 255), outline=OUTLINE)
    # Emerald Workshop Roof
    draw_pitched_roof(d, 1, 8, 86, 34,
                      c_dark=(36, 84, 62, 255), c_mid=(54, 116, 84, 255),
                      c_light=(82, 152, 112, 255), trim=(112, 74, 42, 255))
    # Rooftop IoT Signboard Emblem (Gear + Antenna)
    d.rectangle([30, 17, 57, 29], fill=(92, 58, 34, 255), outline=(234, 192, 88, 255))
    d.ellipse([35, 20, 41, 26], fill=(104, 228, 246, 255), outline=OUTLINE)
    d.rectangle([45, 20, 52, 26], fill=(246, 198, 78, 255), outline=OUTLINE)
    # Striped Red-Cream Merchant Awning over storefront
    for ax in range(7, 79, 6):
        col = (196, 68, 56, 255) if ((ax // 6) % 2 == 0) else (246, 236, 214, 255)
        d.rectangle([ax, 35, min(80, ax + 5), 44], fill=col)
    d.rectangle([7, 35, 80, 44], outline=OUTLINE)
    # Shop Door on left + Wide Display Window on right showing IoT gear
    d.rectangle([13, 48, 26, 73], fill=(116, 74, 42, 255), outline=OUTLINE)
    d.rectangle([16, 51, 23, 58], fill=(252, 228, 146, 255), outline=OUTLINE)
    d.point((24, 62), fill=(248, 212, 92, 255))
    # Wide display showcase window
    d.rectangle([33, 47, 74, 63], fill=(32, 56, 68, 255), outline=OUTLINE)
    d.rectangle([35, 49, 72, 61], fill=(46, 82, 98, 255))
    # Tiny displayed PCB, sensor & lens icons inside window
    d.rectangle([39, 54, 47, 59], fill=(46, 168, 108, 255), outline=(240, 202, 86, 255))
    d.ellipse([52, 53, 58, 59], fill=(246, 198, 78, 255), outline=OUTLINE)
    d.rectangle([62, 52, 68, 59], fill=(98, 226, 248, 255), outline=OUTLINE)
    d.rectangle([32, 62, 75, 65], fill=(132, 86, 48, 255), outline=OUTLINE)
    save_px(im, os.path.join(PROP_DIR, "kota_toko.png"), 3)

    # 5. kota_riset.png (88x76 -> 264x228): Balai Riset & Observasi Air
    im, d = new_px(88, 76)
    d.rectangle([4, 33, 83, 74], fill=(216, 224, 226, 255), outline=OUTLINE)
    d.rectangle([4, 63, 83, 74], fill=(120, 132, 140, 255), outline=OUTLINE)
    draw_pitched_roof(d, 1, 9, 86, 34,
                      c_dark=(34, 78, 92, 255), c_mid=(52, 112, 130, 255),
                      c_light=(82, 152, 172, 255), trim=(92, 104, 116, 255))
    # Solar skylight panel + weather sensor mast on roof
    d.rectangle([16, 16, 34, 27], fill=(32, 62, 104, 255), outline=(168, 224, 244, 255))
    d.line([22, 16, 22, 27], fill=(120, 184, 224, 255))
    d.line([28, 16, 28, 27], fill=(120, 184, 224, 255))
    d.line([68, 2, 68, 14], fill=OUTLINE, width=2)
    d.ellipse([65, 1, 71, 5], fill=(106, 236, 252, 255), outline=OUTLINE)
    # Lab entrance & twin cyan glass lab windows
    d.rectangle([37, 47, 50, 73], fill=(82, 102, 118, 255), outline=OUTLINE)
    d.rectangle([40, 50, 47, 60], fill=(154, 232, 246, 255), outline=OUTLINE)
    draw_window(d, 11, 43, 18, 15, frame=(72, 90, 104, 255), glow=False)
    draw_window(d, 59, 43, 18, 15, frame=(72, 90, 104, 255), glow=False)
    save_px(im, os.path.join(PROP_DIR, "kota_riset.png"), 3)


def gen_town_props():
    # 1. kota_pohon.png (48x56 -> 144x168): Crisp Pixel-Art Park Tree
    im, d = new_px(48, 56)
    # Trunk & roots
    d.rectangle([20, 36, 27, 53], fill=(116, 76, 46, 255), outline=OUTLINE)
    d.rectangle([21, 37, 23, 52], fill=(144, 98, 60, 255))
    d.rectangle([18, 50, 29, 54], fill=(98, 64, 38, 255), outline=OUTLINE)
    # Layered pixel-art leaf canopy clusters
    c0 = (32, 78, 48, 255)
    c1 = (48, 112, 62, 255)
    c2 = (74, 148, 78, 255)
    c3 = (114, 186, 98, 255)
    blobs = [(24, 24, 19), (14, 27, 12), (34, 27, 12), (17, 16, 12), (31, 16, 12), (24, 13, 12)]
    for cx, cy, r in blobs:
        d.ellipse([cx - r - 1, cy - r - 1, cx + r + 1, cy + r + 1], fill=OUTLINE)
    for cx, cy, r in blobs:
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=c0)
    for cx, cy, r in [(24, 22, 16), (15, 25, 10), (33, 25, 10), (18, 15, 10), (30, 15, 10), (24, 12, 10)]:
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=c1)
    for cx, cy, r in [(23, 18, 12), (16, 21, 7), (31, 20, 7), (24, 10, 8)]:
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=c2)
    for cx, cy, r in [(21, 12, 6), (16, 17, 4), (29, 14, 4)]:
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=c3)
    save_px(im, os.path.join(PROP_DIR, "kota_pohon.png"), 3)

    # 2. kota_semak_bunga.png (26x18 -> 78x54): Trimmed Pixel-Art Flowering Bush
    im, d = new_px(26, 18)
    for cx, cy, r in [(13, 10, 7), (7, 11, 5), (19, 11, 5)]:
        d.ellipse([cx - r - 1, cy - r - 1, cx + r + 1, cy + r + 1], fill=OUTLINE)
    for cx, cy, r in [(13, 10, 7), (7, 11, 5), (19, 11, 5)]:
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(44, 108, 58, 255))
    for cx, cy, r in [(13, 8, 5), (8, 10, 3), (18, 10, 3)]:
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(76, 152, 78, 255))
    for fx, fy, fc in [(8, 8, (246, 104, 116, 255)), (14, 6, (252, 216, 86, 255)),
                       (18, 9, (246, 104, 116, 255)), (11, 11, (255, 238, 146, 255))]:
        d.rectangle([fx, fy, fx + 1, fy + 1], fill=fc)
    save_px(im, os.path.join(PROP_DIR, "kota_semak_bunga.png"), 3)

    # 3. kota_lampu.png (18x42 -> 54x126): Wrought-Iron Warm Town Streetlamp
    im, d = new_px(18, 42)
    d.rectangle([5, 37, 12, 40], fill=(72, 78, 88, 255), outline=OUTLINE)
    d.rectangle([7, 15, 10, 37], fill=(58, 64, 74, 255), outline=OUTLINE)
    d.line([8, 16, 8, 36], fill=(96, 106, 120, 255))
    # Lantern head
    d.rectangle([4, 6, 13, 15], fill=(255, 224, 122, 255), outline=OUTLINE)
    d.rectangle([6, 8, 11, 13], fill=(255, 248, 196, 255))
    d.polygon([(8, 2), (15, 6), (2, 6)], fill=(58, 64, 74, 255), outline=OUTLINE)
    save_px(im, os.path.join(PROP_DIR, "kota_lampu.png"), 3)

    # 4. kota_sumur.png (36x38 -> 108x114): Pixel-Art Roofed Stone Town Well
    im, d = new_px(36, 38)
    # Stone cylinder base
    d.rectangle([6, 23, 29, 35], fill=(134, 138, 146, 255), outline=OUTLINE)
    for bx in range(11, 29, 6):
        d.line([bx, 24, bx, 34], fill=(92, 96, 104, 255))
    d.line([7, 29, 28, 29], fill=(92, 96, 104, 255))
    d.ellipse([6, 20, 29, 26], fill=(54, 96, 132, 255), outline=OUTLINE)
    d.arc([6, 20, 29, 26], 0, 360, fill=(172, 176, 184, 255))
    # Wooden support posts & shingle canopy
    d.rectangle([7, 10, 9, 23], fill=(116, 76, 44, 255), outline=OUTLINE)
    d.rectangle([26, 10, 28, 23], fill=(116, 76, 44, 255), outline=OUTLINE)
    d.polygon([(17, 2), (32, 12), (3, 12)], fill=(168, 76, 58, 255), outline=OUTLINE)
    d.line([6, 9, 29, 9], fill=(132, 54, 42, 255))
    # Crossbar & bucket
    d.line([9, 15, 26, 15], fill=(92, 60, 34, 255), width=2)
    d.rectangle([16, 16, 19, 20], fill=(142, 96, 56, 255), outline=OUTLINE)
    save_px(im, os.path.join(PROP_DIR, "kota_sumur.png"), 3)

    # 5. kota_gazebo.png (60x56 -> 180x168): Park Wooden Pavilion / Gazebo
    im, d = new_px(60, 56)
    # Stone floor deck
    d.rectangle([5, 42, 54, 53], fill=(162, 158, 150, 255), outline=OUTLINE)
    d.rectangle([7, 44, 52, 51], fill=(186, 182, 172, 255))
    # Wooden railings left & right (center open step)
    d.rectangle([7, 36, 21, 43], fill=(132, 88, 52, 255), outline=OUTLINE)
    d.rectangle([38, 36, 52, 43], fill=(132, 88, 52, 255), outline=OUTLINE)
    # Four timber pillars
    for px in (7, 19, 39, 50):
        d.rectangle([px, 20, px + 3, 44], fill=(116, 74, 42, 255), outline=OUTLINE)
    # Octagonal/peaked teal-wood pavilion roof
    d.polygon([(30, 3), (57, 21), (2, 21)], fill=(64, 108, 96, 255), outline=OUTLINE)
    d.polygon([(30, 3), (45, 21), (14, 21)], fill=(82, 134, 118, 255), outline=OUTLINE)
    d.rectangle([2, 19, 57, 22], fill=(116, 74, 42, 255), outline=OUTLINE)
    d.rectangle([28, 1, 31, 4], fill=(236, 194, 84, 255), outline=OUTLINE)
    save_px(im, os.path.join(PROP_DIR, "kota_gazebo.png"), 3)

    # 6. kota_plang_toko.png (26x30 -> 78x90): Hanging Pixel-Art Shop Signpost
    im, d = new_px(26, 30)
    d.rectangle([4, 26, 10, 29], fill=(112, 116, 124, 255), outline=OUTLINE)
    d.rectangle([6, 4, 8, 27], fill=(104, 68, 40, 255), outline=OUTLINE)
    d.rectangle([6, 5, 23, 7], fill=(104, 68, 40, 255), outline=OUTLINE)
    # Hanging sign board with golden coin/gear emblem
    d.rectangle([10, 9, 23, 20], fill=(154, 104, 58, 255), outline=OUTLINE)
    d.rectangle([11, 10, 22, 19], outline=(238, 198, 92, 255))
    d.ellipse([14, 12, 19, 17], fill=(248, 210, 88, 255), outline=OUTLINE)
    save_px(im, os.path.join(PROP_DIR, "kota_plang_toko.png"), 3)

    # 7. obj_kota_papan.png (34x30 -> 68x60): Town Bulletin Board (for Papan Pengumuman)
    im, d = new_px(34, 30)
    d.rectangle([5, 19, 8, 28], fill=(104, 68, 40, 255), outline=OUTLINE)
    d.rectangle([25, 19, 28, 28], fill=(104, 68, 40, 255), outline=OUTLINE)
    d.rectangle([3, 4, 30, 21], fill=(134, 88, 48, 255), outline=OUTLINE)
    d.rectangle([5, 6, 28, 19], fill=(86, 56, 32, 255))
    # Little wooden roof hood
    d.rectangle([2, 2, 31, 5], fill=(168, 76, 58, 255), outline=OUTLINE)
    # Pinned colorful notices
    d.rectangle([7, 8, 14, 16], fill=(246, 236, 206, 255))
    d.point((10, 8), fill=(228, 72, 68, 255))
    d.rectangle([16, 8, 21, 13], fill=(176, 228, 246, 255))
    d.rectangle([16, 14, 26, 18], fill=(246, 236, 206, 255))
    d.rectangle([22, 8, 26, 13], fill=(252, 216, 112, 255))
    save_px(im, os.path.join(SPR_DIR, "obj_kota_papan.png"), 2)

    # 8. obj_kota_buku.png (26x30 -> 52x60): Stone Lectern & Open Tome (for Buku Aturan)
    im, d = new_px(26, 30)
    d.rectangle([6, 24, 19, 28], fill=(120, 124, 132, 255), outline=OUTLINE)
    d.rectangle([9, 14, 16, 25], fill=(146, 150, 158, 255), outline=OUTLINE)
    d.rectangle([4, 9, 21, 15], fill=(126, 82, 46, 255), outline=OUTLINE)
    # Open parchment book on lectern
    d.rectangle([5, 6, 12, 13], fill=(248, 240, 216, 255), outline=OUTLINE)
    d.rectangle([13, 6, 20, 13], fill=(238, 228, 200, 255), outline=OUTLINE)
    d.line([7, 8, 10, 8], fill=(120, 104, 82, 255))
    d.line([7, 10, 10, 10], fill=(120, 104, 82, 255))
    d.line([15, 8, 18, 8], fill=(64, 136, 182, 255))
    d.line([15, 10, 18, 10], fill=(120, 104, 82, 255))
    save_px(im, os.path.join(SPR_DIR, "obj_kota_buku.png"), 2)


def build_kota_grid():
    """Clean, picturesque 72x44 Kota Unggul terrain WITHOUT ugly beige B rectangles!"""
    mg.W, mg.H = 72, 44
    g = mg.blank(".")
    # 2-tile outer lush canopy wall
    for i in range(2):
        mg.fill(g, i, i, mg.W - 1 - i, i, "T")
        mg.fill(g, i, mg.H - 1 - i, mg.W - 1 - i, mg.H - 1 - i, "T")
        mg.fill(g, i, i, i, mg.H - 1 - i, "T")
        mg.fill(g, mg.W - 1 - i, i, mg.W - 1 - i, mg.H - 1 - i, "T")

    # Main East-West Boulevard (x=4..67, y=18..20) & North-South Civic Avenue (x=29..31, y=10..41)
    mg.fill(g, 4, 18, 67, 20, ",")
    mg.fill(g, 29, 10, 31, 41, ",")

    # Southern Residential Promenade (x=6..62, y=32..33) & Northern Park Walk (x=8..62, y=10..11)
    mg.fill(g, 8, 10, 62, 10, ",")
    mg.fill(g, 8, 32, 58, 32, ",")
    # Connecting side avenues
    mg.fill(g, 14, 10, 15, 32, ",")
    mg.fill(g, 46, 10, 47, 32, ",")
    mg.fill(g, 60, 10, 61, 32, ",")

    # Grand Central Fountain Plaza (x=22..38, y=11..26)
    mg.fill(g, 22, 11, 38, 26, "S")
    # Sparkling Central Fountain Pool (x=27..32, y=15..20) + stone pedestal island
    mg.fill(g, 27, 15, 32, 20, "W")
    mg.fill(g, 28, 16, 31, 19, "S")

    # Tailored Stone Courtyards right under each building (matching building width cleanly!)
    # 1. Balai Kota Unggul (center x=30, bottom y=9 -> tiles x=27..33, y=8..10)
    mg.fill(g, 26, 8, 34, 10, "S")
    # 2. North-West Residence (center x=19, bottom y=9) & Far-West Residence (center x=9, bottom y=9)
    mg.fill(g, 7, 8, 11, 10, "S")
    mg.fill(g, 17, 8, 21, 10, "S")
    # 3. Balai Riset Lingkungan (center x=41, bottom y=9) & North-East Residence (center x=53, bottom y=9)
    mg.fill(g, 38, 8, 44, 10, "S")
    mg.fill(g, 51, 8, 55, 10, "S")
    # 4. Toko Peralatan & Komponen Plaza (west of main plaza, x=16..21, y=15..18)
    mg.fill(g, 16, 15, 21, 18, "S")
    # 5. Research Reading Courtyard around Peneliti (40,21) & Buku Aturan (44,20)
    mg.fill(g, 39, 19, 45, 22, "S")
    # 6. Eastern Community Park & Market Square (x=51..64, y=13..25)
    mg.fill(g, 52, 14, 57, 17, "S")   # Gazebo terrace
    mg.fill(g, 51, 21, 58, 24, "S")   # Market stalls terrace
    # 7. Southern Cottages along y=32 avenue (bottom at y=31 or y=38)
    for cx in (9, 19, 41, 53):
        mg.fill(g, cx - 2, 30, cx + 2, 31, "S")
    for cx in (11, 21, 39, 51):
        mg.fill(g, cx - 2, 38, cx + 2, 39, "S")
        mg.fill(g, cx - 1, 33, cx + 1, 38, ",")

    # Southern Gate Entry Apron (x=28..32, y=31..35)
    mg.fill(g, 28, 31, 32, 35, "S")

    # Eastern Portal Plaza (x=66..69, y=18..20)
    mg.fill(g, 66, 17, 68, 21, "S")
    g[19][68] = "O"
    g[12][30] = "N"
    return g


def paint_plaza_trim(img: Image.Image):
    """Subtle warm cobblestone border inlay on the central plaza."""
    d = ImageDraw.Draw(img, "RGBA")
    T = mg.T
    gold_inlay = (212, 184, 118, 95)
    slate_trim = (86, 92, 102, 110)
    d.rectangle([22 * T + 4, 11 * T + 4, 39 * T - 5, 27 * T - 5], outline=slate_trim, width=2)
    d.rectangle([23 * T + 2, 12 * T + 2, 38 * T - 3, 26 * T - 3], outline=gold_inlay, width=1)


def rebuild_kota_map_and_props():
    mg.W, mg.H = 72, 44
    mg.reset_shadow()
    g = build_kota_grid()
    seed = abs(hash("kota")) % 9999
    img = mg.paint_ground(g, "kota", seed)
    mg.paint_water(img, g, "kota", seed)
    mg.paint_canopy(img, g, "kota", seed)
    paint_plaza_trim(img)

    sh = mg.SHADOW.copy()
    sh.putalpha(sh.getchannel("A").point(lambda v: int(v * 0.40)))
    img = Image.alpha_composite(img, sh)

    tile = mg.T * mg.UPSCALE
    full_img = img.resize((img.width * mg.UPSCALE, img.height * mg.UPSCALE), Image.NEAREST)
    full_img.save(os.path.join(MAP_DIR, "kota.png"))

    thumb_path = os.path.join(MAP_DIR, "thumb_kota.png")
    tw, th = (320, 176)
    if os.path.exists(thumb_path):
        with Image.open(thumb_path) as old_t:
            tw, th = old_t.size
    full_img.resize((tw, th), Image.LANCZOS).save(thumb_path)

    # Solid matrix: ONLY outer 2-tile canopy border and fountain pool water 'W'
    solid = []
    for y in range(mg.H):
        row = []
        for x in range(mg.W):
            is_s = (g[y][x] == "W") or (x < 2 or x >= mg.W - 2 or y < 2 or y >= mg.H - 2)
            row.append(1 if is_s else 0)
        solid.append(row)

    meta = {
        "w": mg.W,
        "h": mg.H,
        "tile": tile,
        "solid": solid,
        "npc": {"x": 30, "y": 12},
        "portal": {"x": 68, "y": 19},
    }
    with open(os.path.join(MAP_DIR, "kota.json"), "w") as f:
        json.dump(meta, f)

    # Build intentional, symmetrical, pixel-art kota.props.json
    T48 = 48
    props = []

    def add_prop(name: str, tx: float, ty: int, h: float, flip: bool = False):
        it = {
            "t": name.split("_")[0],
            "n": name,
            "x": round(tx * T48 + 24.0, 1),
            "y": round((ty + 1) * T48, 1),
            "h": float(h),
        }
        if flip:
            it["f"] = True
        props.append(it)

    def add_atlas(name: str, region, h: float, tx: float, ty: int):
        props.append({
            "t": "atlas",
            "n": name,
            "sheet": "town_spritesheet.png",
            "region": list(region),
            "x": round(tx * T48 + 24.0, 1),
            "y": round((ty + 1) * T48, 1),
            "h": float(h),
        })

    # --- A. BUILDINGS (12 cohesive pixel-art buildings!) ---
    # Northern Civic & Residential Row (bottom at tile y=9, right above y=10 promenade)
    add_prop("kota_rumah_merah", 9, 9, 210)
    add_prop("kota_rumah_biru", 19, 9, 210)
    add_prop("kota_balai", 30, 9, 252)          # Directly behind Kepala Desa (30, 12)!
    add_prop("kota_riset", 41, 9, 228)          # Research Hall!
    add_prop("kota_rumah_merah", 53, 9, 210)

    # Merchant Shop right behind Pedagang (18, 18) -> placed at (18.5, 16) clear of x=14..15 avenue!
    add_prop("kota_toko", 18.5, 16, 228)
    add_prop("kota_plang_toko", 16.0, 17, 86)

    # Eastern Park Gazebo Pavilion (center of park terrace 52..57, 14..17)
    add_prop("kota_gazebo", 54.5, 16, 174)

    # Mid-South Cottages (bottom at y=30, above y=32 avenue)
    add_prop("kota_rumah_biru", 9, 30, 210)
    add_prop("kota_rumah_merah", 19, 30, 210)
    add_prop("kota_rumah_biru", 41, 30, 210)
    add_prop("kota_rumah_merah", 53, 30, 210)

    # Far-South Cottages (bottom at y=38)
    add_prop("kota_rumah_merah", 11, 38, 210)
    add_prop("kota_rumah_biru", 21, 38, 210)
    add_prop("kota_rumah_merah", 39, 38, 210)
    add_prop("kota_rumah_biru", 51, 38, 210)

    # --- B. CENTRAL PLAZA LANDMARKS & STREETLAMPS ---
    # Fountain centered on pool island (x=28..31, y=16..19 -> center x=30.0*48=1440, y=18.2*48)
    props.append({
        "t": "fountain", "n": "fountain",
        "x": 29.5 * T48 + 24.0, "y": 18.5 * T48,
        "h": 142.0,
    })

    # Warm wrought-iron streetlamps framing plaza corners & avenues (NEVER on roads or patrol loops!)
    # Note patrol loops are (24..28, 24..26) and (32..36, 24..25) -> keep completely clear!
    lamp_spots = [
        (22, 11), (38, 11), (22, 17), (38, 17),
        (22, 21), (38, 21), (27, 31), (33, 31),
        (13, 18), (48, 18), (64, 17), (64, 21),
    ]
    for lx, ly in lamp_spots:
        add_prop("kota_lampu", lx, ly, 120)

    # Royal blue pixel-art town banners flanking Balai Kota & East Portal (full 32x64 sprite!)
    for bx, by in [(26, 10), (34, 10), (65, 17), (65, 21)]:
        add_atlas("banner_town", [64, 128, 32, 64], 116, bx, by)

    # Park benches & flowerboxes around the Fountain Plaza & Eastern Gazebo
    for bx, by in [(24, 15), (35, 15), (52, 17), (57, 17)]:
        add_atlas("kota_bangku", [96, 32, 32, 32], 58, bx, by)
    for fx, fy in [(25, 12), (35, 12), (40, 18), (44, 18)]:
        add_atlas("flower_box", [32, 32, 32, 32], 56, fx, fy)
    for px, py in [(16, 18), (21, 17), (28, 35), (32, 35)]:
        add_atlas("flower_pot", [0, 32, 32, 32], 54, px, py)

    # --- C. MARKET STALLS & WELL ---
    # Eastern Market Square (x=51..58, y=21..24)
    add_atlas("stall_wood", [0, 0, 32, 32], 88, 52, 22)
    add_atlas("stall_cloth", [32, 0, 32, 32], 88, 56, 22)
    add_atlas("barrel", [64, 0, 32, 32], 56, 50, 22)
    add_atlas("supply_sacks", [96, 0, 32, 32], 56, 58, 22)
    # Shop supplies beside Toko (cleanly outside building walls & off road)
    add_atlas("barrel", [64, 0, 32, 32], 56, 21.6, 16)
    add_atlas("supply_sacks", [96, 0, 32, 32], 56, 21.6, 17)
    # Stone town well in western residential green
    add_prop("kota_sumur", 9, 23, 114)

    # --- D. LUSH PIXEL-ART PARK TREES & FLOWERING BUSHES ---
    tree_spots = [
        # Northern greenbelt corners
        (4, 5), (14, 5), (24, 5), (36, 5), (47, 5), (58, 5), (66, 5),
        (65, 11), (66, 14),
        # Western & Central park lawns (strictly on '.' grass away from roads/houses)
        (5, 14), (11, 14), (5, 23), (12, 25),
        # Eastern park lawns
        (50, 13), (59, 13), (65, 25), (58, 27), (49, 26),
        # Southern greenbelt
        (5, 36), (16, 36), (26, 37), (34, 37), (45, 36), (57, 36), (64, 34), (66, 39),
    ]
    for tx, ty in tree_spots:
        add_prop("kota_pohon", tx, ty, 162, flip=((tx + ty) % 2 == 1))

    bush_spots = [
        (6, 11), (12, 11), (23, 9), (37, 9), (49, 11), (57, 11),
        (7, 22), (11, 22), (51, 18), (58, 18),
        (26, 33), (34, 33), (16, 31), (45, 31), (62, 23), (63, 30),
    ]
    for bx, by in bush_spots:
        add_prop("kota_semak_bunga", bx, by, 54)

    for fx, fy in [(7, 15), (11, 24), (53, 13), (56, 13), (63, 15), (63, 24), (26, 29), (34, 29)]:
        add_atlas("flower_patch", [160, 128, 32, 32], 52, fx, fy)

    props.sort(key=lambda it: it["y"])
    with open(os.path.join(MAP_DIR, "kota.props.json"), "w") as f:
        json.dump(props, f)
    print(f"Rebuilt Kota Unggul: {mg.W}x{mg.H} ({full_img.size}), {len(props)} crisp pixel-art props")


if __name__ == "__main__":
    gen_houses()
    gen_town_props()
    rebuild_kota_map_and_props()
