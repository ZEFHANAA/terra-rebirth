"""Generator aset visual khusus Map 3 (Pabrik Limbah - Sistem Operasi):
1. Empat sprite objek quest industri (48x48) di assets/sprites/obj_pabrik_*.png
2. Lima ikon UI puzzle Sistem Operasi (40x40) di assets/ui/pabrik/*.png
"""
import math
import os
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR_OUT = os.path.join(ROOT, "assets", "sprites")
UI_OUT = os.path.join(ROOT, "assets", "ui", "pabrik")
os.makedirs(SPR_OUT, exist_ok=True)
os.makedirs(UI_OUT, exist_ok=True)

S = 4


def p(v):
    return int(round(v * S))


def new_canvas(n=48):
    return Image.new("RGBA", (n * S, n * S), (0, 0, 0, 0))


def add_shadow(im, box=(7, 39, 41, 45), alpha=125):
    sh = Image.new("RGBA", im.size, (0, 0, 0, 0))
    ImageDraw.Draw(sh).ellipse([p(box[0]), p(box[1]), p(box[2]), p(box[3])], fill=(14, 18, 22, alpha))
    im.alpha_composite(sh.filter(ImageFilter.GaussianBlur(p(2.3))))


def rrect(d, box, radius, fill, line=(24, 28, 34), width=2.2):
    w = int(round(width * S)) if line is not None else 0
    d.rounded_rectangle(
        [p(box[0]), p(box[1]), p(box[2]), p(box[3])],
        radius=p(radius),
        fill=fill,
        outline=line,
        width=w,
    )


def save_img(im, out_dir, name, size):
    out = im.resize((size, size), Image.LANCZOS)
    out.save(os.path.join(out_dir, name))
    print("generated", os.path.join(out_dir, name))


# ------------------------------------------------------------------ 4 World Objects (48x48)
def gen_obj_panel():
    """Panel Proses: konsol sakelar besi dengan 4 lampu ruang keadaan proses."""
    im = new_canvas(48)
    add_shadow(im)
    d = ImageDraw.Draw(im)
    rrect(d, (10, 35, 38, 42), 2.0, (74, 82, 92), (22, 26, 32), 2.2)
    rrect(d, (8, 8, 40, 37), 4.0, (102, 112, 124), (22, 26, 32), 2.4)
    rrect(d, (11.5, 11.5, 36.5, 25.5), 2.5, (24, 34, 42), (48, 60, 72), 1.6)
    # 4 ruang LED (Ready kuning, Running hijau, Waiting biru, Done ungu)
    cols = [(244, 196, 74), (104, 224, 118), (88, 196, 242), (192, 138, 240)]
    for i, c in enumerate(cols):
        x0 = 13.5 + (i % 2) * 11.0
        y0 = 13.0 + (i // 2) * 5.8
        d.rounded_rectangle([p(x0), p(y0), p(x0 + 9.0), p(y0 + 4.4)], radius=p(1.2), fill=c)
    # tuas oranye
    rrect(d, (15, 28.5, 23, 33.5), 1.5, (232, 134, 54), (42, 26, 14), 1.4)
    rrect(d, (26, 28.5, 33, 33.5), 1.5, (64, 74, 84), (26, 32, 38), 1.4)
    save_img(im, SPR_OUT, "obj_pabrik_panel.png", 48)


def gen_obj_ram():
    """Ruang Kendali: rak memori RAM industri dengan slot keping emas-hijau."""
    im = new_canvas(48)
    add_shadow(im)
    d = ImageDraw.Draw(im)
    rrect(d, (9, 6, 39, 42), 3.5, (62, 70, 80), (20, 24, 30), 2.4)
    rrect(d, (12, 9.5, 36, 38.5), 2.0, (26, 44, 36), (40, 68, 56), 1.5)
    # 3 slot keping RAM
    slot_cols = [(98, 218, 136), (238, 168, 68), (82, 102, 94)]
    for i, sc in enumerate(slot_cols):
        y = 12.0 + i * 8.5
        rrect(d, (14, y, 34, y + 6.0), 1.4, sc, (18, 30, 24), 1.3)
        for k in range(4):
            px = 16.0 + k * 4.5
            d.rectangle([p(px), p(y + 4.4), p(px + 2.2), p(y + 6.2)], fill=(242, 202, 92))
    save_img(im, SPR_OUT, "obj_pabrik_ram.png", 48)


def gen_obj_mesin():
    """Mesin Utama: mesin roda gigi kembar yang terkunci rantai merah (deadlock)."""
    im = new_canvas(48)
    add_shadow(im)
    d = ImageDraw.Draw(im)
    rrect(d, (6, 12, 42, 41), 4.0, (86, 94, 104), (22, 26, 32), 2.4)
    # garis peringatan kuning-hitam di dasar
    rrect(d, (9, 34, 39, 39), 1.5, (234, 178, 58), (36, 28, 14), 1.3)
    for x in range(12, 38, 6):
        d.line([p(x), p(34.5), p(x - 2.5), p(38.5)], fill=(36, 32, 24), width=p(1.8))
    # dua roda gigi
    d.ellipse([p(10), p(15), p(25), p(30)], fill=(176, 186, 196), outline=(28, 34, 40), width=p(2.0))
    d.ellipse([p(23), p(15), p(38), p(30)], fill=(228, 138, 64), outline=(44, 26, 14), width=p(2.0))
    d.ellipse([p(15.5), p(20.5), p(19.5), p(24.5)], fill=(52, 60, 68))
    d.ellipse([p(28.5), p(20.5), p(32.5), p(24.5)], fill=(68, 40, 20))
    # lampu indikator merah atas
    d.ellipse([p(20), p(6), p(28), p(14)], fill=(242, 92, 78), outline=(48, 18, 16), width=p(1.8))
    save_img(im, SPR_OUT, "obj_pabrik_mesin.png", 48)


def gen_obj_jadwal():
    """Jadwal Lini: meja ban berjalan (conveyor) dengan balok-balok tugas CPU."""
    im = new_canvas(48)
    add_shadow(im)
    d = ImageDraw.Draw(im)
    # kaki meja konveyor
    for x in (11, 33):
        rrect(d, (x, 29, x + 4, 42), 1.4, (74, 82, 92), (22, 26, 32), 2.0)
    # sabuk konveyor
    rrect(d, (5, 23, 43, 32), 4.5, (52, 58, 66), (20, 24, 30), 2.3)
    for cx in (11, 24, 37):
        d.ellipse([p(cx - 2.6), p(25), p(cx + 2.6), p(30.2)], fill=(154, 164, 174), outline=(26, 30, 36), width=p(1.2))
    # 3 balok proses beda ukuran di atas ban
    rrect(d, (8, 15, 16, 23), 1.8, (108, 214, 118), (22, 48, 26), 1.8)
    rrect(d, (18, 12, 29, 23), 1.8, (242, 176, 68), (54, 34, 12), 1.8)
    rrect(d, (31, 16, 40, 23), 1.8, (94, 194, 238), (18, 48, 64), 1.8)
    save_img(im, SPR_OUT, "obj_pabrik_jadwal.png", 48)


# ------------------------------------------------------------------ 5 UI Icons (40x40)
def badge_base(bg, border):
    im = new_canvas(40)
    d = ImageDraw.Draw(im)
    rrect(d, (2.5, 2.5, 37.5, 37.5), 8.0, bg, border, 2.2)
    return im, d


def gen_ui_icons():
    # 1. CPU Chip Icon
    im, d = badge_base((38, 32, 24), (242, 162, 68))
    for k in (13, 20, 27):
        d.line([p(k), p(6), p(k), p(34)], fill=(242, 186, 92), width=p(2.2))
        d.line([p(6), p(k), p(34), p(k)], fill=(242, 186, 92), width=p(2.2))
    rrect(d, (10, 10, 30, 30), 3.0, (54, 62, 72), (246, 196, 102), 2.0)
    rrect(d, (15, 15, 25, 25), 1.8, (242, 154, 58), None, 0)
    save_img(im, UI_OUT, "icon_cpu.png", 40)

    # 2. RAM Stick Icon
    im, d = badge_base((20, 44, 36), (104, 224, 154))
    rrect(d, (6, 12, 34, 27), 2.5, (44, 126, 84), (154, 244, 186), 1.8)
    for x in (10, 17, 24):
        rrect(d, (x, 15, x + 5, 23), 1.0, (28, 36, 42), None, 0)
    d.line([p(8), p(28.5), p(32), p(28.5)], fill=(246, 204, 88), width=p(2.6))
    save_img(im, UI_OUT, "icon_ram.png", 40)

    # 3. Deadlock Gear Lock Icon
    im, d = badge_base((58, 24, 24), (244, 116, 96))
    d.ellipse([p(9), p(9), p(31), p(31)], outline=(246, 136, 112), width=p(3.4))
    for ang in (0, 45, 90, 135):
        rad = math.radians(ang)
        dx, dy = math.cos(rad) * 13, math.sin(rad) * 13
        d.line([p(20 - dx), p(20 - dy), p(20 + dx), p(20 + dy)], fill=(246, 136, 112), width=p(2.6))
    rrect(d, (14, 15, 26, 26), 2.2, (246, 198, 86), (48, 28, 12), 1.6)
    save_img(im, UI_OUT, "icon_deadlock.png", 40)

    # 4. Conveyor Belt Icon
    im, d = badge_base((26, 40, 54), (112, 198, 244))
    rrect(d, (6, 22, 34, 30), 4.0, (64, 78, 92), (148, 216, 250), 1.8)
    rrect(d, (9, 12, 17, 22), 1.8, (116, 224, 128), (22, 46, 28), 1.4)
    rrect(d, (19, 10, 30, 22), 1.8, (244, 178, 72), (52, 34, 14), 1.4)
    save_img(im, UI_OUT, "icon_conveyor.png", 40)

    # 5. Robot Task Capsule Icon
    im, d = badge_base((36, 42, 56), (168, 206, 248))
    rrect(d, (10, 11, 30, 29), 5.0, (94, 158, 218), (24, 36, 52), 2.0)
    d.line([p(20), p(6), p(20), p(11)], fill=(244, 196, 84), width=p(2.2))
    d.ellipse([p(18), p(4.5), p(22), p(8.5)], fill=(244, 196, 84))
    d.ellipse([p(14), p(16), p(18), p(20)], fill=(255, 255, 255))
    d.ellipse([p(22), p(16), p(26), p(20)], fill=(255, 255, 255))
    d.line([p(15), p(24), p(25), p(24)], fill=(186, 246, 214), width=p(2.2))
    save_img(im, UI_OUT, "icon_robot.png", 40)


if __name__ == "__main__":
    gen_obj_panel()
    gen_obj_ram()
    gen_obj_mesin()
    gen_obj_jadwal()
    gen_ui_icons()
