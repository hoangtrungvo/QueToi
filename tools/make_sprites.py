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

DEBUG = False


def keyed2(name, useflat=False):
    """Như keyed nhưng xoá luôn bóng tím nối với nền hồng."""
    a = keyed(name)
    r, g, b = a[..., 0].astype(int), a[..., 1].astype(int), a[..., 2].astype(int)
    bgm = a[..., 3] == 0
    lum = (r + g + b) / 3.0
    mean = ndimage.uniform_filter(lum, 5)
    flat = np.sqrt(np.maximum(ndimage.uniform_filter(lum * lum, 5) - mean * mean, 0)) < 9
    purple = (g < 0.7 * np.minimum(r, b)) & (abs(r - b) < 60) & (np.minimum(r, b) > 50) & (a[..., 3] > 0) & (flat | (not useflat) | ndimage.binary_dilation(bgm, iterations=2))
    lab, n = ndimage.label(purple | bgm, structure=np.ones((3, 3)))
    touch = np.unique(lab[bgm]) if bgm.any() else []
    kill = np.isin(lab, touch) & purple
    a[kill, 3] = 0
    return a


def blobs(name, rowsizes=(4, 4, 4), merge=7, useflat=False):
    """Tách vật thể theo thứ tự đọc (hàng rồi cột), gộp mảnh gần nhau; không phụ thuộc lưới."""
    a = keyed2(name, useflat)
    solid = a[..., 3] > 127
    lab, n = ndimage.label(ndimage.binary_dilation(solid, iterations=merge), structure=np.ones((3, 3)))
    lab = np.where(solid, lab, 0)
    sizes = np.bincount(lab.ravel(), minlength=n + 1)
    objs = []
    for i in range(1, n + 1):
        if sizes[i] >= 150:
            ys, xs = np.nonzero(lab == i)
            if DEBUG:
                print(name, i, int(ys.mean()), int(xs.mean()), sizes[i])
            objs.append((ys.mean(), xs.mean(), i))
    objs.sort()
    ordered = []
    k = 0
    for per in rowsizes:
        ordered += sorted(objs[k:k + per], key=lambda o: o[1])
        k += per
    out = []
    for _, _, i in ordered:
        part = a.copy()
        part[lab != i, 3] = 0
        im = Image.fromarray(part)
        out.append(im.crop(im.getchannel("A").getbbox()))
    return out


def props2(sheet, items, colors=64, rowsizes=(4, 4, 4), merge=7, useflat=False):
    parts = blobs(sheet, rowsizes, merge, useflat)
    if len(parts) != len(items):
        print("CANH BAO", sheet, "tim thay", len(parts), "vat, mong doi", len(items))
    for part, (name, height) in zip(parts, items):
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

    props2("vn5.jpg", [("nha_bac_trang", 130), ("nha_da_ong", 125), ("nha_reu", 120), ("cong_ngo_da_ong", 100),
                       ("tuong_da_ong", 60), ("tuong_voi_reu", 70), ("cong_san_2tru", 90), ("dinh_lang", 170),
                       ("da_co_thu", 230), ("gieng_da_ong", 48), ("gian_to_hong", 90), ("vai_tuong", 40)])
    props2("vn6.jpg", [("cay_rom_tron", 90), ("xe_cai_tien", 80), ("nong_thoc", 36), ("bep_rom", 56),
                       ("rao_dam_but", 40), ("xe_dap_dung", 56), ("ban_ghe_tre", 56), ("be_nuoc_mua", 48),
                       ("cay_xoan", 160), ("choi_canh_lua", 130), ("xe_trau_lua", 90), ("bo_lua_xep", 56)])
    props2("vn7.jpg", [("nha_rong_cao", 220), ("nha_dai_ede", 140), ("cay_neu", 190), ("kho_lua_cao", 100),
                       ("che_ruou_can", 56), ("bo_cong_chieng", 70), ("ca_phe_chin", 56), ("nha_san_thai", 150),
                       ("con_nuoc", 130), ("nha_trinh_am_duong", 120), ("cong_go_mai", 90), ("ngua_tho", 70)])
    props2("vn8.jpg", [("nha_la_ba_gian", 130), ("nha_san_dat_mui", 150), ("san_nuoc_ben", 70), ("xuong_ba_la", 36),
                       ("ghe_thuong_ho", 70), ("cay_beo", 130), ("dua_nuoc_cum", 56), ("dua_nghieng", 170),
                       ("luc_binh", 36), ("gian_phoi_ca", 80), ("dam_duoc", 90), ("cau_khi_dai", 44)], 64, (3, 5, 4))
    props2("vn9.jpg", [("chua_khmer", 170), ("thap_khmer", 110), ("hang_thot_not", 190), ("nui_da", 120),
                       ("thot_not_hung_nuoc", 150), ("bep_nau_duong", 60), ("bo_vang", 46), ("biet_thu_phap", 150),
                       ("biet_thu_nho", 100), ("cong_vom_gach", 110), ("gian_hoa_giay_tim", 100), ("thong_ba_la_cao", 220)], 64, (4, 4, 4), 5, True)
    props2("vn10.jpg", [("nguoi_gia_gao", 56), ("nguoi_ganh_nuoc", 54), ("ba_tem_trau", 44), ("ong_uong_che", 64),
                        ("nguoi_dan_non", 46), ("gian_phoi_non", 50), ("nguoi_xay_lua", 50), ("nguoi_tho_xe_dap", 60),
                        ("tre_o_an_quan", 44), ("co_tuong", 54), ("nguoi_ganh_lua", 60), ("nguoi_ban_rau", 58)], 48)
    props2("vn11.jpg", [("dang_danh_du", 120), ("trong_hoi", 70), ("gian_to_he", 80), ("co_ngu_sac", 100),
                        ("cam_tu_cau", 44), ("mai_anh_dao", 130), ("cau_go_cong", 70), ("thuyen_thien_nga", 50),
                        ("xe_ngua", 76), ("rao_go_trang", 50), ("ghe_da_den", 64), ("nha_kinh_dau", 80)])
    ground3 = Image.open(SRC / "ground3.jpg").convert("RGB")
    cw, ch = ground3.width / 4, ground3.height / 2
    for n, name in enumerate(["nuoc_phu_sa", "da_ong_nen", "san_dat_nen", "bun_ruong", "co_kho", "ruong_can", "gach_xuong_ca", "dat_xam_reu"]):
        x, y = (n % 4) * cw, (n // 4) * ch
        side = min(cw, ch) * 0.82
        ox, oy = x + (cw - side) / 2, y + (ch - side) / 2
        patch = ground3.crop((round(ox), round(oy), round(ox + side), round(oy + side))).resize((96, 96), Image.BOX)
        save(patch.quantize(14, dither=Image.Dither.NONE).convert("RGB"), name)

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
