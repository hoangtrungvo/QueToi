extends Control
## Kéo cá: giữ E/Space cho thanh xanh trồi lên, thả ra thì tụt; giữ con cá nằm trong thanh.

signal done(won: bool)

const Art := preload("res://scripts/art.gd")
const H := 160.0
const ZONE := 46.0

var fish := H * 0.5
var target := H * 0.5
var zone := 10.0
var speed := 0.0
var progress := 0.35
var wait := 0.0
## Cá to thì quẫy mạnh hơn.
var strength := 1.0
var icon := "ca"
## Giữ tham chiếu, không thì ảnh bị giải phóng ngay sau khi vẽ.
var picture: Texture2D


func _ready() -> void:
	position = Vector2(440, 90)
	picture = Art.get_tex("item_" + icon)


## Vị trí tính từ đáy thanh lên.
func step(delta: float, held: bool) -> void:
	wait -= delta
	if wait <= 0.0:
		wait = randf_range(0.5, 1.3) / strength
		target = randf_range(8.0, H - 8.0)
	fish = move_toward(fish, target, 55.0 * strength * delta)
	speed += (260.0 if held else -220.0) * delta
	speed = clampf(speed, -130.0, 130.0)
	zone += speed * delta
	if zone <= 0.0 or zone >= H - ZONE:
		zone = clampf(zone, 0.0, H - ZONE)
		speed = 0.0
	var inside := fish >= zone and fish <= zone + ZONE
	progress = clampf(progress + (0.32 if inside else -0.18) * delta, 0.0, 1.0)
	if progress >= 1.0 or progress <= 0.0:
		set_process(false)
		done.emit(progress >= 1.0)


func _process(delta: float) -> void:
	step(delta, Input.is_physical_key_pressed(KEY_E) or Input.is_physical_key_pressed(KEY_SPACE))
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-8, -26, 58, H + 46), Color("5a3418"))
	draw_rect(Rect2(-5, -23, 52, H + 40), Color("e0bd86"))
	draw_rect(Rect2(4, 0, 24, H), Color("2e6f86"))
	draw_rect(Rect2(4, H - zone - ZONE, 24, ZONE), Color(0.45, 0.85, 0.35, 0.8))
	draw_texture(picture, Vector2(6, H - fish - 10))
	draw_rect(Rect2(34, 0, 8, H), Color("5a3418"))
	draw_rect(Rect2(34, H * (1.0 - progress), 8, H * progress), Color("f0a020"))
	draw_string(get_theme_default_font(), Vector2(-2, -10), "Giữ E!", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("3d200e"))
