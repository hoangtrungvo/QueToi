extends "res://scripts/world.gd"
## Một ngôi làng xa, dựng từ dữ liệu "layout" trong villages.gd (xem docs/GHI_CHU_MAP.md).
## Nền vẽ một lần; đường cong, ao hồ hữu cơ, ruộng thửa, ruộng bậc thang đường đồng mức,
## xóm nhà có sân/rào, luỹ tre, hàng cây. Dùng chung cách đi lại, dân làng với Trúc Vọng.

const Villages := preload("res://scripts/villages.gd")
const ANIMALS := {"trau": "Vỗ lưng trâu", "cho": "Xoa đầu chó", "ga": "Xua đàn gà", "vit": "Ngắm vịt", "meo": "Vuốt mèo", "bo_vang": "Vỗ lưng bò"}

const KIDS := ["kid1", "kid2", "kid3", "kid4", "kid5", "kid6", "kid_dieu", "kid_bi", "kid_nhay", "kid_sao", "kid_vit", "kid_chay"]
const KID_NAMES := ["Bé Na", "Cu Tí", "Út Bông", "Bé Mơ", "Thằng Cò", "Bé Sen", "Cu Đen", "Bé Hương", "Út Mầm", "Cu Tèo", "Bé Ngọc", "Cu Sún"]
const KID_LINES := ["Chị ơi, chơi đuổi bắt với tụi em đi!", "Hôm qua em bắt được con ve to bằng ngón tay cái!", "Mẹ dặn đừng ra gần bờ nước. Mà em vẫn ra.",
	"Anh chị ở xa tới hả? Có kẹo không?", "Trưa nào tụi em cũng ra gốc cây nghe ông kể chuyện cổ.", "Ổi nhà bà Sáu chín rồi, tụi em canh mãi mà chưa dám hái."]
const SPECIAL := {
	"kid_dieu": ["Diều em bay cao nhất làng! Gió to thế này lên tận mây!", "Anh giữ dây giúp em chút, em lau mồ hôi."],
	"kid_bi": ["Anh chơi bắn bi không? Em thắng cả xóm rồi.", "Bi này em đổi bằng hai quả ổi."],
	"kid_sao": ["Em đang tập bài trống cơm. Hay không anh?", "Ông em bảo tiếng sáo gọi được trâu về."],
	"kid_vit": ["Vịt chạy tán loạn! Giúp em lùa với!"],
	"kid_chay": ["Đuổi bắt! Không bắt được tụi em đâu!"],
	"kid_nhay": ["Em nhảy cao nhất xóm đó, xem này!"]}

## Chân vật (ô rộng, ô sâu) chắn mặt đất. Tên không có ở đây: tính theo bề rộng ảnh.
const FOOT := {"nha_bac_trang": [4, 2], "nha_da_ong": [4, 2], "nha_reu": [4, 2], "nha_san_thai": [4, 2], "nha_trinh_am_duong": [4, 2], "nha_dai_ede": [5, 2], "nha_rong_cao": [3, 2], "nha_la_ba_gian": [4, 2], "nha_san_dat_mui": [6, 2], "biet_thu_phap": [4, 2], "biet_thu_nho": [3, 2], "chua_khmer": [5, 2], "dinh_lang": [5, 2], "da_co_thu": [3, 2], "con_nuoc": [3, 2], "kho_lua_cao": [2, 1], "choi_canh_lua": [1, 1], "hang_thot_not": [4, 1], "nui_da": [0, 0], "cong_vom_gach": [3, 1], "gian_hoa_giay_tim": [3, 1], "tuong_da_ong": [2, 1], "tuong_voi_reu": [2, 1], "cay_rom_tron": [2, 1], "xe_cai_tien": [2, 1], "xe_trau_lua": [2, 1], "dang_danh_du": [3, 1], "co_ngu_sac": [3, 1], "ghe_thuong_ho": [0, 0], "xuong_ba_la": [0, 0], "san_nuoc_ben": [2, 1], "bo_cong_chieng": [2, 1], "ngua_tho": [2, 1], "xe_ngua": [3, 1], "cau_go_cong": [3, 1], "gian_phoi_ca": [2, 1], "dam_duoc": [2, 1], "co_tuong": [2, 1], "ong_uong_che": [2, 1], "tre_o_an_quan": [2, 1], "gian_phoi_non": [2, 1], "nguoi_ban_rau": [2, 1], "nguoi_tho_xe_dap": [2, 1], "gian_to_he": [2, 1], "rao_go_trang": [2, 1], "ghe_da_den": [2, 1], "nha_kinh_dau": [2, 1], "xe_dap_dung": [1, 1], "ban_ghe_tre": [1, 1], "nha_ngoi": [5, 2], "nha_nuoc": [5, 2], "nha_san": [5, 2], "nha_trinh": [5, 2], "nha_rong": [4, 2], "house_nha": [7, 3],
	"house_nho": [5, 2], "house_tranh": [6, 2], "quan": [5, 2], "dinh": [8, 3], "da_co": [3, 2], "mieu": [3, 2], "tre": [2, 1],
	"gieng": [2, 1], "rom_to": [2, 1], "da_xep": [3, 1], "gian": [3, 1], "ban_tho": [2, 1], "guong": [4, 2], "ben_go": [2, 1],
	"cau_khi": [2, 1], "thuyen": [3, 1], "xuong": [2, 1], "mo": [2, 1], "phuong": [2, 1], "gao": [2, 1], "rao": [1, 1], "ghe_cho": [2, 1]}
## Nền biến thể tạo từ nền sẵn có: [nền gốc, màu pha, mức pha]
const VARIANTS := {
	"dat_nau": ["path", Color("6b4a2c"), 0.28], "gach_cu": ["brick", Color("a89078"), 0.5], "san_gach": ["brick", Color("b8a089"), 0.42], "gach_xuong": ["gach_xuong_ca", Color("b49a84"), 0.4],
	"dat_xam": ["path", Color("847a6c"), 0.5], "co_dam": ["grass", Color("38622c"), 0.38], "dat_do_dam": ["dat_do", Color("5a2410"), 0.3], "dat_mat": ["path", Color("8a5a38"), 0.3],
	"da_xam": ["da_phien", Color("7a7a78"), 0.3], "ho_xanh": ["ho", Color("2a7a6a"), 0.25], "co_nui": ["grass", Color("46702e"), 0.3],
	"san_dat": ["path", Color("9a7a52"), 0.25], "dat_ruong": ["soil_dry", Color("5a3a22"), 0.2], "rom_rac": ["duong_rom", Color("a88848"), 0.25], "phu_sa_dam": ["nuoc_phu_sa", Color("56623e"), 0.55], "dat_do_nhat": ["dat_do", Color("b88a60"), 0.4]}

const ROOF_TINT := [Color(1, 1, 1), Color(1, 0.94, 0.88), Color(0.94, 0.97, 1.0), Color(1, 1, 0.92), Color(0.93, 0.96, 0.9), Color(1, 0.9, 0.9)]
var vid := ""
var issues: Array = []
var houses: Array = []
var keep: Array = []
var _t := 0.0
var _night := false
var _flutter: Array = []
var _birds: Array = []
var _bird_wait := 5.0
var _kites: Array = []
var _egrets: Array = []
var _bird_tex: Array = []
var _water := {}
var _bridge := {}
var _paths := {}
var _cell := {}
var _plot := {}
var _band := {}
var _noise := FastNoiseLite.new()
var _gr := RandomNumberGenerator.new()
var _patches := {}
var _masks := {}
var _cur := ""
var _field_n := 0
var _lamp_n := 0
var _mount_n := 0
var stats := {}


func _init(id := "ngocmia") -> void:
	vid = id
	def = Villages.DEFS[id]
	W = def.size.x
	H = def.size.y
	tint = def.tint
	_noise.seed = def.seed * 13
	_noise.frequency = 0.08
	_gr.seed = def.seed * 7 + 1
	for op in def.layout:
		if op[0] in ["ground", "road", "water", "bridge", "field", "terrace"]:
			_ground_op(op)


# ───────── Hình khối: ô thuộc một hình ─────────

func _blob_cells(cx: float, cy: float, rx: float, ry: float, seed: int, rough: float, out: Dictionary) -> void:
	for y in range(floori(cy - ry * 1.6), ceili(cy + ry * 1.6) + 1):
		for x in range(floori(cx - rx * 1.6), ceili(cx + rx * 1.6) + 1):
			var dx := (x + 0.5 - cx) / rx
			var dy := (y + 0.5 - cy) / ry
			var n := _noise.get_noise_2d(x * 1.7 + seed * 41.0, y * 1.7 - seed * 17.0)
			if dx * dx + dy * dy < 1.0 + n * rough:
				out[Vector2i(x, y)] = true


## Đường cong mượt qua các điểm (Catmull-Rom), trả về dãy điểm cách nhau chừng 0.4 ô.
func _v(p: Variant) -> Vector2:
	return p if p is Vector2 else Vector2(p[0], p[1])


func _spline(raw: Array) -> Array:
	var pts: Array = raw.map(_v)
	var out: Array = []
	var n := pts.size()
	for i in n - 1:
		var p0: Vector2 = pts[maxi(i - 1, 0)]
		var p1: Vector2 = pts[i]
		var p2: Vector2 = pts[i + 1]
		var p3: Vector2 = pts[mini(i + 2, n - 1)]
		var steps := maxi(2, int(p1.distance_to(p2) / 0.4))
		for s in steps:
			var t := float(s) / steps
			var t2 := t * t
			var t3 := t2 * t
			out.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
	out.append(pts[n - 1])
	return out


func _shape(s: Array) -> Array:
	var cells := {}
	match s[0]:
		"r":
			for y in range(s[2], s[2] + s[4]):
				for x in range(s[1], s[1] + s[3]):
					cells[Vector2i(x, y)] = true
		"b":
			_blob_cells(s[1], s[2], s[3], s[4], s[5] if s.size() > 5 else 1, s[6] if s.size() > 6 else 0.45, cells)
		"p":
			var poly := PackedVector2Array()
			var lo := Vector2(9999, 9999)
			var hi := Vector2(-9999, -9999)
			for p0 in s[1]:
				var p := _v(p0)
				poly.append(p)
				lo = lo.min(p)
				hi = hi.max(p)
			for y in range(floori(lo.y), ceili(hi.y) + 1):
				for x in range(floori(lo.x), ceili(hi.x) + 1):
					if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), poly):
						cells[Vector2i(x, y)] = true
		"l":
			var w: float = s[2]
			var prev := Vector2i(-999, -999)
			for q in _spline(s[1]):
				if w <= 1.5:
					var c := Vector2i(floori(q.x), floori(q.y))
					if prev.x > -999 and c.x != prev.x and c.y != prev.y:
						cells[Vector2i(c.x, prev.y)] = true
					cells[c] = true
					prev = c
				else:
					var r := w * 0.5
					for y in range(floori(q.y - r), floori(q.y + r) + 1):
						for x in range(floori(q.x - r), floori(q.x + r) + 1):
							if Vector2(x + 0.5, y + 0.5).distance_to(q) <= r:
								cells[Vector2i(x, y)] = true
	var out: Array = []
	for c in cells:
		if c.x >= 0 and c.y >= 0 and c.x < W and c.y < H:
			out.append(c)
	return out


func _setc(c: Vector2i, tile: String) -> void:
	_cell[c] = tile
	_plot.erase(c)
	_band.erase(c)


func _ground_op(op: Array) -> void:
	match op[0]:
		"ground":
			for c in _shape(op[1]):
				if not _water.has(c) or _bridge.has(c):
					_setc(c, op[2])
		"road":
			var tile: String = op[2] if op.size() > 2 else def.path_tile
			for c in _shape(op[1]):
				if _water.has(c) and not _bridge.has(c):
					continue
				_setc(c, tile)
				_paths[c] = true
		"water":
			for c in _shape(op[1]):
				_water[c] = true
				_paths.erase(c)
				_plot.erase(c)
				_band.erase(c)
		"bridge":
			for c in _shape(op[1]):
				_bridge[c] = true
				_paths[c] = true
		"field":
			_field(op)
		"terrace":
			_terrace(op)


## Ruộng chia thửa: mỗi thửa là một vùng Voronoi méo, mỗi thửa một màu lúa, có bờ giữa các thửa.
func _field(op: Array) -> void:
	var cells := _shape(op[1])
	var palette: Array = op[2]
	var size: float = op[3]
	var aspect: float = op[4] if op.size() > 4 else 1.5
	var lo := Vector2i(9999, 9999)
	var hi := Vector2i(-9999, -9999)
	for c in cells:
		lo = lo.min(c)
		hi = hi.max(c)
	var seeds: Array = []
	var gx := int((hi.x - lo.x) / (size * aspect)) + 3
	var gy := int((hi.y - lo.y) / size) + 3
	for j in gy:
		for i in gx:
			seeds.append(Vector2(lo.x + (i - 0.5 + _gr.randf_range(0.1, 0.9)) * size * aspect, lo.y + (j - 0.5 + _gr.randf_range(0.1, 0.9)) * size))
	_field_n += 1000
	for c in cells:
		if _water.has(c) or _paths.has(c):
			continue
		var best := 0
		var bd := INF
		var q := Vector2(c.x + 0.5, c.y + 0.5)
		var gi := int((q.x - lo.x) / (size * aspect) + 0.5)
		var gj := int((q.y - lo.y) / size + 0.5)
		for j in range(maxi(gj - 1, 0), mini(gj + 2, gy)):
			for i in range(maxi(gi - 1, 0), mini(gi + 2, gx)):
				var k := j * gx + i
				var sk: Vector2 = seeds[k]
				var d: float = (q.x - sk.x) / aspect
				d = d * d + (q.y - sk.y) * (q.y - sk.y)
				if d < bd:
					bd = d
					best = k
		_cell[c] = palette[(best * 7 + (best / 3)) % palette.size()]
		_plot[c] = _field_n + best
		_band.erase(c)


## Ruộng bậc thang: dải ruộng theo đường đồng mức quanh một đỉnh, tường đất giữa các bậc.
func _terrace(op: Array) -> void:
	var o: Dictionary = op[2]
	var peak := _v(o.peak)
	var step: float = o.get("step", 2.4)
	var sx: float = o.get("sx", 1.0)
	var sy: float = o.get("sy", 1.0)
	var nz: float = o.get("noise", 2.0)
	var tiles: Array = o.tiles
	for c in _shape(op[1]):
		if _water.has(c) or _paths.has(c):
			continue
		var h := Vector2((c.x + 0.5 - peak.x) / sx, (c.y + 0.5 - peak.y) / sy).length() + nz * _noise.get_noise_2d(c.x * 0.9 + 50.0, c.y * 0.9)
		var b := floori(h / step)
		_cell[c] = tiles[(b + b / 3) % tiles.size()]
		_band[c] = b
		_plot.erase(c)


# ───────── Nền ─────────

func river_x(_y: int) -> int:
	return -99


func is_bridge(x: int, y: int) -> bool:
	return _bridge.has(Vector2i(x, y))


func is_dock(_x: int, _y: int) -> bool:
	return false


func is_water(x: int, y: int) -> bool:
	return _water.has(Vector2i(x, y)) and not is_bridge(x, y)


func _is_path(x: int, y: int) -> bool:
	return _paths.has(Vector2i(x, y))


func _is_brick(_x: int, _y: int) -> bool:
	return false


func _is_rice(x: int, y: int) -> bool:
	return _plot.has(Vector2i(x, y)) or _band.has(Vector2i(x, y))


func _tile_at(c: Vector2i) -> String:
	if _bridge.has(c):
		return "plank"
	if _water.has(c):
		return def.water_tile
	return _cell.get(c, def.base)


func _kind(x: int, y: int) -> String:
	var c := Vector2i(x, y)
	if _bridge.has(c):
		return "plank"
	if _water.has(c):
		return "water"
	if _plot.has(c) or _band.has(c):
		return "rice"
	if _paths.has(c):
		return "path"
	var t: String = _cell.get(c, def.base)
	return "brick" if t in ["san_gach", "gach_cu", "brick", "plank", "gach_xuong"] else "grass"


func _hash(x: int, y: int) -> int:
	return ((x * 73856093) ^ (y * 19349663)) & 0xffff


func _rank(t: String) -> int:
	if t == def.base:
		return 0
	if t in ["grass", "co_kho", "co_dam", "co_nui"]:
		return 0 if def.base == "grass" else 1
	if t in ["lua_chin", "lua_xanh", "duong_rom", "rom_rac", "dat_ruong"]:
		return 1
	if t in ["brick", "san_gach", "gach_cu", "plank", "gach_xuong"]:
		return 4
	return 3


func _tint_img(img: Image, c: Color, amt: float) -> void:
	var over := Image.create_empty(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
	over.fill(Color(c.r, c.g, c.b, amt))
	img.blend_rect(over, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ZERO)


func _patch(t: String, shade: int) -> Image:
	var key := "%s|%d" % [t, shade]
	if not _patches.has(key):
		var img: Image
		if VARIANTS.has(t):
			var v: Array = VARIANTS[t]
			img = Art.get_img(v[0])
			if v[0] == "grass":
				_tint_img(img, Color("a3ad6c"), 0.38)
			_tint_img(img, v[1], v[2])
		else:
			img = Art.get_img(t)
			if t == "grass":
				_tint_img(img, Color("a3ad6c"), 0.38)
		if shade != 1:
			_tint_img(img, Color.BLACK if shade == 0 else Color("fff0b0"), 0.07)
		_patches[key] = img
	return _patches[key]


func _mask(side: int, tx: int, ty: int) -> Image:
	var key := "m%d%d%d" % [side, tx, ty]
	if not _masks.has(key):
		var m := Image.create_empty(P, P, false, Image.FORMAT_RGBA8)
		var depth := 8
		for d in depth:
			for t in P:
				var px := Vector2i(t, d) if side == 0 else (Vector2i(t, P - 1 - d) if side == 1 else (Vector2i(d, t) if side == 2 else Vector2i(P - 1 - d, t)))
				var h := ((px.x + tx * 31) * 83492791 ^ (px.y + ty * 57 + side * 13) * 19349663) & 0xff
				if h < 255.0 * (1.0 - d / float(depth)) * 0.85:
					m.set_pixelv(px, Color.WHITE)
		_masks[key] = m
	return _masks[key]


func _paint_ground() -> ImageTexture:
	var img := Image.create_empty(W * P, H * P, false, Image.FORMAT_RGBA8)
	var tiles := {}
	for y in H:
		for x in W:
			var c := Vector2i(x, y)
			var t := _tile_at(c)
			tiles[c] = t
			var n := _noise.get_noise_2d(x * 0.9, y * 0.9 + 200.0) + 0.12 * (_hash(x, y) % 3 - 1)
			var shade := 0 if n < -0.22 else (2 if n > 0.28 else 1)
			img.blit_rect(_patch(t, shade), Rect2i(Vector2i(x % 3, y % 3) * P, Vector2i(P, P)), Vector2i(x, y) * P)
			if _water.has(c) and not _bridge.has(c):
				solid[c] = true
	var sides := [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]
	# mép nền sờn vào nhau: nền "đậm" hơn lấn sang nền nhạt hơn thành viền lốm đốm
	for y in H:
		for x in W:
			var c := Vector2i(x, y)
			if _water.has(c) and not _bridge.has(c):
				continue
			var ta: String = tiles[c]
			var ra := _rank(ta)
			for s in 4:
				var n: Vector2i = c + sides[s]
				if not tiles.has(n) or (_water.has(n) and not _bridge.has(n)):
					continue
				var tb: String = tiles[n]
				if tb != ta and _rank(tb) > ra:
					var src := _patch(tb, 1).get_region(Rect2i(Vector2i(x % 3, y % 3) * P, Vector2i(P, P)))
					img.blit_rect_mask(src, _mask(s, x % 3, y % 3), Rect2i(0, 0, P, P), Vector2i(x, y) * P)
	var rim := Color(def.get("rim", "8a6a45"))
	var lip := rim.lightened(0.25)
	for y in H:
		for x in W:
			var c := Vector2i(x, y)
			if _water.has(c) and not _bridge.has(c):
				for s in 4:
					var n: Vector2i = c + sides[s]
					if not _water.has(n) or _bridge.has(n):
						var r := Rect2i(x * P, y * P, P, P)
						if s >= 2:
							r = Rect2i(r.position + Vector2i(0 if s == 2 else P - 5, 0), Vector2i(5, P))
						else:
							r = Rect2i(r.position + Vector2i(0, 0 if s == 0 else P - 5), Vector2i(P, 5))
						img.fill_rect(r, rim)
			elif _plot.has(c):
				var pid: int = _plot[c]
				for s in 4:
					var n: Vector2i = c + sides[s]
					if _plot.get(n, -1) != pid and not (_water.has(n) and not _bridge.has(n)):
						_bank(img, x, y, s, Color("7a6a3c"), Color("b0a05a"), 5)
			elif _band.has(c):
				var b: int = _band[c]
				for s in 4:
					var n: Vector2i = c + sides[s]
					if _band.has(n) and _band[n] != b:
						# tường đất thấy rõ ở mặt quay xuống, chỉ một đường mảnh ở các mặt kia
						var lower: bool = _band[n] > b
						if s == 1 and lower:
							_bank(img, x, y, s, def.get("wall", Color("7a6040")), Color("b8a070"), 9)
						elif lower:
							_bank(img, x, y, s, Color("8a7048"), Color("b8a070"), 3)
	return ImageTexture.create_from_image(img)


func _bank(img: Image, x: int, y: int, side: int, dark: Color, light: Color, thick: int) -> void:
	var r := Rect2i(x * P, y * P, P, P)
	if side >= 2:
		r = Rect2i(r.position + Vector2i(0 if side == 2 else P - thick, 0), Vector2i(thick, P))
	else:
		r = Rect2i(r.position + Vector2i(0, 0 if side == 0 else P - thick), Vector2i(P, thick))
	img.fill_rect(r, dark)
	var l := r
	if side >= 2:
		l.size.x = maxi(1, thick / 3)
	else:
		l.size.y = maxi(1, thick / 3)
	img.fill_rect(l, light)


# ───────── Vật thể ─────────

func block(x: int, y: int, w := 1, h := 1) -> void:
	for a in range(x, x + w):
		for b in range(y, y + h):
			var c := Vector2i(a, b)
			if _paths.has(c) and _cur != "":
				issues.append("%s chắn đường tại %s" % [_cur, c])
			elif _water.has(c) and not _bridge.has(c) and _cur != "":
				issues.append("%s đè nước tại %s" % [_cur, c])
			solid[c] = true


func _prop(name: String, x: float, y: float, w := 1, h := 1) -> Sprite2D:
	_cur = name
	var s := super._prop(name, x, y, w, h)
	_cur = ""
	return s


func _foot(name: String, k := 1) -> Vector2i:
	var f: Array = FOOT.get(name, [])
	if f.is_empty():
		var tex := Art.get_tex(name)
		f = [maxi(1, int(round(tex.get_width() / 32.0 * 0.7))), 1]
	return Vector2i(f[0] * k, f[1] * k)


## Khung chắn của vật có chân tại (x, y): [trái, trên].
func _rect_of(x: float, y: float, w: int, h: int) -> Rect2i:
	return Rect2i(int(round(x - w / 2.0)), int(ceil(y)) - h, w, h)


func _free(r: Rect2i, field_ok := false, pad := 0, use_keep := true) -> bool:
	for a in range(r.position.x, r.end.x):
		for b in range(r.position.y, r.end.y):
			var c := Vector2i(a, b)
			if a < 2 or b < 2 or a >= W - 2 or b >= H - 2 or solid.has(c) or _paths.has(c) or _water.has(c) or _bridge.has(c):
				return false
			if not field_ok and (_plot.has(c) or _band.has(c)):
				return false
	if not use_keep:
		return true
	var g := r.grow(1)
	for k in keep:
		if g.has_point(Vector2i(k)):
			return false
	return true


func _deploy(name: String, x: float, y: float, w: int, h: int, o: Dictionary) -> Sprite2D:
	var s := _prop(name, x, y, w, h)
	if o.has("mod"):
		s.modulate = o.mod
	if o.get("flip", false):
		s.flip_h = true
	if o.has("scale"):
		s.scale = Vector2.ONE * Art.SCALE * float(o.scale)
	return s


## Đặt một vật nếu chỗ trống. Trả về true khi đặt được.
func _try_prop(name: String, x: float, y: float, o := {}) -> bool:
	var k: int = o.get("k", 1)
	var f := _foot(name, k) if not o.has("fw") else Vector2i(o.fw, o.fh)
	var r := _rect_of(x, y, f.x, f.y)
	if not _free(r, o.get("field_ok", false), o.get("pad", 0)):
		return false
	_deploy(name, x, y, f.x, f.y, o)
	return true


## ["prop", tên, x, y, rộng chắn, cao chắn, {tuỳ chọn}]: đặt cố định, báo lỗi nếu chồng lên đường/nước/vật khác.
func _op_prop(op: Array) -> void:
	var o: Dictionary = op[6] if op.size() > 6 else {}
	var name: String = op[1]
	var w: int = op[4]
	var h: int = op[5]
	if w < 0:
		var f := _foot(name, o.get("k", 1))
		w = f.x
		h = f.y
	if w > 0 and not _free(_rect_of(op[2], op[3], w, h), true, 0, false):
		issues.append("%s đặt chồng tại (%s, %s)" % [name, op[2], op[3]])
	_deploy(name, op[2], op[3], w, h, o)


## Chữ thập hàng rào: một đoạn rào/tường tại ô (x, y) rộng n ô.
func _fence_piece(wall: String, x: int, y: int, n: int, vertical: bool, mod: Color) -> void:
	for a in range(x, x + (1 if vertical else n)):
		for b in range(y, y + (n if vertical else 1)):
			var c := Vector2i(a, b)
			if solid.has(c) or _paths.has(c) or _water.has(c) or a < 2 or b < 2 or a >= W - 2 or b >= H - 2:
				return
	var s := _prop(def.get("side_wall", "rao_dam_but") if vertical else wall, x + (0.5 if vertical else n / 2.0), y + 1.0, 0, 0)
	var wdt: float = Art.get_tex(wall).get_width() * Art.SCALE / T
	if vertical:
		block(x, y, 1, n)
		s.flip_h = (y + x) % 2 == 0
		mod = Color.WHITE
	else:
		block(x, y, n, 1)
		s.scale.x = Art.SCALE * n / wdt
	s.modulate = mod


## Nhà có sân, rào, vườn: ["house", sprite, x, y, {front, m, yd, gate, walls, wall, yard, extras, nx, mod, flip, k}]
func carve_ok_cell(_c: Vector2i) -> bool:
	return false


func _house(name: String, x: float, y: float, o: Dictionary) -> bool:
	var k: int = o.get("k", 1)
	var f := _foot(name, k)
	var r := _rect_of(x, y, f.x, f.y)
	var m: int = o.get("m", 1)
	var mb: int = o.get("mb", 2)
	var yd: int = o.get("yd", 3)
	var comp := Rect2i(r.position.x - m, r.position.y - mb, f.x + 2 * m, f.y + mb + yd)
	var carve: bool = o.get("carve", def.get("carve", false))
	if not _free(r, carve):
		stats["foot"] = stats.get("foot", 0) + 1
		return false
	# lòng sân (trừ viền rào) phải trống hẳn
	for a in range(comp.position.x + 1, comp.end.x - 1):
		for b in range(comp.position.y, comp.end.y - 1):
			var c := Vector2i(a, b)
			if r.has_point(c):
				continue
			if solid.has(c) or _paths.has(c) or _water.has(c) or _bridge.has(c) or (_plot.has(c) and not carve) or a < 2 or b < 2 or a >= W - 2 or b >= H - 2:
				stats["in:" + str(c)] = 1
				return false
	var gt: String = o.get("gate", "s")
	var gx := int(round(x))
	var gcells: Array = []
	match gt:
		"b":
			gcells = [Vector2i(gx - 1, comp.end.y - 1), Vector2i(gx, comp.end.y - 1), Vector2i(gx - 1, comp.end.y), Vector2i(gx, comp.end.y)]
		"t":
			gcells = [Vector2i(gx - 1, comp.position.y), Vector2i(gx, comp.position.y), Vector2i(gx - 1, comp.position.y - 1), Vector2i(gx, comp.position.y - 1)]
		"l":
			gcells = [Vector2i(comp.position.x, comp.end.y - 3), Vector2i(comp.position.x, comp.end.y - 2), Vector2i(comp.position.x - 1, comp.end.y - 3), Vector2i(comp.position.x - 1, comp.end.y - 2)]
		"r":
			gcells = [Vector2i(comp.end.x - 1, comp.end.y - 3), Vector2i(comp.end.x - 1, comp.end.y - 2), Vector2i(comp.end.x, comp.end.y - 3), Vector2i(comp.end.x, comp.end.y - 2)]
	for gc in gcells:
		if solid.has(gc) and not carve_ok_cell(gc):
			stats["gate"] = stats.get("gate", 0) + 1
			return false
	if carve:
		for a in range(comp.position.x - 1, comp.end.x + 1):
			for b in range(comp.position.y - 1, comp.end.y + 1):
				var cc := Vector2i(a, b)
				if not _paths.has(cc) and not _water.has(cc):
					_setc(cc, def.get("pad_tile", "grass"))
	_deploy(name, x, y, f.x, f.y, o)
	var door := Vector2i(int(round(x)), r.end.y)
	for dd in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(-1, 1)]:
		if not solid.has(door + dd):
			door += dd
			break
	houses.append({"name": name, "door": door, "rect": r, "comp": comp})
	keep.append(Vector2(door) + Vector2(0.5, 0.5))
	keep.append(Vector2(door.x, comp.end.y - 2) + Vector2(0.5, 0.5))
	keep.append(Vector2(comp.position.x + 1, comp.end.y - 2) + Vector2(0.5, 0.5))
	keep.append(Vector2(comp.end.x - 2, comp.end.y - 2) + Vector2(0.5, 0.5))
	var yard: String = o.get("yard", def.get("yard", "san_gach"))
	if yard != "":
		for a in range(comp.position.x + 1, comp.end.x - 1):
			for b in range(r.end.y, comp.end.y - 1):
				var c := Vector2i(a, b)
				if not _paths.has(c) and not solid.has(c):
					_setc(c, yard)
	var wall: String = o.get("wall", def.get("wall_sprite", "rao"))
	var gate: String = o.get("gate", "s")
	match gate:
		"b":
			keep.append(Vector2(door.x, comp.end.y - 1) + Vector2(0.5, 0.5))
		"t":
			keep.append(Vector2(door.x, comp.position.y) + Vector2(0.5, 0.5))
		"l":
			keep.append(Vector2(comp.position.x, comp.end.y - 3) + Vector2(0.5, 0.5))
			keep.append(Vector2(comp.position.x - 1, comp.end.y - 3) + Vector2(0.5, 0.5))
		"r":
			keep.append(Vector2(comp.end.x - 1, comp.end.y - 3) + Vector2(0.5, 0.5))
			keep.append(Vector2(comp.end.x, comp.end.y - 3) + Vector2(0.5, 0.5))
	var walls: String = o.get("walls", "lrb")
	if wall != "":
		var mod: Color = o.get("wall_mod", def.get("wall_mod", Color.WHITE))
		for side in walls + gate:
			_wall_side(comp, side, side == gate[0], door, wall, mod)
	# vật trong sân: chum, cây, rơm...
	var pool: Array = o.get("extras", def.get("extras", []))
	for n in o.get("nx", 3):
		if pool.is_empty():
			break
		var nm: String = pool[rng.randi() % pool.size()]
		for attempt in 10:
			var cx := rng.randi_range(comp.position.x + 1, comp.end.x - 2)
			var cy := rng.randi_range(comp.position.y + 1, comp.end.y - 2)
			if cy >= r.end.y - 1:
				continue
			if cx == comp.position.x + 1 or cx == comp.end.x - 2:
				continue
			if _try_prop(nm, cx + 0.5, cy + 1.0, {"fw": 1, "fh": 1, "flip": rng.randf() < 0.5}):
				break
	return true


func _wall_side(comp: Rect2i, side: String, is_gate: bool, door: Vector2i, wall: String, mod: Color) -> void:
	var cells: Array = []
	match side:
		"l":
			for b in range(comp.position.y, comp.end.y):
				cells.append(Vector2i(comp.position.x, b))
		"r":
			for b in range(comp.position.y, comp.end.y):
				cells.append(Vector2i(comp.end.x - 1, b))
		"t":
			for a in range(comp.position.x, comp.end.x):
				cells.append(Vector2i(a, comp.position.y))
		"b":
			for a in range(comp.position.x, comp.end.x):
				cells.append(Vector2i(a, comp.end.y - 1))
	var vertical := side in ["l", "r"]
	var mid := door.x if side in ["t", "b"] else comp.end.y - 2
	var i := 0
	while i < cells.size():
		var c: Vector2i = cells[i]
		var pos := c.x if not vertical else c.y
		if is_gate and (pos == mid - 1 or pos == mid):
			i += 1
			continue
		var run := 1
		if not vertical and i + 1 < cells.size():
			var nx: Vector2i = cells[i + 1]
			var np := nx.x
			if not (is_gate and (np == mid - 1 or np == mid)):
				run = 2
		_fence_piece(wall, c.x, c.y, run, vertical, mod)
		i += run


## Dọc một đường: nhà hai bên có sân. ["street", [điểm], [tên nhà], {gap, side: "a"|"b"|"ab", ...tuỳ chọn nhà}]
## Đường ngang: "a" = nhà phía bắc, mặt quay ra đường; "b" = nhà phía nam, cổng mở lên đường.
## Đường dọc: "a" = nhà phía đông, "b" = nhà phía tây.
func _edge(c: Vector2i, dir: Vector2i) -> Vector2i:
	var p := c
	for i in 8:
		if not _paths.has(p) and not _water.has(p):
			break
		p += dir
	return p


func _street(op: Array) -> void:
	var pts: Array = op[1]
	var names: Array = op[2]
	var o: Dictionary = op[3] if op.size() > 3 else {}
	var gap: float = o.get("gap", 10.0)
	var sides: String = o.get("side", "ab")
	var path := _spline(pts)
	var acc := gap * 0.5
	var last: Vector2 = path[0]
	var count := 0
	for i in range(1, path.size()):
		var q: Vector2 = path[i]
		acc -= q.distance_to(last)
		var tg := (q - last).normalized()
		last = q
		if acc > 0.0:
			continue
		acc = gap + rng.randf_range(-1.0, 1.5)
		var horizontal := absf(tg.x) >= absf(tg.y)
		var qc := Vector2i(floori(q.x), floori(q.y))
		for sd in sides:
			var name: String = names[rng.randi() % names.size()]
			count += 1
			var f := _foot(name, o.get("k", 1))
			var m: int = o.get("m", 1)
			var mb: int = o.get("mb", 2)
			var yd: int = o.get("yd", 3)
			var ho := o.duplicate()
			ho["flip"] = rng.randf() < 0.5
			var px: float
			var py: float
			if horizontal:
				px = q.x + rng.randf_range(-1.0, 1.0)
				if sd == "a":
					py = float(_edge(qc, Vector2i(0, -1)).y + 1 - yd)
					ho["gate"] = "b"
				else:
					ho["m"] = 2
					m = 2
					py = float(_edge(qc, Vector2i(0, 1)).y + mb + f.y)
					ho["gate"] = "t"
			else:
				py = q.y + rng.randf_range(-1.0, 1.0)
				if sd == "a":
					px = float(_edge(qc, Vector2i(1, 0)).x + m) + f.x / 2.0
					ho["gate"] = "l"
				else:
					px = float(_edge(qc, Vector2i(-1, 0)).x + 1 - m) - f.x / 2.0
					ho["gate"] = "r"
			if not ho.has("mod"):
				ho["mod"] = ROOF_TINT[rng.randi() % ROOF_TINT.size()]
			for off in [0.0, 2.0, -2.0, 3.5, -3.5, 1.0, -1.0]:
				var ok: bool
				if horizontal:
					ok = _house(name, px + off, py, ho)
				else:
					ok = _house(name, px, py + off, ho)
				if ok:
					break


## Xóm rải: ["hamlet", [x,y,w,h], [tên nhà], số nhà, {tuỳ chọn nhà}] — mỗi nhà tự nối lối ra đường gần nhất.
func _lane_ok(cells: Array) -> bool:
	var hit := false
	for c in cells:
		var cc: Vector2i = c
		if cc.x < 2 or cc.y < 2 or cc.x >= W - 2 or cc.y >= H - 2:
			return false
		if _paths.has(cc):
			hit = true
			continue
		if solid.has(cc) or _water.has(cc) or _bridge.has(cc):
			return false
	return hit


func _lane_cells(c0: Vector2i, dir: Vector2i, perp: Vector2i, width: int) -> Array:
	var out: Array = []
	var p := c0
	for i in 18:
		for w in width:
			out.append(p + perp * w)
		if _paths.has(p):
			return out
		p += dir
	return []


func _op_hamlet(op: Array) -> void:
	var rc: Array = op[1]
	var names: Array = op[2]
	var n: int = op[3]
	var o: Dictionary = op[4] if op.size() > 4 else {}
	var done := 0
	for attempt in n * 25:
		if done >= n:
			break
		var name: String = names[rng.randi() % names.size()]
		var f := _foot(name, o.get("k", 1))
		var x := rng.randf_range(rc[0], rc[0] + rc[2])
		var y := rng.randf_range(rc[1], rc[1] + rc[3])
		var r := _rect_of(x, y, f.x, f.y)
		var mb: int = o.get("mb", 2)
		var yd: int = o.get("yd", 3)
		var comp := Rect2i(r.position.x - 1, r.position.y - mb, f.x + 2, f.y + mb + yd)
		var dx := int(round(x))
		var best: Array = []
		var bg := ""
		var cand := {
			"b": _lane_cells(Vector2i(dx - 1, comp.end.y - 1), Vector2i(0, 1), Vector2i(1, 0), 2),
			"l": _lane_cells(Vector2i(comp.position.x, comp.end.y - 3), Vector2i(-1, 0), Vector2i(0, 1), 2),
			"r": _lane_cells(Vector2i(comp.end.x - 1, comp.end.y - 3), Vector2i(1, 0), Vector2i(0, 1), 2)}
		for g in cand:
			var cells: Array = cand[g]
			if cells.is_empty() or not _lane_ok(cells):
				continue
			if best.is_empty() or cells.size() < best.size():
				best = cells
				bg = g
		if best.is_empty():
			continue
		var ho := o.duplicate()
		ho["gate"] = bg
		ho["flip"] = rng.randf() < 0.5
		if not ho.has("mod"):
			ho["mod"] = ROOF_TINT[rng.randi() % ROOF_TINT.size()]
		if _house(name, x, y, ho):
			for c in best:
				var cc: Vector2i = c
				if not solid.has(cc) and not _water.has(cc):
					_setc(cc, def.path_tile)
					_paths[cc] = true
			done += 1


func _op_hedge(op: Array) -> void:
	var o: Dictionary = op[2] if op.size() > 2 else {}
	var path := _spline(op[1])
	var names: Array = o.get("names", [def.get("hedge", "tre")])
	var sp: float = o.get("sp", 1.9)
	var rows: int = o.get("rows", 1)
	var gaps: Array = o.get("gaps", [])
	var acc := 0.0
	var last: Vector2 = path[0]
	for i in range(1, path.size()):
		var q: Vector2 = path[i]
		acc += q.distance_to(last)
		var tg := (q - last).normalized()
		last = q
		if acc < sp:
			continue
		acc = 0.0
		for row in rows:
			var p := q + Vector2(-tg.y, tg.x) * (row * 1.2 - (rows - 1) * 0.6) + Vector2(rng.randf_range(-0.3, 0.3), rng.randf_range(-0.2, 0.2))
			var skip := false
			for g in gaps:
				if p.distance_to(Vector2(g[0], g[1])) < g[2]:
					skip = true
			if not skip:
				var nm: String = names[rng.randi() % names.size()]
				_try_prop(nm, p.x, p.y + 1.0, {"field_ok": true, "flip": rng.randf() < 0.5})


func _op_row(op: Array) -> void:
	var o: Dictionary = op[4] if op.size() > 4 else {}
	var path := _spline(op[2])
	var names: Variant = op[1]
	var sp: float = op[3]
	var acc := sp * 0.5
	var last: Vector2 = path[0]
	for i in range(1, path.size()):
		var q: Vector2 = path[i]
		acc -= q.distance_to(last)
		last = q
		if acc > 0.0:
			continue
		acc = sp + rng.randf_range(-0.4, 0.4) * o.get("jit", 1.0)
		var nm: String = names if names is String else names[rng.randi() % names.size()]
		var oo := {"field_ok": o.get("field_ok", true), "flip": rng.randf() < 0.5}
		if o.has("mod"):
			oo["mod"] = o.mod
		if o.has("k"):
			oo["k"] = o.k
		_try_prop(nm, q.x + o.get("dx", 0.0), q.y + o.get("dy", 0.0) + 1.0, oo)


func _op_grove(op: Array) -> void:
	var o: Dictionary = op[4] if op.size() > 4 else {}
	var names: Variant = op[1]
	var cells := _shape(op[2])
	if cells.is_empty():
		return
	var want: int = op[3]
	var placed := 0
	var tries := 0
	while placed < want and tries < want * 14:
		tries += 1
		var c: Vector2i = cells[rng.randi() % cells.size()]
		var nm: String = names if names is String else names[rng.randi() % names.size()]
		var oo := {"field_ok": o.get("field_ok", false), "flip": rng.randf() < 0.5, "pad": o.get("pad", 0)}
		if o.has("mod"):
			oo["mod"] = o.mod
		if o.has("k"):
			oo["k"] = o.k
		if _try_prop(nm, c.x + rng.randf_range(0.3, 0.7), c.y + 1.0, oo):
			placed += 1


## Vật trang trí không chắn (hoa, cỏ, đá, rơm vãi): ["scatter", [tên], hình, số lượng]
func _op_scatter(op: Array) -> void:
	var o: Dictionary = op[4] if op.size() > 4 else {}
	var cells := _shape(op[2])
	if cells.is_empty():
		return
	var names: Array = op[1]
	for n in op[3]:
		var c: Vector2i = cells[rng.randi() % cells.size()]
		if solid.has(c) or (_water.has(c) and not o.get("water", false)) or (_paths.has(c) and not o.get("road", false)) or c.x < 2 or c.y < 2 or c.x >= W - 2 or c.y >= H - 2:
			continue
		var s := put(Art.get_tex(names[rng.randi() % names.size()]), Vector2(c.x * T + rng.randi_range(2, 14), c.y * T + rng.randi_range(9, 15)))
		if o.get("sway", true):
			s.material = sway


func _op_lamps(op: Array) -> void:
	var path := _spline(op[1])
	var sp: float = op[2]
	var acc := sp * 0.5
	var last: Vector2 = path[0]
	var side := 1.0
	for i in range(1, path.size()):
		var q: Vector2 = path[i]
		acc -= q.distance_to(last)
		var tg := (q - last).normalized()
		last = q
		if acc > 0.0 or _lamp_n >= 12:
			continue
		acc = sp
		side = -side
		var p := q + Vector2(-tg.y, tg.x) * side * 1.7
		if _free(_rect_of(p.x, p.y + 1.0, 1, 1), true):
			_prop("den", p.x, p.y + 1.0, 1, 1)
			lamp_points.append(Vector2(p.x, p.y + 1.0) * T + Vector2(0, -8))
			_lamp_n += 1


## Cổng làng: hai trụ chắn, lối giữa rộng 2 ô.
func _op_gate(op: Array) -> void:
	var o: Dictionary = op[4] if op.size() > 4 else {}
	var x: int = int(op[2])
	var y: int = int(ceil(op[3]))
	var s := put(Art.get_tex(op[1]), Vector2(op[2], op[3]) * T)
	if o.has("mod"):
		s.modulate = o.mod
	var span: int = o.get("span", 1)
	var pw: int = o.get("pw", 2)
	block(x - span - pw, y - 2, pw, 2)
	block(x + span, y - 2, pw, 2)


## Luỹ tre bao quanh hình chữ nhật bo góc: ["ring", x0, y0, x1, y1, {hedge opts}]
func _op_ring(op: Array) -> void:
	var x0: float = op[1]
	var y0: float = op[2]
	var x1: float = op[3]
	var y1: float = op[4]
	var c := 4.0
	var pts: Array = []
	var x := x0 + c
	while x <= x1 - c:
		pts.append(Vector2(x, y0))
		x += 12.0
	pts.append(Vector2(x1 - 1.0, y0 + 1.5))
	var y := y0 + c
	while y <= y1 - c:
		pts.append(Vector2(x1, y))
		y += 12.0
	pts.append(Vector2(x1 - 1.0, y1 - 1.5))
	x = x1 - c
	while x >= x0 + c:
		pts.append(Vector2(x, y1))
		x -= 12.0
	pts.append(Vector2(x0 + 1.0, y1 - 1.5))
	y = y1 - c
	while y >= y0 + c:
		pts.append(Vector2(x0, y))
		y -= 12.0
	pts.append(Vector2(x0 + 1.0, y0 + 1.5))
	pts.append(Vector2(x0 + c, y0))
	_op_hedge(["hedge", pts, op[5] if op.size() > 5 else {}])


func _op_wall(op: Array) -> void:
	var o: Dictionary = op[3] if op.size() > 3 else {}
	var name: String = op[2]
	var path := _spline(op[1])
	var step: float = o.get("step", 2.0)
	var mod: Color = o.get("mod", Color.WHITE)
	var acc := 0.0
	var last: Vector2 = path[0]
	var gaps: Array = o.get("gaps", [])
	for i in range(1, path.size()):
		var q: Vector2 = path[i]
		acc += q.distance_to(last)
		last = q
		if acc < step:
			continue
		acc = 0.0
		var skip := false
		for g in gaps:
			if q.distance_to(Vector2(g[0], g[1])) < g[2]:
				skip = true
		if not skip:
			_fence_piece(name, int(q.x), int(q.y), int(step), false, mod)


# ───────── Núi ─────────

## Dãy núi vẽ bằng code: wt×ht ô, chân nằm tại (x, y). kind: "da" (núi đá vôi/đá), "rung" (đồi rừng), "xa" (xa, nhạt).
func _op_mount(op: Array) -> void:
	var o: Dictionary = op[6] if op.size() > 6 else {}
	var wt: int = op[3]
	var ht: int = op[4]
	var kind: String = op[5]
	var tex := _mount_tex(wt, ht, kind, def.seed * 31 + _mount_n)
	_mount_n += 1
	var s := put(tex, Vector2(op[1], op[2]) * T)
	s.z_index = -1 if o.get("back", false) else 0
	var l := int(op[1] - wt / 2.0)
	var yb := int(op[2])
	if o.get("fill", true):
		block(l, 2, wt, yb - 2)
	else:
		block(l, yb - 2, wt, 2)


func _mount_tex(wt: int, ht: int, kind: String, seed: int) -> ImageTexture:
	var iw := wt * 32
	var ih := ht * 32
	var img := Image.create_empty(iw, ih, false, Image.FORMAT_RGBA8)
	var n := FastNoiseLite.new()
	n.seed = seed
	n.frequency = 0.0022 if kind != "da" else 0.0042
	n.fractal_octaves = 3
	var tex_n := FastNoiseLite.new()
	tex_n.seed = seed + 5
	tex_n.frequency = 0.05
	var pal: Array = {"da": [Color("6e7a78"), Color("8a968e"), Color("58645e"), Color("a4b0aa")],
		"rung": [Color("4f7a46"), Color("68924f"), Color("3a5f38"), Color("86ad62")],
		"xa": [Color("8ea8b4"), Color("a9c0c8"), Color("7e98a6"), Color("c9dadf")],
		"nui": [Color("58704a"), Color("748c58"), Color("40583a"), Color("93a86c")]}[kind]
	var forest := Color("557a46") if kind == "da" else Color("3f6a3a")
	var haze := Color("b4c88e") if kind in ["xa", "rung", "nui"] else Color("a8b894")
	var hs: Array = []
	for x in iw:
		var u := float(x) / iw
		var env := pow(sin(clampf(u, 0.0, 1.0) * PI), 0.5)
		var v := 0.5 + 0.5 * n.get_noise_1d(x)
		if kind == "da":
			v = pow(v, 0.85)
		hs.append(clampi(int(ih * (0.22 + 0.74 * v) * env), 2, ih))
	for x in iw:
		var hgt: int = hs[x]
		var slope: float = float(hgt - int(hs[maxi(x - 14, 0)])) / 10.0
		var lightness := clampf(slope, -1.0, 1.0)
		var top := ih - hgt
		for b in 8:
			var y0 := top + int(hgt * b / 8.0)
			var y1 := top + int(hgt * (b + 1) / 8.0)
			var c: Color = pal[1].lerp(pal[3] if lightness > 0.0 else pal[2], absf(lightness) * 0.55)
			c = c.lerp(pal[3], (1.0 - b / 7.0) * 0.18)
			var tv := tex_n.get_noise_2d(x, (y0 + y1) * 0.5) * 0.1
			c = c.lightened(tv) if tv > 0.0 else c.darkened(-tv)
			if kind in ["da", "rung", "nui"] and b >= 3:
				c = c.lerp(forest, clampf((b - 2) * 0.17, 0.0, 0.8))
			c = c.lerp(haze, clampf((b - 4) * 0.12, 0.0, 0.45) if kind != "xa" else clampf((b - 1) * 0.1, 0.0, 0.6))
			img.fill_rect(Rect2i(x, y0, 1, y1 - y0 + 1), c)
		img.fill_rect(Rect2i(x, top, 1, 1), pal[0].darkened(0.2))
	return ImageTexture.create_from_image(img)


# ───────── Dựng ─────────

func _op_house_op(op: Array) -> void:
	var o: Dictionary = op[4] if op.size() > 4 else {}
	if not _house(op[1], op[2], op[3], o):
		issues.append("nhà %s không đặt được tại (%s, %s)" % [op[1], op[2], op[3]])


func _build() -> void:
	rng.seed = def.seed
	keep = [Vector2(def.start), Vector2(def.gate.at)]
	for pe in def.people:
		keep.append(pe.at)
	for j in def.jobs:
		keep.append(j.at)
	for l in def.looks:
		keep.append(Vector2(l[0], l[1]))
	var m: Dictionary = def.market
	keep.append(m.at + Vector2(0, 1.0))
	# chợ trước, để mọi thứ khác tránh ra
	if not _free(_rect_of(m.at.x, m.at.y, 5, 2), true):
		issues.append("chợ đặt chồng tại %s" % m.at)
	var q := _prop(m.prop, m.at.x, m.at.y, 5, 2)
	if m.has("mod"):
		q.modulate = m.mod
	var ordered: Array = []
	for op in def.layout:
		if op[0] == "gate":
			ordered.append(op)
	for op in def.layout:
		if op[0] != "gate":
			ordered.append(op)
	for op in ordered:
		match op[0]:
			"prop":
				_op_prop(op)
			"house":
				_op_house_op(op)
			"street":
				_street(op)
			"hamlet":
				_op_hamlet(op)
			"hedge":
				_op_hedge(op)
			"row":
				_op_row(op)
			"grove":
				_op_grove(op)
			"scatter":
				_op_scatter(op)
			"lamps":
				_op_lamps(op)
			"gate":
				_op_gate(op)
			"ring":
				_op_ring(op)
			"wall":
				_op_wall(op)
			"mount":
				_op_mount(op)
	for p in def.get("lamps", []):
		_prop("den", p.x, p.y, 1, 1)
		lamp_points.append(p * T + Vector2(0, -8))
	for pe in def.people:
		var id: String = "v_" + pe.id
		var at: Vector2 = _free_near(pe.at * T) / T
		_walker(pe.tex, at, pe.r, 12.0, id, "Nói chuyện với " + pe.name)
		var walk := "res://assets/%s_walk.png" % pe.tex
		if ResourceLoader.exists(walk):
			walkers.back().walk = load(walk)
		info[id] = {"type": "npc", "name": pe.name, "lines": pe.lines, "rumor": pe.get("rumor", "")}
	var n := 0
	for a in def.animals:
		var id := "v_an%d" % n
		n += 1
		_walker(a[0], _free_near(a[1] * T) / T, a[2], a[3], id, ANIMALS[a[0]])
		info[id] = {"type": "look", "text": a[4]}
	# cổng làng: nơi đi tiếp
	var g: Dictionary = def.gate
	put(Art.get_tex("cot_co"), (g.at + Vector2(1.2, 0.2)) * T)
	spot("v_gate", g.at, g.label, 30.0)
	info["v_gate"] = {"type": "gate"}
	_spots()


func _spots() -> void:
	var m: Dictionary = def.market
	spot("v_cho", m.at + Vector2(0, 0.9), m.label, 26.0)
	info["v_cho"] = {"type": "market"}
	n_jobs()
	var n := 0
	for l in def.looks:
		var id := "x_v%d" % n
		n += 1
		spot(id, _free_near(Vector2(l[0], l[1]) * T) / T, "Xem: " + l[2], 22.0)
		info[id] = {"type": "look", "text": l[3]}
	# hai điểm không được chồng nhau
	for i in spots.size():
		for j in range(i + 1, spots.size()):
			if spots[i].pos.distance_to(spots[j].pos) < 24.0:
				issues.append("điểm %s và %s chồng nhau" % [spots[i].id, spots[j].id])


func n_jobs() -> void:
	var n := 0
	for j in def.jobs:
		var id := "v_job%d" % n
		n += 1
		spot(id, _free_near(j.at * T) / T, j.label, 26.0)
		info[id] = {"type": "job", "key": vid + ":" + j.id, "job": j}


func _border_prop(name: String, x: float, y: float, w: int, h: int) -> void:
	var r := _rect_of(x, y, w, h)
	for a in range(r.position.x, r.end.x):
		for b in range(r.position.y, r.end.y):
			if _paths.has(Vector2i(a, b)) or _water.has(Vector2i(a, b)):
				return
	_prop(name, x, y, w, h)


func _plants() -> void:
	var b: Variant = def.border
	var names: Array = b if b is Array else [b]
	for x in range(0, W, 2):
		for y in [0, H - 1]:
			if y == 0 and def.get("mountain_n", false):
				continue
			_border_prop(names[(x / 2) % names.size()], x + 0.5 + (0.0 if y == 0 else 0.0), y + 1, 2, 1)
		for y in [1, H - 2]:
			if y == 1 and def.get("mountain_n", false):
				continue
			if (x / 2) % 2 == 0:
				_border_prop(names[(x / 2 + 1) % names.size()], x + 1.5, y + 1, 1, 1)
	for y in range(2, H - 2, 2):
		for x in [0, W - 1]:
			_border_prop(names[(y / 2) % names.size()], x + 0.5, y + 1, 2, 1)
	var dn: Array = def.get("decor", ["co", "co", "co", "hoa", "da_cuoi", "bui"])
	if not dn.is_empty():
		for k in W * H / 11:
			var x := rng.randi() % W
			var y := rng.randi() % H
			var c := Vector2i(x, y)
			if _rank(_tile_at(c)) == 0 and not solid.has(c) and not _paths.has(c) and not _plot.has(c) and not _band.has(c):
				decor[c] = put(Art.get_tex(dn[k % dn.size()]), Vector2(x * T + rng.randi_range(4, 12), y * T + rng.randi_range(8, 15)))
	_flora()


func _flora() -> void:
	# lau sậy dọc bờ nước, sen trên mặt nước
	var lotus := 0
	var reeds := 0
	for c in _water:
		if _bridge.has(c):
			continue
		if rng.randf() < 0.07 and reeds < 260:
			for side in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0)]:
				var n: Vector2i = c + side
				if not _water.has(n) and not _bridge.has(n) and not _paths.has(n) and not solid.has(n) and n.x > 1 and n.y > 1 and n.x < W - 2 and n.y < H - 2 and not _spot_near(n.x + 0.5, n.y + 1.0, 28.0):
					put(Art.get_tex("lau"), Vector2(n.x * T + 8, n.y * T + 15)).material = sway
					reeds += 1
					break
		elif lotus < 40 and def.get("lotus", true) and rng.randf() < 0.03:
			lotus += 1
			put(Art.get_tex("sen_hoa" if rng.randf() < 0.6 else "sen_la"), Vector2(c.x * T + 8, c.y * T + 12)).z_index = -1


func _spot_near(x: float, y: float, d: float) -> bool:
	for s in spots:
		if s.pos.distance_to(Vector2(x, y) * T) < d:
			return true
	return false


# ───────── Cho làng có hồn: trẻ con, trâu, gà vịt, bướm, chim, diều ─────────

func _reach(from: Vector2i, max_d: int) -> Array:
	var seen := {from: 0}
	var queue: Array = [from]
	var out: Array = []
	var qi := 0
	while qi < queue.size():
		var c: Vector2i = queue[qi]
		qi += 1
		var d: int = seen[c]
		if d >= 5:
			out.append(c)
		if d >= max_d:
			continue
		for side in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + side
			if not seen.has(n) and n.x > 1 and n.y > 1 and n.x < W - 2 and n.y < H - 2 and not solid.has(n):
				seen[n] = d + 1
				queue.append(n)
	return out


func _swim_ok(c: Vector2i) -> bool:
	return _water.has(c) and not _bridge.has(c)


func _ambient(tex: String, tile: Vector2, radius: float, speed: float, swim := false) -> void:
	var s := put(Art.get_tex(tex), tile * T)
	walkers.append({"sprite": s, "home": tile * T, "target": tile * T, "radius": radius * T, "speed": speed,
		"wait": rng.randf() * 3.0, "spot": {}, "swim": swim, "id": "amb", "path": [], "t": 0.0, "walk": null, "stand": s.texture})


func _near_any(c: Vector2i, d: int, test: Callable) -> bool:
	for dy in range(-d, d + 1, 2):
		for dx in range(-d, d + 1, 2):
			if test.call(c + Vector2i(dx, dy)):
				return true
	return false


func _extras() -> void:
	var cells := _reach(Vector2i(Vector2(def.start)), 900)
	cells.shuffle()
	var pick := func(min_gap: float, filt: Callable) -> Vector2:
		for c in cells:
			var p := Vector2(c) + Vector2(0.5, 0.8)
			if filt.call(c) and not _spot_near(p.x, p.y, min_gap * T):
				return p
		return Vector2(def.start)
	var any := func(_c: Vector2i) -> bool: return true
	var by_house := func(c: Vector2i) -> bool:
		for h in houses:
			if Vector2(c).distance_to(Vector2(h.door)) < 6.0:
				return true
		return houses.is_empty()
	var by_field := func(c: Vector2i) -> bool:
		return _near_any(c, 3, func(q: Vector2i) -> bool: return _plot.has(q) or _band.has(q) or (_water.has(q) and not _bridge.has(q)))
	# trẻ con chạy nhảy quanh nhà, sân
	var kinds := KIDS.duplicate()
	kinds.shuffle()
	for n in 8:
		var tex: String = kinds[n]
		var p: Vector2 = pick.call(2.6, by_house)
		var still: bool = tex in ["kid_bi", "kid_sao"]
		var id := "v_kid%d" % n
		_walker(tex, p, 0.0 if still else 4.5, 20.0, id, "Chơi với bé")
		info[id] = {"type": "npc", "name": KID_NAMES[(n * 5 + vid.length()) % KID_NAMES.size()], "lines": SPECIAL.get(tex, KID_LINES), "rumor": ""}
		if tex == "kid_dieu":
			_kite(walkers.back())
	# bé chăn trâu thổi sáo, bé dắt trâu: ở gần ruộng, bờ nước
	if def.get("herd", true):
		var herd := [["be_trau_sao", "Cu Tí chăn trâu", "Nghe tiếng sáo", ["Em thổi sáo cho trâu nghe, nó thích bài nào cũng ngoáy đuôi.", "Chiều nào em cũng cưỡi trâu ra bãi, ông mặt trời lặn là về."]],
			["be_dat_trau", "Cu Đen dắt trâu", "Hỏi chuyện bé dắt trâu", ["Trâu nhà em hiền lắm, nhưng gặp người lạ thì nó lườm.", "Anh chị đừng đứng sau đuôi, nó đá đó."]]]
		for k in 2:
			var h: Array = herd[k]
			var p: Vector2 = pick.call(3.0, by_field)
			var id := "v_trau%d" % k
			_walker(h[0], p, 6.0, 9.0, id, h[2])
			info[id] = {"type": "npc", "name": h[1], "lines": h[3], "rumor": ""}
	# bé câu cá bên bờ nước
	for c in cells:
		if _water.has(c + Vector2i(0, 1)) and not _bridge.has(c + Vector2i(0, 1)) and not _spot_near(c.x + 0.5, c.y + 0.9, 40.0) and not _paths.has(c):
			put(Art.get_tex("be_cau"), Vector2(c.x + 0.5, c.y + 0.95) * T)
			spot("x_vcau", Vector2(c.x + 0.5, c.y + 0.9), "Xem: Bé câu cá", 22.0)
			info["x_vcau"] = {"type": "look", "text": "Cậu bé ngồi im như tượng, chiếc giỏ tre còn trống. \"Suỵt, cá nghe thấy đó.\""}
			break
	# gà quanh sân nhà, vịt trên ao
	var cn := 0
	for h in houses:
		if cn >= 12:
			break
		if rng.randf() < 0.28:
			cn += 1
			var d: Vector2i = h.door
			var gp := Vector2(d.x + rng.randf_range(-1.5, 1.5), d.y + 1.0)
			if walkable(gp * T):
				_ambient("ga", gp, 1.6, 14.0)
	var ducks := 0
	var wc := _water.keys()
	wc.shuffle()
	for c in wc:
		if ducks >= def.get("ducks", 6):
			break
		if not _bridge.has(c) and _water.has(c + Vector2i(1, 0)) and _water.has(c + Vector2i(-1, 0)) and _water.has(c + Vector2i(0, 1)) and _water.has(c + Vector2i(0, -1)):
			ducks += 1
			_ambient("vit", Vector2(c.x + 0.5, c.y + 0.7), 2.5, 7.0, true)
	# cò trắng đứng giữa ruộng, thấy người lại gần thì bay
	var rice: Array = cells.filter(func(c: Vector2i) -> bool: return _plot.has(c) and _cell.get(c, "") in ["lua_chin", "lua_xanh", "rom_rac", "duong_rom"])
	var shore: Array = cells.filter(func(c: Vector2i) -> bool: return _water.has(c + Vector2i(0, 1)) or _water.has(c + Vector2i(1, 0)))
	var spots_for: Array = rice if rice.size() > 8 else shore
	if not spots_for.is_empty():
		for k in mini(def.get("egrets", 6), spots_for.size()):
			var c: Vector2i = spots_for[rng.randi() % spots_for.size()]
			var e := put(Art.get_tex("co_trang"), Vector2(c.x + 0.5, c.y + 0.9) * T)
			_egrets.append({"s": e, "home": e.position, "mode": 0, "t": 0.0})
	# bướm bay quanh vạt hoa
	for k in 18:
		var c: Vector2i = cells[rng.randi() % cells.size()]
		var b := Sprite2D.new()
		b.texture = _butterfly(Color.from_hsv([0.12, 0.0, 0.08, 0.58, 0.95, 0.02][k % 6], 0.7 if k % 6 != 1 else 0.0, 1.0))
		b.z_index = 12
		objects.add_child(b)
		_flutter.append({"s": b, "c": (Vector2(c) + Vector2(0.5, 0.0)) * T, "p": rng.randf() * TAU})
	_bird_tex = [_bird_frame(true), _bird_frame(false)]


func _butterfly(c: Color) -> ImageTexture:
	var img := Image.create_empty(7, 5, false, Image.FORMAT_RGBA8)
	for p in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(1, 2), Vector2i(2, 2),
			Vector2i(6, 0), Vector2i(5, 0), Vector2i(6, 1), Vector2i(5, 1), Vector2i(4, 1), Vector2i(5, 2), Vector2i(4, 2), Vector2i(2, 3), Vector2i(4, 3)]:
		img.set_pixelv(p, c)
	for y in range(1, 4):
		img.set_pixel(3, y, Color("3a2a20"))
	return ImageTexture.create_from_image(img)


func _bird_frame(up: bool) -> ImageTexture:
	var img := Image.create_empty(9, 5, false, Image.FORMAT_RGBA8)
	var pts := [Vector2i(0, 0), Vector2i(1, 1), Vector2i(2, 2), Vector2i(3, 3), Vector2i(4, 3), Vector2i(5, 3), Vector2i(6, 2), Vector2i(7, 1), Vector2i(8, 0)] if up \
		else [Vector2i(0, 4), Vector2i(1, 3), Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2), Vector2i(5, 2), Vector2i(6, 2), Vector2i(7, 3), Vector2i(8, 4)]
	for p in pts:
		img.set_pixelv(p, Color("f6f2e6"))
		if p.y + 1 < 5 and up:
			img.set_pixel(p.x, p.y + 1, Color("a9adb5"))
	return ImageTexture.create_from_image(img)


## Diều buộc dây vào tay bé, bay lơ lửng trên cao.
func _kite(kid: Dictionary) -> void:
	var k := put(Art.get_tex("dieu"), kid.sprite.position + Vector2(26, -56))
	k.z_index = 14
	var line := Line2D.new()
	line.width = 0.6
	line.default_color = Color(1, 1, 1, 0.75)
	line.z_index = 13
	objects.add_child(line)
	_kites.append({"kid": kid.sprite, "k": k, "line": line})


func update_walkers(delta: float, player_pos: Vector2) -> void:
	super.update_walkers(delta, player_pos)
	_t += delta
	for f in _flutter:
		var s: Sprite2D = f.s
		s.visible = not _night
		s.position = f.c + Vector2(sin(_t * 0.55 + f.p) * 34.0 + sin(_t * 1.7 + f.p) * 6.0, cos(_t * 0.8 + f.p * 2.0) * 16.0 - 8.0)
		s.scale = Vector2(0.4 + absf(sin(_t * 15.0 + f.p)) * 0.8, 1.0)
	for k in _kites:
		var base: Vector2 = k.kid.position
		var tip := base + Vector2(26 + sin(_t * 1.3) * 5.0, -62 + cos(_t * 1.7) * 3.0)
		k.k.position = tip
		k.k.rotation = sin(_t * 1.5) * 0.14
		k.line.points = PackedVector2Array([base + Vector2(6, -30), tip + Vector2(0, -12)])
	for e in _egrets:
		var s: Sprite2D = e.s
		match e.mode:
			0:
				if s.position.distance_to(player_pos) < 46.0:
					e.mode = 1
					e.t = 0.0
			1:
				e.t += delta
				s.position += Vector2(46.0, -34.0) * delta
				s.modulate.a = clampf(1.0 - e.t / 3.0, 0.0, 1.0)
				if e.t > 3.0:
					e.mode = 2
					e.t = 0.0
					s.visible = false
			2:
				e.t += delta
				if e.t > 25.0 and s.position.distance_to(player_pos) > 120.0:
					s.position = e.home
					s.modulate.a = 1.0
					s.visible = true
					e.mode = 0
	_bird_wait -= delta
	if _bird_wait <= 0.0 and not _night and not _bird_tex.is_empty():
		_bird_wait = randf_range(14.0, 30.0)
		var y := randf_range(0.15, 0.5) * H * T
		for n in 3:
			var b := Sprite2D.new()
			b.texture = _bird_tex[0]
			b.z_index = 15
			b.position = Vector2(-20.0 - n * 16.0, y + n * 9.0)
			objects.add_child(b)
			_birds.append(b)
	for b in _birds.duplicate():
		b.position.x += 44.0 * delta
		b.position.y += sin(_t * 2.0 + b.position.x * 0.05) * 6.0 * delta
		b.texture = _bird_tex[int(_t * 7.0 + b.position.x * 0.1) % 2]
		if b.position.x > W * T + 30.0:
			_birds.erase(b)
			b.queue_free()


func follow_schedule(_hour: float) -> void:
	pass


## Ở làng xa ai cũng ở đó cả đêm, chỉ nhợt đi trong ánh trăng.
func set_state(night: bool, _wanted: String, _chapter: int) -> void:
	_night = night
	for w in walkers:
		w.sprite.visible = true
		w.sprite.modulate = Color(0.75, 0.85, 1.0) if night else Color.WHITE


func lit(_p: Vector2) -> bool:
	return true


func update_night(delta: float, _p: Vector2) -> bool:
	time += delta
	return false


func can_dig(_c: Vector2i) -> bool:
	return false


func draw_ditches(_ditches: Dictionary, _wet: Dictionary) -> void:
	pass
