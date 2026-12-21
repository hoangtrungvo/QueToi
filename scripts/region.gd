extends "res://scripts/world.gd"
## Một ngôi làng xa, dựng từ dữ liệu trong villages.gd. Dùng chung cách vẽ, đi lại, dân làng với Trúc Vọng.

const Villages := preload("res://scripts/villages.gd")
const ANIMALS := {"trau": "Vỗ lưng trâu", "cho": "Xoa đầu chó", "ga": "Xua đàn gà", "vit": "Ngắm vịt"}

const KIDS := ["kid1", "kid2", "kid3", "kid4", "kid5", "kid6", "kid_dieu", "kid_bi", "kid_nhay", "kid_sao", "kid_vit", "kid_chay"]
const KID_NAMES := ["Bé Na", "Cu Tí", "Út Bông", "Bé Mơ", "Thằng Cò", "Bé Sen", "Cu Đen", "Bé Hương", "Út Mầm", "Cu Tèo", "Bé Ngọc", "Cu Sún"]
const KID_LINES := ["Chị ơi, chơi đuổi bắt với tụi em đi!", "Hôm qua em bắt được con ve to bằng ngón tay cái!", "Mẹ dặn đừng ra gần bờ nước. Mà em vẫn ra.",
	"Anh chị ở xa tới hả? Có kẹo không?", "Trưa nào tụi em cũng ra gốc đa nghe ông kể chuyện cổ.", "Ổi nhà bà Sáu chín rồi, tụi em canh mãi mà chưa dám hái."]
const SPECIAL := {
	"kid_dieu": ["Diều em bay cao nhất làng! Gió to thế này lên tận mây!", "Anh giữ dây giúp em chút, em lau mồ hôi."],
	"kid_bi": ["Anh chơi bắn bi không? Em thắng cả xóm rồi.", "Bi này em đổi bằng hai quả ổi."],
	"kid_sao": ["Em đang tập bài trống cơm. Hay không anh?", "Ông em bảo tiếng sáo gọi được trâu về."],
	"kid_vit": ["Vịt chạy tán loạn! Giúp em lùa với!"],
	"kid_chay": ["Đuổi bắt! Không bắt được tụi em đâu!"],
	"kid_nhay": ["Em nhảy cao nhất xóm đó, xem này!"]}
## Cây phượng, cây gạo thêm mỗi làng: [phượng, gạo].
const FLORA := {"ngocmia": [3, 0], "ngorom": [2, 2], "dongvang": [1, 2], "hoigat": [3, 0], "thotnot": [2, 0], "hoangsu": [0, 3],
	"mucang": [0, 3], "hothong": [2, 0], "songnuoc": [2, 0], "taynguyen": [0, 4]}

var vid := ""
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


func _init(id := "ngocmia") -> void:
	vid = id
	def = Villages.DEFS[id]
	W = def.size.x
	H = def.size.y
	tint = def.tint
	_fill(_water, def.get("water", []))
	_fill(_bridge, def.get("bridges", []))
	for p in def.paths:
		for y in range(p[1], p[3] + 1):
			for x in range(p[0], p[2] + 1):
				_paths[Vector2i(x, y)] = true


func _fill(into: Dictionary, rects: Array) -> void:
	for r in rects:
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				into[Vector2i(x, y)] = true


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


func _is_rice(_x: int, _y: int) -> bool:
	return false


func _kind(x: int, y: int) -> String:
	if is_bridge(x, y):
		return "plank"
	if is_water(x, y):
		return "water"
	return "path" if _is_path(x, y) else "grass"


## Tên nền (ảnh trong assets) của một ô.
func _tile(x: int, y: int) -> String:
	var c := Vector2i(x, y)
	if _bridge.has(c):
		return "plank"
	if _water.has(c):
		return def.water_tile
	if _paths.has(c):
		return def.path_tile
	for z in def.get("zones", []):
		# mép vùng sờn ra từng mảng, không thẳng như ô vuông
		if z[0].has_point(c) and (z[0].grow(-1).has_point(c) or _hash(x, y) % 3 != 0):
			return z[1]
	for b in def.get("bands", []):
		if b[0].has_point(c):
			return b[1] if _band(b, x, y) % 2 == 0 else b[2]
	return def.base


func _hash(x: int, y: int) -> int:
	return ((x * 73856093) ^ (y * 19349663)) & 0xffff


## Ruộng bậc thang: các dải cong theo sóng, mỗi dải đổi màu.
func _band(b: Array, x: int, y: int) -> int:
	return floori((y + sin(x * 0.35 + b[3]) * 2.0 - b[0].position.y) / float(b[3]))


func _paint_ground() -> ImageTexture:
	var patches := {}
	var i := Image.create_empty(W * P, H * P, false, Image.FORMAT_RGBA8)
	for y in H:
		for x in W:
			var t := _tile(x, y)
			# mỗi nền có ba sắc độ, đổi dần theo sóng chậm cho khỏi phẳng lì
			var shade := 1 + int(signf(sin(x * 0.31 + sin(y * 0.23) * 2.0) + sin(y * 0.29 + x * 0.11) - 0.15 * (_hash(x, y) % 3 - 1)) * 0.99 + 0.0)
			shade = clampi(shade, 0, 2)
			var key := "%s%d" % [t, shade]
			if not patches.has(key):
				var img := Art.get_img(t)
				if t == "grass":
					# cỏ dịu lại, ngả vàng olive thay vì xanh chói
					for py in img.get_height():
						for px in img.get_width():
							img.set_pixel(px, py, img.get_pixel(px, py).lerp(Color("a3ad6c"), 0.38))
				if shade != 1:
					for py in img.get_height():
						for px in img.get_width():
							img.set_pixel(px, py, img.get_pixel(px, py).lerp(Color.BLACK if shade == 0 else Color("fff0b0"), 0.07))
				patches[key] = img
			i.blit_rect(patches[key], Rect2i(Vector2i(x % 3, y % 3) * P, Vector2i(P, P)), Vector2i(x, y) * P)
			if is_water(x, y):
				solid[Vector2i(x, y)] = true
	var sides := [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]
	for y in H:
		for x in W:
			if is_water(x, y):
				for side in sides:
					if not is_water(x + side.x, y + side.y):
						var r := Rect2i(x * P, y * P, P, P)
						if side.x != 0:
							r = Rect2i(r.position + Vector2i(0 if side.x < 0 else P - 5, 0), Vector2i(5, P))
						else:
							r = Rect2i(r.position + Vector2i(0, 0 if side.y < 0 else P - 5), Vector2i(P, 5))
						i.fill_rect(r, Color("8a6a45"))
			# bờ đất giữa hai bậc ruộng
			for b in def.get("bands", []):
				if b[0].has_point(Vector2i(x, y)) and b[0].has_point(Vector2i(x, y + 1)) and not _is_path(x, y) \
						and _band(b, x, y) != _band(b, x, y + 1):
					i.fill_rect(Rect2i(x * P, y * P + P - 6, P, 6), Color("8a6a45"))
					i.fill_rect(Rect2i(x * P, y * P + P - 6, P, 2), Color("b08a56"))
	return ImageTexture.create_from_image(i)


func _clear_for(x: float, y: float, w: int, h: int) -> bool:
	var left := int(round(x - w / 2.0))
	var top := int(ceil(y)) - h
	for a in range(left - 1, left + w + 1):
		for b in range(top - 1, top + h + 1):
			var c := Vector2i(a, b)
			if a < 1 or b < 1 or a >= W - 1 or b >= H - 1 or solid.has(c) or _is_path(a, b) or _water.has(c) or _bridge.has(c):
				return false
	return true


func _build() -> void:
	rng.seed = def.seed
	for p in def.props:
		_prop(p[0], p[1], p[2], p[3], p[4])
	for p in def.lamps:
		_prop("den", p.x, p.y, 1, 1)
		lamp_points.append(p * T + Vector2(0, -8))
	# sân nhà: vườn rau, chum, khóm chuối kề bên
	for p in def.props:
		if p[0].begins_with("nha_") and p[3] > 0:
			for v in [["crop_rau_2", -2.2, 1.0], ["crop_cai_2", -0.8, 1.2], ["crop_ot_2", 0.6, 1.0], ["crop_rau_1", 2.0, 1.2]]:
				put(Art.get_tex(v[0]), Vector2(p[1] + v[1], p[2] + v[2]) * T)
			_prop("chum", p[1] + 3.6, p[2] - 0.3, 1, 1)
			_prop("rao", p[1] - 3.5, p[2] + 0.6, 0, 0)
	for pe in def.people:
		var id: String = "v_" + pe.id
		_walker(pe.tex, pe.at, pe.r, 12.0, id, "Nói chuyện với " + pe.name)
		var walk := "res://assets/%s_walk.png" % pe.tex
		if ResourceLoader.exists(walk):
			walkers.back().walk = load(walk)
		info[id] = {"type": "npc", "name": pe.name, "lines": pe.lines, "rumor": pe.get("rumor", "")}
	var n := 0
	for a in def.animals:
		var id := "v_an%d" % n
		n += 1
		_walker(a[0], a[1], a[2], a[3], id, ANIMALS[a[0]])
		info[id] = {"type": "look", "text": a[4]}
	# cổng làng: nơi đi tiếp
	var g: Dictionary = def.gate
	put(Art.get_tex("cot_co"), (g.at + Vector2(1.2, 0.2)) * T)
	spot("v_gate", g.at, g.label, 30.0)
	info["v_gate"] = {"type": "gate"}
	_spots()


func _spots() -> void:
	var m: Dictionary = def.market
	_prop(m.prop, m.at.x, m.at.y, 7, 3)
	spot("v_cho", m.at + Vector2(0, 0.9), m.label, 26.0)
	info["v_cho"] = {"type": "market"}
	n_jobs()
	var n := 0
	for l in def.looks:
		var id := "x_v%d" % n
		n += 1
		spot(id, Vector2(l[0], l[1]), "Xem: " + l[2], 22.0)
		info[id] = {"type": "look", "text": l[3]}


func n_jobs() -> void:
	var n := 0
	for j in def.jobs:
		var id := "v_job%d" % n
		n += 1
		spot(id, j.at, j.label, 26.0)
		info[id] = {"type": "job", "key": vid + ":" + j.id, "job": j}


func _plants() -> void:
	var b: String = def.border
	for x in range(0, W, 2):
		for y in [0, H - 1]:
			_prop(b, x + 0.5, y + 1, 2, 1)
	for y in range(2, H - 1, 2):
		for x in [0, W - 1]:
			_prop(b, x + 0.5, y + 1, 2, 1)
	var busy := func(x: float, y: float) -> bool:
		for s in spots:
			if s.pos.distance_to(Vector2(x, y) * T) < 40.0:
				return true
		return Vector2(def.start).distance_to(Vector2(x, y)) < 3.0
	for s in def.scatter:
		var r: Rect2i = s[2]
		var cover: bool = s[0].begins_with("crop_")
		# cây mọc thành cụm, không rải đều như gieo hạt
		var centers: Array = []
		for c in 5:
			centers.append(Vector2i(rng.randi_range(r.position.x, r.end.x - 1), rng.randi_range(r.position.y, r.end.y - 1)))
		for k in s[1]:
			for attempt in 14:
				var x := rng.randi_range(r.position.x, r.end.x - 1)
				var y := rng.randi_range(r.position.y, r.end.y - 1)
				if not cover and attempt < 10:
					var c: Vector2i = centers[rng.randi() % centers.size()]
					x = clampi(c.x + rng.randi_range(-4, 4), r.position.x, r.end.x - 1)
					y = clampi(c.y + rng.randi_range(-3, 3), r.position.y, r.end.y - 1)
				if cover:
					if _tile(x, y) in ["lua_chin", "lua_xanh"] and not _is_path(x, y) and not busy.call(x + 0.5, y + 1.0) and not solid.has(Vector2i(x, y)):
						put(Art.get_tex(s[0]), Vector2(x * T + rng.randi_range(3, 13), y * T + rng.randi_range(9, 15))).material = sway
						break
				elif _clear_for(x + 0.5, y + 1.0, s[3], s[4]) and not busy.call(x + 0.5, y + 1.0):
					_prop(s[0], x + 0.5, y + 1.0, s[3], s[4])
					break
	if def.decor:
		for k in 500:
			var x := rng.randi() % W
			var y := rng.randi() % H
			if _tile(x, y) == "grass" and not solid.has(Vector2i(x, y)):
				decor[Vector2i(x, y)] = put(Art.get_tex(["co", "co", "co", "hoa", "da_cuoi", "bui"][k % 6]), Vector2(x * T + rng.randi_range(4, 12), y * T + rng.randi_range(8, 15)))


	_flora()


func _flora() -> void:
	var counts: Array = FLORA.get(vid, [2, 1])
	for kind in 2:
		for k in counts[kind]:
			for attempt in 40:
				var x := rng.randi_range(4, W - 5)
				var y := rng.randi_range(5, H - 4)
				if _clear_for(x + 0.5, y + 1.0, 1, 1) and not _spot_near(x + 0.5, y + 1.0, 56.0):
					_prop(["phuong", "gao"][kind], x + 0.5, y + 1.0, 1, 1)
					break
	# hoa dại mọc thành vạt, lay theo gió
	for c in 16:
		var cx := rng.randi_range(4, W - 5)
		var cy := rng.randi_range(4, H - 4)
		var name: String = ["cuc_dai", "cosmos"][c % 2]
		for k in 5:
			var x := cx + rng.randi_range(-2, 2)
			var y := cy + rng.randi_range(-2, 2)
			if _tile(x, y) in ["grass", "dat_do"] and not solid.has(Vector2i(x, y)) and not _is_path(x, y) and not _spot_near(x + 0.5, y + 1.0, 28.0):
				put(Art.get_tex(name), Vector2(x * T + rng.randi_range(2, 14), y * T + rng.randi_range(10, 16))).material = sway
	# lau sậy dọc bờ nước, sen trên mặt nước
	var lotus := 0
	for c in _water:
		if rng.randf() < 0.1:
			for side in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0)]:
				var n: Vector2i = c + side
				if not _water.has(n) and not _bridge.has(n) and not _is_path(n.x, n.y) and not solid.has(n) and n.x > 1 and n.y > 1 and n.x < W - 2 and n.y < H - 2 and not _spot_near(n.x + 0.5, n.y + 1.0, 28.0):
					put(Art.get_tex("lau"), Vector2(n.x * T + 8, n.y * T + 15)).material = sway
					break
		elif lotus < 10 and rng.randf() < 0.03 and not _bridge.has(c):
			lotus += 1
			put(Art.get_tex("sen_hoa"), Vector2(c.x * T + 8, c.y * T + 12)).z_index = -1


func _spot_near(x: float, y: float, d: float) -> bool:
	for s in spots:
		if s.pos.distance_to(Vector2(x, y) * T) < d:
			return true
	return false


# ───────── Cho làng có hồn: trẻ con, trâu, bướm, chim, diều ─────────

func _reach(from: Vector2i, max_d: int) -> Array:
	var seen := {from: 0}
	var queue: Array = [from]
	var out: Array = []
	while queue.size():
		var c: Vector2i = queue.pop_front()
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


func _extras() -> void:
	var cells := _reach(Vector2i(Vector2(def.start)), 60)
	cells.shuffle()
	var pick := func(min_gap: float) -> Vector2:
		for c in cells:
			var p := Vector2(c) + Vector2(0.5, 0.8)
			if not _spot_near(p.x, p.y, min_gap * T):
				return p
		return Vector2(def.start)
	# trẻ con chạy nhảy khắp làng
	var kinds := KIDS.duplicate()
	kinds.shuffle()
	for n in 6:
		var tex: String = kinds[n]
		var p: Vector2 = pick.call(2.6)
		var still: bool = tex in ["kid_bi", "kid_sao"]
		var id := "v_kid%d" % n
		_walker(tex, p, 0.0 if still else 4.5, 20.0, id, "Chơi với bé")
		info[id] = {"type": "npc", "name": KID_NAMES[(n * 5 + vid.length()) % KID_NAMES.size()], "lines": SPECIAL.get(tex, KID_LINES), "rumor": ""}
		if tex == "kid_dieu":
			_kite(walkers.back())
	# bé chăn trâu thổi sáo, bé dắt trâu đi ăn cỏ
	if not vid in ["songnuoc", "hothong"]:
		var herd := [["be_trau_sao", "Cu Tí chăn trâu", "Nghe tiếng sáo", ["Em thổi sáo cho trâu nghe, nó thích bài nào cũng ngoáy đuôi.", "Chiều nào em cũng cưỡi trâu ra bãi, ông mặt trời lặn là về."]],
			["be_dat_trau", "Cu Đen dắt trâu", "Hỏi chuyện bé dắt trâu", ["Trâu nhà em hiền lắm, nhưng gặp người lạ thì nó lườm.", "Anh chị đừng đứng sau đuôi, nó đá đó."]]]
		for k in 2:
			var h: Array = herd[k]
			var p: Vector2 = pick.call(3.0)
			var id := "v_trau%d" % k
			_walker(h[0], p, 6.0, 9.0, id, h[2])
			info[id] = {"type": "npc", "name": h[1], "lines": h[3], "rumor": ""}
	# bé câu cá bên bờ nước
	for c in cells:
		if _water.has(c + Vector2i(0, 1)) and not _spot_near(c.x + 0.5, c.y + 0.9, 40.0):
			put(Art.get_tex("be_cau"), Vector2(c.x + 0.5, c.y + 0.95) * T)
			spot("x_vcau", Vector2(c.x + 0.5, c.y + 0.9), "Xem: Bé câu cá", 22.0)
			info["x_vcau"] = {"type": "look", "text": "Cậu bé ngồi im như tượng, chiếc giỏ tre còn trống. \"Suỵt, cá nghe thấy đó.\""}
			break
	# cò trắng đứng giữa ruộng, thấy người lại gần thì bay
	var rice: Array = []
	for c in cells:
		if _tile(c.x, c.y) in ["lua_chin", "lua_xanh"] and not _is_path(c.x, c.y):
			rice.append(c)
	var shore: Array = cells.filter(func(c: Vector2i) -> bool: return _water.has(c + Vector2i(0, 1)) or _water.has(c + Vector2i(1, 0)))
	var spots_for: Array = rice if rice.size() > 8 else shore
	for k in mini(4, spots_for.size()):
		var c: Vector2i = spots_for[rng.randi() % spots_for.size()]
		var e := put(Art.get_tex("co_trang"), Vector2(c.x + 0.5, c.y + 0.9) * T)
		_egrets.append({"s": e, "home": e.position, "mode": 0, "t": 0.0})
	# bướm bay quanh vạt hoa
	for k in 14:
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
				s.offset.y -= 0.0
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


func can_dig(_cell: Vector2i) -> bool:
	return false


func draw_ditches(_ditches: Dictionary, _wet: Dictionary) -> void:
	pass
