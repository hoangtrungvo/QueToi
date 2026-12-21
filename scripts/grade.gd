extends CanvasLayer
## Chỉnh màu toàn cảnh: hơi giảm chói, tăng tương phản nhẹ, ngả xanh lạnh vào vùng tối,
## ngả ấm vào vùng sáng, và tối góc màn hình cho có chiều sâu.

const SHADER := "shader_type canvas_item;
uniform sampler2D scene : hint_screen_texture, filter_nearest;
uniform float night = 0.0;
void fragment() {
	vec3 c = texture(scene, SCREEN_UV).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, 0.86 - night * 0.1);
	c = (c - 0.5) * 1.07 + 0.5;
	c = mix(c, c * vec3(0.90, 1.0, 1.10), (1.0 - smoothstep(0.1, 0.55, l)) * 0.45);
	c = mix(c, c * vec3(1.07, 1.02, 0.90), smoothstep(0.5, 0.9, l) * 0.35);
	vec2 d = SCREEN_UV - 0.5;
	float v = smoothstep(0.30, 0.82, length(d * vec2(1.15, 1.0)));
	c *= 1.0 - v * (0.38 + night * 0.18);
	COLOR = vec4(c, 1.0);
}"

var rect := ColorRect.new()
var mat := ShaderMaterial.new()


func _ready() -> void:
	layer = 2
	mat.shader = Shader.new()
	mat.shader.code = SHADER
	rect.material = mat
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(rect)


func set_night(v: float) -> void:
	mat.set_shader_parameter("night", v)
