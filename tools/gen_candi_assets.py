"""Generator ikon UI Kriptografi khusus Map 4 (Candi Kuno):
Membuat 6 ikon 40x40 bergaya batu emas & kristal biru di assets/ui/candi/*.png.
"""
import math
import os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
UI_OUT = os.path.join(ROOT, "assets", "ui", "candi")
os.makedirs(UI_OUT, exist_ok=True)

S = 4


def p(v):
    return int(round(v * S))


def rrect(d, box, radius, fill, line=(36, 26, 14), width=2.2):
    w = int(round(width * S)) if line is not None else 0
    d.rounded_rectangle(
        [p(box[0]), p(box[1]), p(box[2]), p(box[3])],
        radius=p(radius),
        fill=fill,
        outline=line,
        width=w,
    )


def badge_base(bg, border):
    im = Image.new("RGBA", (40 * S, 40 * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    rrect(d, (2.5, 2.5, 37.5, 37.5), 8.0, bg, border, 2.2)
    return im, d


def save_img(im, name):
    out = im.resize((40, 40), Image.LANCZOS)
    out.save(os.path.join(UI_OUT, name))
    print("generated", os.path.join(UI_OUT, name))


def gen_all():
    # 1. Prasasti Rune Tablet
    im, d = badge_base((52, 40, 22), (238, 190, 82))
    rrect(d, (10, 7, 30, 33), 4.0, (148, 134, 108), (44, 34, 20), 1.8)
    d.polygon([(p(20), p(12)), (p(25), p(18)), (p(20), p(24)), (p(15), p(18))],
              fill=(104, 222, 246), outline=(28, 64, 78))
    d.line([p(14), p(28), p(26), p(28)], fill=(244, 198, 86), width=p(2.2))
    save_img(im, "icon_rune.png")

    # 2. Totem Vigenere Pillars
    im, d = badge_base((46, 36, 22), (232, 176, 74))
    for i, h in enumerate((20, 24, 18)):
        x = 8 + i * 8.5
        rrect(d, (x, 32 - h, x + 7, 32), 1.8, (186, 166, 128), (48, 36, 20), 1.5)
        d.rectangle([p(x + 1), p(19), p(x + 6), p(24)], fill=(244, 196, 84))
    save_img(im, "icon_totem.png")

    # 3. Public Key (Open Cyan-Gold Key)
    im, d = badge_base((22, 48, 58), (112, 218, 242))
    d.ellipse([p(8), p(13), p(20), p(25)], outline=(132, 232, 252), width=p(2.8))
    d.line([p(20), p(19), p(32), p(19)], fill=(132, 232, 252), width=p(2.8))
    d.line([p(28), p(19), p(28), p(25)], fill=(132, 232, 252), width=p(2.4))
    save_img(im, "icon_pub_key.png")

    # 4. Private Key (Secret Crimson-Gold Crown Key)
    im, d = badge_base((62, 26, 28), (246, 152, 114))
    d.polygon([(p(9), p(19)), (p(14), p(12)), (p(19), p(19)), (p(14), p(26))],
              fill=(246, 184, 84), outline=(54, 24, 16))
    d.line([p(19), p(19), p(32), p(19)], fill=(246, 184, 84), width=p(3.0))
    d.line([p(26), p(19), p(26), p(25)], fill=(246, 184, 84), width=p(2.4))
    d.line([p(30.5), p(19), p(30.5), p(24)], fill=(246, 184, 84), width=p(2.4))
    save_img(im, "icon_priv_key.png")

    # 5. Hash Crystal Seal
    im, d = badge_base((34, 28, 56), (186, 148, 246))
    d.polygon([(p(20), p(7)), (p(31), p(16)), (p(27), p(31)), (p(13), p(31)), (p(9), p(16))],
              fill=(164, 122, 238), outline=(236, 214, 255))
    for off in (-3.5, 3.5):
        d.line([p(14), p(20 + off), p(26), p(20 + off)], fill=(255, 244, 196), width=p(2.0))
        d.line([p(20 + off), p(14), p(20 + off), p(26)], fill=(255, 244, 196), width=p(2.0))
    save_img(im, "icon_hash.png")

    # 6. Vault Gate Lock
    im, d = badge_base((54, 42, 24), (244, 198, 92))
    d.arc([p(13), p(8), p(27), p(22)], 180, 360, fill=(244, 198, 92), width=p(3.0))
    rrect(d, (10, 17, 30, 32), 3.0, (232, 178, 72), (48, 32, 12), 1.8)
    d.ellipse([p(18), p(21), p(22), p(25)], fill=(48, 32, 12))
    d.line([p(20), p(24), p(20), p(29)], fill=(48, 32, 12), width=p(2.2))
    save_img(im, "icon_vault.png")


if __name__ == "__main__":
    gen_all()
