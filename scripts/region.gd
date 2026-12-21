extends "res://scripts/world.gd"
## Một ngôi làng xa, dựng từ dữ liệu trong villages.gd. Dùng chung cách vẽ, đi lại, dân làng với Trúc Vọng.

const Villages := preload("res://scripts/villages.gd")
const ANIMALS := {"trau": "Vỗ lưng trâu", "cho": "Xoa đầu chó", "ga": "Xua đàn gà", "vit": "Ngắm vịt"}

var vid := ""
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


func _extras() -> void:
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
						put(Art.get_tex(s[0]), Vector2(x * T + rng.randi_range(3, 13), y * T + rng.randi_range(9, 15)))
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


func follow_schedule(_hour: float) -> void:
	pass


## Ở làng xa ai cũng ở đó cả đêm, chỉ nhợt đi trong ánh trăng.
func set_state(night: bool, _wanted: String, _chapter: int) -> void:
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
