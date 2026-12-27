#!/usr/bin/env python3
"""
1. Rebuild Danau Citra as a wide, scenic 60x30 lakeside IoT research campus
   (danau.png, thumb_danau.png, danau.json, danau.props.json).
2. Fix all invisible solid tiles ("tidak ada objek tapi tidak bisa melangkah")
   in pabrik.json and candi.json (and clean orphan canopy smudges on candi.png),
   plus filter any prop in pabrik.props.json that sits too close to narrow paths,
   NPCs, quest objects, spawn, or portal so adding real prop collisions in
   world.gd never blocks navigation.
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

MAP_DIR = os.path.join(ROOT, "assets", "maps")
T48 = 48


def build_wide_danau_grid():
    """60x30 wide lakeside IoT campus with island sensor dock & 4 stone plazas."""
    mg.W, mg.H = 60, 30
    g = mg.blank(".")
    for i in range(2):
        mg.fill(g, i, i, mg.W - 1 - i, i, "T")
        mg.fill(g, i, mg.H - 1 - i, mg.W - 1 - i, mg.H - 1 - i, "T")
        mg.fill(g, i, i, i, mg.H - 1 - i, "T")
        mg.fill(g, mg.W - 1 - i, i, mg.W - 1 - i, mg.H - 1 - i, "T")

    # Organic curved lake on the western 42% of the map (x = 2..shore_x)
    for y in range(2, mg.H - 2):
        shore_x = 25 + int(round(1.8 * math.sin(y / 3.8)))
        mg.fill(g, 2, y, shore_x, y, "W")
        mg.fill(g, shore_x + 1, y, shore_x + 2, y, "D")

    # Scenic Sensor Calibration Island inside the lake (x = 11..16, y = 12..16)
    mg.fill(g, 10, 11, 17, 17, "D")
    mg.fill(g, 11, 12, 16, 16, "S")

    # Wide wooden boardwalk/pier connecting Island to Mainland (x = 17..28, y = 13..14)
    mg.fill(g, 17, 13, 28, 14, "=")

    # Main East-West Avenue from boardwalk landing (29,13..15) to Eastern Portal (56,14)
    mg.fill(g, 29, 13, 55, 15, ",")
    mg.fill(g, 55, 13, 57, 15, "S")
    g[14][56] = "O"

    # Landing roundabout plaza at spawn (30..33, 12..16)
    mg.fill(g, 30, 12, 33, 16, "S")

    # 1. North-Center IoT Assembly Workshop Courtyard (x = 33..41, y = 5..9)
    mg.fill(g, 36, 10, 38, 12, ",")
    mg.fill(g, 33, 5, 41, 9, "S")

    # 2. South-Center Automated Sluice & Pipe Terrace (x = 34..42, y = 21..25)
    mg.fill(g, 36, 16, 38, 20, ",")
    mg.fill(g, 34, 21, 42, 25, "S")
    # Secondary footpath to Nelayan overlooking southern bay (29..33, 21..22)
    mg.fill(g, 29, 21, 33, 22, ",")

    # 3. North-East High-Ground Gateway Tower Pad (x = 47..54, y = 5..10)
    mg.fill(g, 49, 11, 51, 12, ",")
    mg.fill(g, 47, 5, 54, 10, "S")

    # 4. South-East Telemetry Dashboard Command Plaza (x = 44..52, y = 18..23)
    mg.fill(g, 47, 16, 49, 17, ",")
    mg.fill(g, 44, 18, 52, 23, "S")

    return g


def paint_danau_pilings(img: Image.Image):
    """Draw neat wooden pier pilings under the boardwalk (x=18..26, y=15)."""
    d = ImageDraw.Draw(img, "RGBA")
    T = mg.T
    wood_d, wood_l = (74, 52, 34, 255), (120, 88, 58, 255)
    for x in (18, 20, 22, 24, 26):
        cx = x * T + T // 2
        top = 15 * T - 2
        bottom = 15 * T + 18
        d.polygon([(cx - 2, top), (cx + 2, top), (cx + 1, bottom), (cx - 1, bottom)], fill=wood_d)
        d.line((cx - 1, top + 2, cx - 1, bottom - 2), fill=wood_l, width=1)
        d.rectangle([cx - 3, top - 1, cx + 3, top + 1], fill=wood_d)


def rebuild_danau():
    mg.W, mg.H = 60, 30
    mg.reset_shadow()
    g = build_wide_danau_grid()
    seed = abs(hash("danau")) % 9999
    img = mg.paint_ground(g, "danau", seed)
    mg.paint_water(img, g, "danau", seed)
    mg.paint_canopy(img, g, "danau", seed)
    paint_danau_pilings(img)

    sh = mg.SHADOW.copy()
    sh.putalpha(sh.getchannel("A").point(lambda v: int(v * 0.40)))
    img = Image.alpha_composite(img, sh)

    tile = mg.T * mg.UPSCALE
    full_img = img.resize((img.width * mg.UPSCALE, img.height * mg.UPSCALE), Image.LANCZOS)
    full_img.save(os.path.join(MAP_DIR, "danau.png"))

    thumb_path = os.path.join(MAP_DIR, "thumb_danau.png")
    tw, th = (320, 176)
    if os.path.exists(thumb_path):
        with Image.open(thumb_path) as old_t:
            tw, th = old_t.size
    full_img.resize((tw, th), Image.LANCZOS).save(thumb_path)

    # Solid ONLY on outer canopy border 'T' and lake water 'W' -> ZERO invisible walls!
    solid = []
    for y in range(mg.H):
        row = []
        for x in range(mg.W):
            row.append(1 if g[y][x] in ("T", "W", "#") else 0)
        solid.append(row)

    meta = {
        "w": mg.W,
        "h": mg.H,
        "tile": tile,
        "solid": solid,
        "npc": {"x": 34, "y": 7},
        "portal": {"x": 56, "y": 14},
    }
    with open(os.path.join(MAP_DIR, "danau.json"), "w") as f:
        json.dump(meta, f)

    # Build clean, spacious danau.props.json
    reserved = [
        (31, 14), (56, 14),               # Spawn & Portal
        (34, 7), (45, 20), (30, 21),      # 3 NPCs (Inventor, Teknisi Sensor, Nelayan)
        (38, 7), (13, 14), (39, 23), (51, 7), (49, 20),  # 5 IoT Stations
    ]
    rnd = random.Random(5105)
    props = []

    def add_tree(tx: int, ty: int, h: float, flip: bool = False):
        it = {"t": "tree", "n": "tree_big", "x": round(tx * T48 + 24.0, 1), "y": round((ty + 1) * T48, 1), "h": h}
        if flip:
            it["f"] = True
        props.append(it)

    def add_atlas(name: str, region, h: float, tx: int, ty: int):
        props.append({
            "t": "atlas", "n": name,
            "sheet": "lake_spritesheet.png",
            "region": list(region),
            "x": round(tx * T48 + 24.0, 1),
            "y": round((ty + 1) * T48, 1),
            "h": float(h),
        })

    # Well-spaced park trees framing the grassy campus (strictly on '.' tiles away from paths)
    tree_spots = [
        (30, 4, 152, False), (44, 4, 158, True), (56, 4, 148, False),
        (31, 10, 144, True), (43, 10, 150, False), (56, 10, 146, True),
        (32, 18, 148, False), (42, 17, 144, True), (55, 19, 154, False),
        (30, 26, 152, True), (45, 26, 156, False), (55, 25, 148, True),
    ]
    for tx, ty, hh, fl in tree_spots:
        if g[ty][tx] == "." and not any(abs(tx - rx) <= 2 and abs(ty - ry) <= 2 for rx, ry in reserved):
            add_tree(tx, ty, hh, fl)

    # Thematic IoT & shoreline props
    atlas_spots = [
        # Solar panels powering Workshop & Gateway Ridge
        ("solar_panel", [0, 32, 32, 32], 78, 33, 4),
        ("solar_panel", [0, 32, 32, 32], 78, 41, 4),
        ("solar_panel", [0, 32, 32, 32], 78, 54, 4),
        # Auxiliary weather/sensor masts & signal posts
        ("sensor_station", [64, 32, 32, 32], 78, 44, 7),
        ("signal_post", [160, 0, 32, 32], 84, 47, 4),
        ("signal_post", [160, 0, 32, 32], 84, 53, 18),
        ("sensor_station", [64, 32, 32, 32], 78, 34, 26),
        # Shoreline rocks & lake flora/buoys
        ("shore_rock", [64, 0, 32, 32], 44, 27, 6),
        ("shore_rock", [96, 0, 32, 32], 44, 28, 18),
        ("shore_rock", [64, 0, 32, 32], 42, 27, 25),
        ("lake_bush", [32, 0, 32, 32], 56, 29, 8),
        ("lake_bush", [32, 0, 32, 32], 56, 29, 17),
        ("lake_bush", [32, 0, 32, 32], 56, 43, 24),
        ("reeds", [0, 0, 32, 32], 54, 25, 5),
        ("reeds", [0, 0, 32, 32], 58, 26, 10),
        ("reeds", [0, 0, 32, 32], 56, 26, 16),
        ("reeds", [0, 0, 32, 32], 54, 25, 23),
        ("reeds", [0, 0, 32, 32], 52, 17, 11),
        ("reeds", [0, 0, 32, 32], 54, 17, 16),
        ("water_buoy", [128, 0, 32, 32], 76, 19, 7),
        ("water_buoy", [128, 0, 32, 32], 76, 8, 14),
        ("water_buoy", [128, 0, 32, 32], 76, 18, 21),
    ]
    for name, reg, hh, tx, ty in atlas_spots:
        add_atlas(name, reg, hh, tx, ty)

    props.sort(key=lambda it: it["y"])
    with open(os.path.join(MAP_DIR, "danau.props.json"), "w") as f:
        json.dump(props, f)
    print(f"Rebuilt wide danau: {mg.W}x{mg.H} ({full_img.size}), {len(props)} props")


def fix_pabrik_and_candi_collisions():
    """Remove all 16 invisible P-walls in pabrik and 20 invisible P/T-walls in candi."""
    # --- 1. PABRIK ---
    mg.W, mg.H = 40, 22
    g_pab = mg.map_pabrik()
    pab_meta_path = os.path.join(MAP_DIR, "pabrik.json")
    pab_meta = json.load(open(pab_meta_path))
    for y in range(mg.H):
        for x in range(mg.W):
            # Only actual perimeter/interior '#' walls and 'X' toxic vats are tile-solid!
            # Visible machines/tanks/pylons/crates get tight StaticBody2D in world.gd.
            pab_meta["solid"][y][x] = 1 if g_pab[y][x] in ("#", "X") else 0
    json.dump(pab_meta, open(pab_meta_path, "w"))

    # Filter any pabrik prop that sits on walkways ',' or within 1.6 tiles of key points
    pab_reserved = [
        (19, 15), (19, 19), (20, 19),     # Spawn & Portal
        (17, 8), (9, 12), (29, 15),       # 3 NPCs
        (8, 7), (24, 9), (14, 16), (31, 13),  # 4 Quest Objects
    ]
    pab_props_path = os.path.join(MAP_DIR, "pabrik.props.json")
    pab_props = json.load(open(pab_props_path))
    clean_pab_props = []
    for it in pab_props:
        tx = int(it["x"] // T48)
        ty = int((it["y"] - 4) // T48)
        if not (1 <= tx < mg.W - 1 and 1 <= ty < mg.H - 1):
            continue
        if g_pab[ty][tx] in (",", "O", "#", "X"):
            continue
        if any(abs(tx - rx) <= 1 and abs(ty - ry) <= 1 for rx, ry in pab_reserved):
            continue
        clean_pab_props.append(it)
    json.dump(clean_pab_props, open(pab_props_path, "w"))
    print(f"Cleaned pabrik.json (0 invisible P-tiles) & pabrik.props.json ({len(pab_props)} -> {len(clean_pab_props)} props)")

    # --- 2. CANDI ---
    mg.W, mg.H = 40, 22
    mg.reset_shadow()
    # Build clean Candi grid WITHOUT scattered 'T' smudges or invisible 'P' blocks!
    g_can = mg.blank("D")
    mg.border(g_can, "#")
    mg.fill(g_can, 5, 4, 34, 17, "S")
    mg.fill(g_can, 17, 8, 22, 12, "W")
    mg.fill(g_can, 18, 17, 21, mg.H - 2, ",")
    mg.fill(g_can, 18, 1, 21, 4, ",")
    g_can[2][19] = "O"
    g_can[5][19] = "N"

    seed_c = abs(hash("candi")) % 9999
    img_c = mg.paint_ground(g_can, "candi", seed_c)
    mg.paint_water(img_c, g_can, "candi", seed_c)
    sh_c = mg.SHADOW.copy()
    sh_c.putalpha(sh_c.getchannel("A").point(lambda v: int(v * 0.40)))
    img_c = Image.alpha_composite(img_c, sh_c)
    full_c = img_c.resize((img_c.width * mg.UPSCALE, img_c.height * mg.UPSCALE), Image.LANCZOS)
    full_c.save(os.path.join(MAP_DIR, "candi.png"))
    thumb_c = os.path.join(MAP_DIR, "thumb_candi.png")
    if os.path.exists(thumb_c):
        with Image.open(thumb_c) as ot:
            tw_c, th_c = ot.size
        full_c.resize((tw_c, th_c), Image.LANCZOS).save(thumb_c)

    can_meta_path = os.path.join(MAP_DIR, "candi.json")
    can_meta = json.load(open(can_meta_path))
    for y in range(mg.H):
        for x in range(mg.W):
            can_meta["solid"][y][x] = 1 if g_can[y][x] in ("#", "W") else 0
    json.dump(can_meta, open(can_meta_path, "w"))
    print("Cleaned candi.png & candi.json (0 invisible P/T tiles; only '#' border & 'W' pool are tile-solid)")


if __name__ == "__main__":
    rebuild_danau()
    fix_pabrik_and_candi_collisions()
