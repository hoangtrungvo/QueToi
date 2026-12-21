extends SceneTree
## Luật chơi và cốt truyện. Chạy: Godot --headless --path . -s tests/test_game.gd

const Game := preload("res://scripts/game.gd")
const Story := preload("res://scripts/story.gd")
var failed := 0


func check(ok: bool, what: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL: ", what)


func pic(name: String) -> void:
	check(ResourceLoader.exists("res://assets/%s.png" % name), "thiếu ảnh " + name)


func speakers(lines: Array) -> void:
	for line in lines:
		var who: String = line.get_slice(":", 0)
		# dòng dạng "ten_khong_dau:..." mà không có trong NAMES là gõ nhầm người nói
		if line.contains(":") and who == who.to_lower() and not who.contains(" ") and not who.begins_with("("):
			check(Story.NAMES.has(who), "người nói lạ: " + line)


func _init() -> void:
	var g := Game.new()
	check(g.need_tool(0) == "cuoc" and g.use_plot(0) == "till", "cuốc trước")
	check(g.use_plot(0) == "plant" and g.use_plot(0) == "water" and g.use_plot(0) == "", "gieo, tưới một lần")
	g.sleep()
	check(g.ripe(0) and g.need_tool(0) == "liem" and g.use_plot(0) == "harvest" and g.count("rau") == 1, "rau muống chín sau một đêm")
	check(g.need_tool(0) == "hat", "đất đã cuốc thì gieo tiếp được")
	g.seed_crop = "bi"
	g.use_plot(1)
	g.use_plot(1)
	g.sleep()
	check(g.plots[1].age == 0, "không tưới thì không lớn")
	for n in 6:
		if g.need_tool(1) == "binh":
			g.use_plot(1)
		g.sleep()
	check(g.ripe(1), "bí chín sau ba lần tưới")

	# đồng là đất hoang: khai, dẫn nước rồi mới cấy được
	check(not Game.GARDEN_SEEDS.has("lua"), "vườn đất khô không gieo lúa")
	var farm := Game.new()
	check(range(Game.GARDEN, farm.plots.size()).all(func(i: int) -> bool: return not farm.plots[i].till and farm.plots[i].crop == ""), "không làm sẵn gì")
	# sông giả ở cột x = 40, bên phải thửa đầu (x 26..33, y 25..26)
	farm.is_water = func(c: Vector2i) -> bool: return c.x >= 40
	var first := Game.GARDEN
	var last := Game.GARDEN + 3
	check(farm.need_tool(first) == "cuoc" and farm.use_plot(first) == "till", "khai hoang")
	for i in range(first + 1, last + 1):
		farm.use_plot(i)
	check(farm.need_tool(first) == "" and farm.flooded.is_empty(), "chưa có nước thì không cấy được")
	for x in range(34, 39):
		farm.toggle_ditch(Vector2i(x, 25))
	check(farm.flooded.is_empty() and farm.wet.is_empty(), "mương chưa tới sông thì còn khô")
	farm.toggle_ditch(Vector2i(39, 25))
	check(farm.wet.size() == 6 and farm.flooded.size() == 4, "nước chảy tới và tràn cả bốn khóm: %d %d" % [farm.wet.size(), farm.flooded.size()])
	check(farm.need_tool(first) == "hat" and farm.use_plot(first) == "plant" and farm.plots[first].crop == "lua", "cấy lúa")
	farm.sleep()
	farm.toggle_ditch(Vector2i(36, 25))
	farm.sleep()
	check(farm.flooded.is_empty() and farm.plots[first].age == 1, "lấp mương thì lúa ngừng lớn")
	farm.toggle_ditch(Vector2i(36, 25))
	farm.sleep()
	farm.sleep()
	check(farm.use_plot(first) == "harvest" and farm.count("lua") == 1, "gặt được một bó")
	var back := Game.new()
	back.is_water = farm.is_water
	back.load_dict(JSON.parse_string(JSON.stringify(farm.to_dict())))
	check(back.ditches == farm.ditches and back.flooded == farm.flooded and back.flooded.size() == 4, "lưu rồi đọc lại mất mương")
	g.add("lua", 2)

	# mưa thì vườn tự được tưới
	var r := Game.new()
	r.use_plot(0)
	r.use_plot(0)
	r.day = 2
	r.sleep()
	check(Game.is_rain(r.day) and r.plots[0].watered, "trời mưa tưới hộ")

	var seen := {}
	for d in range(1, 9):
		seen[Game.weather(d)] = true
	check(seen.size() == 5 and Game.weather(1) == "nang" and Game.weather(9) == "nang", "đủ năm kiểu trời")

	# chuồng gà, bếp, quà tặng, các loại cá
	check(g.use_coop().begins_with("Vãi") and g.count("lua") == 1, "cho gà ăn")
	g.sleep()
	g.use_coop()
	check(g.count("trung") == 2, "nhặt trứng")
	g.add("cai", 1)
	g.add("cachep", 1)
	g.add("caro", 1)
	check(g.count("ca") == 2, "cá gộp mọi loại")
	g.cook()
	check(g.count("canh") == 1 and g.count("caro") == 0 and g.count("cachep") == 1, "nấu canh dùng con cá rẻ trước")
	g.coins = 0
	check(g.gift("hen", "trung") != "" and g.hearts.hen == 2 and g.count("trung") == 1, "tặng đúng món thích")
	g.gift("hen", "trung")
	check(g.hearts.hen == 2 and g.count("trung") == 1, "mỗi ngày một món")
	g.day += 1
	g.gift("hen", "trung")
	g.add("trung", 1)
	g.day += 1
	g.gift("hen", "trung")
	check(g.hearts.hen == 6 and g.coins == Game.GIFT_BACK, "đủ thân thì được đáp lễ")
	g.add("trung", 1)
	check(g.gift("hen", "trung") != "" and g.gift("cha", "trung") == "", "không tặng người lạ")
	check(Game.pick_fish(0.0) == "ca" and Game.pick_fish(0.999) == "cachep", "rút cá")
	g.items.clear()

	g.coins = 0
	check(not g.buy_fry(), "không tiền thì không mua được")
	g.add("rau", 1)
	check(g.sell("rau") and not g.sell("rau") and g.coins == Game.CROPS.rau.price, "bán đúng số đang có")
	g.coins = Game.FRY_PRICE
	check(g.buy_fry() and g.coins == 0, "mua cá giống")
	g.use_pond()
	check(g.pond == 0 and g.count("cagiong") == 0, "thả cá")
	for n in Game.POND_DAYS:
		check(g.gather_beo() and not g.gather_beo(), "mỗi ngày vớt bèo một lần")
		g.use_pond()
		g.use_pond()
		g.sleep()
	check(g.pond == Game.POND_DAYS, "cho ăn đủ ngày")
	g.use_pond()
	check(g.count("ca") == Game.POND_CATCH and g.pond == -1, "kéo ao")

	# đi hết cốt truyện, không bước nào kẹt
	var s := Game.new()
	while not s.current().get("choice", false):
		var step: Dictionary = s.current()
		if s.waiting():
			check(s.try_step(step.at, 22.0).is_empty(), "chưa qua đêm mà làm được: " + step.goal)
			s.sleep()
		for k in step.get("need", {}):
			if k in ["anh", "giapha", "mo", "so", "cagiong"]:
				check(s.count(k) >= step.need[k], "bước trước không đưa %s: %s" % [k, step.goal])
			else:
				s.add(k, step.need[k] - s.count(k))
		if step.get("night", false):
			check(s.try_step(step.at, 12.0).has("hint"), "ban ngày không được: " + step.goal)
		var at := s.step
		check(s.try_step(step.at, 22.0 if step.get("night", false) else 9.0).has("step") and s.step == at + 1, "kẹt ở: " + step.goal)
		if s.step == at:
			break
	check(s.clues.size() == Story.CLUES.size(), "nhặt đủ manh mối: %s" % [s.clues])
	s.sleep()
	check(s.try_step("ben", 22.0).has("step"), "đêm rằm ra bến thì được chọn")
	check(not s.can_choose("den") and s.can_choose("mo"), "chưa giúp ai thì chưa cùng thả đèn")
	for who in Story.FAVORS:
		var f: Dictionary = Story.FAVORS[who]
		check(s.try_favor(who) == f.ask or s.has_all(f.need), "nhờ việc " + who)
		for k in f.need:
			s.add(k, f.need[k])
		check(s.try_favor(who) == f.thanks and s.try_favor(who) == "", "giúp xong " + who)
	check(s.can_choose("den"), "giúp đủ thì cùng thả đèn")
	check(Story.CHOICES.size() == Story.ENDINGS.size(), "số cái kết")
	for c in Story.CHOICES:
		for page in Story.ENDINGS[c.id]:
			pic(page[0])

	var loaded := Game.new()
	loaded.load_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	check(loaded.to_dict() == s.to_dict(), "đọc lại khác lúc lưu: %s" % [loaded.to_dict()])

	for step in Story.STEPS:
		speakers(step.lines)
		for page in step.get("scene", []):
			pic(page[0])
		check(Story.CHAPTERS[step.ch] != "", "chương")
	for page in Story.INTRO:
		pic(page[0])
	for id in Story.CLUES:
		pic(Story.CLUES[id].icon)
	for who in Story.NAMES:
		if who != "toi":
			pic("face_" + who)
	for n in ["face_thanh", "face_thuong", "scene_return_nu", "scene_flood_nu"]:
		pic(n)
	check(Story.fill("{ten} {anh}", true) == "Thương chị", "xưng hô nữ")

	print("OK (%d bước truyện)" % Story.STEPS.size() if failed == 0 else "%d lỗi" % failed)
	quit(1 if failed else 0)
