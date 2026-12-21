extends SceneTree
## Chơi tự động trong làng thật: đi tới được mọi điểm, bấm hết cốt truyện và bốn cái kết.
## Chạy: Godot --headless --path . -s tests/test_play.gd

const Main := preload("res://scripts/main.gd")
const Cutscene := preload("res://scripts/cutscene.gd")
const Story := preload("res://scripts/story.gd")
const Save := preload("res://scripts/save.gd")
const TEST_SAVE := "user://test_save.json"

var failed := 0
var m: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL: ", what)


## Bỏ qua mọi tranh và thoại đang mở.
func flush() -> void:
	for n in 4:
		for c in m.get_children():
			if c is Cutscene and not c.is_queued_for_deletion():
				c._end()
		while m.dialog != null and m.dialog.visible:
			m._next_line()


func reachable(world: Node2D) -> Dictionary:
	var start: Vector2 = world.START
	var seen := {start: true}
	var queue: Array = [start]
	var found := {}
	while queue.size():
		var p: Vector2 = queue.pop_back()
		for s in world.spots:
			if p.distance_to(s.pos) <= s.radius and not found.has(s.id):
				found[s.id] = p
		for d in [Vector2(4, 0), Vector2(-4, 0), Vector2(0, 4), Vector2(0, -4)]:
			var q: Vector2 = p + d
			if not seen.has(q) and world.walkable(q):
				seen[q] = true
				queue.append(q)
	return found


## Dụng cụ, câu cá, trong nhà, chợ, quà, bản đồ, menu.
func features() -> void:
	m.hour = 9.0
	await process_frame
	m.game.plots[2] = {"till": false, "crop": "", "age": 0, "watered": false}
	m.tool = "liem"
	m._use_plot(2)
	check(not m.game.plots[2].till, "cầm nhầm dụng cụ mà vẫn làm")
	m.tool = "tay"
	for n in 3:
		m._use_plot(2)
	check(m.game.plots[2].till and m.game.plots[2].watered, "cuốc, gieo, tưới bằng tay tự chọn đồ")
	# khóm nào cũng lội tới và khai được
	for i in range(m.Game.GARDEN, m.game.plots.size()):
		var spot: Dictionary = m.world.find_spot("plot%d" % i)
		if not m.world.walkable(spot.pos) or m.world.nearest_spot(spot.pos).get("id", "") != spot.id:
			check(false, "không làm được khóm %d ở %s" % [i, spot.pos / 16.0])
	# khai thửa cạnh ao, đào một ô mương nối ao với ruộng rồi cấy gặt
	var first: int = m.Game.GARDEN
	for i in range(first, first + 4):
		m.player.position = m.world.find_spot("plot%d" % i).pos
		m.acting = 0.0
		m._use_plot(i)
	check(m.game.flooded.is_empty() and m.game.need_tool(first) == "", "chưa đào mương mà đã có nước")
	check(m.world.can_dig(Vector2i(27, 24)), "không đào được cạnh ao")
	m.tool = "xeng"
	m.player.position = Vector2(27.5, 24.9) * 16
	m.facing = "up"
	check(m._facing_cell() == Vector2i(27, 24), "ô trước mặt sai: %s" % m._facing_cell())
	m._dig(m._facing_cell())
	check(m.game.flooded.size() == 4 and m.world.ditch_sprites.size() == 1, "nước chưa vào ruộng")
	m.tool = "tay"
	for i in range(first, first + 4):
		m.player.position = m.world.find_spot("plot%d" % i).pos
		m.acting = 0.0
		m._use_plot(i)
		check(m.game.plots[i].crop == "lua", "không cấy được")
	for n in 3:
		m.game.sleep()
	for i in range(first, first + 4):
		m.acting = 0.0
		m._use_plot(i)
	check(m.game.count("lua") == 4, "gặt thiếu: %d" % m.game.count("lua"))
	m.game.items.erase("lua")

	# giữ đúng nhịp thì kéo được cá, buông tay thì sổng
	for hold in [true, false]:
		m.player.position = m.world.find_spot("cau").pos
		m._cast()
		m.fishing = "bite"
		m._hook()
		var bar: Control = m.reel_game
		# cố định độ khó: cá rút ngẫu nhiên làm bài thử lúc được lúc không
		bar.strength = 1.0
		var had: int = m.game.count("ca")
		for n in 4000:
			if m.reel_game == null:
				break
			bar.step(0.02, hold and bar.fish > bar.zone + 23.0 + bar.speed * 0.15)
		check(m.reel_game == null and m.fishing == "", "trò kéo cá không kết thúc")
		check(m.game.count("ca") == had + (1 if hold else 0), "kết quả kéo cá sai (giữ=%s)" % hold)
		flush()

	m._enter_house()
	var seen := {m.room.feet: true}
	var queue: Array = [m.room.feet]
	var near := {}
	while queue.size():
		var p: Vector2 = queue.pop_back()
		m.room.feet = p
		near[m.room.nearest().get("id", "")] = true
		for d in [Vector2(6, 0), Vector2(-6, 0), Vector2(0, 6), Vector2(0, -6)]:
			if not seen.has(p + d) and m.Interior.walkable(p + d):
				seen[p + d] = true
				queue.append(p + d)
	for s in m.Interior.SPOTS:
		check(near.has(s.id), "trong nhà không tới được: " + s.id)
		m.room.feet = s.pos
		m._room_interact()
		m._close_menu()
		flush()
		if m.room == null:
			m._enter_house()
	m._leave_house()

	for k in ["rau", "cai", "trung", "ot", "bi", "catim", "lua", "ca", "caro", "canh"]:
		m.game.add(k, 2)
	m.player.position = m.world.find_spot("hen").pos
	m._show_gifts()
	check(m.options.size() == 9, "menu quà có trang: %d" % m.options.size())
	m.options[0].pressed.emit()
	flush()
	m._shop()
	m.options[1].pressed.emit()
	m.options[0].pressed.emit()
	m.options[0].pressed.emit()
	m._shop()
	m.options[0].pressed.emit()
	check(m._goods().is_empty(), "bán hết vẫn còn: %s" % [m._goods()])
	for f in [m._show_bag, m._show_map, m._show_pause, m._show_help]:
		f.call()
		check(not m.options.is_empty(), "menu không mở")
		m._close_menu()
	for tab in 3:
		m.journal_tab = tab
		m.journal.visible = true
		m._refresh_journal()
	m.journal.visible = false

	# mỗi kiểu trời, ngày và đêm, đều chạy được
	for today in m.Weather.NAMES:
		m.forced_weather = today
		for hour in [8.0, 22.0]:
			m.hour = hour
			await process_frame
			check(m.sky.rain.visible == (today in ["mua", "giong"]), "mưa sai lúc " + today)
	m.sky.strike()
	m.forced_weather = ""

	# dân làng đi bộ tới chỗ mới theo giờ
	m.hour = 9.0
	await process_frame
	m.hour = 12.0
	await process_frame
	m.player.position = m.world.START
	for i in 3000:
		m.world.update_walkers(0.05, m.player.position)
	for w in m.world.walkers:
		if m.world.SCHEDULE.has(w.id) and w.sprite.visible:
			check(w.path.is_empty(), "chưa tới chỗ: " + w.id)
			check(m.world.walkable(w.sprite.position), "đứng trong tường: " + w.id)


func _initialize() -> void:
	clean()
	m = Main.new()
	m.save_path = TEST_SAVE
	root.add_child(m)
	await process_frame
	check(m.options.size() == 3, "màn tạo nhân vật")
	m.options[0].pressed.emit()
	m.options[1].pressed.emit()
	m.options[2].pressed.emit()
	flush()
	await process_frame
	check(m.player != null and m.game.female and m.game.shirt == 1, "vào làng với nhân vật nữ áo chàm")
	var found := reachable(m.world)
	for s in m.world.spots:
		check(found.has(s.id), "không tới được: " + s.id)

	var guard := 0
	while not m.game.current().get("choice", false) and guard < 100:
		guard += 1
		var step: Dictionary = m.game.current()
		if m.game.waiting():
			m.game.sleep()
		for k in step.get("need", {}):
			m.game.add(k, step.need[k] - m.game.count(k))
		m.hour = 22.0 if step.get("night", false) else 9.0
		await process_frame
		var spot: Dictionary = m.world.find_spot(step.at)
		check(not spot.off, "điểm truyện đang ẩn: " + step.goal)
		check(m.world.mark.visible, "thiếu dấu chấm than: " + step.goal)
		m.player.position = found.get(step.at, spot.pos)
		var near: Dictionary = m.world.nearest_spot(m.player.position)
		if near.get("id", "") != step.at:
			m.player.position = spot.pos
		var before: int = m.game.step
		m._interact()
		flush()
		# việc trong nhà: vào cửa rồi lên giường
		if step.at == "nha":
			check(m.room != null, "không vào được nhà")
			m.room.feet = m.Interior.SPOTS[0].pos
			m._room_interact()
			flush()
			m._close_menu()
			m._leave_house()
		check(m.game.step == before + 1, "bấm mà truyện không đi: " + step.goal)
		if m.game.step == before:
			break

	# mọi điểm còn lại, cả ngày lẫn đêm, không được lỗi
	for hour in [9.0, 22.0]:
		m.hour = hour
		await process_frame
		for s in m.world.spots:
			if s.off or s.id == "ben":
				continue
			m.player.position = s.pos
			m._interact()
			m._close_menu()
			if m.fishing != "":
				m.fishing = "bite"
				m._hook()
				m._landed(true, m.reel_game.icon)
			m._leave_house()
			flush()

	await features()

	for who in Story.FAVORS:
		for k in Story.FAVORS[who].need:
			m.game.add(k, Story.FAVORS[who].need[k])
		m.game.try_favor(who)
	for c in Story.CHOICES:
		m.game.sleep()
		m.hour = 22.0
		await process_frame
		m.player.position = m.world.find_spot("ben").pos
		m._interact()
		flush()
		check(m.options.size() == 4, "không hiện bốn lựa chọn")
		if m.options.size() == 4:
			m._choose(c.id)
			flush()
	check(m.game.endings.size() == 4, "đủ bốn cái kết: %s" % [m.game.endings])

	# kẻ ướt bắt được người đứng ngoài vùng sáng
	m.hour = 23.0
	await process_frame
	m.player.position = Vector2(70, 28) * 16
	var caught := false
	for i in 200:
		caught = m.world.update_night(0.05, m.player.position)
		if caught:
			break
	check(caught, "ra chỗ tối mà không sao")
	check(not m.world.update_night(0.05, m.world.START), "sân nhà phải an toàn")

	m.journal.visible = true
	m._refresh_journal()
	m.journal.visible = false
	m.hour = 14.0
	m.player.position = Vector2(41, 39) * 16
	m.save_game()
	var before_save: Dictionary = m.game.to_dict()
	m.queue_free()
	await process_frame
	m = Main.new()
	m.save_path = TEST_SAVE
	root.add_child(m)
	await process_frame
	check(m.title != null, "không hiện Chơi tiếp")
	m._continue()
	check(m.game.to_dict() == before_save and m.player.position.distance_to(Vector2(41, 39) * 16) < 1.0, "chơi tiếp sai tiến độ")
	m.queue_free()
	await process_frame
	clean()
	print("OK" if failed == 0 else "%d lỗi" % failed)
	quit(1 if failed else 0)


func clean() -> void:
	for f in [TEST_SAVE, TEST_SAVE + ".bak"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)
