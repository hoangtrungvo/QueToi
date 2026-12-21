extends SceneTree
## Mười làng xa: dựng được, đi tới mọi điểm, làm việc thuê, bán hàng, đi lại.
## Chạy: Godot --headless --path . -s tests/test_villages.gd

const Main := preload("res://scripts/main.gd")
const Villages := preload("res://scripts/villages.gd")
const Cutscene := preload("res://scripts/cutscene.gd")
const TEST_SAVE := "user://test_villages.json"

var failed := 0
var m: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL: ", what)


func flush() -> void:
	for n in 4:
		for c in m.get_children():
			if c is Cutscene and not c.is_queued_for_deletion():
				c._end()
		while m.dialog != null and m.dialog.visible:
			m._next_line()


func reachable(world: Node2D, start: Vector2) -> Dictionary:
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


func _initialize() -> void:
	if FileAccess.file_exists(TEST_SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	m = Main.new()
	m.save_path = TEST_SAVE
	root.add_child(m)
	await process_frame
	for n in 3:
		m.options[n].pressed.emit()
	flush()
	await process_frame
	m.hour = 8.0

	# từ Trúc Vọng đi ra được
	var home := reachable(m.world, m.player.position)
	check(home.has("di"), "Trúc Vọng không có đường đi xa")
	check(m.world.spots.any(func(s: Dictionary) -> bool: return s.id == "di"), "thiếu điểm đi xa")

	for id in Villages.ORDER:
		var d: Dictionary = Villages.DEFS[id]
		m.hour = 8.0
		m.game.coins = 0
		m._go(id)
		await process_frame
		check(m.here == id and m.world.W == d.size.x, "không sang được " + id)
		check(m.world.walkable(m.player.position), "%s: chỗ đứng đầu tiên kẹt trong vật cản" % id)
		var found := reachable(m.world, m.player.position)
		for s in m.world.spots:
			check(found.has(s.id), "%s: không tới được %s" % [id, s.id])
		# mỗi điểm tương tác đều trả lời được
		for s in m.world.spots:
			if m.world.info.has(s.id):
				m.hour = 8.0
				m.tool = "tay"
				var inf: Dictionary = m.world.info[s.id]
				if inf.type == "job":
					m.tool = inf.job.tool
				var had: int = m.game.count("lua") + m.game.count("ca") + m.game.count("trung")
				m._village_spot(s)
				flush()
				if inf.type == "job":
					check(m.game.jobs_done.get(inf.key, -1) == m.game.day, "%s: việc %s không ghi nhận" % [id, s.id])
					m.game.items.clear()
		# chợ trả tiền
		var buys: Dictionary = d.market.buys
		var first: String = buys.keys()[0]
		m.game.add(first, 2)
		m.game.coins = 0
		m._village_market()
		m.options[0].pressed.emit()
		check(m.game.coins >= 2 * Game_price(first), "%s: chợ không trả đủ tiền" % id)
		m._close_menu()
		m.world.update_walkers(0.5, m.player.position)
		m.world.set_state(true, "", 3)
		m._refresh_state()
		m.world.set_state(false, "", 3)
		# bản đồ và menu đi xa mở được
		m._show_map()
		m._close_menu()
		m._travel_menu()
		check(m.options.size() >= 10, "%s: menu đi xa thiếu làng" % id)
		m._close_menu()

	# đi một vòng thật: nhà -> làng -> nhà, có tốn giờ và ghi nhận ghé
	m._go("home", Vector2(8.0, 31.0) * 16)
	await process_frame
	m.hour = 8.0
	m.game.visited.clear()
	m._travel("ngocmia")
	await create_timer(1.8).timeout
	check(m.here == "ngocmia" and m.hour > 10.5, "đi đường không tốn giờ: %s %s" % [m.here, m.hour])
	check(m.game.visited.has("ngocmia"), "không ghi nhận đã ghé")
	flush()
	var saved: bool = m.save_game()
	check(saved, "không lưu được khi ở làng xa")
	m._travel("home")
	await create_timer(1.8).timeout
	check(m.here == "home" and m.world.walkable(m.player.position), "không về được nhà")
	flush()
	# ngất giữa đường ở làng xa thì tỉnh dậy ở nhà
	m._go("hothong")
	await process_frame
	m._faint("test")
	await create_timer(2.2).timeout
	check(m.here == "home", "ngất ở làng xa mà không về nhà")

	print("OK" if failed == 0 else "%d lỗi" % failed)
	if FileAccess.file_exists(TEST_SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	quit(1 if failed else 0)


func Game_price(item: String) -> int:
	return preload("res://scripts/game.gd").price(item)
