extends CanvasLayer
## Thời tiết: bóng mây, sương, mưa, nước bắn, lá bay, sấm chớp. Lớp này nằm trên làng, dưới giao diện.

signal thunder

const NAMES := {"nang": "Nắng", "gio": "Gió", "mua": "Mưa", "giong": "Giông", "suong": "Sương mù"}
## Mây/sương trôi: nhiễu mượt, neo theo toạ độ làng nên đi thì mây không chạy theo người.
const HAZE := "shader_type canvas_item;
uniform vec2 offset;
uniform vec4 tone : source_color;
uniform float cover = 0.5;
uniform float speed = 8.0;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0)), f.x), f.y);
}
void fragment() {
	// làm tròn theo ô 2 điểm ảnh cho hợp nét pixel
	vec2 p = floor((UV * vec2(640.0, 360.0) + offset * 2.0) / 2.0) * 2.0;
	p.x += TIME * speed;
	float n = noise(p / 110.0) * 0.65 + noise(p / 43.0 + vec2(TIME * 0.05)) * 0.35;
	COLOR = vec4(tone.rgb, tone.a * smoothstep(1.0 - cover - 0.15, 1.0 - cover + 0.25, n));
}"

var haze := ColorRect.new()
var flash := ColorRect.new()
var rain := CPUParticles2D.new()
var splash := CPUParticles2D.new()
var leaves := CPUParticles2D.new()
var kind := ""
var wait := 4.0
var material_haze := ShaderMaterial.new()


func _ready() -> void:
	layer = 1
	material_haze.shader = Shader.new()
	material_haze.shader.code = HAZE
	haze.material = material_haze
	_full(haze)

	var streak := Image.create_empty(2, 11, false, Image.FORMAT_RGBA8)
	for y in 11:
		streak.fill_rect(Rect2i(0, y, 2, 1), Color(0.78, 0.87, 1.0, 0.15 + y * 0.065))
	_fall(rain, 420, 0.75, Vector2(320, -30), Vector2(420, 20))
	rain.texture = ImageTexture.create_from_image(streak)
	rain.spread = 1.0
	rain.gravity = Vector2.ZERO

	# giọt vỡ trên mặt đất, rải khắp màn hình
	var drop := Image.create_empty(6, 2, false, Image.FORMAT_RGBA8)
	drop.fill(Color(0.85, 0.93, 1.0, 0.7))
	_fall(splash, 140, 0.22, Vector2(320, 180), Vector2(320, 180))
	splash.texture = ImageTexture.create_from_image(drop)
	splash.gravity = Vector2.ZERO
	var shrink := Curve.new()
	shrink.add_point(Vector2(0, 0.3))
	shrink.add_point(Vector2(1, 1.4))
	splash.scale_amount_curve = shrink

	var leaf := Image.create_empty(7, 5, false, Image.FORMAT_RGBA8)
	for r in [Rect2i(2, 0, 3, 1), Rect2i(1, 1, 5, 1), Rect2i(0, 2, 7, 1), Rect2i(1, 3, 5, 1), Rect2i(3, 4, 2, 1)]:
		leaf.fill_rect(r, Color.WHITE)
	_fall(leaves, 46, 5.0, Vector2(-20, 130), Vector2(20, 190))
	leaves.texture = ImageTexture.create_from_image(leaf)
	leaves.direction = Vector2(1, 0.15)
	leaves.spread = 14.0
	leaves.gravity = Vector2(6, 14)
	leaves.initial_velocity_min = 80.0
	leaves.initial_velocity_max = 170.0
	leaves.angular_velocity_min = -260.0
	leaves.angular_velocity_max = 260.0
	leaves.angle_max = 360.0
	var tones := Gradient.new()
	tones.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	tones.colors = PackedColorArray([Color("8fbf3a"), Color("e0b42c"), Color("b8682a")])
	leaves.color_initial_ramp = tones

	flash.color = Color(0.9, 0.93, 1.0, 0.0)
	_full(flash)


func _full(r: ColorRect) -> void:
	r.size = Vector2(640, 360)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)


func _fall(p: CPUParticles2D, amount: int, life: float, at: Vector2, extent: Vector2) -> void:
	p.amount = amount
	p.lifetime = life
	p.preprocess = life
	p.position = at
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = extent
	p.emitting = false
	p.visible = false
	add_child(p)


func _show(p: CPUParticles2D, on: bool) -> void:
	p.emitting = on
	p.visible = on


## offset: góc nhìn của máy quay; dark: 0 ban ngày, 1 đêm hẳn.
func apply(now: String, hour: float, dark: float, offset: Vector2, delta: float, eerie: bool) -> void:
	var wet := now in ["mua", "giong"]
	if now != kind:
		kind = now
		var storm := now == "giong"
		rain.amount = 750 if storm else 380
		rain.direction = Vector2(-0.35 if storm else -0.12, 1)
		rain.initial_velocity_min = 620.0 if storm else 420.0
		rain.initial_velocity_max = 760.0 if storm else 500.0
		rain.position = Vector2(440 if storm else 360, -30)
	_show(rain, wet)
	_show(splash, wet)
	_show(leaves, now == "gio" or now == "giong")

	var tone := Color(0.05, 0.12, 0.2, 0.22)
	var cover := 0.38
	var speed := 9.0
	match now:
		"gio":
			speed = 45.0
		"mua":
			tone = Color(0.16, 0.2, 0.28, 0.3)
			cover = 0.75
			speed = 20.0
		"giong":
			tone = Color(0.08, 0.09, 0.16, 0.5)
			cover = 0.8
			speed = 70.0
		"suong":
			# dày lúc sớm, tan dần tới trưa, chiều tối lại xuống
			var thick := clampf((11.0 - hour) / 4.0, 0.0, 1.0) if hour < 14.0 else clampf((hour - 16.0) / 3.0, 0.0, 1.0)
			tone = Color(0.88, 0.92, 0.94, 0.18 + 0.36 * thick)
			cover = 0.72
			speed = 6.0
	# đêm có chuyện thì hơi sương lạnh bò ra
	if eerie and dark > 0.5 and not wet:
		tone = Color(0.55, 0.75, 0.72, 0.22)
		cover = 0.55
		speed = 4.0
	elif dark > 0.0:
		tone = tone.darkened(dark * 0.6)
		if now == "nang" or now == "gio":
			tone.a *= 1.0 - dark
	material_haze.set_shader_parameter("tone", tone)
	material_haze.set_shader_parameter("cover", cover)
	material_haze.set_shader_parameter("speed", speed)
	material_haze.set_shader_parameter("offset", offset)

	if now == "giong":
		wait -= delta
		if wait <= 0.0:
			wait = randf_range(5.0, 12.0)
			strike()


## Chớp hai nhịp, sấm tới sau một lát.
func strike() -> void:
	var t := create_tween()
	t.tween_property(flash, "color:a", 0.75, 0.05)
	t.tween_property(flash, "color:a", 0.1, 0.08)
	t.tween_property(flash, "color:a", 0.55, 0.05)
	t.tween_property(flash, "color:a", 0.0, 0.35)
	t.tween_interval(0.5)
	t.tween_callback(thunder.emit)
