"""Generator aset visual khusus Hutan Pengetahuan (Map 2 - Basis Data):
1. Lima sprite objek quest dunia (48x48) di assets/sprites/obj_hutan_*.png
2. Dua belas ikon UI puzzle interaktif (40x40) di assets/ui/hutan/*.png

Mengikuti gaya garis & palet tools/icons48.py dan tools/gen_ui_textures.py.
"""
import math
import os
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR_OUT = os.path.join(ROOT, "assets", "sprites")
UI_OUT = os.path.join(ROOT, "assets", "ui", "hutan")
os.makedirs(SPR_OUT, exist_ok=True)
os.makedirs(UI_OUT, exist_ok=True)

S = 4


def p(v):
    return int(round(v * S))


def new_canvas(n=48):
    return Image.new("RGBA", (n * S, n * S), (0, 0, 0, 0))


def add_shadow(im, box=(8, 39, 40, 45), alpha=115):
    sh = Image.new("RGBA", im.size, (0, 0, 0, 0))
    ImageDraw.Draw(sh).ellipse([p(box[0]), p(box[1]), p(box[2]), p(box[3])], fill=(22, 34, 24, alpha))
    im.alpha_composite(sh.filter(ImageFilter.GaussianBlur(p(2.3))))


def rrect(d, box, radius, fill, line=(42, 30, 20), width=2.2):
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


# ------------------------------------------------------------------ 5 World Objects (48x48)
def gen_obj_papan():
    """Papan Data: papan pengumuman kayu berlumut dengan tabel data & kunci emas."""
    im = new_canvas(48)
    add_shadow(im)
    d = ImageDraw.Draw(im)
    # dua kaki kayu
    for x in (13, 31):
        rrect(d, (x, 26, x + 4, 42), 1.5, (126, 86, 50), (40, 26, 16), 2.0)
    # bingkai papan kayu hutan
    rrect(d, (5, 5, 43, 30), 4.0, (148, 104, 60), (40, 26, 16), 2.4)
    rrect(d, (8, 8, 40, 27), 2.5, (236, 224, 188), (96, 68, 38), 1.4)
    # header tabel hijau
    d.rounded_rectangle([p(10), p(10), p(38), p(14.5)], radius=p(1.2), fill=(86, 148, 68))
    # garis kolom & baris tabel
    for y in (18, 22):
        d.line([p(10), p(y), p(38), p(y)], fill=(176, 160, 126), width=p(1.0))
    for x in (18, 29):
        d.line([p(x), p(10.5), p(x), p(25.5)], fill=(176, 160, 126), width=p(1.0))
    # segel kunci emas kecil di sudut kanan atas
    d.ellipse([p(33), p(4), p(43), p(14)], fill=(238, 190, 74), outline=(58, 38, 14), width=p(1.8))
    d.ellipse([p(36.2), p(7.2), p(39.8), p(10.8)], fill=(116, 78, 22))
    # lumut kecil di sudut kiri atas
    d.ellipse([p(5), p(4), p(12), p(9)], fill=(96, 164, 74), outline=(34, 62, 26), width=p(1.4))
    save_img(im, SPR_OUT, "obj_hutan_papan.png", 48)


def gen_obj_buku():
    """Buku Registri: podium kayu dengan buku besar terbuka & pita relasi."""
    im = new_canvas(48)
    add_shadow(im)
    d = ImageDraw.Draw(im)
    # tiang podium
    rrect(d, (17, 36, 31, 42), 2.0, (118, 80, 46), (38, 26, 16), 2.0)
    rrect(d, (21, 24, 27, 38), 1.5, (138, 96, 56), (38, 26, 16), 2.0)
    # alas miring buku
    rrect(d, (7, 10, 41, 28), 3.5, (58, 108, 64), (24, 48, 28), 2.4)
    # halaman kiri & kanan
    rrect(d, (9.5, 11.5, 24, 25.5), 2.0, (244, 234, 202), (120, 104, 74), 1.3)
    rrect(d, (24, 11.5, 38.5, 25.5), 2.0, (236, 224, 190), (120, 104, 74), 1.3)
    # garis teks & benang relasi emas antar halaman
    for y in (15, 18.5, 22):
        d.line([p(12), p(y), p(21), p(y)], fill=(120, 102, 76), width=p(1.1))
        d.line([p(27), p(y), p(36), p(y)], fill=(120, 102, 76), width=p(1.1))
    d.line([p(20), p(15), p(28), p(22)], fill=(232, 174, 56), width=p(1.8))
    d.ellipse([p(18.5), p(13.5), p(21.5), p(16.5)], fill=(242, 196, 78), outline=(74, 48, 14), width=p(1.0))
    d.ellipse([p(26.5), p(20.5), p(29.5), p(23.5)], fill=(96, 198, 226), outline=(24, 64, 84), width=p(1.0))
    # pita pembatas merah-emas
    d.polygon([(p(23), p(25)), (p(26), p(25)), (p(26), p(33)), (p(24.5), p(31)), (p(23), p(33))],
              fill=(216, 84, 64), outline=(64, 22, 18))
    save_img(im, SPR_OUT, "obj_hutan_buku.png", 48)


def gen_obj_catatan():
    """Catatan Lapangan: papan klip peneliti + botol sampel pH + kaca pembesar."""
    im = new_canvas(48)
    add_shadow(im)
    d = ImageDraw.Draw(im)
    # clipboard kayu miring
    rrect(d, (8, 7, 34, 40), 3.5, (162, 114, 66), (42, 28, 18), 2.3)
    rrect(d, (11, 11, 31, 37), 2.0, (242, 234, 206), (132, 112, 82), 1.2)
    # penjepit logam atas
    rrect(d, (16, 5, 26, 10), 1.8, (186, 196, 204), (44, 52, 60), 1.8)
    # grafik/baris SQL kecil
    d.rounded_rectangle([p(13), p(14), p(29), p(17.5)], radius=p(1.0), fill=(104, 172, 92))
    for i, w in enumerate((14, 11, 15)):
        y = 20.5 + i * 4.2
        d.line([p(13.5), p(y), p(13.5 + w), p(y)], fill=(96, 84, 64), width=p(1.3))
    # tabung sampel air biru di kanan bawah
    rrect(d, (31, 20, 41, 41), 4.0, (214, 238, 246), (32, 56, 72), 2.1)
    d.rounded_rectangle([p(33), p(28), p(39), p(39)], radius=p(2.2), fill=(72, 186, 218))
    rrect(d, (32, 17, 40, 21), 1.4, (148, 102, 58), (42, 28, 18), 1.8)
    save_img(im, SPR_OUT, "obj_hutan_catatan.png", 48)


def gen_obj_terminal():
    """Terminal Soal: batu prasasti teknologi hutan dengan layar kristal bercahaya."""
    im = new_canvas(48)
    add_shadow(im)
    d = ImageDraw.Draw(im)
    # alas batu
    rrect(d, (8, 35, 40, 42), 2.5, (102, 108, 98), (34, 40, 34), 2.2)
    # bodi konsol batu berlumut
    rrect(d, (10, 8, 38, 37), 4.5, (124, 130, 118), (34, 40, 34), 2.4)
    # layar kristal cyan-hijau
    rrect(d, (13.5, 12, 34.5, 26.5), 2.6, (22, 56, 52), (38, 92, 78), 2.0)
    d.rounded_rectangle([p(15.5), p(14), p(32.5), p(24.5)], radius=p(1.6), fill=(74, 214, 178))
    # garis scan tabel di layar
    for y in (17, 20, 22.5):
        d.line([p(17.5), p(y), p(30.5), p(y)], fill=(20, 82, 68), width=p(1.2))
    # lampu tombol panel
    d.ellipse([p(16), p(29.5), p(20), p(33.5)], fill=(242, 194, 78), outline=(58, 42, 16), width=p(1.2))
    d.ellipse([p(22), p(29.5), p(26), p(33.5)], fill=(112, 218, 116), outline=(26, 64, 30), width=p(1.2))
    d.ellipse([p(28), p(29.5), p(32), p(33.5)], fill=(228, 104, 86), outline=(68, 24, 20), width=p(1.2))
    # sulur daun di atas
    d.ellipse([p(10), p(6), p(19), p(11)], fill=(92, 162, 72), outline=(30, 58, 24), width=p(1.5))
    save_img(im, SPR_OUT, "obj_hutan_terminal.png", 48)


def gen_obj_pompa():
    """Pompa Rusak: pompa penyaring air hutan dengan pipa, tabung, & roda katup merah."""
    im = new_canvas(48)
    add_shadow(im, (6, 38, 42, 45))
    d = ImageDraw.Draw(im)
    # pipa kiri & kanan
    rrect(d, (4, 24, 15, 31), 2.0, (98, 122, 134), (28, 38, 46), 2.1)
    rrect(d, (33, 24, 44, 31), 2.0, (98, 122, 134), (28, 38, 46), 2.1)
    # dudukan besi
    rrect(d, (11, 35, 37, 42), 2.2, (84, 92, 98), (28, 34, 40), 2.2)
    # tabung filter air tengah
    rrect(d, (13, 10, 35, 37), 5.0, (74, 138, 168), (26, 44, 56), 2.4)
    d.rounded_rectangle([p(16.5), p(15), p(31.5), p(33)], radius=p(3.0), fill=(124, 212, 236))
    # tutup kuningan atas
    rrect(d, (15, 7, 33, 13), 2.2, (214, 168, 72), (56, 38, 14), 2.0)
    # roda katup merah di tengah
    d.ellipse([p(18), p(19), p(30), p(31)], fill=(218, 86, 68), outline=(58, 20, 16), width=p(2.0))
    d.ellipse([p(22), p(23), p(26), p(27)], fill=(242, 204, 106), outline=(58, 20, 16), width=p(1.3))
    save_img(im, SPR_OUT, "obj_hutan_pompa.png", 48)


# ------------------------------------------------------------------ 12 UI Icons (40x40)
def badge_base(bg, border):
    im = new_canvas(40)
    d = ImageDraw.Draw(im)
    rrect(d, (2.5, 2.5, 37.5, 37.5), 8.0, bg, border, 2.2)
    return im, d


def gen_ui_icons():
    # 1. PK Golden Key Seal
    im, d = badge_base((72, 52, 18), (242, 194, 78))
    d.ellipse([p(8), p(12), p(21), p(25)], fill=(246, 204, 88), outline=(44, 28, 10), width=p(1.8))
    d.ellipse([p(12), p(16), p(17), p(21)], fill=(72, 52, 18))
    d.line([p(20), p(18.5), p(32), p(18.5)], fill=(246, 204, 88), width=p(3.0))
    d.line([p(27), p(18.5), p(27), p(25)], fill=(246, 204, 88), width=p(2.5))
    d.line([p(31), p(18.5), p(31), p(24)], fill=(246, 204, 88), width=p(2.5))
    save_img(im, UI_OUT, "seal_pk.png", 40)

    # 2. FK Cyan Chain Link Seal
    im, d = badge_base((18, 52, 66), (112, 214, 238))
    d.rounded_rectangle([p(7), p(14), p(23), p(26)], radius=p(5), outline=(126, 224, 246), width=p(2.8))
    d.rounded_rectangle([p(17), p(14), p(33), p(26)], radius=p(5), outline=(182, 242, 255), width=p(2.8))
    save_img(im, UI_OUT, "seal_fk.png", 40)

    # 3. Table Icon
    im, d = badge_base((28, 56, 34), (132, 196, 98))
    rrect(d, (8, 9, 32, 31), 3.0, (236, 228, 198), (44, 68, 36), 1.6)
    d.rounded_rectangle([p(9), p(10), p(31), p(16)], radius=p(2.0), fill=(108, 174, 78))
    d.line([p(9), p(21), p(31), p(21)], fill=(154, 144, 118), width=p(1.2))
    d.line([p(9), p(26), p(31), p(26)], fill=(154, 144, 118), width=p(1.2))
    d.line([p(17), p(11), p(17), p(30)], fill=(154, 144, 118), width=p(1.2))
    save_img(im, UI_OUT, "icon_table.png", 40)

    # 4. Reference Table Badge
    im, d = badge_base((34, 48, 64), (138, 198, 228))
    rrect(d, (7, 10, 23, 29), 2.5, (226, 236, 244), (36, 56, 74), 1.5)
    d.rectangle([p(8), p(11), p(22), p(15.5)], fill=(86, 162, 202))
    d.line([p(22), p(20), p(33), p(20)], fill=(244, 198, 84), width=p(2.6))
    d.polygon([(p(33), p(20)), (p(28), p(15.5)), (p(28), p(24.5))], fill=(244, 198, 84))
    save_img(im, UI_OUT, "icon_ref.png", 40)

    # 5. SQL SELECT (Magnifier over columns)
    im, d = badge_base((32, 62, 38), (144, 212, 108))
    for i, col in enumerate([(144, 212, 108), (236, 224, 186), (144, 212, 108)]):
        rrect(d, (8 + i * 7.5, 9, 14 + i * 7.5, 28), 1.5, col, (24, 44, 28), 1.2)
    d.ellipse([p(18), p(16), p(30), p(28)], fill=(40, 84, 72, 180), outline=(246, 206, 92), width=p(2.4))
    d.line([p(28.5), p(26.5), p(34), p(32)], fill=(246, 206, 92), width=p(3.0))
    save_img(im, UI_OUT, "sql_select.png", 40)

    # 6. SQL FROM (Database cylinder)
    im, d = badge_base((58, 44, 24), (226, 180, 92))
    rrect(d, (10, 12, 30, 29), 4.0, (228, 184, 96), (48, 34, 14), 1.8)
    d.ellipse([p(10), p(9), p(30), p(17)], fill=(248, 214, 128), outline=(48, 34, 14), width=p(1.8))
    d.arc([p(10), p(16), p(30), p(23)], 0, 180, fill=(92, 64, 24), width=p(1.6))
    save_img(im, UI_OUT, "sql_from.png", 40)

    # 7. SQL JOIN (Two interlocking circles)
    im, d = badge_base((22, 54, 64), (114, 212, 232))
    d.ellipse([p(7), p(11), p(24), p(28)], fill=(86, 186, 214, 150), outline=(146, 232, 250), width=p(2.3))
    d.ellipse([p(16), p(11), p(33), p(28)], fill=(124, 212, 114, 150), outline=(182, 244, 156), width=p(2.3))
    save_img(im, UI_OUT, "sql_join.png", 40)

    # 8. SQL WHERE (Filter funnel)
    im, d = badge_base((56, 36, 66), (206, 152, 236))
    d.polygon([(p(8), p(10)), (p(32), p(10)), (p(23), p(21)), (p(23), p(31)), (p(17), p(29)), (p(17), p(21))],
              fill=(216, 168, 244), outline=(44, 24, 54))
    save_img(im, UI_OUT, "sql_where.png", 40)

    # 9. SQL ORDER BY (Sorted bars + arrow)
    im, d = badge_base((36, 56, 48), (132, 216, 182))
    for i, w in enumerate((9, 14, 19)):
        rrect(d, (8, 10 + i * 7.5, 8 + w, 15.5 + i * 7.5), 1.4, (142, 224, 188), (22, 46, 38), 1.2)
    d.line([p(31), p(10), p(31), p(29)], fill=(246, 204, 88), width=p(2.4))
    d.polygon([(p(31), p(32)), (p(27), p(26)), (p(35), p(26))], fill=(246, 204, 88))
    save_img(im, UI_OUT, "sql_order.png", 40)

    # 10. Scanner Anomaly Warning
    im, d = badge_base((74, 26, 24), (242, 114, 96))
    d.polygon([(p(20), p(8)), (p(33), p(30)), (p(7), p(30))], fill=(244, 122, 96), outline=(52, 16, 14))
    d.line([p(20), p(15), p(20), p(23)], fill=(52, 16, 14), width=p(2.8))
    d.ellipse([p(18.3), p(25.3), p(21.7), p(28.7)], fill=(52, 16, 14))
    save_img(im, UI_OUT, "scan_alert.png", 40)

    # 11. Scanner Valid Shield
    im, d = badge_base((22, 62, 36), (118, 224, 142))
    d.line([p(11), p(20.5), p(17.5), p(27), p(29.5), p(13)], fill=(144, 242, 162), width=p(3.4))
    save_img(im, UI_OUT, "scan_ok.png", 40)

    # 12. Pump Valve Wheel
    im, d = badge_base((58, 30, 26), (236, 122, 96))
    d.ellipse([p(8), p(8), p(32), p(32)], outline=(242, 128, 102), width=p(3.2))
    for ang in (0, 60, 120):
        rad = math.radians(ang)
        dx, dy = math.cos(rad) * 10, math.sin(rad) * 10
        d.line([p(20 - dx), p(20 - dy), p(20 + dx), p(20 + dy)], fill=(242, 128, 102), width=p(2.2))
    d.ellipse([p(16), p(16), p(24), p(24)], fill=(246, 204, 96), outline=(58, 26, 18), width=p(1.6))
    save_img(im, UI_OUT, "pump_valve.png", 40)


if __name__ == "__main__":
    gen_obj_papan()
    gen_obj_buku()
    gen_obj_catatan()
    gen_obj_terminal()
    gen_obj_pompa()
    gen_ui_icons()
