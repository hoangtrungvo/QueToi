extends RefCounted
## Luật chơi thuần, không đụng tới hình ảnh (để test được bằng dòng lệnh).

const Story := preload("res://scripts/story.gd")

## Ô 0..15 là vườn đất khô (rau màu), từ 16 trở đi là các khóm ruộng phải tự khai hoang.
const GARDEN := 16
## Những vùng đất hoang khai khẩn được thành ruộng (tính theo ô). Mỗi khóm chiếm 2×2 ô.
const FIELDS := [Rect2i(26, 25, 8, 2), Rect2i(7, 22, 4, 4), Rect2i(5, 6, 6, 16), Rect2i(5, 47, 20, 10),
	Rect2i(27, 47, 16, 10), Rect2i(45, 47, 14, 10), Rect2i(72, 48, 16, 8)]
## days: số đêm để chín; n: số món thu được mỗi ô.
const CROPS := {
	"rau": {"name": "rau muống", "days": 1, "price": 3}, "cai": {"name": "cải", "days": 2, "price": 6},
	"ot": {"name": "ớt", "days": 2, "price": 7}, "bi": {"name": "bí", "days": 3, "price": 12},
	"catim": {"name": "cà tím", "days": 3, "price": 11}, "lua": {"name": "lúa", "days": 3, "price": 3}}
const GARDEN_SEEDS := ["rau", "cai", "ot", "bi", "catim"]
## Loại cá: giá bán và trọng số khi câu. "ca" là cá thường.
const FISH := {"ca": {"price": 5, "weight": 55}, "caro": {"price": 8, "weight": 22},
	"catre": {"price": 10, "weight": 15}, "cachep": {"price": 18, "weight": 8}}
const PRICES := {"trung": 4, "canh": 16}
const FRY_PRICE := 10
## Cho ăn đủ chừng này ngày thì kéo ao, được chừng này cá.
const POND_DAYS := 3
const POND_CATCH := 5
const NIGHT := 19.0
const DAWN := 5.0
const ITEM_NAMES := {"rau": "rau muống", "cai": "cải", "bi": "bí", "ot": "ớt", "catim": "cà tím", "lua": "lúa",
	"ca": "cá", "caro": "cá rô", "catre": "cá trê", "cachep": "cá chép", "trung": "trứng", "canh": "bát canh",
	"cagiong": "cá giống", "beo": "bèo", "xu": "đồng", "anh": "tấm ảnh", "giapha": "gia phả", "mo": "cái mõ",
	"so": "bản sớ", "den": "đèn hoa"}
## Món mỗi người thích: tặng đúng món được gấp đôi tình cảm.
const LIKES := {"ba": "canh", "khiem": "catre", "hen": "trung", "tu": "ot", "dau": "rau", "do": "bi",
	"tinh": "catim", "sau": "cachep", "lanh": "cai", "tuan": "caro"}
## Đủ chừng này điểm thì người đó đáp lễ một lần.
const HEART_GIFT := 6
const GIFT_BACK := 40

var female := false
var shirt := 0
var day := 1
var coins := 20
var items := {}
var plots: Array = []
var seed_crop := "rau"
var step := 0
## Ngày hoàn thành bước gần nhất, cho các bước phải chờ qua đêm.
var step_day := 0
var clues: Array = []
var favors: Array = []
var endings: Array = []
## Ao: -1 là chưa thả cá, ngược lại là số ngày đã cho ăn.
var pond := -1
var pond_fed := false
var beo_day := 0
var hearts := {}
## Ngày tặng quà gần nhất cho từng người.
var gifted := {}
## Ngày cho gà ăn, 0 là chưa.
var fed_day := 0
## Những lời hướng dẫn đã hiện.
var seen: Array = []


## Mương đã đào: {Vector2i: true}; wet là những đoạn đang có nước.
var ditches := {}
## Làng xa đã ghé, và việc làm thuê đã làm hôm nào (khoá "làng:việc" -> ngày).
var visited: Array = []
var jobs_done := {}
var wet := {}
## Chỉ số các khóm ruộng đang có nước.
var flooded := {}
## Hỏi thế giới ô nào là sông, ao. Chưa gắn thế giới thì không có nước.
var is_water := func(_c: Vector2i) -> bool: return false
## Ô góc trên trái của từng khóm, theo thứ tự chỉ số (bắt đầu từ GARDEN).
var clump_at: Array = []


func _init() -> void:
	for i in GARDEN:
		plots.append({"till": false, "crop": "", "age": 0, "watered": false})
	for field in FIELDS:
		for tile in clumps(field):
			clump_at.append(tile)
			plots.append({"till": false, "crop": "", "age": 0, "watered": false})


## Góc trên trái của từng khóm trong một thửa.
static func clumps(r: Rect2i) -> Array:
	var out: Array = []
	for y in range(r.position.y, r.end.y - 1, 2):
		for x in range(r.position.x, r.end.x - 1, 2):
			out.append(Vector2i(x, y))
	return out


## Đào hoặc lấp một ô mương.
func toggle_ditch(cell: Vector2i) -> bool:
	if ditches.has(cell):
		ditches.erase(cell)
	else:
		ditches[cell] = true
	update_water()
	return ditches.has(cell)


## Nước từ sông, ao chảy dọc các đoạn mương nối nhau, rồi tràn từ khóm ruộng này sang khóm kề bên.
func update_water() -> void:
	const SIDES := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	wet = {}
	var queue: Array = []
	for c in ditches:
		if SIDES.any(func(d: Vector2i) -> bool: return is_water.call(c + d)):
			wet[c] = true
			queue.append(c)
	while queue.size():
		var c: Vector2i = queue.pop_back()
		for d in SIDES:
			if ditches.has(c + d) and not wet.has(c + d):
				wet[c + d] = true
				queue.append(c + d)
	# các ô viền quanh một khóm 2×2
	var border: Array = []
	for k in 2:
		border.append_array([Vector2i(k, -1), Vector2i(k, 2), Vector2i(-1, k), Vector2i(2, k)])
	var index := {}
	for n in clump_at.size():
		index[clump_at[n]] = GARDEN + n
	flooded = {}
	var spread: Array = []
	for n in clump_at.size():
		var at: Vector2i = clump_at[n]
		if plots[GARDEN + n].till and border.any(func(d: Vector2i) -> bool: return wet.has(at + d) or is_water.call(at + d)):
			flooded[GARDEN + n] = true
			spread.append(at)
	while spread.size():
		var at: Vector2i = spread.pop_back()
		for d in SIDES:
			var i: int = index.get(at + d * 2, -1)
			if i >= 0 and plots[i].till and not flooded.has(i):
				flooded[i] = true
				spread.append(at + d * 2)


static func is_night(hour: float) -> bool:
	return hour >= NIGHT or hour < DAWN


func count(item: String) -> int:
	if item == "xu":
		return coins
	# đếm "cá" thì tính cả các loại cá
	if item == "ca":
		return FISH.keys().reduce(func(sum: int, k: String) -> int: return sum + int(items.get(k, 0)), 0)
	return int(items.get(item, 0))


func add(item: String, n: int) -> void:
	if item == "xu":
		coins += n
		return
	# nộp cá thì lấy con rẻ trước
	if item == "ca" and n < 0:
		for k in FISH:
			var take := mini(int(items.get(k, 0)), -n)
			if take > 0:
				add_raw(k, -take)
				n += take
		return
	add_raw(item, n)


func add_raw(item: String, n: int) -> void:
	items[item] = int(items.get(item, 0)) + n
	if items[item] <= 0:
		items.erase(item)


func has_all(need: Dictionary) -> bool:
	return need.keys().all(func(k: String) -> bool: return count(k) >= need[k])


func current() -> Dictionary:
	return Story.STEPS[step] if step < Story.STEPS.size() else {}


func chapter() -> int:
	return int(current().get("ch", 12))


## Bước hiện tại có đang đợi trời sáng hôm khác không.
func waiting() -> bool:
	return current().get("wait", false) and day <= step_day


## Thử làm bước hiện tại tại điểm spot. {} = không liên quan,
## {"hint": ...} = đúng chỗ nhưng chưa đủ điều kiện, {"step": ...} = xong bước.
func try_step(spot: String, hour: float) -> Dictionary:
	var s := current()
	if s.is_empty() or s.at != spot or waiting():
		return {}
	if s.get("night", false) and not is_night(hour):
		return {"hint": "Ban ngày chưa được. Phải đợi trời tối."}
	var need: Dictionary = s.get("need", {})
	if not has_all(need):
		var parts: Array = need.keys().map(func(k: String) -> String: return "%s %d/%d" % [ITEM_NAMES[k], mini(count(k), need[k]), need[k]])
		return {"hint": "Còn thiếu: " + ", ".join(parts)}
	if s.get("choice", false):
		return {"step": s}
	if s.get("take", false):
		for k in need:
			add(k, -need[k])
	for k in s.get("give", {}):
		add(k, s.give[k])
	if s.has("clue") and not clues.has(s.clue):
		clues.append(s.clue)
	if spot == "ao" and need.has("cagiong"):
		add("cagiong", -1)
		pond = 0
	step += 1
	step_day = day
	return {"step": s}


## Giúp riêng: trả về câu thoại, "" nếu người này không nhờ gì lúc này.
func try_favor(who: String) -> String:
	var f: Dictionary = Story.FAVORS.get(who, {})
	if f.is_empty() or favors.has(who) or chapter() < f.from:
		return ""
	if not has_all(f.need):
		return f.ask
	for k in f.need:
		add(k, -f.need[k])
	favors.append(who)
	return f.thanks


func can_choose(id: String) -> bool:
	return id != "den" or favors.size() >= Story.FAVORS.size()


func finish(id: String) -> void:
	if not endings.has(id):
		endings.append(id)


## Việc ô này đang cần: "cuoc", "hat", "binh", "liem" hoặc "".
func need_tool(i: int) -> String:
	var p: Dictionary = plots[i]
	if not p.till:
		return "cuoc"
	if p.crop == "":
		# ruộng phải có nước mới cấy được
		return "" if i >= GARDEN and not flooded.has(i) else "hat"
	if ripe(i):
		return "liem"
	return "binh" if i < GARDEN and not p.watered else ""


## Làm việc đó. Trả về "till", "plant", "water", "harvest" hoặc "".
func use_plot(i: int) -> String:
	var p: Dictionary = plots[i]
	match need_tool(i):
		"cuoc":
			p.till = true
			if i >= GARDEN:
				update_water()
			return "till"
		"hat":
			p.crop = "lua" if i >= GARDEN else seed_crop
			p.age = 0
			p.watered = false
			return "plant"
		"liem":
			add(p.crop, int(CROPS[p.crop].get("n", 1)))
			p.crop = ""
			p.watered = false
			return "harvest"
		"binh":
			p.watered = true
			return "water"
	return ""


func ripe(i: int) -> bool:
	return plots[i].crop != "" and plots[i].age >= CROPS[plots[i].crop].days


func stage(i: int) -> int:
	if ripe(i):
		return 2
	return 1 if plots[i].age * 2 >= CROPS[plots[i].crop].days else 0


func next_seed() -> void:
	seed_crop = GARDEN_SEEDS[(GARDEN_SEEDS.find(seed_crop) + 1) % GARDEN_SEEDS.size()]


## Thời tiết lặp theo chu kỳ tám ngày, bắt đầu bằng ngày nắng.
const WEATHER := ["nang", "gio", "mua", "nang", "suong", "nang", "giong", "nang"]


static func weather(d: int) -> String:
	return WEATHER[posmod(d - 1, WEATHER.size())]


static func is_rain(d: int) -> bool:
	return weather(d) in ["mua", "giong"]


static func price(item: String) -> int:
	if FISH.has(item):
		return FISH[item].price
	if CROPS.has(item):
		return CROPS[item].price
	return PRICES.get(item, 0)


## roll trong khoảng 0..1.
static func pick_fish(roll: float) -> String:
	var total := 0
	for k in FISH:
		total += FISH[k].weight
	var at := roll * total
	for k in FISH:
		at -= FISH[k].weight
		if at < 0.0:
			return k
	return "ca"


## Tặng quà. Trả về câu đáp, "" nếu món không tặng được.
func gift(who: String, item: String) -> String:
	if not LIKES.has(who) or price(item) <= 0 or int(items.get(item, 0)) < 1:
		return ""
	if int(gifted.get(who, 0)) == day:
		return "Hôm nay nhận quà rồi, để dành mai."
	add_raw(item, -1)
	gifted[who] = day
	var before := int(hearts.get(who, 0))
	hearts[who] = before + (2 if LIKES[who] == item else 1)
	if before < HEART_GIFT and hearts[who] >= HEART_GIFT:
		coins += GIFT_BACK
		return "Quý quá. Cầm lấy %d đồng này, đừng từ chối." % GIFT_BACK
	return "Ôi, đúng món khoái khẩu!" if LIKES[who] == item else "Cảm ơn nhé, quý hoá quá."


## Chuồng gà: cho ăn lúa, hôm sau nhặt trứng.
func use_coop() -> String:
	if fed_day > 0 and day > fed_day:
		fed_day = 0
		add("trung", 2)
		return "Nhặt được 2 quả trứng còn ấm."
	if fed_day > 0:
		return "Đàn gà no rồi. Mai nhặt trứng."
	if count("lua") < 1:
		return "Cần một bó lúa cho gà ăn. Ra đồng mà gặt."
	add("lua", -1)
	fed_day = day
	return "Vãi thóc ra, gà tranh nhau mổ."


func cook() -> String:
	if count("cai") < 1 or count("ca") < 1:
		return "Muốn nấu canh cần 1 cây cải và 1 con cá."
	add("cai", -1)
	add("ca", -1)
	add("canh", 1)
	return "Bếp rơm đượm lửa. Được một bát canh cá nấu cải."


func gather_beo() -> bool:
	if beo_day == day:
		return false
	beo_day = day
	add("beo", 2)
	return true


## Trả về câu kể việc vừa làm ở ao.
func use_pond() -> String:
	if pond < 0:
		if count("cagiong") < 1:
			return "Ao chưa có cá. Cô Hến ngoài chợ bán cá giống."
		add("cagiong", -1)
		pond = 0
		return "Thả đàn cá giống xuống ao. Vớt bèo cho chúng ăn mỗi ngày."
	if pond >= POND_DAYS:
		pond = -1
		add("ca", POND_CATCH)
		return "Kéo lưới được %d con cá quẫy đành đạch!" % POND_CATCH
	if pond_fed:
		return "Cá no rồi. (Đã cho ăn %d/%d ngày)" % [pond + 1, POND_DAYS]
	if count("beo") < 1:
		return "Cần bèo cho cá ăn. Bèo mọc ở góc ruộng nước."
	add("beo", -1)
	pond_fed = true
	return "Rắc bèo xuống, cá đớp lao xao. (%d/%d ngày)" % [pond + 1, POND_DAYS]


func sell(item: String) -> bool:
	if price(item) <= 0 or int(items.get(item, 0)) < 1:
		return false
	add_raw(item, -1)
	coins += price(item)
	return true


func buy_fry() -> bool:
	if coins < FRY_PRICE:
		return false
	coins -= FRY_PRICE
	add("cagiong", 1)
	return true


func sleep() -> void:
	day += 1
	for i in plots.size():
		var p: Dictionary = plots[i]
		# lúa chỉ lớn khi ruộng còn nước
		if p.crop != "" and (p.watered or flooded.has(i)):
			p.age = mini(p.age + 1, CROPS[p.crop].days)
		p.watered = false
	# trời mưa thì vườn khỏi tưới
	if is_rain(day):
		for i in GARDEN:
			plots[i].watered = plots[i].crop != ""
	if pond_fed:
		pond += 1
	pond_fed = false


func to_dict() -> Dictionary:
	return {"female": female, "shirt": shirt, "day": day, "coins": coins, "items": items.duplicate(),
		"plots": plots.duplicate(true), "seed_crop": seed_crop, "step": step, "step_day": step_day,
		"clues": clues.duplicate(), "favors": favors.duplicate(), "endings": endings.duplicate(),
		"pond": pond, "pond_fed": pond_fed, "beo_day": beo_day,
		"hearts": hearts.duplicate(), "visited": visited.duplicate(), "jobs_done": jobs_done.duplicate(), "ditches": ditches.keys().map(func(c: Vector2i) -> Array: return [c.x, c.y]), "gifted": gifted.duplicate(), "fed_day": fed_day, "seen": seen.duplicate()}


## JSON trả số về dạng thực nên phải đổi lại thành số nguyên.
func load_dict(d: Dictionary) -> void:
	female = bool(d.get("female", false))
	shirt = int(d.get("shirt", 0))
	day = int(d.get("day", 1))
	coins = int(d.get("coins", 20))
	seed_crop = d.get("seed_crop", "rau")
	step = clampi(int(d.get("step", 0)), 0, Story.STEPS.size())
	step_day = int(d.get("step_day", 0))
	clues = Array(d.get("clues", []))
	favors = Array(d.get("favors", []))
	endings = Array(d.get("endings", []))
	pond = int(d.get("pond", -1))
	pond_fed = bool(d.get("pond_fed", false))
	beo_day = int(d.get("beo_day", 0))
	fed_day = int(d.get("fed_day", 0))
	seen = Array(d.get("seen", []))
	hearts = {}
	for k in d.get("hearts", {}):
		hearts[k] = int(d.hearts[k])
	gifted = {}
	for k in d.get("gifted", {}):
		gifted[k] = int(d.gifted[k])
	items = {}
	for k in d.get("items", {}):
		items[k] = int(d.items[k])
	var saved: Array = d.get("plots", [])
	# bản lưu từ trước khi có mương: ruộng làm sẵn bỏ đi, chỉ giữ vườn
	for i in mini(saved.size(), plots.size() if d.has("ditches") else GARDEN):
		plots[i] = {"till": bool(saved[i].get("till", false)), "crop": saved[i].crop, "age": int(saved[i].age), "watered": bool(saved[i].watered)}
	visited = Array(d.get("visited", []))
	jobs_done = {}
	for k in d.get("jobs_done", {}):
		jobs_done[k] = int(d.jobs_done[k])
	ditches = {}
	for c in d.get("ditches", []):
		ditches[Vector2i(int(c[0]), int(c[1]))] = true
	update_water()
