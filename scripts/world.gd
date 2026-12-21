extends Node2D
## Làng Trúc Vọng: nền vẽ một lần, vật thể xếp theo trục y, và lưới ô không đi qua được.

const Art := preload("res://scripts/art.gd")
const Game := preload("res://scripts/game.gd")
const T := 16
## Cỡ bản đồ tính theo ô; làng xa (region.gd) đặt lại cho mình.
var W := 92
var H := 62
## Số pixel của một ô trong ảnh.
const P := 32
## Ngọn cây đung đưa: chỉ hai đỉnh trên của sprite bị xô ngang.
const SWAY := "shader_type canvas_item;
uniform float wind = 1.0;
void vertex() {
	float gust = sin(TIME * 1.6 + MODEL_MATRIX[3].x * 0.05);
	// gió to thì ngọn nghiêng hẳn về một phía rồi mới rung
	VERTEX.x += (gust * 2.5 * wind + (wind - 1.0) * 2.0) * (1.0 - UV.y);
}"
## Nước chảy: gợn lượn và ánh lấp lánh, chỉ trên ô được đánh dấu trong mask.
const WATER := "shader_type canvas_item;
uniform sampler2D mask : filter_nearest;
float edge(vec2 t, vec2 f, vec2 d, float wob) {
	if (texture(mask, (t + d) / vec2(textureSize(mask, 0))).r > 0.5) { return 0.0; }
	float dist = dot(f - 0.5, d) * -1.0 + 0.5;
	return smoothstep(0.30 + wob, 0.0, 0.5 - dot(f - 0.5, d));
}
void fragment() {
	if (texture(mask, UV).r > 0.5) {
		vec2 p = UV / TEXTURE_PIXEL_SIZE;
		vec2 sz = vec2(textureSize(mask, 0));
		vec2 q = UV + vec2(sin(p.y * 0.12 + TIME * 1.8) * 4.0, sin(p.x * 0.09 + TIME * 1.3) * 2.0) * TEXTURE_PIXEL_SIZE;
		if (texture(mask, q).r > 0.5) {
			COLOR = texture(TEXTURE, q);
		}
		vec2 t = floor(UV * sz);
		vec2 f = fract(UV * sz);
		// sâu dần vào giữa: tối và lạnh hơn
		float deep = 0.0;
		for (int i = 0; i < 8; i++) {
			float a = float(i) * 0.785398;
			vec2 o = vec2(cos(a), sin(a)) * 2.0;
			deep += texture(mask, (t + 0.5 + o) / sz).r;
		}
		deep /= 8.0;
		COLOR.rgb = mix(COLOR.rgb, COLOR.rgb * vec3(0.62, 0.78, 0.92), deep * 0.55);
		// vệt sóng dài trôi chậm
		float band = sin(p.x * 0.045 + sin(p.y * 0.07 + TIME * 0.5) * 2.0 + TIME * 0.9) * sin(p.y * 0.11 - TIME * 0.6);
		COLOR.rgb += step(0.82, band) * vec3(0.10, 0.14, 0.16);
		// bọt trắng nhỏ ven bờ, lượn theo sóng
		float wob = 0.06 * sin(p.x * 0.3 + p.y * 0.2 + TIME * 2.0);
		float foam = edge(t, f, vec2(1.0, 0.0), wob) + edge(t, f, vec2(-1.0, 0.0), wob) + edge(t, f, vec2(0.0, 1.0), wob) + edge(t, f, vec2(0.0, -1.0), wob);
		float dots = step(0.35, sin(p.x * 0.9 + TIME) * sin(p.y * 0.8 - TIME * 1.3) * 0.5 + 0.5);
		COLOR.rgb = mix(COLOR.rgb, vec3(0.88, 0.95, 0.95), clamp(foam, 0.0, 1.0) * (0.35 + 0.35 * dots));
		// lấp lánh nắng
		float glint = step(0.985, sin(p.x * 0.11 + TIME) * sin(p.y * 0.23 - TIME * 0.7));
		COLOR.rgb += glint * 0.30;
	}
}"
## Lịch sinh hoạt: chỗ đứng sáng, trưa, chiều (tính theo ô).
const SCHEDULE := {
	"khiem": [Vector2(53, 27), Vector2(40, 28), Vector2(56, 30)],
	"hen": [Vector2(41, 40.5), Vector2(41, 40.5), Vector2(37, 41)],
	"tu": [Vector2(62, 36), Vector2(45, 30.5), Vector2(62, 33.5)],
	"dau": [Vector2(33, 30.5), Vector2(29, 25), Vector2(50, 31)],
	"do": [Vector2(36.5, 27), Vector2(44, 28), Vector2(38, 31)],
	"sau": [Vector2(27, 42.5), Vector2(36, 41.5), Vector2(25.5, 34)],
	"lanh": [Vector2(12, 41.5), Vector2(12, 34), Vector2(20, 42)],
	"tuan": [Vector2(61, 27), Vector2(9, 31), Vector2(62.5, 14)],
}
const START := Vector2(17.5, 21.0) * T
const SWAYERS := ["tre", "cau", "chuoi", "xoai", "da", "thotnot", "dua", "thong", "hoagiay"]
const POND := Rect2i(26, 17, 8, 7)
## Cầu tre sang xóm Bãi.
const BRIDGE_Y := 40

## Dân làng ban ngày: id -> [ô, bán kính đi dạo, lời nhắc].
const PEOPLE := {
	"ba": [Vector2(16.0, 20.5), 0.0, "Nói chuyện với Bà Tằm"],
	"khiem": [Vector2(53.0, 27.0), 1.5, "Nói chuyện với Cụ Khiêm"],
	"hen": [Vector2(41.0, 40.5), 1.0, "Nói chuyện với Cô Hến"],
	"tu": [Vector2(62.0, 36.0), 1.5, "Nói chuyện với Ông Tư Chài"],
	"dau": [Vector2(33.0, 30.5), 2.0, "Nói chuyện với Bé Đậu"],
	"do": [Vector2(36.5, 27.0), 1.5, "Nói chuyện với Cụ Đồ"],
	"tinh": [Vector2(52.0, 14.0), 1.5, "Nói chuyện với Sư cô Tịnh"],
	"sau": [Vector2(27.0, 42.5), 1.5, "Nói chuyện với Bác Sáu"],
	"lanh": [Vector2(12.0, 41.5), 1.5, "Nói chuyện với Bà Mụ Lành"],
	"tuan": [Vector2(61.0, 27.0), 3.0, "Nói chuyện với Anh Tuần"],
}
## Chỉ hiện ban đêm, khi truyện gọi tới.
const GHOSTS := {
	"cha": [Vector2(61.5, 16.5), "Lại gần người gõ mõ"],
}
const LAMPS := [Vector2(19.5, 20.5), Vector2(11.0, 30.0), Vector2(24.0, 30.0), Vector2(38.0, 30.0), Vector2(52.0, 30.0),
	Vector2(61.0, 33.5), Vector2(41.0, 36.5), Vector2(51.0, 14.5), Vector2(60.0, 17.5), Vector2(79.0, 39.0)]

var solid := {}
var objects := Node2D.new()
var soil := Node2D.new()
## Mỗi điểm tương tác: {id, pos, label, radius, off}
var spots: Array = []
var plot_sprites: Array = []
var walkers: Array = []
var ghosts := {}
## Người đứng quay mặt ra sông, và kẻ ướt đi tìm người.
var watchers: Array = []
var drowned: Array = []
var wisps: Array = []
var lamp_points: Array = []
var lights: Array = []
var mark: Sprite2D
var rng := RandomNumberGenerator.new()
var time := 0.0
var ground: Sprite2D
var nav := AStarGrid2D.new()
var sway: ShaderMaterial
var slot := -1
## Dữ liệu của làng xa (rỗng ở Trúc Vọng), thông tin từng điểm tương tác, màu nền ngày.
var def := {}
var info := {}
var tint := Color.WHITE


func _ready() -> void:
	rng.seed = 11
	sway = ShaderMaterial.new()
	sway.shader = Shader.new()
	sway.shader.code = SWAY
	ground = Sprite2D.new()
	ground.centered = false
	ground.texture = _paint_ground()
	ground.scale = Vector2.ONE * Art.SCALE
	add_child(ground)
	add_child(soil)
	objects.y_sort_enabled = true
	add_child(objects)
	_build()
	_plants()
	_extras()
	_water_shader()
	_build_nav()
	mark = Sprite2D.new()
	mark.texture = Art.get_tex("item_alert")
	mark.scale = Vector2.ONE * Art.SCALE
	mark.z_index = 20
	mark.visible = false
	add_child(mark)


func river_x(y: int) -> int:
	return 66 + int(round(sin(y * 0.22) * 1.4))


func is_bridge(x: int, y: int) -> bool:
	return (y == BRIDGE_Y or y == BRIDGE_Y + 1) and x >= river_x(BRIDGE_Y) - 2 and x <= river_x(BRIDGE_Y + 1) + 6


func is_dock(x: int, y: int) -> bool:
	return y >= 33 and y <= 34 and x >= river_x(y) - 3 and x <= river_x(y) + 1


func is_water(x: int, y: int) -> bool:
	if is_bridge(x, y) or is_dock(x, y):
		return false
	return POND.has_point(Vector2i(x, y)) or (x >= river_x(y) and x < river_x(y) + 5)


func _is_path(x: int, y: int) -> bool:
	# đường cái, đường đê, rồi các ngõ: [x đầu, y đầu, x cuối, y cuối]
	for p in [[1, 30, 65, 31], [62, 3, 63, 58], [17, 20, 18, 29], [19, 23, 25, 24], [40, 27, 41, 29], [40, 32, 41, 41],
			[51, 14, 52, 29], [53, 16, 61, 17], [25, 32, 26, 42], [11, 32, 12, 42], [13, 41, 50, 42], [64, BRIDGE_Y, 82, BRIDGE_Y + 1]]:
		if x >= p[0] and x <= p[2] and y >= p[1] and y <= p[3]:
			return true
	return false


func _is_brick(x: int, y: int) -> bool:
	return Rect2i(34, 25, 14, 5).has_point(Vector2i(x, y)) or Rect2i(14, 20, 8, 2).has_point(Vector2i(x, y))


func _is_rice(x: int, y: int) -> bool:
	return Game.FIELDS.any(func(f: Rect2i) -> bool: return f.has_point(Vector2i(x, y)))


func _kind(x: int, y: int) -> String:
	if is_bridge(x, y) or is_dock(x, y):
		return "plank"
	if is_water(x, y):
		return "water"
	if _is_brick(x, y):
		return "brick"
	if _is_path(x, y):
		return "path"
	return "grass"


func _paint_ground() -> ImageTexture:
	var patches := {}
	for n in ["grass", "path", "brick", "water", "plank"]:
		var img := Art.get_img(n)
		patches[n] = img
		if n == "grass":
			# cỏ dịu lại, ngả olive thay vì xanh chói; thêm hai sắc nhạt và đậm
			for py in img.get_height():
				for px in img.get_width():
					img.set_pixel(px, py, img.get_pixel(px, py).lerp(Color("a3ad6c"), 0.38))
			for shade in [0, 2]:
				var v := img.duplicate()
				for py in v.get_height():
					for px in v.get_width():
						v.set_pixel(px, py, v.get_pixel(px, py).lerp(Color.BLACK if shade == 0 else Color("fff0b0"), 0.07))
				patches["grass%d" % shade] = v
	var i := Image.create_empty(W * P, H * P, false, Image.FORMAT_RGBA8)
	for y in H:
		for x in W:
			var kind := _kind(x, y)
			var key := kind
			if kind == "grass":
				var shade := clampi(1 + int(signf(sin(x * 0.31 + sin(y * 0.23) * 2.0) + sin(y * 0.29 + x * 0.11)) * 0.99), 0, 2)
				key = "grass" if shade == 1 else "grass%d" % shade
			i.blit_rect(patches[key], Rect2i(Vector2i(x % 3, y % 3) * P, Vector2i(P, P)), Vector2i(x, y) * P)
			if kind == "water":
				solid[Vector2i(x, y)] = true
	# cỏ lấn vào mép sân gạch, bờ nước: mép sờn thay vì cắt thẳng
	var turf: Image = patches["grass"]
	for y in H:
		for x in W:
			var here := _kind(x, y)
			if here != "brick":
				continue
			for side in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
				if _kind(x + side.x, y + side.y) != "grass":
					continue
				for d in 7:
					for t in P:
						var px := Vector2i(t, d) if side.y < 0 else (Vector2i(t, P - 1 - d) if side.y > 0 else (Vector2i(d, t) if side.x < 0 else Vector2i(P - 1 - d, t)))
						var h := ((x * P + px.x) * 83492791 ^ (y * P + px.y) * 19349663) & 0xff
						if h < 255 * (1.0 - d / 7.0) * 0.8:
							i.set_pixelv(Vector2i(x, y) * P + px, turf.get_pixelv(Vector2i((x * P + px.x) % 96, (y * P + px.y) % 96)))
	# mép đường đất lấn vào cỏ thành viền lốm đốm, không cắt thẳng như dao
	var dirt: Image = patches["path"]
	for y in H:
		for x in W:
			if _kind(x, y) != "grass":
				continue
			for side in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
				if _kind(x + side.x, y + side.y) != "path":
					continue
				for d in 9:
					for t in P:
						var px := Vector2i(t, d) if side.y < 0 else (Vector2i(t, P - 1 - d) if side.y > 0 else (Vector2i(d, t) if side.x < 0 else Vector2i(P - 1 - d, t)))
						var h := ((x * P + px.x) * 73856093 ^ (y * P + px.y) * 19349663) & 0xff
						if h < 255 * (1.0 - d / 9.0) * 0.85:
							i.set_pixelv(Vector2i(x, y) * P + px, dirt.get_pixelv(Vector2i((x * P + px.x) % 96, (y * P + px.y) % 96)))
	# bờ: viền đất quanh nước và ruộng
	for y in H:
		for x in W:
			var kind := _kind(x, y)
			if kind != "water":
				continue
			var rim := Color("8a6a45")
			for side in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
				if _kind(x + side.x, y + side.y) != kind:
					var r := Rect2i(x * P, y * P, P, P)
					if side.x != 0:
						r = Rect2i(r.position + Vector2i(0 if side.x < 0 else P - 5, 0), Vector2i(5, P))
					else:
						r = Rect2i(r.position + Vector2i(0, 0 if side.y < 0 else P - 5), Vector2i(P, 5))
					i.fill_rect(r, rim)
	return ImageTexture.create_from_image(i)


## Đặt sprite sao cho chân nằm tại foot (toạ độ thế giới) để xếp lớp đúng.
func put(texture: Texture2D, foot: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = texture
	s.position = foot
	s.scale = Vector2.ONE * Art.SCALE
	s.offset = Vector2(0, -texture.get_height() / 2.0)
	objects.add_child(s)
	return s


func block(x: int, y: int, w := 1, h := 1) -> void:
	for a in range(x, x + w):
		for b in range(y, y + h):
			solid[Vector2i(a, b)] = true


func spot(id: String, tile: Vector2, label: String, radius := 24.0) -> void:
	spots.append({"id": id, "pos": tile * T, "label": label, "radius": radius, "off": false})


func find_spot(id: String) -> Dictionary:
	for s in spots:
		if s.id == id:
			return s
	return {}


## Vật có chân tại (x, y) tính theo ô, chắn w×h ô phía trên chân.
func _prop(name: String, x: float, y: float, w := 1, h := 1) -> Sprite2D:
	var s := put(Art.get_tex(name), Vector2(x, y) * T)
	if name in SWAYERS:
		s.material = sway
	if w > 0:
		block(int(round(x - w / 2.0)), int(ceil(y)) - h, w, h)
	return s


func _build() -> void:
	# nhà bà và vườn
	_prop("house_nha", 17.5, 19.0, 9, 4)
	spot("nha", Vector2(17.5, 19.6), "Vào nhà ngủ", 18.0)
	_prop("banthoi", 21.5, 20.6, 1, 1)
	spot("banthoi", Vector2(21.5, 21.3), "Bàn thờ ngoài hiên", 20.0)
	_prop("chum", 13.5, 20.5)
	for row in 4:
		for col in 4:
			var tile := Vector2(12 + col, 22 + row)
			var s := Sprite2D.new()
			s.centered = false
			s.texture = Art.plot("", 0, false)
			s.scale = Vector2.ONE * Art.SCALE
			s.position = tile * T
			soil.add_child(s)
			plot_sprites.append(s)
			spot("plot%d" % (row * 4 + col), tile + Vector2(0.5, 0.5), "", 13.0)
	# ao cá
	spot("ao", Vector2(25.5, 21.0), "Ao cá", 26.0)
	for d in [["sen_la", 31.5, 19.0], ["sen_la", 32.0, 22.5], ["nom", 25.3, 18.0]]:
		put(Art.get_tex(d[0]), Vector2(d[1], d[2]) * T)
	block(24, 17, 2, 1)
	_prop("beo", 29.0, 46.8, 0)
	spot("beo", Vector2(29.0, 46.3), "Vớt bèo", 22.0)

	# đình, bia, giếng, cây đa, miếu
	_prop("dinh", 40.5, 25.0, 12, 5)
	_prop("bia", 35.5, 27.0, 2, 1)
	spot("bia", Vector2(35.5, 27.8), "Đọc bia đá")
	_prop("gieng", 31.0, 29.0, 2, 1)
	spot("gieng", Vector2(31.0, 29.6), "Nhìn xuống giếng", 18.0)
	_prop("da", 56.0, 26.0, 4, 2)
	_prop("mieu", 58.5, 29.0, 3, 2)
	spot("mieu", Vector2(58.5, 29.8), "Miếu gốc đa")

	# chùa, điếm canh
	_prop("mieu", 49.0, 12.0, 3, 2)
	_prop("chum", 54.5, 12.5)
	_prop("mo", 60.0, 16.0, 2, 1)
	spot("mo_danh", Vector2(60.0, 16.8), "Điếm canh: chỗ treo mõ")

	# chợ
	_prop("quan", 37.5, 38.0, 7, 3)
	_prop("quan", 45.5, 38.0, 7, 3)
	spot("quan", Vector2(37.5, 38.8), "Sạp hàng: mua bán")
	spot("di", Vector2(5.0, 31.0), "Đường đi xa: ghé làng khác", 24.0)

	# nhà dân
	for h in [["house_nho", 53.0, 25.0, 6, 3], ["house_nho", 27.0, 41.0, 6, 3], ["house_tranh", 47.0, 40.0, 7, 3],
			["house_tranh", 12.0, 40.0, 7, 3], ["house_nho", 55.0, 40.0, 6, 3], ["house_tranh", 33.0, 15.0, 7, 3]]:
		_prop(h[0], h[1], h[2], h[3], h[4])

	# cổng làng: hai chân cổng chắn, lối giữa đi được
	put(Art.get_tex("cong"), Vector2(6.0, 32.0) * T)
	block(2, 27, 3, 3)
	block(2, 32, 3, 1)

	# bến sông
	put(Art.get_tex("thuyen"), Vector2(68.0, 35.6) * T)
	spot("ben", Vector2(64.0, 34.0), "Bến sông", 26.0)
	spot("cau", Vector2(65.6, 33.8), "Buông câu", 18.0)
	spot("cau_ao", Vector2(29.5, 16.4), "Câu cá ao làng", 18.0)

	# xóm Bãi bên kia sông
	for d in [["bia", 76.0, 37.0], ["bia", 79.0, 36.0], ["bia", 82.0, 37.5], ["bia", 77.5, 45.0], ["bia", 83.0, 44.0],
			["chum", 74.0, 44.0], ["bui", 80.0, 43.0], ["bui", 73.0, 37.0]]:
		_prop(d[0], d[1], d[2])
	spot("bai", Vector2(79.0, 40.5), "Nền nhà cũ xóm Bãi", 30.0)

	for p in LAMPS:
		_prop("den", p.x, p.y, 1, 1)
		lamp_points.append(p * T + Vector2(0, -8))

	for d in [["rom", 22.0, 27.0], ["rom", 23.5, 29.0], ["rom", 45.0, 45.5], ["chum", 49.5, 40.0], ["chum", 15.0, 40.0]]:
		_prop(d[0], d[1], d[2])

	for id in PEOPLE:
		var d: Array = PEOPLE[id]
		_walker(id, d[0], d[1], 12.0, id, d[2])
	for id in GHOSTS:
		var d: Array = GHOSTS[id]
		ghosts[id] = put(Art.get_tex(id), d[0] * T)
		ghosts[id].visible = false
		spot(id, d[0], d[1])
		spots.back().off = true

	_walker("cho", Vector2(20.0, 27.0), 3.0, 26.0, "cho", "Xoa đầu chó Vàng")
	_walker("meo", Vector2(13.0, 20.8), 2.0, 14.0, "meo", "Vuốt mèo")
	_walker("trau", Vector2(30.0, 45.0), 2.0, 7.0, "trau", "Vỗ lưng trâu")
	for p in [Vector2(30, 20), Vector2(31, 23), Vector2(28, 19)]:
		var duck := put(Art.get_tex("vit"), p * T)
		walkers.append({"sprite": duck, "home": p * T, "target": p * T, "radius": 24.0, "speed": 8.0,
			"wait": rng.randf() * 3.0, "spot": {}, "swim": true, "id": "vit", "path": [], "t": 0.0, "walk": null, "stand": duck.texture})
	for p in [Vector2(22, 23), Vector2(23, 26), Vector2(9, 28)]:
		_walker("ga", p, 2.0, 18.0, "ga", "Xua đàn gà")

	# bóng người quay mặt ra sông
	# không bị đêm làm tối: thân đen, hai mắt sáng rực
	var glow := CanvasItemMaterial.new()
	glow.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	for n in 8:
		var s := put(Art.get_tex("bong"), Vector2(64.7 if n % 2 else 63.3, [27.5, 28.5, 30.0, 31.5, 36.5, 38.0, 39.0, 43.5][n]) * T)
		s.material = glow
		s.visible = false
		watchers.append(s)
	for p in [Vector2(70, 28), Vector2(60, 45), Vector2(76, 42), Vector2(57, 12)]:
		var s := put(Art.get_tex("sen" if drowned.size() % 2 else "luc"), p * T)
		s.visible = false
		s.modulate.a = 0.85
		drowned.append({"sprite": s, "home": p * T})
	for p in [Vector2(69, 20), Vector2(75, 39), Vector2(81, 41), Vector2(68, 47), Vector2(57, 27)]:
		var s := put(Art.get_tex("matroi"), p * T)
		s.material = glow
		s.visible = false
		wisps.append({"sprite": s, "home": p * T})


func _walker(name: String, tile: Vector2, radius: float, speed: float, id: String, label: String) -> void:
	var s := put(Art.get_tex(name), tile * T)
	spot(id, tile, label)
	walkers.append({"sprite": s, "home": tile * T, "target": tile * T, "radius": radius * T,
		"speed": speed, "wait": rng.randf() * 3.0, "spot": spots.back(), "swim": false, "id": id, "path": [], "t": 0.0,
		"stand": s.texture, "walk": Art.get_tex(id + "_walk") if PEOPLE.has(id) else null})


func _plants() -> void:
	var taken := func(x: int, y: int) -> bool:
		for dx in range(-2, 3):
			for dy in range(-1, 5):
				if _is_path(x + dx, y + dy) or is_water(x + dx, y + dy) or solid.has(Vector2i(x + dx, y + dy)) or _is_brick(x + dx, y + dy) or is_dock(x + dx, y + dy) or _is_rice(x + dx, y + dy):
					return true
		for r in [Rect2i(9, 12, 26, 17), Rect2i(72, 34, 14, 13)]:
			if r.has_point(Vector2i(x, y)):
				return true
		for s in spots:
			if s.pos.distance_to(Vector2(x, y) * T) < 48.0:
				return true
		return false
	# luỹ tre quanh làng, chừa lối đường cái
	for x in range(1, W - 1, 2):
		for y in [3, H - 2]:
			if not _is_path(x, y) and not is_water(x, y) and not is_water(x + 1, y) and not is_water(x - 1, y):
				_prop("tre", x + 0.5, y + 1, 2, 1)
	for y in range(5, H - 3, 2):
		for x in [1, W - 2]:
			if not (y >= 27 and y <= 33):
				_prop("tre", x + 0.5, y + 1, 2, 1)
	var trees := ["cau", "chuoi", "xoai", "tre", "chuoi"]
	for n in 260:
		var x := rng.randi_range(3, W - 4)
		var y := rng.randi_range(6, H - 3)
		if not taken.call(x, y):
			_prop(trees[n % trees.size()], x + 0.5, y + 1, 1, 1)
	for n in 900:
		var x := rng.randi() % W
		var y := rng.randi() % H
		if _kind(x, y) == "grass" and not solid.has(Vector2i(x, y)) and not Rect2i(11, 21, 6, 6).has_point(Vector2i(x, y)) and not _is_rice(x, y):
			decor[Vector2i(x, y)] = put(Art.get_tex(["co", "co", "co", "hoa", "da_cuoi", "bui"][n % 6]), Vector2(x * T + rng.randi_range(4, 12), y * T + rng.randi_range(8, 15)))


## Ruộng nước, chuồng gà, và những thứ bấm vào để ngắm.
func _extras() -> void:
	for field in Game.FIELDS:
		for tile in Game.clumps(field):
			var s := Sprite2D.new()
			s.centered = false
			s.scale = Vector2.ONE * Art.SCALE
			s.position = Vector2(tile * T)
			soil.add_child(s)
			spot("plot%d" % plot_sprites.size(), Vector2(tile) + Vector2.ONE, "", 23.0)
			plot_sprites.append(s)
	_prop("rom", 23.5, 22.5, 2, 1)
	put(Art.get_tex("nom"), Vector2(22.0, 24.6) * T)
	spot("chuong", Vector2(22.0, 25.2), "Chuồng gà", 24.0)
	for x in [["x_gieng", 31.0, 29.6, "Giếng"], ["x_cong", 7.5, 31.5, "Cổng làng"], ["x_dinh", 40.5, 26.0, "Đình làng"],
			["x_chua", 49.0, 13.0, "Chùa"], ["x_da", 55.0, 27.0, "Cây đa"], ["x_thuyen", 66.5, 34.5, "Thuyền"],
			["x_khiem", 53.0, 26.0, "Nhà cụ Khiêm"], ["x_sau", 27.0, 41.6, "Xưởng mộc"], ["x_lanh", 12.0, 40.6, "Nhà bà Mụ"],
			["x_nha1", 47.0, 40.6, "Nhà hàng xóm"], ["x_nha2", 55.0, 40.6, "Nhà hàng xóm"], ["x_nha3", 33.0, 15.6, "Nhà bỏ không"],
			["x_quan", 43.0, 38.6, "Sạp bên"], ["x_rom", 45.0, 46.0, "Đống rơm"], ["x_chum", 49.5, 40.6, "Chum nước"]]:
		spot(x[0], Vector2(x[1], x[2]), "Xem: " + x[3], 20.0)


func _water_shader() -> void:
	var mask := Image.create_empty(W, H, false, Image.FORMAT_L8)
	for y in H:
		for x in W:
			if _kind(x, y) == "water":
				mask.set_pixel(x, y, Color.WHITE)
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = WATER
	mat.set_shader_parameter("mask", ImageTexture.create_from_image(mask))
	ground.material = mat


## Lưới tìm đường cho dân làng đi theo lịch.
func _build_nav() -> void:
	nav.region = Rect2i(0, 0, W, H)
	nav.cell_size = Vector2(T, T)
	nav.offset = Vector2(T, T) / 2.0
	nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	nav.update()
	for cell in solid:
		if nav.is_in_boundsv(cell):
			nav.set_point_solid(cell, true)


## Chỗ trống gần nhất quanh một điểm, để không ai đi vào trong tường.
func _free_near(p: Vector2) -> Vector2:
	for r in 6:
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var q := p + Vector2(dx, dy) * T
				if walkable(q):
					return q
	return p


## Đến giờ đổi chỗ thì mỗi người tự đi bộ sang chỗ mới.
func follow_schedule(hour: float) -> void:
	var now := 0 if hour < 11.0 else (1 if hour < 14.0 else 2)
	if now == slot:
		return
	var first := slot < 0
	slot = now
	for w in walkers:
		if not SCHEDULE.has(w.id):
			continue
		w.home = _free_near(SCHEDULE[w.id][now] * T)
		var s: Sprite2D = w.sprite
		var path := nav.get_point_path(Vector2i(s.position / T), Vector2i(w.home / T), true)
		if first or path.is_empty():
			s.position = w.home
			w.spot.pos = w.home
			w.path = []
		else:
			w.path = Array(path)
		w.target = w.home


## Đổi giữa ngày và đêm: ai ra, ai vào. wanted là id mà bước truyện đang cần.
func set_state(night: bool, wanted: String, chapter: int) -> void:
	for w in walkers:
		var person: bool = PEOPLE.has(w.id)
		# ban đêm người làng biến đi, trừ người truyện đang cần gặp
		var shown: bool = not night or w.id == wanted or w.id in ["cho", "meo"]
		if w.id == "dau" and chapter < 3:
			shown = false
		w.sprite.visible = shown
		if person:
			w.sprite.modulate = Color(0.75, 0.85, 1.0) if night else Color.WHITE
		if not w.spot.is_empty():
			w.spot.off = not shown
	for id in ghosts:
		var on: bool = night and id == wanted
		ghosts[id].visible = on
		find_spot(id).off = not on
	for s in watchers:
		s.visible = night and chapter >= 2
	for d in drowned:
		if not (night and chapter >= 2):
			d.sprite.visible = false
			d.sprite.position = d.home
		else:
			d.sprite.visible = true
	for w in wisps:
		w.sprite.visible = night and chapter >= 2


func update_walkers(delta: float, player_pos: Vector2) -> void:
	for w in walkers:
		var s: Sprite2D = w.sprite
		if not s.visible:
			continue
		var rest := -s.texture.get_height() / 2.0
		var near: bool = s.position.distance_to(player_pos) < 26.0
		var next := s.position
		if not near and not w.path.is_empty():
			next = s.position.move_toward(w.path[0], 26.0 * delta)
			if next.distance_to(w.path[0]) < 0.5:
				w.path.pop_front()
		elif not near and w.radius > 0.0 and w.wait <= 0.0:
			next = s.position.move_toward(w.target, w.speed * delta)
			var ok: bool = _swim_ok(Vector2i(next / T)) if w.swim else walkable(next)
			if next.distance_to(s.position) < 0.01 or not ok:
				w.wait = rng.randf_range(1.0, 4.0)
				w.target = w.home + Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * w.radius
				next = s.position
		else:
			w.wait -= delta
		var moving := next.distance_to(s.position) > 0.001
		if moving:
			w.t += delta * 6.0
			if absf(next.x - s.position.x) > 0.01:
				s.flip_h = next.x < s.position.x
			s.position = next
			if not w.spot.is_empty():
				w.spot.pos = next
		var frame := int(w.t) % 4 if moving else 0
		if w.walk != null:
			s.texture = w.walk if frame % 2 == 1 else w.stand
			# chân kia: lật khung bước
			s.flip_h = frame == 3
			s.offset.y = rest - (2.0 if frame % 2 == 1 else 0.0)
		else:
			if not w.has("gait"):
				var quad: bool = s.texture.get_width() > s.texture.get_height() * 0.9
				w["gait"] = Art.stride(w.stand, quad)
			if moving:
				s.texture = w.gait[frame]
				s.offset.y = rest - (1.5 if frame % 2 == 1 else 0.0)
				s.scale.y = Art.SCALE * (1.0 + 0.03 * (frame % 2))
			else:
				s.texture = w.stand
				# thở nhẹ khi đứng yên
				w.breath = w.get("breath", rng.randf() * 6.0) + delta * 2.2
				s.scale.y = Art.SCALE * (1.0 + 0.018 * sin(w.breath))
				s.offset.y = rest


func _swim_ok(c: Vector2i) -> bool:
	return POND.has_point(c)


func lit(p: Vector2) -> bool:
	for l in lamp_points:
		if p.distance_to(l) < 52.0:
			return true
	# sân nhà bà luôn an toàn
	return Rect2(9 * T, 12 * T, 18 * T, 16 * T).has_point(p)


## Kẻ ướt lần theo người chơi ngoài vùng sáng. Trả về true khi chạm được.
func update_night(delta: float, player_pos: Vector2) -> bool:
	time += delta
	for n in wisps.size():
		var w: Dictionary = wisps[n]
		w.sprite.position = w.home + Vector2(sin(time * 0.7 + n) * 24.0, cos(time * 0.9 + n * 2) * 12.0)
	var safe := lit(player_pos)
	var caught := false
	for d in drowned:
		var s: Sprite2D = d.sprite
		if not s.visible:
			continue
		var near := s.position.distance_to(player_pos)
		var goal: Vector2 = player_pos if not safe and near < 150.0 else d.home
		s.position = s.position.move_toward(goal, (34.0 if goal == player_pos else 18.0) * delta)
		s.flip_h = goal.x < s.position.x
		if not safe and near < 9.0:
			caught = true
	return caught


func send_drowned_home() -> void:
	for d in drowned:
		d.sprite.position = d.home


func walkable(p: Vector2) -> bool:
	for off in [Vector2(-4, -3), Vector2(4, -3), Vector2(-4, 2), Vector2(4, 2)]:
		var q: Vector2 = p + off
		var cell := Vector2i(floori(q.x / T), floori(q.y / T))
		if cell.x < 0 or cell.y < 0 or cell.x >= W or cell.y >= H or solid.has(cell):
			return false
	return true


func set_mark(id: String) -> void:
	var s := find_spot(id) if id != "" else {}
	mark.visible = not s.is_empty() and not s.off
	if mark.visible:
		var lift := 40.0 if PEOPLE.has(id) or GHOSTS.has(id) else 28.0
		mark.position = s.pos + Vector2(0, -lift - absf(sin(Time.get_ticks_msec() / 300.0)) * 3.0)


## Điểm "Xem:" chỉ được chọn khi quanh đó không còn gì khác.
func nearest_spot(p: Vector2) -> Dictionary:
	var best := {}
	var best_d := INF
	for s in spots:
		var d: float = p.distance_to(s.pos)
		if not s.off and d <= s.radius:
			if s.id.begins_with("x_"):
				d += 1000.0
			if d < best_d:
				best = s
				best_d = d
	return best


## Chỉ đào được trên đất trống hoặc đường đất; đường thì nước chui cống ngầm.
func can_dig(cell: Vector2i) -> bool:
	if solid.has(cell) or cell.x < 1 or cell.y < 1 or cell.x >= W - 1 or cell.y >= H - 1:
		return false
	if Rect2i(12, 22, 4, 4).has_point(cell) or _is_rice(cell.x, cell.y):
		return false
	return _kind(cell.x, cell.y) in ["grass", "path"]


var ditch_sprites := {}
## Cỏ, đá trang trí theo ô; đào mương qua thì dọn đi.
var decor := {}
var _ditch_art := {}


## Vẽ lại mương: mỗi ô nối với các ô mương hoặc nguồn nước kề bên.
func draw_ditches(ditches: Dictionary, wet: Dictionary) -> void:
	for cell in ditch_sprites.keys():
		if not ditches.has(cell):
			ditch_sprites[cell].queue_free()
			ditch_sprites.erase(cell)
	for cell in decor:
		decor[cell].visible = not ditches.has(cell)
	for cell in ditches:
		if not ditch_sprites.has(cell):
			var s := Sprite2D.new()
			s.centered = false
			s.position = Vector2(cell * T)
			soil.add_child(s)
			ditch_sprites[cell] = s
		var mask := 0
		var sides := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
		for n in 4:
			var q: Vector2i = cell + sides[n]
			if ditches.has(q) or is_water(q.x, q.y) or _is_rice(q.x, q.y):
				mask |= 1 << n
		ditch_sprites[cell].texture = _ditch_texture(mask, wet.has(cell))


func _ditch_texture(mask: int, full: bool) -> ImageTexture:
	var key := mask * 2 + int(full)
	if not _ditch_art.has(key):
		var img := Image.create_empty(T, T, false, Image.FORMAT_RGBA8)
		var arms := [Rect2i(4, 0, 8, 12), Rect2i(4, 4, 12, 8), Rect2i(4, 4, 8, 12), Rect2i(0, 4, 12, 8)]
		var parts: Array = [Rect2i(4, 4, 8, 8)]
		for n in 4:
			if mask & (1 << n):
				parts.append(arms[n])
		# bờ đất trước, lòng mương sau
		for r in parts:
			img.fill_rect(r.grow(1), Color("8a6a45"))
		for r in parts:
			img.fill_rect(r, Color("2f8f98") if full else Color("4a3020"))
		if full:
			img.fill_rect(Rect2i(6, 7, 4, 1), Color("9fd8dc"))
		_ditch_art[key] = ImageTexture.create_from_image(img)
	return _ditch_art[key]
