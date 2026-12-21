extends RefCounted
## Vẽ bản đồ làng từ loại ô của thế giới.

const World := preload("res://scripts/world.gd")
const Game := preload("res://scripts/game.gd")
const S := 5
const COLORS := {"grass": "5a9e34", "path": "c8995f", "brick": "b0503c", "water": "2f8f98", "plank": "d9a860",
	"rice": "8fc072", "paddy": "7f9a62"}


static func paint(world: Node2D, marks: Array) -> ImageTexture:
	var img := Image.create_empty(world.W * S, world.H * S, false, Image.FORMAT_RGBA8)
	for y in world.H:
		for x in world.W:
			var kind: String = world._kind(x, y)
			var c := Color(COLORS[kind])
			# vật cản trên đất liền là nhà và cây
			if world.solid.has(Vector2i(x, y)) and kind != "water" and kind != "rice":
				c = c.darkened(0.45)
			img.fill_rect(Rect2i(x * S, y * S, S, S), c)
	# đất khai khẩn được tô khác màu cỏ
	for f in Game.FIELDS:
		img.fill_rect(Rect2i(f.position * S, f.size * S), Color("8a9a40"))
	for m in marks:
		var at := Vector2i(m[0] / World.T * S)
		var r: int = m[2]
		img.fill_rect(Rect2i(at - Vector2i(r + 1, r + 1), Vector2i(r * 2 + 3, r * 2 + 3)), Color.BLACK)
		img.fill_rect(Rect2i(at - Vector2i(r, r), Vector2i(r * 2 + 1, r * 2 + 1)), m[1])
	return ImageTexture.create_from_image(img)
