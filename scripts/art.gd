extends RefCounted
## Nạp sprite trong assets (tạo bằng tools/make_sprites.py). Sprite vẽ ở 32px một ô,
## hiển thị với tỉ lệ 0.5 trong thế giới 16 đơn vị một ô.

const SCALE := 0.5


static func get_tex(name: String) -> Texture2D:
	return load("res://assets/%s.png" % name)


static func get_img(name: String) -> Image:
	var i := get_tex(name).get_image()
	i.convert(Image.FORMAT_RGBA8)
	return i


## Ô vườn: đất khô/ướt, cây theo giống và nấc lớn (crop = "" là đất trống).
static func plot(crop: String, stage: int, watered: bool) -> ImageTexture:
	var i := get_img("soil_wet" if watered else "soil_dry")
	var rim := Color("4a2c18")
	for r in [Rect2i(0, 0, 32, 1), Rect2i(0, 31, 32, 1), Rect2i(0, 0, 1, 32), Rect2i(31, 0, 1, 32)]:
		i.fill_rect(r, rim)
	if crop != "":
		var plant := get_img("crop_%s_%d" % [crop, stage])
		var at := Vector2i((32 - plant.get_width()) / 2, maxi(0, 29 - plant.get_height()))
		i.blend_rect(plant, Rect2i(Vector2i.ZERO, plant.get_size()), at)
	return ImageTexture.create_from_image(i)


## Một khóm ruộng 2×2 ô: đất hoang (mọc cỏ), đất đã khai, ruộng ngập nước, rồi có lúa.
static var _rice := {}


static func rice(tilled: bool, flooded: bool, stage: int) -> ImageTexture:
	var key := "%s%s%d" % [tilled, flooded, stage]
	if not _rice.has(key):
		var i := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
		if not tilled:
			var weed := get_img("co")
			for at in [Vector2i(6, 8), Vector2i(38, 14), Vector2i(18, 36), Vector2i(44, 44)]:
				i.blend_rect(weed, Rect2i(Vector2i.ZERO, weed.get_size()), at)
		else:
			var ground := get_img("water" if flooded else "soil_dry")
			for n in 4:
				i.blit_rect(ground, Rect2i(0, 0, 32, 32), Vector2i(n % 2, n / 2) * 32)
			if flooded:
				for y in 64:
					for x in 64:
						i.set_pixel(x, y, i.get_pixel(x, y).lerp(Color("8a9a5a"), 0.6))
			i.fill_rect(Rect2i(0, 0, 64, 1), Color("6a4a2a"))
			i.fill_rect(Rect2i(0, 0, 1, 64), Color("6a4a2a"))
		if stage >= 0:
			var plant := get_img("crop_lua_%d" % stage)
			for n in 4:
				var at := Vector2i((n % 2) * 32 + (32 - plant.get_width()) / 2, (n / 2) * 32 + maxi(0, 29 - plant.get_height()))
				i.blend_rect(plant, Rect2i(Vector2i.ZERO, plant.get_size()), at)
		_rice[key] = ImageTexture.create_from_image(i)
	return _rice[key]
