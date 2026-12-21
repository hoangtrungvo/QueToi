extends Node
## Ghép cảnh truyện, làng, nhân vật, ngày đêm, tương tác và giao diện.
## Chụp ảnh thử: Godot --path . -- --shot=<file.png> --weather=nang|gio|mua|giong|suong view=title|create|intro|village|field|market|ben|night|bai|talk|journal|map|choice|female|room|bag|pause|fish|rain

const Art := preload("res://scripts/art.gd")
const Ui := preload("res://scripts/ui.gd")
const Game := preload("res://scripts/game.gd")
const Story := preload("res://scripts/story.gd")
const World := preload("res://scripts/world.gd")
const Cutscene := preload("res://scripts/cutscene.gd")
const Save := preload("res://scripts/save.gd")
const Sound := preload("res://scripts/sound.gd")
const Fx := preload("res://scripts/fx.gd")
const Fishing := preload("res://scripts/fishing.gd")
const Interior := preload("res://scripts/interior.gd")
const Minimap := preload("res://scripts/minimap.gd")
const Weather := preload("res://scripts/weather.gd")
const Region := preload("res://scripts/region.gd")
const Villages := preload("res://scripts/villages.gd")

## Thanh đồ, phím 1–7.
const TOOLS := [["tay", "Tay"], ["cuoc", "Cuốc"], ["binh", "Bình tưới"], ["liem", "Liềm"], ["hat", "Hạt giống"], ["can", "Cần câu"], ["xeng", "Xẻng"]]
const BAG_ORDER := ["rau", "cai", "ot", "bi", "catim", "lua", "ca", "caro", "catre", "cachep", "trung", "canh", "cagiong", "beo", "anh", "giapha", "mo", "so", "den"]
## Ngắm đồ vật: [ban ngày, ban đêm].
const LOOKS := {
	"x_gieng": ["Giếng làng, gàu treo lủng lẳng.", "Đáy giếng có ai đang thở."],
	"x_cong": ["Cổng làng rêu phong. Chữ trên vòm đã mờ, chỉ còn đọc được chữ VỌNG.", "Ngoài cổng không còn đường. Chỉ có nước."],
	"x_dinh": ["Cột đình lên nước bóng loáng. Mùi nhang và gỗ cũ.", "Trong đình có tiếng người họp, mà cửa khoá."],
	"x_chua": ["Chuông chùa im, lư hương còn ấm.", "Đèn chùa là thứ duy nhất không chớp."],
	"x_da": ["Cây đa trăm tuổi, rễ buông như tóc. Người ta buộc dải đỏ cầu may.", "Đếm được ba mươi bảy dải đỏ. Không, ba mươi tám."],
	"x_thuyen": ["Thuyền nan úp mạn, còn mùi cá.", "Thuyền tự xoay mũi về phía xóm Bãi."],
	"x_khiem": ["Cửa nhà cụ Khiêm đóng im ỉm, then cài trong.", "Sau cửa có tiếng ai gọi khẽ một tên đàn bà."],
	"x_sau": ["Xưởng mộc thơm mùi mùn cưa. Mấy cỗ áo quan dựng ở góc.", "Tiếng đục đều đều, mà bác Sáu đã ngủ."],
	"x_lanh": ["Lá thuốc phơi đầy nong.", "Trong nhà có tiếng trẻ khóc. Bà Mụ ở một mình."],
	"x_nha1": ["Nhà hàng xóm đang kho cá.", "Cửa mở toang, giường trống."],
	"x_nha2": ["Trẻ con trong nhà đang ê a đánh vần.", "Cả nhà ra bến cả rồi."],
	"x_nha3": ["Nhà bỏ không, mạng nhện giăng kín. Ai từng ở đây?", "Đèn trong nhà hoang sáng lên rồi tắt."],
	"x_quan": ["Sạp bên chất đầy rổ rá.", "Rổ rá ướt sũng."],
	"x_rom": ["Đống rơm thơm mùi nắng. Hồi bé hay chui vào ngủ.", "Trong đống rơm có một chỗ lõm vừa bằng đứa trẻ."],
	"x_chum": ["Chum nước mưa mát lạnh.", "Mặt nước trong chum không soi ra bạn."],
}

const AUTOSAVE_SECONDS := 30.0
const SPEED := 72.0
const RUN := 1.8
## Số giây thật cho một giờ trong game.
const HOUR_SECONDS := 22.0
## Quá giờ này thì gục ngủ.
const LATE := 26.0
## Áo: nâu, chàm, xanh lá, đỏ gạch (độ lệch màu so với ảnh gốc).
const SHIRTS := [["Nâu", 0.0, 1.0, 1.0], ["Chàm", 0.55, 1.0, 0.9], ["Lá", 0.22, 0.9, 1.0], ["Đỏ", -0.07, 1.25, 1.1]]
const ANIMAL_LINES := {"cho": "Gâu! Ban đêm nó chỉ sủa về phía sông.", "meo": "Meo. Nó nhìn chăm chăm vào khoảng trống sau lưng mình.",
	"trau": "Con trâu thở phì phò, đuôi phe phẩy.", "ga": "Cục tác! Cả đàn chạy toán loạn.",
	"gieng": "Nước giếng trong vắt. Soi xuống, thấy sau lưng mình có thêm một cái bóng nhỏ."}
const WHISPERS := ["\"{ten} ơi...\"", "\"Mõ đâu?\"", "\"Lạnh quá...\"", "\"Gọi tên tôi đi.\"", "Có tiếng chân lội nước sau lưng."]

var game := Game.new()
var save_path := Save.PATH
var since_save := 0.0
var title: CanvasLayer
var world: Node2D
## Đang ở đâu: "home" là Trúc Vọng, còn lại là mã làng xa trong villages.gd.
var here := "home"
var chat_n := {}
var player: Sprite2D
var camera := Camera2D.new()
var tint := CanvasModulate.new()
var player_light: PointLight2D
var sound: Node
var frames := {}
var idle_t := 0.0
var facing := "down"
var walk := 0.0
var hour := 7.0
var fishing := ""
var fish_time := 0.0
var sleeping := false
var in_scene := false
var queue: Array = []
var tool := "tay"
## Đang giữa động tác thì chưa làm việc khác.
var acting := 0.0
var room: CanvasLayer
var reel_game: Control
var cast_nodes: Array = []
var sky: CanvasLayer
## Ép thời tiết để chụp thử; để trống thì theo ngày.
var forced_weather := ""
var bugs: Array = []
var slots: Array = []
var journal_tab := 0
## Các nút của menu đang mở, bấm phím số theo thứ tự.
var options: Array = []
var menu := CanvasLayer.new()
var whisper_wait := 8.0
var toast_time := 0.0

var hud := CanvasLayer.new()
var stats := {}
var chapter_label: Label
var tasks: Label
var prompt: Label
var toast: Label
var dialog: PanelContainer
var face: TextureRect
var speaker: Label
var dialog_text: Label
var journal: PanelContainer
var journal_scroll: ScrollContainer
var journal_list := VBoxContainer.new()
var fade := ColorRect.new()
## Tham số dòng lệnh (chụp ảnh): --zoom= --at=x,y --hour= --vw= --vh=
var cli := {}


func _ready() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv: PackedStringArray = a.trim_prefix("--").split("=")
		args[kv[0]] = kv[1] if kv.size() > 1 else ""
	cli = args
	if args.has("vw"):
		get_window().content_scale_size = Vector2i(int(args.vw), int(args.get("vh", int(args.vw) * 9 / 16)))
	var view: String = args.get("view", "")
	forced_weather = args.get("weather", "")
	if view != "" or args.has("shot"):
		save_path = ""
	sound = Sound.new()
	add_child(sound)
	menu.layer = 6
	add_child(menu)
	if view == "" or view == "title":
		if view == "title" or not Save.read(save_path).is_empty():
			_show_title()
		else:
			_show_create()
	elif view == "create":
		_show_create()
	elif view == "intro":
		_play_scene(Story.INTRO, func() -> void: pass)
	else:
		game.female = view == "female"
		_start_village()
		_setup_view(view)
	if args.has("shot"):
		await get_tree().create_timer(2.0).timeout
		get_viewport().get_texture().get_image().save_png(args.shot)
		get_tree().quit()


func _fill(text: String) -> String:
	return Story.fill(text, game.female)


# ───────── Menu: tiêu đề, tạo nhân vật, chợ, lựa chọn ─────────

func _menu(heading: String, list: Array, pos: Vector2, width := 260) -> VBoxContainer:
	_close_menu()
	var panel := Ui.panel(menu)
	panel.position = pos
	panel.custom_minimum_size = Vector2(width, 0)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	panel.add_child(col)
	col.add_child(Ui.label(heading))
	for n in list.size():
		var b := Button.new()
		b.text = "%d. %s" % [n + 1, list[n][0]]
		# menu dài thì nút dẹt lại cho vừa màn hình
		if list.size() > 6:
			for state in ["normal", "hover", "pressed", "disabled"]:
				var flat: StyleBox = Ui.theme().get_stylebox(state, "Button").duplicate()
				flat.content_margin_top = 7
				flat.content_margin_bottom = 7
				b.add_theme_stylebox_override(state, flat)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.disabled = list[n].size() > 2 and not list[n][2]
		b.pressed.connect(list[n][1])
		col.add_child(b)
		options.append(b)
	return col


func _close_menu() -> void:
	options = []
	for child in menu.get_children():
		menu.remove_child(child)
		child.queue_free()


func _show_title() -> void:
	title = CanvasLayer.new()
	add_child(title)
	var picture := Sprite2D.new()
	picture.centered = false
	picture.texture = Art.get_tex("scene_night")
	title.add_child(picture)
	_menu("QUÊ TÔI", [["Chơi tiếp", _continue], ["Chơi mới", _restart]], Vector2(30, 40), 200)


func _close_title() -> void:
	if title != null:
		title.queue_free()
		title = null
	_close_menu()


func _restart() -> void:
	Save.backup(save_path)
	_close_title()
	_show_create()


func _show_create() -> void:
	var col := _menu("Bạn là ai?", [
		["Đổi: " + ("Nữ (Thương)" if game.female else "Nam (Thành)"), func() -> void:
			game.female = not game.female
			_show_create()],
		["Đổi áo: " + SHIRTS[game.shirt][0], func() -> void:
			game.shirt = (game.shirt + 1) % SHIRTS.size()
			_show_create()],
		["Về quê", _new_game],
	], Vector2(220, 40), 200)
	var preview := TextureRect.new()
	preview.texture = _hero_frame("down", 0)
	preview.custom_minimum_size = Vector2(0, 110)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	col.add_child(preview)


func _new_game() -> void:
	_close_menu()
	_play_scene(Story.INTRO, func() -> void:
		_start_village()
		_say(["Cổng làng Trúc Vọng. Nắng vàng, rơm thơm. Bà đang đợi trước hiên.", "(WASD đi · Shift chạy · E tương tác · J sổ tay · Q đổi giống)"]))


func _continue() -> void:
	var data := Save.read(save_path)
	_close_title()
	game.load_dict(data.get("game", {}))
	_start_village()
	hour = float(data.get("hour", 7.0))
	var at := Vector2(float(data.get("x", player.position.x)), float(data.get("y", player.position.y)))
	if world.walkable(at):
		player.position = at
	_refresh_plots()


func save_game() -> bool:
	if save_path == "" or player == null:
		return false
	since_save = 0.0
	# đang ở làng xa thì lưu chỗ đứng trước cổng Trúc Vọng
	var at := player.position if here == "home" else Vector2(8.0, 31.0) * World.T
	return Save.write(save_path, {"game": game.to_dict(), "hour": hour, "x": at.x, "y": at.y})


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()


# ───────── Dựng làng và giao diện ─────────

## Khung hình nhân vật theo giới tính, áo được đổi màu trên các điểm ảnh nâu đỏ của áo.
func _hero_frame(dir: String, step: int) -> Texture2D:
	var name := "hero%s_%s_%d" % ["_nu" if game.female else "", dir, step]
	if game.shirt == 0:
		return Art.get_tex(name)
	var img := Art.get_img(name)
	var shirt: Array = SHIRTS[game.shirt]
	for y in range(int(img.get_height() * 0.45), int(img.get_height() * 0.8)):
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			# áo nâu: sắc cam đỏ, đậm vừa; da sáng hơn và viền tối hơn nên giữ nguyên
			if c.a > 0.5 and c.h > 0.01 and c.h < 0.11 and c.s > 0.45 and c.v > 0.25 and c.v < 0.68:
				img.set_pixel(x, y, Color.from_hsv(fposmod(c.h + shirt[1], 1.0), minf(c.s * shirt[2], 1.0), minf(c.v * shirt[3], 1.0)))
	return ImageTexture.create_from_image(img)


func _start_village() -> void:
	world = World.new()
	add_child(world)
	for f in ["down", "up", "side"]:
		frames[f] = []
		for step in 3:
			frames[f].append(_hero_frame(f, step))
	player = world.put(frames.down[0], World.START)
	camera.zoom = Vector2(2, 2)
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = world.W * World.T
	camera.limit_bottom = world.H * World.T
	player.add_child(camera)
	camera.make_current()
	add_child(tint)
	player_light = _light(player, Vector2(0, -24), 1.6, Color(0.95, 0.72, 0.55))
	world.lights.clear()
	for p in world.lamp_points:
		world.lights.append(_light(world, p, 1.0, Color(0.95, 0.5, 0.22)))
	game.is_water = func(c: Vector2i) -> bool: return world.is_water(c.x, c.y)
	game.update_water()
	_build_hud()
	sky = Weather.new()
	sky.thunder.connect(func() -> void: sound.play("sam"))
	add_child(sky)
	add_child(preload("res://scripts/grade.gd").new())
	bugs = [Fx.fireflies(world, Vector2(10, 16) * World.T, Vector2(60, 110)),
		Fx.fireflies(world, Vector2(30, 20) * World.T, Vector2(90, 70)),
		Fx.fireflies(world, Vector2(34, 46) * World.T, Vector2(260, 40))]
	_refresh_plots()


## Sang một làng khác (hoặc về nhà): dựng lại thế giới quanh người chơi.
func _go(id: String, at := Vector2.ZERO) -> void:
	var old := world
	here = id
	world = World.new() if id == "home" else Region.new(id)
	add_child(world)
	player.get_parent().remove_child(player)
	world.objects.add_child(player)
	player.position = at if at != Vector2.ZERO else Vector2(Villages.DEFS[id].start) * World.T
	camera.limit_right = world.W * World.T
	camera.limit_bottom = world.H * World.T
	camera.reset_smoothing()
	old.queue_free()
	for p in world.lamp_points:
		world.lights.append(_light(world, p, 1.0, Color(0.95, 0.5, 0.22)))
	if id == "home":
		game.update_water()
		bugs = [Fx.fireflies(world, Vector2(10, 16) * World.T, Vector2(60, 110)),
			Fx.fireflies(world, Vector2(30, 20) * World.T, Vector2(90, 70)),
			Fx.fireflies(world, Vector2(34, 46) * World.T, Vector2(260, 40))]
	else:
		bugs = [Fx.fireflies(world, Vector2(world.W, world.H) * World.T * 0.5, Vector2(world.W, world.H) * World.T * 0.4)]
	_refresh_plots()
	slot_reset()


func slot_reset() -> void:
	world.slot = -1


func _light(parent: Node, pos: Vector2, size: float, color: Color) -> PointLight2D:
	var grad := Gradient.new()
	grad.set_color(0, Color.WHITE)
	grad.set_color(1, Color(1, 1, 1, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 128
	tex.height = 128
	var l := PointLight2D.new()
	l.texture = tex
	l.position = pos
	# đèn là con của sprite đã thu nhỏ 0.5 thì phải phóng bù
	l.texture_scale = size
	if parent is Sprite2D:
		l.position = pos * 2.0
		l.texture_scale = size * 2.0
	l.color = color
	l.enabled = false
	parent.add_child(l)
	return l


func _build_hud() -> void:
	hud.layer = 3
	add_child(hud)
	_build_hotbar()
	var top := Ui.panel(hud)
	top.position = Vector2(4, 4)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 2)
	top.add_child(rows)
	stats.time = Ui.label()
	rows.add_child(stats.time)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	rows.add_child(row)
	for k in ["xu", "ca", "beo"]:
		row.add_child(Ui.icon("item_" + k))
		stats[k] = Ui.label()
		row.add_child(stats[k])
	var todo := Ui.panel(hud)
	todo.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	todo.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	todo.offset_top = 4
	todo.offset_right = -4
	var col := VBoxContainer.new()
	todo.add_child(col)
	chapter_label = Ui.label()
	chapter_label.add_theme_color_override("font_color", Color("a0391f"))
	col.add_child(chapter_label)
	tasks = Ui.label()
	tasks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tasks.custom_minimum_size = Vector2(190, 0)
	col.add_child(tasks)

	var hint := Ui.panel(hud)
	hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	hint.grow_horizontal = Control.GROW_DIRECTION_BOTH
	hint.grow_vertical = Control.GROW_DIRECTION_BEGIN
	hint.offset_bottom = -44
	prompt = Ui.label()
	hint.add_child(prompt)

	toast = Ui.label()
	toast.position = Vector2(0, 90)
	toast.size = Vector2(640, 20)
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast.add_theme_color_override("font_color", Color("cfe8ff"))
	toast.add_theme_color_override("font_outline_color", Color.BLACK)
	toast.add_theme_constant_override("outline_size", 4)
	toast.theme = Ui.theme()
	toast.visible = false
	hud.add_child(toast)

	dialog = Ui.panel(hud)
	dialog.position = Vector2(60, 222)
	dialog.custom_minimum_size = Vector2(520, 92)
	var talk_row := HBoxContainer.new()
	talk_row.add_theme_constant_override("separation", 8)
	dialog.add_child(talk_row)
	face = Ui.icon("face_thanh")
	face.custom_minimum_size = Vector2(56, 56)
	talk_row.add_child(face)
	var talk_col := VBoxContainer.new()
	talk_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	talk_row.add_child(talk_col)
	speaker = Ui.label()
	speaker.add_theme_color_override("font_color", Color("a0391f"))
	talk_col.add_child(speaker)
	dialog_text = Ui.label()
	dialog_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog_text.custom_minimum_size = Vector2(420, 0)
	talk_col.add_child(dialog_text)
	dialog.visible = false

	journal = Ui.panel(hud)
	journal.position = Vector2(70, 30)
	journal_scroll = ScrollContainer.new()
	journal_scroll.custom_minimum_size = Vector2(480, 280)
	journal_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	journal.add_child(journal_scroll)
	journal_list.add_theme_constant_override("separation", 6)
	journal_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	journal_scroll.add_child(journal_list)
	journal.visible = false

	fade.color = Color(0, 0, 0, 0)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(fade)


func _setup_view(view: String) -> void:
	# v_<làng>: nhìn toàn làng; w_<làng>: cận cảnh chỗ vào làng
	if view.begins_with("v_") or view.begins_with("w_"):
		_go(view.substr(2))
		if cli.has("hour"):
			hour = float(cli.hour)
		if cli.has("at"):
			var xy: PackedStringArray = str(cli.at).split(",")
			player.position = Vector2(float(xy[0]), float(xy[1])) * World.T
		if view.begins_with("v_"):
			if not cli.has("at"):
				player.position = Vector2(world.W, world.H) * World.T * 0.5
			camera.zoom = Vector2.ONE * float(cli.get("zoom", 0.55))
			camera.limit_left = -999
			camera.limit_top = -999
			camera.limit_right = 99999
			camera.limit_bottom = 99999
		elif cli.has("zoom"):
			camera.zoom = Vector2.ONE * float(cli.zoom)
		camera.reset_smoothing()
		return
	var at := {"village": Vector2(33, 31), "field": Vector2(12, 24), "market": Vector2(41, 39), "ben": Vector2(61, 33),
		"night": Vector2(60, 31), "bai": Vector2(78, 41), "talk": Vector2(17, 21), "journal": Vector2(17, 21),
		"choice": Vector2(64, 34), "female": Vector2(17, 22), "fish": Vector2(65.4, 34), "rain": Vector2(17, 24),
		"rice": Vector2(34, 51)}
	player.position = at.get(view, Vector2(17.5, 21)) * World.T
	if view in ["field", "rain"]:
		for i in Game.GARDEN:
			var crop: String = ["rau", "cai", "ot", "catim"][i / 4]
			game.plots[i] = {"till": i % 7 != 6, "crop": "" if i % 7 >= 5 else crop, "age": mini(i % 4, Game.CROPS[crop].days), "watered": i % 3 == 0}
		_refresh_plots()
		if view == "rain":
			game.day = 3
	elif view == "rice":
		player.position = Vector2(56, 47) * World.T
		tool = "xeng"
		for x in range(57, world.river_x(46)):
			game.ditches[Vector2i(x, 46)] = true
		for n in game.clump_at.size():
			var corner: Vector2i = game.clump_at[n]
			if corner.x >= 49 and corner.y >= 47 and corner.x < 59 and corner.y < 53:
				var age := (corner.x / 2 + corner.y / 2) % 5 - 1
				game.plots[Game.GARDEN + n] = {"till": true, "crop": "" if age < 0 else "lua", "age": maxi(age, 0), "watered": false}
		game.update_water()
		_refresh_plots()
	elif view in ["night", "bai"]:
		hour = 22.0
		game.step = 12
	elif view == "talk":
		_say(Story.STEPS[0].lines)
	elif view == "journal":
		game.step = 30
		game.clues = Story.CLUES.keys()
		journal.visible = true
		_refresh_journal()
	elif view == "choice":
		game.step = Story.STEPS.size() - 1
		_show_choices()
	elif view == "room":
		_enter_house()
		room.feet = Vector2(225, 230)
	elif view == "bag":
		for k in BAG_ORDER:
			game.add_raw(k, randi_range(1, 9))
		_show_bag()
	elif view == "pause":
		_show_pause()
	elif view == "map":
		_refresh_state()
		_show_map()
	elif view == "fish":
		_cast()
		fishing = "bite"
		_hook()
		reel_game.progress = 0.9


# ───────── Cảnh, thoại ─────────

func _play_scene(pages: Array, after: Callable) -> void:
	in_scene = true
	hud.visible = false
	var cut := Cutscene.new()
	cut.pages = pages.map(func(p: Array) -> Array:
		var picture: String = p[0]
		if game.female and picture in ["scene_return", "scene_flood"]:
			picture += "_nu"
		return [picture, _fill(p[1])])
	cut.finished.connect(func() -> void:
		in_scene = false
		hud.visible = true
		after.call())
	add_child(cut)


func _say(lines: Array) -> void:
	queue = lines.duplicate()
	_next_line()


func _next_line() -> void:
	if queue.is_empty():
		dialog.visible = false
		return
	var line: String = queue.pop_front()
	var who := line.get_slice(":", 0)
	var known := Story.NAMES.has(who)
	var text := line.substr(who.length() + 1) if known else line
	speaker.text = _fill(Story.NAMES[who]) if known else ""
	speaker.visible = known
	face.visible = known
	if known:
		var picture := "face_" + who
		if who == "toi":
			picture = "face_thuong" if game.female else "face_thanh"
		face.texture = Art.get_tex(picture)
	dialog_text.text = _fill(text)
	dialog.visible = true


func _show_toast(text: String, seconds := 2.5) -> void:
	toast.text = _fill(text)
	toast.visible = true
	toast_time = seconds


## Món đồ nảy lên trên đầu nhân vật.
func _pop(names: Array) -> void:
	for n in names.size():
		var s := Sprite2D.new()
		s.texture = Art.get_tex("item_" + names[n])
		s.scale = Vector2.ONE * Art.SCALE
		s.position = player.position + Vector2((n - (names.size() - 1) / 2.0) * 12.0, -34)
		s.z_index = 10
		world.add_child(s)
		var t := s.create_tween()
		t.tween_property(s, "position:y", s.position.y - 12.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_interval(0.5)
		t.tween_property(s, "modulate:a", 0.0, 0.25)
		t.tween_callback(s.queue_free)


# ───────── Vòng lặp ─────────

func _busy() -> bool:
	return in_scene or not options.is_empty() or dialog.visible or journal.visible or sleeping or fishing != "" or acting > 0.0


## Điểm mà bước truyện hiện tại đang chờ, "" nếu phải đợi qua đêm.
func _wanted() -> String:
	return "" if game.waiting() or game.current().is_empty() else game.current().at


func _weather() -> String:
	return forced_weather if forced_weather != "" else Game.weather(game.day)


func _raining() -> bool:
	return _weather() in ["mua", "giong"]


func _refresh_state() -> void:
	var now := fmod(hour, 24.0)
	var night := Game.is_night(now)
	var wanted := "" if night and not game.current().get("night", false) else _wanted()
	world.follow_schedule(now)
	world.set_state(night, wanted, game.chapter())
	world.set_mark(wanted)
	var flicker := 1.0 + sin(Time.get_ticks_msec() * 0.011) * 0.06 + sin(Time.get_ticks_msec() * 0.029) * 0.04
	for l in world.lights:
		l.enabled = hour >= 17.5
		l.energy = flicker
	player_light.enabled = hour >= 18.0
	# trắng trong ban ngày, cam lúc chiều, xanh đen về đêm; mưa thì xám
	var c := Color.WHITE.lerp(Color(1.0, 0.74, 0.55), clampf((hour - 16.0) / 2.0, 0.0, 1.0))
	c = c.lerp(Color(0.13, 0.19, 0.32), clampf((hour - 18.0) / 1.5, 0.0, 1.0))
	var today := _weather()
	c *= {"mua": Color(0.68, 0.73, 0.82), "giong": Color(0.5, 0.53, 0.68), "suong": Color(0.9, 0.93, 0.96)}.get(today, Color.WHITE)
	tint.color = c * world.tint
	sky.visible = room == null
	sky.apply(today, now, clampf((hour - 18.0) / 1.5, 0.0, 1.0), camera.get_screen_center_position(), get_process_delta_time(), game.chapter() >= 2)
	world.sway.set_shader_parameter("wind", {"gio": 2.6, "mua": 1.6, "giong": 3.5, "suong": 0.4}.get(today, 1.0))
	for b in bugs:
		b.emitting = hour >= 18.0 and not _raining() and today != "gio"
		b.visible = b.emitting
	sound.set_state(night, _raining(), today in ["gio", "giong"])


func _process(delta: float) -> void:
	if player == null:
		return
	since_save += delta
	acting = maxf(0.0, acting - delta)
	if since_save >= AUTOSAVE_SECONDS and not _busy():
		save_game()
	if toast_time > 0.0:
		toast_time -= delta
		toast.visible = toast_time > 0.0
	_refresh_state()
	if not _busy():
		hour += delta / HOUR_SECONDS
		_move(delta)
		_ambience(delta)
		if room == null:
			world.update_walkers(delta, player.position)
			var night := Game.is_night(fmod(hour, 24.0))
			if night and game.chapter() >= 2 and here == "home":
				if world.update_night(delta, player.position):
					_caught()
				whisper_wait -= delta
				if whisper_wait <= 0.0:
					whisper_wait = randf_range(9.0, 18.0)
					_show_toast(WHISPERS.pick_random())
			_tutorial()
		if hour >= LATE and not sleeping:
			_faint("Mắt díp lại giữa đường. Tỉnh ra đã thấy nằm trên chõng tre.")
	if room != null:
		room.show_frame(player.texture, player.flip_h, Game.is_night(fmod(hour, 24.0)))
	if fishing in ["wait", "bite"]:
		fish_time -= delta
		if fish_time <= 0.0:
			if fishing == "wait":
				fishing = "bite"
				sound.play("can")
				_show_toast("CẮN CÂU! Bấm E ngay!", 0.9)
				_splash()
				fish_time = 0.9
			else:
				_stop_fishing()
				_say(["Cá chạy mất rồi."])
	_refresh_hud()


## Lời nhắc hiện một lần khi lần đầu gặp.
func _tutorial() -> void:
	var id: String = world.nearest_spot(player.position).get("id", "")
	var tips := [["ruong", id.begins_with("plot") and int(id.substr(4)) >= Game.GARDEN, "Đất hoang: cuốc để khai, cầm xẻng (7) đào mương từ sông hoặc ao vào, có nước mới cấy."],
		["vuon", id.begins_with("plot"), "E làm đúng việc ô đất cần. Phím 1–7 chọn dụng cụ, Q đổi giống."],
		["nuoc", id in ["cau", "cau_ao"], "Bấm E để quăng câu."],
		["qua", Game.LIKES.has(id), "Bấm G để tặng quà. Đúng món họ thích được gấp đôi."],
		["dem", Game.is_night(fmod(hour, 24.0)), "Đêm xuống: ở gần đèn. Esc mở menu, M xem bản đồ."]]
	for tip in tips:
		if tip[1] and not game.seen.has(tip[0]):
			game.seen.append(tip[0])
			_show_toast(tip[2], 5.0)
			return


func _move(delta: float) -> void:
	var dir := Vector2(
		float(_down(KEY_D, KEY_RIGHT)) - float(_down(KEY_A, KEY_LEFT)),
		float(_down(KEY_S, KEY_DOWN)) - float(_down(KEY_W, KEY_UP))).normalized()
	var run := RUN if Input.is_physical_key_pressed(KEY_SHIFT) else 1.0
	if dir == Vector2.ZERO:
		walk = 0.0
	else:
		facing = "side" if dir.x != 0 else ("up" if dir.y < 0 else "down")
		player.flip_h = dir.x < 0
		var before := int(walk)
		walk += delta * 9.0 * (1.4 if run > 1.0 else 1.0)
		if room != null:
			room.move(dir * SPEED * 2.0 * delta * run)
		else:
			var step := dir * SPEED * delta * run
			for axis in [Vector2(step.x, 0), Vector2(0, step.y)]:
				if world.walkable(player.position + axis):
					player.position += axis
			# bụi chân khi chạy
			if run > 1.0 and int(walk) != before and int(walk) % 2 == 0:
				Fx.burst(world, player.position, Color(0.8, 0.68, 0.48, 0.8), 4, 18.0)
	var tex: Texture2D = frames[facing][0 if walk == 0.0 else [1, 0, 2, 0][int(walk) % 4]]
	player.texture = tex
	player.offset.y = -tex.get_height() / 2.0
	# thở khi đứng yên, nhún theo bước khi đi, nghiêng người khi chạy
	idle_t += delta
	if walk == 0.0:
		player.scale = Vector2(Art.SCALE, Art.SCALE * (1.0 + 0.015 * sin(idle_t * 2.4)))
		player.rotation = 0.0
	else:
		var hop := absf(sin(walk * 1.5))
		player.scale = Vector2(Art.SCALE * (1.0 + 0.02 * hop), Art.SCALE * (1.0 - 0.025 * hop))
		player.rotation = (0.06 if run > 1.0 else 0.0) * (-1.0 if player.flip_h else 1.0) * (0.0 if facing != "side" else 1.0)


func _down(a: Key, b: Key) -> bool:
	return Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b)


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var key: Key = event.physical_keycode
	if not options.is_empty():
		var n := key - KEY_1
		if n >= 0 and n < mini(options.size(), 9) and not options[n].disabled:
			sound.play("chon")
			options[n].pressed.emit()
		elif key == KEY_ESCAPE and player != null:
			_close_menu()
		return
	if player == null or in_scene or sleeping or reel_game != null:
		return
	if journal.visible:
		if key in [KEY_J, KEY_ESCAPE]:
			journal.visible = false
		elif key in [KEY_W, KEY_UP, KEY_S, KEY_DOWN]:
			journal_scroll.scroll_vertical += -40 if key in [KEY_W, KEY_UP] else 40
		elif key in [KEY_A, KEY_LEFT, KEY_D, KEY_RIGHT]:
			journal_tab = posmod(journal_tab + (-1 if key in [KEY_A, KEY_LEFT] else 1), 3)
			_refresh_journal()
		return
	if key == KEY_F5:
		if save_game():
			_show_toast("Đã lưu")
	elif key == KEY_ESCAPE:
		if dialog.visible or fishing != "":
			dialog.visible = false
			queue = []
			_stop_fishing()
		else:
			_show_pause()
	elif key in [KEY_E, KEY_SPACE]:
		if dialog.visible:
			_next_line()
		elif fishing != "":
			_hook()
		elif acting <= 0.0:
			if room != null:
				_room_interact()
			elif tool == "xeng" and not Story.NAMES.has(world.nearest_spot(player.position).get("id", "")):
				_dig(_facing_cell())
			else:
				_interact()
	elif _busy():
		return
	elif key >= KEY_1 and key < KEY_1 + TOOLS.size():
		_set_tool(TOOLS[key - KEY_1][0])
	elif key == KEY_J:
		journal.visible = true
		_refresh_journal()
	elif key in [KEY_I, KEY_TAB]:
		_show_bag()
	elif key == KEY_M:
		_show_map()
	elif key == KEY_G:
		_show_gifts()
	elif key == KEY_Q:
		game.next_seed()
		_set_tool("hat")


func _set_tool(id: String) -> void:
	tool = id
	sound.play("chon")
	if id == "hat":
		_show_toast("Giống rau đang cầm: " + Game.CROPS[game.seed_crop].name + " (Q đổi)", 1.8)


# ───────── Tương tác ─────────

func _interact() -> void:
	var s: Dictionary = world.nearest_spot(player.position)
	if s.is_empty():
		return
	var id: String = s.id
	var now := fmod(hour, 24.0)
	if id.begins_with("plot"):
		_use_plot(int(id.substr(4)))
		return
	if id == "di":
		_travel_menu()
		return
	if world.info.has(id):
		_village_spot(s)
		return
	if id == "nha":
		_enter_house()
		return
	if id in ["cau", "cau_ao"]:
		_cast()
		return
	var result := game.try_step(id, now)
	if result.has("step"):
		_run_step(result.step)
		return
	if Story.NAMES.has(id):
		_talk(id, result.get("hint", ""))
	elif result.has("hint"):
		if id == "quan":
			_shop()
		elif id == "ao":
			_say([game.use_pond()])
		else:
			_say([result.hint])
	else:
		match id:
			"ao":
				_say([game.use_pond()])
				Fx.burst(world, Vector2(27, 20.5) * World.T, Color("bfe8f0"))
				sound.play("nuoc")
			"quan": _shop()
			"chuong":
				_say([game.use_coop()])
				Fx.burst(world, player.position + Vector2(0, -10), Color("e8c860"))
				sound.play("hat")
			"beo":
				if game.gather_beo():
					_pop(["beo", "beo"])
					Fx.burst(world, s.pos, Color("7cc84a"))
					sound.play("nuoc")
				else:
					_say(["Hôm nay vớt đủ rồi, để bèo còn mọc."])
			"ben": _say(["Sông Vọng phẳng lặng, nước đục ngầu." if not Game.is_night(now) else "Mặt sông đen như mực. Đừng nhìn lâu."])
			"bia": _say(["Bia công đức. Rêu phủ lỗ chỗ."])
			"mo_danh": _say(["Cái giá treo mõ để không."])
			"mieu": _say(["Bát hương đầy chân nhang cũ."])
			"bai": _say(["Nền nhà lẫn trong cỏ. Ai từng ở đây?"])
			"banthoi": _say(["Bàn thờ nhỏ ngoài hiên, ba chén nước. Nhà chỉ còn hai người."])
			_:
				if ANIMAL_LINES.has(id):
					_say([ANIMAL_LINES[id]])
				elif LOOKS.has(id):
					_say([LOOKS[id][1 if Game.is_night(now) else 0]])


# ───────── Đi xa, làng khác ─────────

func _travel_cost(a: String, b: String) -> float:
	var ha: float = 0.0 if a == "home" else Villages.DEFS[a].hours
	var hb: float = 0.0 if b == "home" else Villages.DEFS[b].hours
	return maxf(3.0, absf(ha - hb) if a != "home" and b != "home" else ha + hb)


func _travel_menu() -> void:
	var list: Array = []
	var ids: Array = ["home"] + Villages.ORDER
	for id in ids:
		if id == here:
			continue
		var cost: float = _travel_cost(here, id)
		var name: String = "Trúc Vọng (về nhà)" if id == "home" else Villages.DEFS[id].name
		var detail: String = "" if id == "home" else "  ·  " + Villages.DEFS[id].region
		var late: bool = hour + cost >= 23.0 and id != "home"
		list.append(["%s%s%s  ·  %d giờ%s" % [name, " ✓" if game.visited.has(id) else "", detail, int(cost), "  (khuya quá)" if late else ""],
			_travel.bind(id), not late])
	list.append(["Ở lại", _close_menu])
	_menu("Đi đâu?  ·  bây giờ %02d:%02d" % [int(fmod(hour, 24.0)), int(fmod(hour, 1.0) * 6) * 10], list, Vector2(40, 18), 560)


func _travel(id: String) -> void:
	_close_menu()
	var cost: float = _travel_cost(here, id)
	sleeping = true
	var t := create_tween()
	t.tween_property(fade, "color:a", 1.0, 0.6)
	t.tween_callback(func() -> void:
		hour += cost
		_go(id, Vector2(8.0, 31.0) * World.T if id == "home" else Vector2.ZERO)
		sound.play("chon"))
	t.tween_interval(0.3)
	t.tween_property(fade, "color:a", 0.0, 0.6)
	t.tween_callback(func() -> void:
		sleeping = false
		if id == "home":
			_say(["Về tới cổng Trúc Vọng khi trời đã dịu."])
		else:
			var d: Dictionary = Villages.DEFS[id]
			var lines := [d.name + ". " + d.region + "."]
			if not game.visited.has(id):
				game.visited.append(id)
				game.coins += 10
				lines.append("Người làng mừng khách lạ, biếu 10 đồng lộc đường. (Làng đã ghé: %d/%d)" % [game.visited.size(), Villages.ORDER.size()])
			_say(lines))


func _village_spot(s: Dictionary) -> void:
	var inf: Dictionary = world.info[s.id]
	var night := Game.is_night(fmod(hour, 24.0))
	match inf.type:
		"gate":
			_travel_menu()
		"look":
			_say([inf.text])
		"npc":
			var n: int = chat_n.get(s.id, 0)
			chat_n[s.id] = n + 1
			var text: String = inf.lines[n % inf.lines.size()]
			if inf.rumor != "" and n % 4 == 3:
				text = inf.rumor
			_say([inf.name + ": " + text])
		"market":
			_village_market()
		"job":
			_village_job(inf)


func _village_job(inf: Dictionary) -> void:
	var j: Dictionary = inf.job
	if Game.is_night(fmod(hour, 24.0)):
		_say(["Trời tối rồi, mai làm tiếp."])
		return
	if int(game.jobs_done.get(inf.key, -1)) == game.day:
		_say([j.done])
		return
	var ids: Array = TOOLS.map(func(t: Array) -> String: return t[0])
	if j.tool != "tay" and tool != j.tool:
		_show_toast("Việc này cần %s (phím %d)." % [TOOLS[ids.find(j.tool)][1].to_lower(), ids.find(j.tool) + 1], 2.5)
		return
	game.jobs_done[inf.key] = game.day
	var got: Array = []
	var words: Array = []
	for item in j.give:
		game.add(item, int(j.give[item]))
		for k in int(j.give[item]):
			got.append(item)
		words.append("%d %s" % [j.give[item], Game.ITEM_NAMES[item]])
	if j.tool != "tay":
		Fx.swing(player, j.tool, player.flip_h)
	Fx.burst(world, player.position + Vector2(0, -10), Color("e8c860"), 10, 30.0)
	sound.play({"liem": "liem", "can": "quang"}.get(j.tool, "hat"))
	acting = 0.4
	hour += j.hours
	_pop(got)
	_say([j.text, "Nhận: " + ", ".join(words) + "."])


func _village_market() -> void:
	var m: Dictionary = world.def.market
	var buys: Dictionary = m.buys
	var total := 0
	for k in buys:
		total += int(game.items.get(k, 0)) * ceili(Game.price(k) * float(buys[k]))
	var list: Array = [["Bán hết món làng này thích (+%d)" % total, func() -> void:
		for k in buys:
			while int(game.items.get(k, 0)) > 0:
				game.add_raw(k, -1)
				game.coins += ceili(Game.price(k) * float(buys[k]))
		sound.play("duoc")
		_village_market(), total > 0],
		["Xem họ trả bao nhiêu", func() -> void:
			_close_menu()
			_say(["Họ mua cao: " + ", ".join(buys.keys().map(func(k: String) -> String: return "%s %d đồng" % [Game.ITEM_NAMES[k], ceili(Game.price(k) * float(buys[k]))]))])],
		["Thôi", _close_menu]]
	_menu("%s  ·  %d đồng" % [m.name, game.coins], list, Vector2(150, 90), 300)


# ───────── Trong nhà ─────────

func _enter_house() -> void:
	room = Interior.new()
	room.layer = 2
	add_child(room)
	facing = "up"
	player.texture = frames.up[0]
	room.show_frame(player.texture, false, Game.is_night(fmod(hour, 24.0)))
	sound.play("cuoc")


func _leave_house() -> void:
	if room == null:
		return
	remove_child(room)
	room.queue_free()
	room = null
	facing = "down"
	player.texture = frames.down[0]


func _room_interact() -> void:
	var s: Dictionary = room.nearest()
	if s.is_empty():
		return
	var night := Game.is_night(fmod(hour, 24.0))
	match s.id:
		"cua":
			_leave_house()
			sound.play("cuoc")
		"giuong":
			var result := game.try_step("nha", fmod(hour, 24.0))
			if result.has("step"):
				_run_step(result.step)
			else:
				_ask_sleep()
		"thotu":
			_say(["Khói hương bay thẳng. Ảnh trên bàn thờ là một người đàn ông, mặt mờ như bị ai lau đi." if not night else "Ba nén hương tắt cùng một lúc."])
		"bep":
			_say([game.cook()])
			Fx.burst(room, Vector2(530, 130), Color(1.0, 0.6, 0.2), 20, 60.0)
			sound.play("cuoc")
		"ruong": _say(["Trong rương: áo trẻ con gấp phẳng phiu, và một tờ lịch năm Thìn dừng ở rằm tháng Bảy."])
		"chumgao": _say(["Chum gạo đầy đến miệng. Bà bảo mười lăm năm nay chưa bao giờ vơi."])
		"banuoc": _say(["Ấm chè còn nóng. Có ba cái chén đã rót."])


func _run_step(step: Dictionary) -> void:
	sound.play("mo" if step.at == "mo_danh" else "duoc")
	var after := func() -> void:
		if step.get("choice", false):
			_show_choices()
			return
		var lines: Array = step.lines.duplicate()
		if step.has("clue"):
			_pop(["thu"])
			lines.append("Đã ghi vào sổ (J): " + Story.CLUES[step.clue].title)
		_say(lines)
		save_game()
	if step.has("scene"):
		_play_scene(step.scene, after)
	else:
		after.call()


func _talk(who: String, hint: String) -> void:
	if hint != "":
		var small := Story.chat(who, game.chapter())
		_say([who + ":" + (small if small != "" else "..."), hint])
		return
	var done := game.favors.size()
	var favor := game.try_favor(who)
	if favor != "":
		var lines := [who + ":" + favor]
		if game.favors.size() > done:
			lines.append("(Làng tin bạn thêm: %d/%d)" % [game.favors.size(), Story.FAVORS.size()])
		_say(lines)
		return
	var chat := Story.chat(who, game.chapter())
	_say([who + ":" + (chat if chat != "" else "...")])


func _use_plot(i: int) -> void:
	var need := game.need_tool(i)
	if need == "":
		_show_toast(_plot_label(i) if i >= Game.GARDEN else "Đã tưới rồi. Mai quay lại.")
		return
	# đang cầm tay không thì tự lấy đúng đồ, cầm nhầm đồ thì nhắc
	if tool != "tay" and tool != need:
		var ids: Array = TOOLS.map(func(t: Array) -> String: return t[0])
		var n := ids.find(need)
		_show_toast("Ô này cần %s (phím %d, hoặc 1 để tự chọn)." % [TOOLS[n][1].to_lower(), n + 1], 2.0)
		return
	var crop: String = game.plots[i].crop
	var did := game.use_plot(i)
	if did == "":
		return
	var at: Vector2 = world.plot_sprites[i].position + Vector2.ONE * (16.0 if i >= Game.GARDEN else 8.0)
	player.flip_h = at.x < player.position.x
	Fx.swing(player, need, player.flip_h)
	acting = 0.3
	match did:
		"till":
			Fx.burst(world, at, Color("a0703c"), 18, 55.0)
			sound.play("cuoc")
		"plant":
			Fx.burst(world, at, Color("9be05a") if i >= Game.GARDEN else Color("f0d070"), 10, 30.0)
			sound.play("nuoc" if i >= Game.GARDEN else "hat")
		"water":
			Fx.burst(world, at + Vector2(0, -6), Color("8fd0ff"), 22, 45.0)
			sound.play("nuoc")
		"harvest":
			Fx.burst(world, at, Color("8cc840") if crop != "lua" else Color("e8c040"), 18, 60.0)
			sound.play("liem")
			_pop([crop])
	_refresh_plots()


func _shop() -> void:
	if Game.is_night(fmod(hour, 24.0)):
		_say(["Sạp trống. Chợ đêm không dành cho người sống."])
		return
	var list: Array = [["Bán hết nông sản và cá (+%d)" % _goods_value(), func() -> void:
		for item in _goods():
			while game.sell(item):
				pass
		sound.play("duoc")
		_shop(), _goods_value() > 0],
		["Bán từng món...", _shop_sell],
		["Mua hũ cá giống (-%d) · có %d" % [Game.FRY_PRICE, game.count("cagiong")], func() -> void:
			game.buy_fry()
			_shop(), game.coins >= Game.FRY_PRICE],
		["Thôi", _close_menu]]
	_menu("Sạp cô Hến  ·  %d đồng" % game.coins, list, Vector2(180, 90), 280)


## Những món bán được đang có trong tay.
func _goods() -> Array:
	return BAG_ORDER.filter(func(k: String) -> bool: return Game.price(k) > 0 and int(game.items.get(k, 0)) > 0)


func _goods_value() -> int:
	return _goods().reduce(func(sum: int, k: String) -> int: return sum + Game.price(k) * int(game.items[k]), 0)


## Menu chọn một món trong tay nải, mỗi trang 7 món.
func _pick_goods(heading: String, label: Callable, act: Callable, back: Array, page := 0) -> void:
	var goods := _goods()
	var list: Array = []
	for item in goods.slice(page * 7, page * 7 + 7):
		list.append([label.call(item), act.bind(item)])
	if goods.size() > 7:
		list.append(["Trang khác...", func() -> void: _pick_goods(heading, label, act, back, (page + 1) % ceili(goods.size() / 7.0))])
	list.append(back)
	_menu(heading, list, Vector2(180, 40), 280)


func _shop_sell() -> void:
	_pick_goods("Bán gì?  ·  %d đồng" % game.coins,
		func(item: String) -> String: return "%s (+%d) · có %d" % [Game.ITEM_NAMES[item].capitalize(), Game.price(item), game.items[item]],
		func(item: String) -> void:
			game.sell(item)
			sound.play("chon")
			_shop_sell(),
		["Quay lại", _shop])


func _show_gifts() -> void:
	var s: Dictionary = {} if room != null else world.nearest_spot(player.position)
	var who: String = s.get("id", "")
	if not Game.LIKES.has(who):
		_show_toast("Lại gần ai đó rồi bấm G để tặng quà.")
		return
	if _goods().is_empty():
		_show_toast("Tay nải chưa có gì để tặng.")
		return
	_pick_goods("Tặng %s  ·  thân %d" % [Story.NAMES[who], int(game.hearts.get(who, 0))],
		func(item: String) -> String: return "%s · có %d" % [Game.ITEM_NAMES[item].capitalize(), game.items[item]],
		func(item: String) -> void:
			_close_menu()
			var had := int(game.items.get(item, 0))
			var reply := game.gift(who, item)
			if int(game.items.get(item, 0)) < had:
				_pop([item])
				sound.play("duoc")
			_say([who + ":" + reply]),
		["Thôi", _close_menu])


# ───────── Túi đồ, bản đồ, menu ─────────

func _show_bag() -> void:
	var col := _menu("Tay nải  ·  %d đồng" % game.coins, [["Đóng", _close_menu]], Vector2(150, 40), 340)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 14)
	for k in BAG_ORDER:
		if int(game.items.get(k, 0)) <= 0:
			continue
		var row := HBoxContainer.new()
		var picture := Ui.icon(_icon_of(k))
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(22, 22)
		row.add_child(picture)
		row.add_child(Ui.label("%s ×%d" % [Game.ITEM_NAMES[k].capitalize(), game.items[k]]))
		grid.add_child(row)
	if grid.get_child_count() == 0:
		grid.add_child(Ui.label("Trống không."))
	col.add_child(grid)


func _icon_of(item: String) -> String:
	return {"canh": "item_ca", "mo": "mo", "so": "item_thu", "den": "den"}.get(item, "item_" + item)


func _show_map() -> void:
	_leave_house()
	var marks: Array = []
	for id in (World.PEOPLE if here == "home" else world.info):
		var spot: Dictionary = world.find_spot(id)
		if not spot.is_empty() and not spot.off and (here == "home" or world.info[id].type in ["npc", "market", "gate"]):
			marks.append([spot.pos, Color("f0e0c0"), 1])
	var goal: Dictionary = world.find_spot(_wanted()) if _wanted() != "" else {}
	if not goal.is_empty():
		marks.append([goal.pos, Color("ff3020"), 3])
	marks.append([player.position, Color("40e0ff"), 3])
	var col := _menu(("Làng Trúc Vọng" if here == "home" else world.def.name) + "  ·  xanh: bạn  ·  đỏ: việc chính", [["Đóng", _close_menu]], Vector2(80, 2), 480)
	var picture := TextureRect.new()
	picture.texture = Minimap.paint(world, marks)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(460, 270)
	col.add_child(picture)


func _show_pause() -> void:
	_menu("Tạm dừng", [["Chơi tiếp", _close_menu],
		["Sổ việc (J)", func() -> void:
			_close_menu()
			journal.visible = true
			_refresh_journal()],
		["Tay nải (I)", _show_bag],
		["Bản đồ (M)", _show_map],
		["Hướng dẫn", _show_help],
		["Nhạc: " + ("bật" if sound.music_on else "tắt"), func() -> void:
			sound.music_on = not sound.music_on
			_show_pause()],
		["Tiếng động: " + ("bật" if sound.sound_on else "tắt"), func() -> void:
			sound.sound_on = not sound.sound_on
			_show_pause()],
		["Lưu và thoát", func() -> void:
			save_game()
			get_tree().quit()]], Vector2(220, 20), 200)


func _show_help() -> void:
	var col := _menu("Hướng dẫn", [["Quay lại", _show_pause]], Vector2(100, 30), 440)
	col.add_child(Ui.label("WASD đi · Shift chạy · E/Space làm việc, nói chuyện\n1–7 dụng cụ · Q đổi giống rau · G tặng quà\nI tay nải · M bản đồ · J sổ việc · F5 lưu · Esc menu\n\nVườn đất: cuốc, gieo, tưới, gặt. Ruộng: cuốc khai hoang, xẻng đào mương dẫn nước, rồi cấy, gặt.\nLúa cho gà ăn để lấy trứng. Cải và cá nấu canh ở bếp.\nCâu cá: quăng, đợi cắn, bấm E, rồi giữ E để kéo.\nMưa thì khỏi tưới. Đêm thì ở gần đèn."))


func _ask_sleep() -> void:
	_menu("Đi ngủ hay thức?", [["Ngủ tới sáng", func() -> void:
		_close_menu()
		_faint("")],
		["Ngồi đợi trời tối", func() -> void:
			_close_menu()
			_skip_to(Game.NIGHT + 0.2), not Game.is_night(fmod(hour, 24.0))],
		["Thôi", _close_menu]], Vector2(220, 100), 200)


func _skip_to(target: float) -> void:
	sleeping = true
	var t := create_tween()
	t.tween_property(fade, "color:a", 1.0, 0.5)
	t.tween_callback(func() -> void: hour = target)
	t.tween_property(fade, "color:a", 0.0, 0.5)
	t.tween_callback(func() -> void:
		sleeping = false
		_say(["Mặt trời lặn sau luỹ tre."]))


func _faint(note: String) -> void:
	sleeping = true
	_stop_fishing()
	var t := create_tween()
	t.tween_property(fade, "color:a", 1.0, 0.7)
	t.tween_callback(func() -> void:
		_leave_house()
		game.sleep()
		hour = 6.0
		if here != "home":
			_go("home", World.START)
		player.position = World.START
		world.send_drowned_home()
		_refresh_plots())
	t.tween_interval(0.4)
	t.tween_property(fade, "color:a", 0.0, 0.7)
	t.tween_callback(func() -> void:
		sleeping = false
		var saved := "  (Đã lưu)" if save_game() else ""
		var news: String = {"nang": "Gà gáy, khói bếp thơm.", "gio": "Gió lồng lộng, lá tre bay đầy sân.",
			"mua": "Mưa lộp độp trên mái ngói, vườn khỏi phải tưới.", "giong": "Sấm ì ầm phía sông. Trời giông, vườn khỏi tưới.",
			"suong": "Sương trắng đặc ngoài ngõ, đứng hiên không thấy cổng."}[_weather()]
		var lines := ["Ngày %d. %s%s" % [game.day, news, saved]]
		if note != "":
			lines.push_front(note)
		_say(lines))


func _caught() -> void:
	var lost: int = game.coins / 5
	game.coins -= lost
	_faint("Một bàn tay lạnh buốt nắm cổ chân. Tỉnh dậy, người ướt sũng, mất %d đồng." % lost)


# ───────── Câu cá ─────────

func _cast() -> void:
	var pond: bool = world.nearest_spot(player.position).get("id", "") == "cau_ao"
	var at := Vector2(29.5, 18.0) * World.T if pond else Vector2(68.0, 33.2) * World.T
	fishing = "wait"
	fish_time = randf_range(1.5, 4.0)
	player.flip_h = at.x < player.position.x
	Fx.swing(player, "can", player.flip_h)
	sound.play("quang")
	var from := player.position + Vector2(0, -22)
	var line := Line2D.new()
	line.width = 0.6
	line.default_color = Color(1, 1, 1, 0.8)
	line.z_index = 9
	world.add_child(line)
	var bobber := Sprite2D.new()
	bobber.texture = Art.get_tex("item_phao")
	bobber.scale = Vector2.ONE * 0.45
	bobber.position = from
	bobber.z_index = 10
	world.add_child(bobber)
	cast_nodes = [line, bobber]
	var t := bobber.create_tween()
	t.tween_method(func(k: float) -> void:
		bobber.position = from.lerp(at, k) + Vector2(0, -sin(k * PI) * 26.0)
		line.points = PackedVector2Array([from, from.lerp(bobber.position, 0.5) + Vector2(0, 6), bobber.position]), 0.0, 1.0, 0.45)
	t.tween_callback(_splash)
	_show_toast("Đang chờ cá cắn...", fish_time)


func _splash() -> void:
	if not cast_nodes.is_empty():
		Fx.burst(world, cast_nodes[1].position, Color("d0f0ff"), 14, 45.0)
		sound.play("nuoc")


func _hook() -> void:
	if fishing == "wait":
		_stop_fishing()
		_say(["Giật sớm quá, cá chưa cắn."])
	elif fishing == "bite":
		fishing = "reel"
		toast.visible = false
		toast_time = 0.0
		var fish := Game.pick_fish(randf())
		reel_game = Fishing.new()
		reel_game.icon = fish
		reel_game.strength = {"ca": 1.0, "caro": 1.2, "catre": 1.4, "cachep": 1.8}[fish]
		reel_game.done.connect(_landed.bind(fish))
		hud.add_child(reel_game)


func _landed(won: bool, fish: String) -> void:
	_stop_fishing()
	# phím E đang giữ để kéo không được tính thành lượt làm việc mới
	acting = 0.4
	if won:
		game.add(fish, 1)
		_pop([fish])
		sound.play("duoc")
		_show_toast("Được %s!" % Game.ITEM_NAMES[fish])
	else:
		_say(["Đứt cước. Con cá quẫy một cái rồi mất hút."])


func _stop_fishing() -> void:
	fishing = ""
	for n in cast_nodes:
		n.queue_free()
	cast_nodes = []
	if reel_game != null:
		reel_game.queue_free()
		reel_game = null


func _show_choices() -> void:
	var list: Array = []
	for c in Story.CHOICES:
		var text: String = c.title
		if not game.can_choose(c.id):
			text += "  (làng tin %d/%d)" % [game.favors.size(), Story.FAVORS.size()]
		list.append([text, _choose.bind(c.id), game.can_choose(c.id)])
	var col := _menu("Đêm rằm. Bạn làm gì?", list, Vector2(150, 90), 340)
	col.add_child(Ui.label("Esc: lùi lại, nghĩ thêm"))


func _choose(id: String) -> void:
	if not game.can_choose(id):
		return
	_close_menu()
	game.finish(id)
	_play_scene(Story.ENDINGS[id], _after_ending)


## Sau cái kết quay về trước đêm rằm, để còn thử ngả khác.
func _after_ending() -> void:
	game.sleep()
	hour = 6.0
	if here != "home":
		_go("home", World.START)
	player.position = World.START
	_refresh_plots()
	save_game()
	_say(["Choàng tỉnh trên chõng tre, lịch vẫn là rằm tháng Bảy. Tối nay còn có thể ra bến mà chọn khác.",
		"Đã xem %d/%d cái kết." % [game.endings.size(), Story.ENDINGS.size()]])


func _refresh_plots() -> void:
	if world.plot_sprites.is_empty():
		return
	for i in game.plots.size():
		var p: Dictionary = game.plots[i]
		var sprite: Sprite2D = world.plot_sprites[i]
		if i >= Game.GARDEN:
			sprite.texture = Art.rice(p.till, game.flooded.has(i), -1 if p.crop == "" else game.stage(i))
		elif p.till:
			sprite.texture = Art.plot(p.crop, 0 if p.crop == "" else game.stage(i), p.watered)
		else:
			sprite.texture = Art.hard()
	world.draw_ditches(game.ditches, game.wet)


## Ô ngay trước mặt nhân vật.
func _facing_cell() -> Vector2i:
	var ahead := {"down": Vector2(0, 12), "up": Vector2(0, -12), "side": Vector2(-13 if player.flip_h else 13, 0)}
	return Vector2i(((player.position + ahead[facing]) / World.T).floor())


## Cầm xẻng: đào mương ở ô trước mặt, đào lại thì lấp.
func _dig(cell: Vector2i) -> void:
	if not game.ditches.has(cell) and not world.can_dig(cell):
		_show_toast("Chỗ này không đào được.", 1.5)
		return
	var dug := game.toggle_ditch(cell)
	var at := Vector2(cell * World.T) + Vector2(8, 8)
	Fx.swing(player, "xeng", at.x < player.position.x)
	acting = 0.3
	Fx.burst(world, at, Color("a0703c"), 16, 50.0)
	sound.play("cuoc")
	if dug and game.wet.has(cell):
		sound.play("nuoc")
		_show_toast("Nước đã về tới đây!", 1.5)
	_refresh_plots()


func _plot_label(i: int) -> String:
	var p: Dictionary = game.plots[i]
	var rice := i >= Game.GARDEN
	match game.need_tool(i):
		"cuoc": return "Khai hoang (cuốc)" if rice else "Cuốc đất"
		"hat": return "Cấy lúa" if rice else "Gieo %s (Q đổi giống)" % Game.CROPS[game.seed_crop].name
		"liem": return "Gặt lúa" if rice else "Hái " + Game.CROPS[p.crop].name
		"binh": return "Tưới " + Game.CROPS[p.crop].name
	if rice and p.crop == "":
		return "Thiếu nước: đào mương từ sông hoặc ao (phím 7)"
	if rice:
		return "Lúa đang lớn" if game.flooded.has(i) else "Lúa khát: ruộng mất nước"
	return "Đã tưới, mai quay lại"


func _goal() -> String:
	var s := game.current()
	if s.is_empty():
		return ""
	if game.waiting():
		return "Để qua một đêm (vào nhà ngủ)"
	var later := ""
	if Game.is_night(fmod(hour, 24.0)) and not s.get("night", false) and World.PEOPLE.has(s.at):
		later = " (đợi trời sáng)"
	return _fill(s.goal) + later


func _build_hotbar() -> void:
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 3)
	bar.position = Vector2(180, 318)
	hud.add_child(bar)
	slots = []
	for n in TOOLS.size():
		var slot := Ui.panel(bar)
		slot.custom_minimum_size = Vector2(36, 36)
		var picture := Ui.icon("item_tay")
		slot.add_child(picture)
		slots.append([slot, picture])


func _refresh_hotbar() -> void:
	for n in TOOLS.size():
		var id: String = TOOLS[n][0]
		var icon: String = {"tay": "item_tay", "hat": "item_" + game.seed_crop}.get(id, "item_" + id)
		slots[n][1].texture = Art.get_tex(icon)
		slots[n][0].modulate = Color(1.15, 1.1, 0.8) if tool == id else Color(0.72, 0.68, 0.64)


func _refresh_hud() -> void:
	var now := fmod(hour, 24.0)
	stats.time.text = "Ngày %d  %02d:%02d · %s%s" % [game.day, int(now), int(fmod(now, 1.0) * 6) * 10, Weather.NAMES[_weather()], " · ĐÊM" if Game.is_night(now) else ""]
	for k in ["xu", "ca", "beo"]:
		stats[k].text = str(game.count(k))
	chapter_label.text = "Chương %d: %s" % [game.chapter(), Story.CHAPTERS[game.chapter()]]
	tasks.text = _goal()
	_refresh_hotbar()

	var text := ""
	if not _busy():
		if room != null:
			var here: Dictionary = room.nearest()
			if not here.is_empty():
				text = "E: " + here.label
		else:
			var s: Dictionary = world.nearest_spot(player.position)
			if not s.is_empty():
				var id: String = s.id
				text = "E: " + (_plot_label(int(id.substr(4))) if id.begins_with("plot") else s.label)
				if Game.LIKES.has(id):
					text += "  ·  G: tặng quà"
	if tool == "xeng" and room == null and not _busy():
		var cell := _facing_cell()
		text = "E: Lấp mương" if game.ditches.has(cell) else ("E: Đào mương" if world.can_dig(cell) else "Không đào được ở đây")
	prompt.text = text
	prompt.get_parent().visible = text != ""


func _entry(icon_name: String, text: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var picture := Ui.icon(icon_name)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(30, 30)
	row.add_child(picture)
	var l := Ui.label(_fill(text))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(420, 0)
	row.add_child(l)
	journal_list.add_child(row)


func _refresh_journal() -> void:
	for child in journal_list.get_children():
		journal_list.remove_child(child)
		child.queue_free()
	journal_scroll.scroll_vertical = 0
	var tabs := ["Việc", "Manh mối", "Dân làng"]
	tabs[journal_tab] = "[ %s ]" % tabs[journal_tab]
	journal_list.add_child(Ui.label("SỔ TAY    " + "   ".join(tabs)))
	journal_list.add_child(Ui.label("A/D đổi trang · W/S cuộn · J đóng"))
	if journal_tab == 0:
		journal_list.add_child(Ui.label("Chương %d: %s" % [game.chapter(), Story.CHAPTERS[game.chapter()]]))
		journal_list.add_child(Ui.label("Việc chính: " + _goal()))
		journal_list.add_child(Ui.label("Làng xa đã ghé: %d/%d" % [game.visited.size(), Villages.ORDER.size()]))
		journal_list.add_child(Ui.label("Làng tin bạn: %d/%d  ·  Cái kết đã xem: %d/%d" % [game.favors.size(), Story.FAVORS.size(), game.endings.size(), Story.ENDINGS.size()]))
		for who in Story.FAVORS:
			var f: Dictionary = Story.FAVORS[who]
			if not game.favors.has(who) and game.chapter() >= f.from:
				_entry("face_" + who, "%s nhờ: %s" % [Story.NAMES[who], f.ask])
	elif journal_tab == 1:
		if game.clues.is_empty():
			journal_list.add_child(Ui.label("Chưa có gì lạ. Chỉ là những ngày nắng ở quê."))
		for id in game.clues:
			var c: Dictionary = Story.CLUES[id]
			_entry(c.icon, c.title + ": " + c.text)
	else:
		for who in Game.LIKES:
			if who == "dau" and game.chapter() < 3:
				continue
			# món thích chỉ lộ ra sau khi đã thân một chút
			var likes: String = Game.ITEM_NAMES[Game.LIKES[who]] if int(game.hearts.get(who, 0)) >= 2 else "?"
			_entry("face_" + who, "%s  ·  thân %d  ·  thích: %s" % [Story.NAMES[who], int(game.hearts.get(who, 0)), likes])


## Tiếng nước gần suối ao, bước chân khi đi.
func _ambience(delta: float) -> void:
	var c := Vector2i(player.position / World.T)
	var near := false
	for dy in range(-4, 5, 2):
		for dx in range(-4, 5, 2):
			if world.is_water(c.x + dx, c.y + dy):
				near = true
	sound.tick(delta, near, walk > 0.0 and room == null, true)
