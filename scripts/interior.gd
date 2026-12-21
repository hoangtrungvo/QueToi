extends CanvasLayer
## Trong nhà bà: một tranh nền, đi lại trong phòng, vài chỗ bấm được.

const Art := preload("res://scripts/art.gd")
const FLOOR := Rect2(52, 140, 540, 176)
## Đồ đạc chắn đường (chỗ bàn chân không được vào).
const BLOCKS := [Rect2(50, 100, 146, 80), Rect2(212, 100, 28, 54), Rect2(400, 100, 30, 54), Rect2(272, 100, 96, 44),
	Rect2(464, 100, 134, 48), Rect2(390, 150, 92, 50), Rect2(262, 186, 116, 56)]
const SPOTS := [
	{"id": "giuong", "pos": Vector2(120, 196), "label": "Lên giường"},
	{"id": "thotu", "pos": Vector2(320, 158), "label": "Thắp hương"},
	{"id": "bep", "pos": Vector2(530, 162), "label": "Nấu canh (1 cải, 1 cá)"},
	{"id": "ruong", "pos": Vector2(415, 214), "label": "Mở rương"},
	{"id": "chumgao", "pos": Vector2(465, 214), "label": "Xem chum gạo"},
	{"id": "banuoc", "pos": Vector2(320, 258), "label": "Bàn nước"},
	{"id": "cua", "pos": Vector2(320, 312), "label": "Ra sân"},
]

var room := Sprite2D.new()
var player := Sprite2D.new()
var shade := ColorRect.new()
var feet := Vector2(320, 300)


func _ready() -> void:
	room.centered = false
	room.texture = Art.get_tex("interior")
	add_child(room)
	player.scale = Vector2.ONE * 1.5
	add_child(player)
	shade.size = Vector2(640, 360)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)


func show_frame(tex: Texture2D, flip: bool, night: bool) -> void:
	player.texture = tex
	player.flip_h = flip
	player.offset = Vector2(0, -tex.get_height() / 2.0)
	player.position = feet
	shade.color = Color(0.05, 0.03, 0.12, 0.45) if night else Color(0, 0, 0, 0)


static func walkable(p: Vector2) -> bool:
	return FLOOR.has_point(p) and not BLOCKS.any(func(r: Rect2) -> bool: return r.has_point(p))


func move(step: Vector2) -> void:
	for axis in [Vector2(step.x, 0), Vector2(0, step.y)]:
		if walkable(feet + axis):
			feet += axis


func nearest() -> Dictionary:
	var best := {}
	var best_d := 46.0
	for s in SPOTS:
		var d: float = feet.distance_to(s.pos)
		if d < best_d:
			best = s
			best_d = d
	return best
