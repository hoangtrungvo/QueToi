"""Cắt các tấm ảnh trong art_src thành sprite trong assets. Chạy: python tools/make_sprites.py"""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parent.parent
SRC, OUT = ROOT / "art_src", ROOT / "assets"


def keyed(name):
    """Bỏ nền hồng cánh sen và viền hồng sót lại."""
    a = np.array(Image.open(SRC / name).convert("RGBA")).astype(int)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    bg = (r > 170) & (b > 170) & (g < 110)
    fringe = (r - g > 70) & (b - g > 70) & (r > 110) & (b > 110) & (abs(r - b) < 70)
    for _ in range(3):
        near = bg.copy()
        for axis in (0, 1):
            for step in (1, -1):
                near |= np.roll(bg, step, axis)
        bg |= near & fringe
    a[bg, 3] = 0
    return a.astype(np.uint8)


def grid(name, cols, rows):
    """Gán từng mảng liền vào ô chứa tâm của nó, để món lấn mép ô không bị cắt cụt."""
    a = keyed(name)
    labels, count = ndimage.label(a[..., 3] > 127, structure=np.ones((3, 3)))
    centers = ndimage.center_of_mass(a[..., 3] > 127, labels, range(1, count + 1))
    sizes = np.bincount(labels.ravel())
    h, w = labels.shape
    cells = {}
    for n, (y, x) in enumerate(centers, 1):
        if sizes[n] >= 30:
            cells.setdefault((int(y * rows / h), int(x * cols / w)), []).append(n)
    out = []
    for r in range(rows):
        for c in range(cols):
            mask = np.isin(labels, cells.get((r, c), []))
            part = a.copy()
            part[~mask, 3] = 0
            im = Image.fromarray(part)
            out.append(im.crop(im.getchannel("A").getbbox()) if mask.any() else None)
    return out


def shrink(im, factor, colors=32):
    size = (max(1, round(im.width * factor)), max(1, round(im.height * factor)))
    small = im.convert("RGBa").resize(size, Image.BOX).convert("RGBA")
    alpha = small.getchannel("A").point(lambda v: 255 if v > 127 else 0)
    rgb = small.convert("RGB").quantize(colors, dither=Image.Dither.NONE).convert("RGB")
    rgb.putalpha(alpha)
    return rgb


def save(im, name):
    im.save(OUT / f"{name}.png")


def props(sheet, cols, rows, items, colors=32):
    for part, (name, height) in zip(grid(sheet, cols, rows), items):
        if name:
            save(shrink(part, height / part.height, colors), name)


def face(t, name):
    side = min(t.width, round(t.height * 0.55))
    head = t.crop(((t.width - side) // 2, 0, (t.width - side) // 2 + side, side))
    save(shrink(head, 56 / side, 48), f"face_{name}")


def main():
    OUT.mkdir(exist_ok=True)

    for suffix, portrait in [("", "thanh"), ("_nu", "thuong")]:
        hero = grid(f"hero{suffix}.jpg", 3, 3)
        for r, facing in enumerate(["down", "up", "side"]):
            cells = hero[r * 3:r * 3 + 3]
            width = max(c.width for c in cells)
            height = max(c.height for c in cells)
            for c, t in enumerate(cells):
                canvas = Image.new("RGBA", (width, height))
                canvas.paste(t, ((width - t.width) // 2, height - t.height))
                save(shrink(canvas, 50 / cells[0].height), f"hero{suffix}_{facing}_{c}")
        face(hero[0], portrait)

    for sheet, people in [
        ("npc1.jpg", [("ba", 46), ("khiem", 52), ("hen", 50), ("tu", 52), ("dau", 38), ("do", 52), ("tinh", 50), ("sau", 52)]),
        ("npc2.jpg", [("lanh", 50), ("tuan", 52), ("luc", 52), ("sen", 52), ("bong", 50), ("cha", 54), ("matroi", 20), ("cho", 28)]),
    ]:
        for part, (name, height) in zip(grid(sheet, 4, 2), people):
            save(shrink(part, height / part.height, 48), name)
            if name not in ("bong", "matroi", "cho"):
                face(part, name)

    # khung bước chân của dân làng: cùng tỉ lệ với khung đứng
    for sheet, people in [("npc1", [("ba", 46), ("khiem", 52), ("hen", 50), ("tu", 52), ("dau", 38), ("do", 52), ("tinh", 50), ("sau", 52)]),
                          ("npc2", [("lanh", 50), ("tuan", 52), ("luc", 52), ("sen", 52), (None, 0), ("cha", 54), (None, 0), (None, 0)])]:
        for part, (name, height) in zip(grid(f"{sheet}_walk.jpg", 4, 2), people):
            if name:
                save(shrink(part, height / part.height, 48), f"{name}_walk")

    more = ["lua", "ot", "catim", "trung", "caro", "catre", "cachep", "cuoc", "liem", "binh", "hat", "phao"]
    for part, name in zip(grid("items2.jpg", 4, 3), more):
        save(shrink(part, 20 / max(part.size), 24), f"item_{name}")
    crops = grid("crops2.jpg", 3, 3)
    for r, crop in enumerate(["lua", "ot", "catim"]):
        for s, width in enumerate([14, 22, 28]):
            part = crops[r * 3 + s]
            save(shrink(part, min(width / part.width, 30 / part.height), 24), f"crop_{crop}_{s}")

    room = Image.open(SRC / "interior.jpg").convert("RGB")
    room = room.resize((640, round(room.height * 640 / room.width)), Image.BOX)
    top = max(0, (room.height - 360) // 2)
    save(room.crop((0, top, 640, top + 360)).quantize(96, dither=Image.Dither.NONE).convert("RGB"), "interior")

    props("houses.jpg", 2, 2, [("house_nha", 172), ("house_tranh", 138), ("house_nho", 130), ("quan", 108)], 96)
    props("landmarks.jpg", 2, 2, [("dinh", 210), ("cong", 150), ("mieu", 118), ("da", 210)], 96)
    props("nature.jpg", 4, 3, [("tre", 108), ("cau", 118), ("chuoi", 72), ("xoai", 98),
                               ("rom", 66), ("gieng", 44), ("chum", 32), ("bia", 52),
                               ("den", 62), ("mo", 56), ("rao", 26), ("banthoi", 34)])
    props("farm.jpg", 4, 3, [("trau", 44), ("vit", 22), ("ga", 20), ("meo", 24),
                             ("thuyen", 34), ("beo", 18), ("sen_la", 30), ("nom", 32),
                             ("co", 14), ("hoa", 17), ("da_cuoi", 20), ("bui", 30)])
    props("vn1.jpg", 4, 3, [("cong_gach", 150), ("nha_ngoi", 130), ("da_co", 220), ("thotnot", 150),
                            ("nha_san", 130), ("nha_trinh", 120), ("nha_nuoc", 130), ("dua", 130),
                            ("thong", 150), ("hoagiay", 56), ("rom_to", 70), ("nha_rong", 150)], 96)
    props("vn2.jpg", 4, 3, [("guong", 120), ("xuong", 40), ("cau_khi", 40), ("cot_co", 90),
                            ("gian", 80), ("met", 36), ("da_xep", 36), ("ghe_cho", 56),
                            ("ben_go", 40), ("cot_rong", 100), ("ban_tho", 90), ("bo_lua", 40)], 96)
    props("vn3.jpg", 4, 3, [("be_trau_sao", 54), ("be_dat_trau", 50), ("bu_nhin", 56), ("co_trang", 40),
                            ("phuong", 120), ("gao", 110), ("lau", 40), ("cuc_dai", 26),
                            ("cosmos", 28), ("sen_hoa", 32), ("dieu", 40), ("be_cau", 36)], 64)
    props("vn4.jpg", 4, 3, [("kid1", 34), ("kid2", 34), ("kid3", 30), ("kid4", 34),
                            ("kid5", 36), ("kid6", 34), ("kid_dieu", 38), ("kid_bi", 26),
                            ("kid_nhay", 32), ("kid_sao", 28), ("kid_vit", 34), ("kid_chay", 32)], 64)
    items = ["rau", "cai", "bi", "ca", "cagiong", "beo", "thu", "xu", "can", "giapha", "anh", "alert"]
    for part, name in zip(grid("items.jpg", 4, 3), items):
        save(shrink(part, 20 / max(part.size), 24), f"item_{name}")

    crops = grid("crops.jpg", 3, 3)
    for r, crop in enumerate(["rau", "cai", "bi"]):
        for s, width in enumerate([14, 22, 30]):
            part = crops[r * 3 + s]
            save(shrink(part, min(width / part.width, 30 / part.height), 24), f"crop_{crop}_{s}")

    ground = Image.open(SRC / "ground.jpg").convert("RGB")
    cw, ch = ground.width / 4, ground.height / 2
    for n, (name, size) in enumerate([("grass", 96), ("path", 96), ("brick", 96), ("water", 96),
                                      ("plank", 96), ("soil_dry", 32), ("soil_wet", 32), ("rice", 96)]):
        x, y = (n % 4) * cw, (n // 4) * ch
        side = min(cw, ch) * 0.82
        ox, oy = x + (cw - side) / 2, y + (ch - side) / 2
        patch = ground.crop((round(ox), round(oy), round(ox + side), round(oy + side))).resize((size, size), Image.BOX)
        save(patch.quantize(14, dither=Image.Dither.NONE).convert("RGB"), name)

    ground2 = Image.open(SRC / "ground2.jpg").convert("RGB")
    cw, ch = ground2.width / 4, ground2.height / 2
    for n, name in enumerate(["lua_chin", "lua_xanh", "duong_rom", "ho", "dat_do", "da_phien", "cat", "da_xanh"]):
        x, y = (n % 4) * cw, (n // 4) * ch
        side = min(cw, ch) * 0.82
        ox, oy = x + (cw - side) / 2, y + (ch - side) / 2
        patch = ground2.crop((round(ox), round(oy), round(ox + side), round(oy + side))).resize((96, 96), Image.BOX)
        save(patch.quantize(14, dither=Image.Dither.NONE).convert("RGB"), name)

    # đất chưa cuốc: đất khô pha cỏ
    hard = Image.blend(Image.open(OUT / "soil_dry.png").convert("RGB"), Image.open(OUT / "grass.png").convert("RGB").crop((0, 0, 32, 32)), 0.55)
    save(hard.quantize(14, dither=Image.Dither.NONE).convert("RGB"), "soil_hard")
    # biểu tượng "tay không" trên thanh đồ
    shovel = grid("shovel.jpg", 1, 1)[0]
    save(shrink(shovel, 20 / max(shovel.size), 24), "item_xeng")
    hand = grid("hand.jpg", 1, 1)[0]
    save(shrink(hand, 20 / max(hand.size), 24), "item_tay")

    save(Image.open(SRC / "frame.jpg").convert("RGB").resize((64, 64), Image.BOX).quantize(16, dither=Image.Dither.NONE).convert("RGB"), "frame")

    for name in ["return", "return_nu", "night", "flood", "flood_nu", "lanterns"]:
        im = Image.open(SRC / f"scene_{name}.jpg").convert("RGB")
        im = im.resize((round(im.width * 360 / im.height), 360), Image.BOX)
        left = (im.width - 640) // 2
        save(im.crop((left, 0, left + 640, 360)).quantize(96, dither=Image.Dither.NONE).convert("RGB"), f"scene_{name}")


if __name__ == "__main__":
    main()
