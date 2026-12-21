extends RefCounted
## Hiệu ứng: vung dụng cụ, bụi đất, giọt nước, đom đóm.

const Art := preload("res://scripts/art.gd")


## Dụng cụ vung một vòng cung cạnh người, người nhún theo.
static func swing(player: Sprite2D, tool: String, left: bool) -> void:
	var side := -1.0 if left else 1.0
	var s := Sprite2D.new()
	s.texture = Art.get_tex("item_" + tool)
	s.scale = Vector2.ONE * 1.3
	s.position = Vector2(20.0 * side, -40)
	s.flip_h = left
	s.rotation = -1.1 * side
	s.z_index = 8
	player.add_child(s)
	var t := s.create_tween()
	t.tween_property(s, "rotation", 0.9 * side, 0.16).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	t.parallel().tween_property(s, "position", Vector2(26.0 * side, -18), 0.16)
	t.tween_interval(0.12)
	t.tween_callback(s.queue_free)
	var squash := player.create_tween()
	squash.tween_property(player, "scale", Vector2(0.54, 0.45), 0.12)
	squash.tween_property(player, "scale", Vector2.ONE * Art.SCALE, 0.16)


## Chùm hạt bắn một lần: bụi, nước, hạt giống, lá.
static func burst(parent: Node, at: Vector2, color: Color, count := 14, rise := 40.0) -> void:
	var p := CPUParticles2D.new()
	p.position = at
	p.z_index = 9
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = count
	p.lifetime = 0.5
	p.direction = Vector2.UP
	p.spread = 65.0
	p.initial_velocity_min = rise * 0.5
	p.initial_velocity_max = rise
	p.gravity = Vector2(0, 160)
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.2
	p.color = color
	parent.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


static func fireflies(parent: Node, at: Vector2, extent: Vector2) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.position = at
	p.z_index = 15
	p.amount = 24
	p.lifetime = 4.0
	p.preprocess = 4.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = extent
	p.gravity = Vector2.ZERO
	p.spread = 180.0
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 10.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.0
	var blink := Gradient.new()
	blink.offsets = PackedFloat32Array([0.0, 0.3, 0.5, 0.7, 1.0])
	blink.colors = PackedColorArray([Color(1, 1, 0.5, 0), Color(1, 1, 0.5, 1), Color(1, 1, 0.5, 0.2), Color(1, 1, 0.5, 1), Color(1, 1, 0.5, 0)])
	p.color_ramp = blink
	var glow := CanvasItemMaterial.new()
	glow.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	p.material = glow
	p.emitting = false
	parent.add_child(p)
	return p
