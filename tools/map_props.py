"""Susun ulang assets/maps/<map>.props.json sesuai latar tiap map pada
Tabel 2.6 dokumen (Kota Unggul, Hutan Pengetahuan, Pabrik Limbah, Candi Kuno,
Danau Citra, The Source).

Pohon, semak, bangunan, dan peralatan digambar scripts/world.gd sebagai sprite
terpisah di atas PNG peta (supaya pemain bisa lewat di belakangnya), jadi daftar
inilah yang menentukan isi visual map. PNG peta hanya berisi tanah.

Jalankan:  python3 tools/map_props.py
"""
import json
import random
import sys

sys.path.insert(0, "tools")
import maps_gen as m  # noqa: E402

T = 48  # px per tile (sama dengan meta "tile" pada *.json)

# tinggi sprite di layar (px)
H = {
    "tree_big": 150, "bush": 54, "rubble": 44, "lamp": 86,
    "bldg_house": 190, "bldg_shop": 172, "bldg_office": 200, "hall": 205,
    "machine": 92, "conveyor": 66, "pipe": 78, "tank": 112, "crates": 74,
    "crate": 48, "chimney": 150, "pillar": 118, "pillar_broken": 66,
    "house": 250, "flag": 150, "sign_toko": 150, "banner_red": 150, "banner_blue": 150, "campfire": 90, "fountain": 142, "fence_h": 90, "fence_v": 90, "relief": 88, "stone_tower": 236, "well": 120, "tent": 130, "windmill": 240, "castle_sq": 200, "castle_rnd": 200, "core": 140, "server": 92, "terminal": 78, "pylon": 128,
}


def open_cell(g, x, y):
    return 0 <= x < m.W and 0 <= y < m.H and g[y][x] not in "#TBWXLRPC"


def near_special(g, x, y, r=1):
    """Jangan menaruh properti di dekat NPC/portal supaya tetap bisa diakses."""
    for yy in range(max(0, y - r), min(m.H, y + r + 1)):
        for xx in range(max(0, x - r), min(m.W, x + r + 1)):
            if g[yy][xx] in "NO":
                return True
    return False


def rects(g, ch):
    """Cari persegi panjang terbesar dari karakter ch (dipakai untuk gedung)."""
    out = []
    seen = [[False] * m.W for _ in range(m.H)]
    for y in range(m.H):
        for x in range(m.W):
            if g[y][x] != ch or seen[y][x]:
                continue
            w = 0
            while x + w < m.W and g[y][x + w] == ch and not seen[y][x + w]:
                w += 1
            h = 1
            while y + h < m.H and all(g[y + h][x + i] == ch and not seen[y + h][x + i] for i in range(w)):
                h += 1
            for j in range(h):
                for i in range(w):
                    seen[y + j][x + i] = True
            out.append((x, y, w, h))
    return out


def put(items, name, x, y, h=None, rnd=None, flip=None):
    jx = (rnd.random() - .5) * 10 if rnd else 0
    it = {"t": name.split("_")[0], "n": name,
          "x": round(x * T + T * .5 + jx, 1),
          "y": round((y + 1) * T, 1),
          "h": float(h if h is not None else H.get(name, 100))}
    if flip or (flip is None and rnd and rnd.random() < 0.35):
        it["f"] = True
    items.append(it)


def build(name, g):
    rnd = random.Random(abs(hash(name)) % 9999)
    items = []

    # ---- pohon & semak: hanya di tepi agar tidak menutup seluruh map
    for y in range(m.H):
        for x in range(m.W):
            ch = g[y][x]
            # Canopy latar sudah membentuk dinding hutan di tepi selatan kota.
            # Hindari sprite pohon tinggi di tiga baris ini agar tidak menutupi
            # fasad rumah yang berada tepat di atas batas peta.
            if name == "kota" and y >= m.H - 3:
                continue
            if near_special(g, x, y):
                continue
            if ch == "T":
                edge = any(open_cell(g, x + dx, y + dy)
                           for dx, dy in ((0, 1), (1, 0), (-1, 0), (0, -1)))
                if not edge:
                    continue
                keep_tree_rate = (0.42 if name == "hutan" else
                                  (0.24 if name == "danau" else (1.0 if name == "kota" else 0.85)))
                keep_tree = rnd.random() < keep_tree_rate
                if keep_tree:
                    hh = (140 + rnd.random() * 55) if name == "hutan" else (128 + rnd.random() * 48)
                    put(items, "tree_big", x, y, hh, rnd)
            elif ch == "f":
                if rnd.random() < 0.7:
                    put(items, "bush", x, y, 46 + rnd.random() * 16, rnd)
            elif ch == "R":
                put(items, "rubble", x, y, 36 + rnd.random() * 14, rnd)

    # ---- gedung & perlengkapan sesuai latar tiap map
    if name == "kota":
        # tiap kavling dapat bangunan berbeda supaya tidak terasa copy-paste
        kavling = {(5, 4): ("house", 252), (18, 4): ("house", 244),
                   (34, 4): ("castle_sq", 286), (46, 5): ("windmill", 272),
                   (5, 26): ("castle_rnd", 250), (34, 26): ("house", 248),
                   (57, 4): ("castle_sq", 264), (57, 26): ("castle_rnd", 250),
                   (5, 33): ("house", 246), (18, 33): ("house", 242),
                   (34, 33): ("castle_sq", 250), (46, 33): ("house", 244)}
        for (x, y, w, h) in rects(g, "B"):
            k, hh = kavling.get((x, y), ("house", 240))
            put(items, k, x + w // 2 - 0.5, y + h - 1, hh, rnd)
        # Air mancur berada di pulau batu tengah kolam plaza.
        items.append({"t": "fountain", "n": "fountain",
                      "x": 30 * T, "y": 18 * T + T * 0.5,
                      "h": float(H["fountain"])})
        # lampu di tepi plaza
        for (x, y) in [(21, 11), (38, 11), (21, 26), (38, 26), (24, 18), (35, 20)]:
            if open_cell(g, x, y):
                put(items, "lamp", x, y, 86, rnd)
        # plang toko di sebelah pedagang
        for (x, y, k) in [(13, 17, "sign_toko"), (16, 19, "crate"), (12, 20, "crates")]:
            # Plang toko selalu ditaruh depan kios; jangan ditolak karena tile dekoratif.
            if k == "sign_toko" or open_cell(g, x, y):
                put(items, k, x, y, H.get(k, 120), rnd, flip=False)
        # pasar: tenda + peti + gerobak di kiri (dekat pedagang) dan kanan
        for (x, y, k) in [(15, 12, "tent"), (18, 12, "crates"), (20, 12, "crate"),
                          (12, 13, "crate"), (22, 13, "crates"),
                          (46, 12, "tent"), (49, 12, "crates"), (52, 12, "crate"),
                          (44, 27, "crate"), (45, 27, "crates"),
                          (23, 22, "well"), (36, 12, "campfire")]:
            if open_cell(g, x, y):
                put(items, k, x, y, H.get(k, 120), rnd)
        # bendera & umbul-umbul di depan balai kota dan pasar
        for (x, y, k) in [(34, 11, "flag"), (42, 11, "banner_red"),
                          (15, 11, "banner_blue"), (53, 11, "flag"),
                          (5, 25, "banner_red"), (42, 25, "banner_blue")]:
            if open_cell(g, x, y):
                put(items, k, x, y, H.get(k, 150), rnd)
        # Aset pasar dan lingkungan baru disebar di kawasan timur dan selatan.
        town_decor = [
            ("stall_wood", [0, 0, 32, 32], 78, 59, 13),
            ("stall_cloth", [32, 0, 32, 32], 78, 64, 13),
            ("barrel", [64, 0, 32, 32], 64, 58, 16),
            ("supply_sacks", [96, 0, 32, 32], 62, 63, 16),
            ("crate_stack", [64, 32, 32, 32], 66, 65, 16),
            ("market_sign", [160, 32, 32, 32], 74, 58, 11),
            ("garden_tree", [64, 96, 32, 32], 76, 59, 36),
            ("flower_pot", [0, 32, 32, 32], 62, 63, 36),
            ("flower_box", [32, 32, 32, 32], 64, 66, 36),
            ("banner_town", [64, 128, 32, 32], 92, 66, 11),
            ("town_lamp", [0, 128, 32, 32], 80, 57, 22),
            ("flower_patch", [160, 128, 32, 32], 56, 60, 39),
        ]
        for label, region, height, x, y in town_decor:
            items.append({"t": "atlas", "n": label,
                          "sheet": "town_spritesheet.png", "region": region,
                          "x": x * T + T * .5, "y": (y + 1) * T,
                          "h": float(height)})

    elif name == "hutan":
        # Area sekitar titik interaksi dijaga lapang agar NPC dan quest
        # tersebar serta mudah ditemukan pemain.
        reserved = [(18, 6), (14, 13), (42, 22), (12, 7), (36, 9),
                    (34, 21), (28, 27), (46, 14), (18, 18), (22, 2)]
        items = [it for it in items if not any(
            abs(it["x"] / T - (x + .5)) < 2.2 and abs(it["y"] / T - (y + 1)) < 2.2
            for x, y in reserved)]
        for (x, y, w, h) in rects(g, "R"):
            put(items, "rubble", x, y, 50, rnd)
        # batang pohon tumbang: pakai pillar_broken sebagai kayu rebah
        for (x, y) in [(20, 6), (30, 16), (12, 17)]:
            if open_cell(g, x, y) and not any(abs(x - sx) <= 2 and abs(y - sy) <= 2 for sx, sy in reserved):
                put(items, "pillar_broken", x, y, 60, rnd)
        # Variasi flora dan perlengkapan hutan dari spritesheet 16 px.
        atlas_props = [
            ("semak", (0, 0, 16, 16), 48), ("semak_beri", (32, 0, 16, 16), 48),
            ("pakis", (64, 0, 16, 16), 48), ("bunga", (128, 0, 16, 16), 48),
            ("batu", (64, 16, 16, 16), 42), ("batu_besar", (96, 16, 32, 16), 42),
            ("rumput", (128, 16, 16, 16), 44), ("papan_petunjuk", (160, 16, 32, 16), 48),
            ("pagar", (32, 32, 32, 16), 48), ("bangku", (128, 32, 32, 16), 48),
            ("buku", (160, 32, 32, 16), 48), ("peti", (0, 48, 32, 16), 48),
            ("api_unggun", (32, 48, 32, 16), 48),
        ]
        decor_spots = [(5, 7), (9, 15), (25, 5), (31, 7), (48, 8),
                       (6, 21), (25, 23), (33, 14), (48, 25), (16, 25),
                       (39, 5), (8, 25), (34, 26)]
        for idx, ((label, region, height), (x, y)) in enumerate(zip(atlas_props, decor_spots)):
            if open_cell(g, x, y) and not any(abs(x - sx) <= 2 and abs(y - sy) <= 2 for sx, sy in reserved):
                items.append({"t": "atlas", "n": label, "region": list(region),
                              "x": x * T + T * .5, "y": (y + 1) * T,
                              "h": float(height)})

    elif name == "pabrik":
        pool = ["machine", "conveyor", "pipe", "tank", "crates", "crate", "chimney"]
        for y in range(m.H):
            for x in range(m.W):
                if g[y][x] != "M" or near_special(g, x, y):
                    continue
                if rnd.random() < 0.11:
                    k = rnd.choice(pool)
                    put(items, k, x, y, H[k], rnd)
        for (x, y, w, h) in rects(g, "P"):
            put(items, "pylon", x, y, 128, rnd)

    elif name == "candi":
        # Empat menara penjaga mengembalikan siluet kompleks candi. Letaknya
        # hanya di sudut pelataran agar tidak menumpuk dengan benda quest.
        reserved = [(35, 5), (4, 13), (34, 20), (4, 8), (35, 8),
                    (4, 19), (35, 14), (27, 20), (16, 20), (12, 20),
                    (19, 19), (19, 2)]
        items = [it for it in items if not any(
            abs(it["x"] / T - (x + .5)) < 2.5 and abs(it["y"] / T - (y + 1)) < 2.5
            for x, y in reserved)]
        for x, y in [(8, 6), (28, 6), (8, 15), (28, 15)]:
            put(items, "stone_tower", x, y, 212, rnd, flip=False)
        decor = [
            ("altar_rune", [0, 0, 32, 32], 96, 8, 3),
            ("altar_rune", [0, 0, 32, 32], 96, 31, 3),
            ("glyph", [0, 64, 32, 32], 96, 10, 10),
            ("glyph", [0, 64, 32, 32], 96, 29, 10),
            ("plant", [0, 96, 32, 32], 96, 7, 5),
            ("plant", [0, 96, 32, 32], 96, 32, 5),
            ("ruin", [0, 32, 32, 32], 96, 6, 16),
            ("ruin", [0, 32, 32, 32], 96, 33, 16),
            ("shrub", [32, 64, 32, 32], 96, 8, 18),
            ("shrub", [32, 64, 32, 32], 96, 31, 18),
        ]
        for label, region, height, x, y in decor:
            if open_cell(g, x, y) and not any(abs(x - sx) <= 2 and abs(y - sy) <= 2 for sx, sy in reserved):
                items.append({"t": "atlas", "n": label,
                              "sheet": "temple_spritesheet_32.png", "region": region,
                              "x": x * T + T * .5, "y": (y + 1) * T,
                              "h": float(height)})
        # Kelopak danau teratai ditempatkan di atas kolam, bukan di jalur jalan.
        for x, y in [(18, 9), (21, 11)]:
            if g[y][x] == "W":
                items.append({"t": "atlas", "n": "water_lily",
                              "sheet": "temple_spritesheet_32.png", "region": [64, 64, 32, 32],
                              "x": x * T + T * .5, "y": (y + 1) * T, "h": 96.0})

    elif name == "danau":
        # Danau memakai perangkat pemantau, rumpun rawa, batu tepi air, dan
        # pelampung dari sheet tematik; singkirkan puing dan lampu generik.
        items = [it for it in items if it["n"] == "tree_big"]
        decor = [
            ("reeds", [0, 0, 32, 32], 52, 24, 4),
            ("reeds", [0, 0, 32, 32], 58, 24, 7),
            ("reeds", [0, 0, 32, 32], 54, 24, 13),
            ("reeds", [0, 0, 32, 32], 56, 24, 18),
            ("lake_bush", [32, 0, 32, 32], 58, 25, 5),
            ("lake_bush", [32, 0, 32, 32], 58, 25, 15),
            ("shore_rock", [64, 0, 32, 32], 42, 22, 6),
            ("shore_rock", [96, 0, 32, 32], 42, 23, 17),
            ("water_buoy", [128, 0, 32, 32], 78, 18, 6),
            ("sensor_station", [64, 32, 32, 32], 78, 28, 13),
            ("solar_panel", [0, 32, 32, 32], 76, 35, 7),
            ("signal_post", [160, 0, 32, 32], 84, 31, 16),
        ]
        for label, region, height, x, y in decor:
            items.append({"t": "atlas", "n": label,
                          "sheet": "lake_spritesheet.png", "region": region,
                          "x": x * T + T * .5, "y": (y + 1) * T,
                          "h": float(height)})

    elif name == "source":
        for y in range(m.H):
            for x in range(m.W):
                if near_special(g, x, y):
                    continue
                if g[y][x] == "C":
                    put(items, "core" if rnd.random() < 0.5 else "pylon", x, y, 130, rnd)
                elif g[y][x] == "S" and rnd.random() < 0.10:
                    put(items, rnd.choice(["pylon", "terminal"]), x, y, 110, rnd)
                elif g[y][x] == "P":
                    put(items, "pylon", x, y, 128, rnd)
                elif g[y][x] == "#" and rnd.random() < 0.30:
                    put(items, "server" if rnd.random() < 0.5 else "terminal", x, y, 88, rnd)

    # area gerbang jangan ditutup properti (pohon/semak/batu)
    gates = [(x, y) for y in range(m.H) for x in range(m.W) if g[y][x] == "O"]
    if gates:
        gx0 = min(x for x, y in gates) - 2
        gx1 = max(x for x, y in gates) + 2
        gy0 = min(y for x, y in gates) - 2
        gy1 = max(y for x, y in gates) + 1
        items = [it for it in items
                 if not (gx0 * T <= it["x"] <= (gx1 + 1) * T
                         and gy0 * T <= it["y"] <= (gy1 + 1) * T)
                 or it["n"] in ("lamp",)]

    items.sort(key=lambda it: it["y"])
    return items


def main():
    for name, fn in m.MAPS:
        m.W, m.H = m.MAP_SIZE.get(name, (40, 22))
        g = fn()
        items = build(name, g)
        with open("assets/maps/%s.props.json" % name, "w") as f:
            json.dump(items, f)
        kinds = {}
        for it in items:
            kinds[it["n"]] = kinds.get(it["n"], 0) + 1
        print(name, len(items), kinds)


if __name__ == "__main__":
    main()
