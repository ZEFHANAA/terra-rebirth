#!/usr/bin/env python3
"""Regenerate clean symmetrical The Source map + 4 monument sprites + 4 UI icons."""
import json
import os
import sys
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))
import maps_gen as mg

MAP_DIR = os.path.join(ROOT, "assets", "maps")
SPR_DIR = os.path.join(ROOT, "assets", "sprites")
UI_DIR = os.path.join(ROOT, "assets", "ui", "source")
os.makedirs(MAP_DIR, exist_ok=True)
os.makedirs(SPR_DIR, exist_ok=True)
os.makedirs(UI_DIR, exist_ok=True)


def make_canvas(w: int, h: int):
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    return img, ImageDraw.Draw(img)


def save_scaled(img: Image.Image, path: str, scale: int = 2):
    out = img.resize((img.width * scale, img.height * scale), Image.NEAREST)
    out.save(path)
    print("saved:", path, out.size)


def clean_source_grid():
    """Symmetrical Grand Obsidian Citadel layout (40x22 tiles)."""
    mg.W, mg.H = 40, 22
    g = mg.blank(".")
    mg.border(g, "#")

    # Symmetrical twin magma moats at south (y=17..18), bridged cleanly at x=18..21
    mg.fill(g, 1, 17, 16, 18, "L")
    mg.fill(g, 23, 17, 38, 18, "L")

    # Southern arrival plaza & bridge (x=18..21, y=15..20)
    mg.fill(g, 17, 19, 22, 20, "S")
    mg.fill(g, 18, 15, 21, 18, "S")

    # Central Grand Sanctuary Plaza (x=13..26, y=6..14) - solid stone, NO hole
    mg.fill(g, 13, 6, 26, 14, "S")

    # Northern Portal Corridor (x=18..21, y=2..5)
    mg.fill(g, 18, 2, 21, 5, "S")

    # 4 Symmetrical Elemental Wing Platforms + connecting stone walkways
    # NW Wing (Basis Data) - center (7, 6)
    mg.fill(g, 5, 4, 9, 8, "S")
    mg.fill(g, 10, 6, 12, 7, ",")
    # NE Wing (Sistem Operasi) - center (32, 6)
    mg.fill(g, 30, 4, 34, 8, "S")
    mg.fill(g, 27, 6, 29, 7, ",")
    # SW Wing (Kriptografi) - center (7, 13)
    mg.fill(g, 5, 11, 9, 15, "S")
    mg.fill(g, 10, 12, 12, 13, ",")
    # SE Wing (Integrasi Akhir / IoT) - center (32, 13)
    mg.fill(g, 30, 11, 34, 15, "S")
    mg.fill(g, 27, 12, 29, 13, ",")

    # Single centered portal tile at (19, 2)
    g[2][19] = "O"
    return g


def paint_circuit_inlays(img: Image.Image):
    """Add crisp glowing violet-cyan circuit lines onto the sanctuary stone floor."""
    d = ImageDraw.Draw(img)
    T = 16  # pre-upscale tile size in maps_gen
    cyan_glow = (96, 214, 232, 135)
    violet_glow = (176, 124, 236, 140)
    gold_trim = (224, 182, 96, 120)

    # Central sanctuary inner border (x=14..25, y=7..13)
    d.rectangle([14 * T + 4, 7 * T + 4, 26 * T - 5, 14 * T - 5], outline=violet_glow, width=1)
    # Central Guardian dais ring around (19..20, 10)
    cx, cy = int(19.5 * T), int(10.5 * T)
    d.ellipse([cx - 20, cy - 20, cx + 20, cy + 20], outline=cyan_glow, width=1)
    d.ellipse([cx - 13, cy - 13, cx + 13, cy + 13], outline=violet_glow, width=1)

    # Glowing energy conduits from center plaza to the 4 Wing Platforms + Portal + Bridge
    # To NW Wing (7, 6) & NE Wing (32, 6)
    d.line([7 * T + 8, 6 * T + 12, 14 * T + 4, 6 * T + 12], fill=cyan_glow, width=1)
    d.line([26 * T - 4, 6 * T + 12, 32 * T + 8, 6 * T + 12], fill=gold_trim, width=1)
    # To SW Wing (7, 13) & SE Wing (32, 13)
    d.line([7 * T + 8, 13 * T + 4, 14 * T + 4, 13 * T + 4], fill=gold_trim, width=1)
    d.line([26 * T - 4, 13 * T + 4, 32 * T + 8, 13 * T + 4], fill=violet_glow, width=1)
    # North-South spine (Bridge -> Dais -> Portal)
    d.line([cx, 3 * T, cx, 7 * T + 4], fill=cyan_glow, width=1)
    d.line([cx, 14 * T - 4, cx, 20 * T], fill=cyan_glow, width=1)

    # Wing pad rune frames
    for wx, wy, col in [
        (5, 4, cyan_glow),
        (30, 4, gold_trim),
        (5, 11, gold_trim),
        (30, 11, violet_glow),
    ]:
        d.rectangle([wx * T + 3, wy * T + 3, (wx + 5) * T - 4, (wy + 5) * T - 4], outline=col, width=1)


def build_source_map():
    mg.W, mg.H = 40, 22
    mg.reset_shadow()
    g = clean_source_grid()
    seed = abs(hash("source")) % 9999
    img = mg.paint_ground(g, "source", seed)
    mg.paint_water(img, g, "source", seed)
    paint_circuit_inlays(img)

    sh = mg.SHADOW.copy()
    sh.putalpha(sh.getchannel("A").point(lambda v: int(v * 0.40)))
    img = Image.alpha_composite(img, sh)

    tile = mg.T * mg.UPSCALE
    full_img = img.resize((img.width * mg.UPSCALE, img.height * mg.UPSCALE), Image.NEAREST)
    map_png = os.path.join(MAP_DIR, "source.png")
    full_img.save(map_png)
    print("saved map:", map_png, full_img.size)

    thumb_path = os.path.join(MAP_DIR, "thumb_source.png")
    if os.path.exists(thumb_path):
        with Image.open(thumb_path) as old_t:
            tw, th = old_t.size
    else:
        tw, th = 480, 264
    full_img.resize((tw, th), Image.LANCZOS).save(thumb_path)
    print("saved thumb:", thumb_path, (tw, th))

    # Build clean solid matrix
    solid = []
    for y in range(mg.H):
        row = []
        for x in range(mg.W):
            row.append(1 if g[y][x] in "#TBWXLRPC" else 0)
        solid.append(row)
    meta = {
        "w": mg.W,
        "h": mg.H,
        "tile": tile,
        "solid": solid,
        "npc": {"x": 19, "y": 10},
        "portal": {"x": 19, "y": 2},
    }
    with open(os.path.join(MAP_DIR, "source.json"), "w") as f:
        json.dump(meta, f)

    # Symmetrical, non-overlapping architectural props (18 intentional props vs 71 messy ones!)
    T48 = 48
    props = []

    def add_prop(kind: str, tx: int, ty: int, h: float, flip: bool = False):
        it = {"t": kind, "n": kind, "x": round(tx * T48 + T48 * 0.5, 1), "y": (ty + 1) * T48, "h": float(h)}
        if flip:
            it["f"] = True
        props.append(it)

    # Clean symmetrical server racks along upper obsidian gallery (y=2, away from walkways)
    for sx in (3, 5, 11, 13):
        add_prop("server", sx, 2, 92.0, False)
    for sx in (26, 28, 34, 36):
        add_prop("server", sx, 2, 92.0, True)

    # Twin Core Obelisks flanking the Northern Final Portal
    add_prop("core", 16, 3, 132.0, False)
    add_prop("core", 23, 3, 132.0, True)

    # 4 Symmetrical Sanctuary Corner Pylons framing the central plaza
    add_prop("pylon", 12, 5, 126.0, False)
    add_prop("pylon", 27, 5, 126.0, True)
    add_prop("pylon", 12, 14, 126.0, False)
    add_prop("pylon", 27, 14, 126.0, True)

    # Twin Bridge Guardian Pylons flanking the southern magma crossing
    add_prop("pylon", 16, 16, 122.0, False)
    add_prop("pylon", 23, 16, 122.0, True)

    # Outer West & East Obsidian Bastion Cores (far from wings)
    add_prop("core", 2, 9, 124.0, False)
    add_prop("core", 37, 9, 124.0, True)

    props.sort(key=lambda it: it["y"])
    with open(os.path.join(MAP_DIR, "source.props.json"), "w") as f:
        json.dump(props, f)
    print("saved source.props.json:", len(props), "clean symmetrical props")


def gen_monument_sprites():
    # 1. obj_source_data.png (36x40 -> 72x80): Emerald-Obsidian Data Pillar
    img, d = make_canvas(36, 40)
    d.rectangle([6, 33, 29, 38], fill=(54, 48, 68, 255), outline=(24, 20, 34, 255))
    d.rectangle([9, 30, 26, 34], fill=(74, 66, 92, 255), outline=(28, 24, 38, 255))
    d.rectangle([11, 10, 24, 31], fill=(36, 44, 56, 255), outline=(20, 24, 32, 255))
    # Glowing emerald database table rows inside crystal pillar
    for ry in (13, 18, 23):
        d.rectangle([13, ry, 22, ry + 3], fill=(34, 118, 86, 255), outline=(112, 246, 178, 255))
    # Floating crystal crown
    d.polygon([(17, 2), (23, 7), (17, 11), (12, 7)], fill=(112, 246, 178, 255), outline=(28, 92, 64, 255))
    save_scaled(img, os.path.join(SPR_DIR, "obj_source_data.png"), 2)

    # 2. obj_source_sistem.png (36x40 -> 72x80): Amber-Obsidian OS Kernel Reactor
    img, d = make_canvas(36, 40)
    d.rectangle([6, 33, 29, 38], fill=(54, 48, 68, 255), outline=(24, 20, 34, 255))
    d.rectangle([9, 13, 26, 33], fill=(46, 42, 58, 255), outline=(22, 18, 30, 255))
    # Reactor core window with amber CPU bars
    d.ellipse([11, 15, 24, 28], fill=(32, 24, 20, 255), outline=(244, 168, 66, 255))
    d.ellipse([14, 18, 21, 25], fill=(252, 198, 88, 255))
    # Side cooling fins
    for fy in (16, 21, 26):
        d.rectangle([6, fy, 9, fy + 2], fill=(232, 146, 58, 255))
        d.rectangle([26, fy, 29, fy + 2], fill=(232, 146, 58, 255))
    d.rectangle([14, 5, 21, 13], fill=(72, 64, 88, 255), outline=(244, 168, 66, 255))
    save_scaled(img, os.path.join(SPR_DIR, "obj_source_sistem.png"), 2)

    # 3. obj_source_sandi.png (36x40 -> 72x80): Gold-Violet Cipher Altar
    img, d = make_canvas(36, 40)
    d.rectangle([5, 33, 30, 38], fill=(54, 48, 68, 255), outline=(24, 20, 34, 255))
    d.rectangle([8, 22, 27, 33], fill=(68, 58, 86, 255), outline=(28, 22, 38, 255))
    d.line([9, 24, 26, 24], fill=(242, 202, 96, 255))
    # Floating holographic cipher ring & lock emblem above altar
    d.ellipse([9, 4, 26, 21], outline=(246, 204, 92, 255))
    d.rectangle([14, 11, 21, 17], fill=(246, 204, 92, 255), outline=(74, 52, 18, 255))
    d.arc([15, 7, 20, 13], 180, 360, fill=(255, 236, 156, 255))
    save_scaled(img, os.path.join(SPR_DIR, "obj_source_sandi.png"), 2)

    # 4. obj_source_gerbang.png (40x42 -> 80x84): 4-Element Nexus Synthesis Gate
    img, d = make_canvas(40, 42)
    d.rectangle([5, 35, 34, 40], fill=(56, 48, 72, 255), outline=(22, 18, 32, 255))
    # Twin obsidian pillars
    d.rectangle([7, 10, 12, 35], fill=(68, 58, 88, 255), outline=(26, 20, 38, 255))
    d.rectangle([27, 10, 32, 35], fill=(68, 58, 88, 255), outline=(26, 20, 38, 255))
    d.rectangle([6, 6, 33, 11], fill=(84, 72, 108, 255), outline=(188, 136, 248, 255))
    # 4 elemental gems on arch (Green DB, Amber OS, Gold Crypto, Cyan IoT)
    d.rectangle([9, 7, 11, 9], fill=(112, 246, 168, 255))
    d.rectangle([15, 7, 17, 9], fill=(246, 166, 68, 255))
    d.rectangle([22, 7, 24, 9], fill=(248, 214, 94, 255))
    d.rectangle([28, 7, 30, 9], fill=(92, 228, 252, 255))
    # Glowing violet-cyan portal core inside
    d.rectangle([13, 12, 26, 34], fill=(34, 24, 54, 255), outline=(176, 124, 242, 255))
    d.polygon([(19, 15), (24, 23), (19, 31), (15, 23)], fill=(124, 234, 252, 255), outline=(212, 166, 255, 255))
    save_scaled(img, os.path.join(SPR_DIR, "obj_source_gerbang.png"), 2)


def gen_ui_icons():
    # 1. icon_sql.png
    img, d = make_canvas(24, 24)
    d.rectangle([3, 3, 20, 20], fill=(24, 52, 44, 255), outline=(112, 242, 176, 255))
    d.line([3, 8, 20, 8], fill=(112, 242, 176, 255))
    d.line([10, 8, 10, 20], fill=(76, 184, 134, 255))
    for y in (12, 16):
        d.line([5, y, 18, y], fill=(76, 184, 134, 255))
    save_scaled(img, os.path.join(UI_DIR, "icon_sql.png"), 2)

    # 2. icon_os.png
    img, d = make_canvas(24, 24)
    d.rectangle([5, 5, 18, 18], fill=(48, 34, 24, 255), outline=(246, 172, 76, 255))
    for p in (7, 11, 15):
        d.line([2, p, 5, p], fill=(246, 172, 76, 255))
        d.line([18, p, 21, p], fill=(246, 172, 76, 255))
        d.line([p, 2, p, 5], fill=(246, 172, 76, 255))
        d.line([p, 18, p, 21], fill=(246, 172, 76, 255))
    d.rectangle([9, 9, 14, 14], fill=(252, 206, 104, 255))
    save_scaled(img, os.path.join(UI_DIR, "icon_os.png"), 2)

    # 3. icon_crypto.png
    img, d = make_canvas(24, 24)
    d.rectangle([5, 10, 18, 20], fill=(54, 42, 22, 255), outline=(248, 208, 92, 255))
    d.arc([7, 3, 16, 13], 180, 360, fill=(248, 208, 92, 255))
    d.rectangle([11, 13, 12, 17], fill=(255, 238, 164, 255))
    save_scaled(img, os.path.join(UI_DIR, "icon_crypto.png"), 2)

    # 4. icon_nexus.png
    img, d = make_canvas(24, 24)
    d.polygon([(12, 2), (21, 12), (12, 21), (3, 12)], fill=(44, 30, 68, 255), outline=(194, 142, 252, 255))
    d.polygon([(12, 6), (17, 12), (12, 17), (7, 12)], fill=(104, 232, 252, 255))
    save_scaled(img, os.path.join(UI_DIR, "icon_nexus.png"), 2)


if __name__ == "__main__":
    build_source_map()
    gen_monument_sprites()
    gen_ui_icons()
