extends RefCounted
## Toàn bộ cốt truyện ở dạng dữ liệu. Trong câu chữ:
##   {ten} tên nhân vật chính, {anh} "anh"/"chị".
## Một dòng "người:lời" là lời thoại; không có "người:" là lời dẫn.

const NAMES := {
	"toi": "{ten}", "ba": "Bà Tằm", "khiem": "Cụ Khiêm", "hen": "Cô Hến", "tu": "Ông Tư Chài", "dau": "Bé Đậu",
	"do": "Cụ Đồ Văn", "tinh": "Sư cô Tịnh", "sau": "Bác Sáu Mộc", "lanh": "Bà Mụ Lành", "tuan": "Anh Tuần",
	"cha": "Người gõ mõ", "luc": "Người ướt", "sen": "Cô gái ướt",
}

const INTRO := [
	["scene_return", "Mười lăm năm. Ngần ấy lâu {ten} mới lại đi trên con đê này."],
	["scene_return", "Trong túi là lá thư không đề ngày, chỉ một dòng: \"Về đi con. Rằm tháng Bảy này đê lại vỡ.\""],
	["scene_return", "Mẹ xem thư, mặt trắng bệch, rồi xé đôi. \"Làng ấy không còn ai viết thư cho con được đâu.\""],
	["scene_return", "Bác xe ôm: Làng Trúc Vọng hả? Sướng nhất vùng. Mười lăm năm nay mùa nào cũng được, lũ không đụng tới một viên ngói."],
	["scene_return", "Bác xe ôm: Có điều tôi chỉ chở tới cổng, mà phải trước lúc mặt trời lặn. Đừng hỏi tại sao."],
]

## Mỗi bước: at = điểm phải tới, goal = dòng nhắc. Tuỳ chọn:
##   night: chỉ làm được lúc tối · wait: phải qua một đêm kể từ bước trước
##   need: {món: số} phải có · take: true thì nộp các món đó · give: được nhận
##   clue: ghi vào sổ · scene: tranh hiện trước lời thoại
const STEPS := [
	# ───────── Chương 1: Nắng quê ─────────
	{"ch": 1, "at": "ba", "goal": "Chào bà nội ở trước hiên", "lines": [
		"ba:{ten} đấy hả con? Trời đất ơi, cao thế này rồi.",
		"toi:Con về rồi bà ơi. Bà gửi thư cho con phải không?",
		"ba:Thư nào? Bà có biết chữ nghĩa gì mấy đâu... Mà thôi, về là quý. Cất cái túi đi.",
		"ba:Vườn sau nhà bỏ không cả tháng nay. Con gieo lấy vài luống rau, tối bà nấu canh.",
		"(Ra vườn bấm E: cuốc, gieo, tưới, gặt. Q đổi giống rau. Lúa thì cấy ở ruộng nước ngay bên cạnh.)",
	]},
	{"ch": 1, "at": "ba", "goal": "Hái 2 bó rau muống cho bà (ngủ để cây lớn)", "need": {"rau": 2}, "take": true, "give": {"cagiong": 1}, "lines": [
		"ba:Rau non quá, xanh rờn. Đúng tay người làng.",
		"ba:Đây, hũ cá giống bà để dành. Con đem thả xuống ao đi, có cá thì có cái ăn.",
		"ba:Mỗi ngày nhớ vớt ít bèo cho nó. Cá đói là nó... nó gọi.",
		"toi:Cá gọi ạ?",
		"ba:Bà bảo cá đói là nó đớp bọt. Con nghe nhầm.",
	]},
	{"ch": 1, "at": "ao", "goal": "Thả cá giống xuống ao", "need": {"cagiong": 1}, "lines": [
		"Đàn cá con tản ra như một nắm kim bạc.",
		"Mặt ao yên lại. Bóng {ten} dưới nước chậm hơn một nhịp mới đứng yên.",
	]},
	{"ch": 1, "at": "hen", "goal": "Ra chợ chào cô Hến", "lines": [
		"hen:Ối giời, thằng Cò... à con bé... à không, {ten}! Con nhà ông Thuận đây mà!",
		"toi:Cô còn nhớ bố cháu ạ?",
		"hen:Bố cháu? Ai cơ? Cô vừa nói tên gì ấy nhỉ...",
		"hen:Thôi, cô già rồi. Có rau có cá cứ mang ra đây, cô mua hết. Cá giống cô cũng bán.",
		"hen:Mà này, chợ tan trước khi mặt trời lặn đấy. Đừng la cà.",
	]},
	# ───────── Chương 2: Luật của đêm ─────────
	{"ch": 2, "at": "nha", "night": true, "goal": "Trời tối thì vào nhà ngủ", "lines": [
		"ba:Nằm xuống đi con. Ở làng này có mấy điều phải nhớ.",
		"ba:Một: mõ điểm canh rồi thì đừng ra ngõ.",
		"ba:Hai: đêm có ai gọi tên, đừng thưa.",
		"ba:Ba: thấy người đứng quay mặt ra sông, đừng hỏi họ làm gì.",
		"toi:Sao lại thế hả bà?",
		"ba:...Bà cũng không nhớ sao lại thế.",
	]},
	{"ch": 2, "at": "ben", "night": true, "goal": "Đêm nghe tiếng gọi: ra bến sông xem", "clue": "bong", "scene": [
		["scene_night", "Cả làng đứng ở bến. Cô Hến, anh Tuần, cụ Khiêm... im phăng phắc, quay mặt ra sông."],
		["scene_night", "Không ai chớp mắt. Không ai thở ra khói dù đêm lạnh buốt."],
	], "lines": [
		"toi:Cô Hến? Cô Hến ơi!",
		"Cô Hến không quay lại. Từ giữa sông, một giọng trẻ con đáp thay: \"{ten} ơi... mõ đâu?\"",
		"toi:(Đừng thưa. Bà dặn rồi. Đừng thưa.)",
		"Đèn dầu giữ được thứ dưới sông ở xa. Ra khỏi vùng sáng, có kẻ ướt lướt thướt đi theo.",
	]},
	{"ch": 2, "at": "hen", "wait": true, "goal": "Sáng hỏi cô Hến chuyện đêm qua", "lines": [
		"toi:Đêm qua cô ra bến làm gì thế?",
		"hen:Bến nào? Cô ngủ một mạch từ lúc gà lên chuồng.",
		"hen:Mà lạ thật, sáng dậy ống quần cô ướt đến gối. Chắc đái dầm, ha ha ha!",
		"Cô cười rất to. Cười xong, cô nhìn xuống chân mình rất lâu.",
	]},
	# ───────── Chương 3: Cô bé ở bến ─────────
	{"ch": 3, "at": "dau", "goal": "Gặp cô bé ngồi bên giếng", "lines": [
		"dau:{ten}! Đi lâu thế. Hứa mang bi ve về cho em cơ mà.",
		"toi:Em là... Đậu? Đậu nhà xóm Bãi?",
		"toi:(Đậu bằng tuổi mình. Sao nó vẫn tám tuổi?)",
		"dau:Em đói. Anh chị em trong xóm cũng đói. Cho em bó rau với.",
	]},
	{"ch": 3, "at": "dau", "goal": "Mang cho Đậu 2 bó rau muống", "need": {"rau": 2}, "take": true, "lines": [
		"dau:Ngon quá. Mười mấy năm mới có người cho.",
		"dau:Trả công nè. Em giấu kỹ lắm.",
		"Đậu dúi vào tay {anh} một tấm ảnh cũ, ướt sũng.",
		"dau:Đêm về nhìn mới rõ. Ban ngày người ta không thấy đâu.",
	], "give": {"anh": 1}},
	{"ch": 3, "at": "banthoi", "night": true, "goal": "Đêm, soi ảnh dưới đèn ở bàn thờ nhà bà", "need": {"anh": 1}, "clue": "anh", "lines": [
		"Dưới ánh đèn, tấm ảnh hiện dần: một người đàn ông, một người đàn bà, một đứa trẻ.",
		"Người đàn bà là mẹ. Đứa trẻ là mình. Gương mặt người đàn ông bị cạo trắng.",
		"Mặt sau, nét chữ run: \"Thuận, vợ và con. Mùng Một Tết.\"",
		"toi:Thuận... bố mình tên Thuận. Sao từ bé đến giờ mình không nhớ nổi một lần gọi bố?",
	]},
	# ───────── Chương 4: Đếm người ─────────
	{"ch": 4, "at": "tu", "wait": true, "goal": "Hỏi ông Tư Chài về người trong ảnh", "lines": [
		"tu:Ảnh đâu... Chịu. Mắt ông giờ chỉ nhìn được cá.",
		"tu:Muốn hỏi chuyện cũ thì ngồi câu với ông. Câu được 3 con, ông nói.",
		"(Câu ở bến sông hoặc cầu ao làng.)",
	]},
	{"ch": 4, "at": "tu", "goal": "Câu 3 con cá cho ông Tư", "need": {"ca": 3}, "take": true, "lines": [
		"tu:Được. Thế này nhé. Ông đánh cá năm mươi năm, ông đếm giỏi.",
		"tu:Làng có ba trăm mười hai người. Năm nào đếm cũng ba trăm mười hai.",
		"tu:Nhưng nhà thì năm nào cũng trống thêm một gian. Người đi đâu mà số vẫn đủ?",
		"tu:Ra đình mà đọc bia. Ông không biết chữ, con biết.",
	]},
	{"ch": 4, "at": "bia", "goal": "Đọc bia công đức ở sân đình", "clue": "bia", "lines": [
		"Bia ghi tên những người góp của đắp đê. Cứ cách vài dòng lại có một khoảng đục nhẵn.",
		"Đếm được ba mươi bảy chỗ bị đục.",
		"Dòng cuối còn nguyên: \"Năm Thìn, tháng Bảy, đê vững, cả làng bình an.\"",
		"Có ai dùng móng tay cào bên dưới: \"KHÔNG PHẢI CẢ\".",
	]},
	# ───────── Chương 5: Gia phả bị cắt ─────────
	{"ch": 5, "at": "do", "goal": "Hỏi cụ Đồ Văn giữ đình", "lines": [
		"do:Gia phả họ nào cũng ở trong hậu cung. Người ngoài không xem.",
		"toi:Cháu không phải người ngoài. Cháu là con ông Thuận.",
		"Cụ Đồ đánh rơi cái bút. Mực loang thành hình một bàn tay.",
		"do:...Đừng nói cái tên ấy giữa ban ngày.",
		"do:Lấy cho lão một quả bí, đặt lễ. Có lễ thì sổ mới mở.",
	]},
	{"ch": 5, "at": "do", "goal": "Dâng cụ Đồ một quả bí", "need": {"bi": 1}, "take": true, "give": {"giapha": 1}, "clue": "giapha", "lines": [
		"Trang chi của bà Tằm bị cắt mất một nhánh, vết dao rất ngọt.",
		"do:Chính tay lão cắt. Lão viết sớ, lão đốt, lão khoá ba mươi bảy cái tên vào gốc đa.",
		"do:Tên bị khoá thì người sống không nhớ. Không nhớ thì không đau. Không đau thì làm ăn được.",
		"toi:Thế còn người chết?",
		"do:...Ban ngày của người sống. Họ chỉ còn ban đêm.",
	]},
	{"ch": 5, "at": "tinh", "goal": "Lên chùa hỏi sư cô Tịnh", "lines": [
		"tinh:Cụ Đồ nói thật, nhưng mới được một nửa.",
		"tinh:Khoá tên phải trả giá. Mỗi năm, sông đòi thêm một cái tên của người còn sống.",
		"tinh:Người ấy quên dần, rồi một đêm ra bến đứng và không về nữa.",
		"toi:Năm nay là ai?",
		"tinh:Con về nhà nhìn mâm cơm đi.",
	]},
	# ───────── Chương 6: Cái bát thừa ─────────
	{"ch": 6, "at": "ba", "goal": "Về xem bà thế nào", "lines": [
		"Trên mâm có ba cái bát. Bà đang xới cơm vào cái thứ ba.",
		"ba:Ơ... nhà có hai bà cháu, sao bà lại lấy ba bát nhỉ?",
		"ba:Mà cô... cậu là khách của ai thế?",
		"toi:Cháu {ten} đây mà bà.",
		"ba:{ten}... {ten}. Ừ. Cháu bà. Bà xin lỗi, dạo này đầu óc như có nước.",
		"ba:Con nấu cho bà bát canh cải. Hồi trước có người nấu ngon lắm, mà bà không nhớ là ai.",
	]},
	{"ch": 6, "at": "ba", "goal": "Hái 2 cây cải, bắt 1 con cá nấu canh cho bà", "need": {"cai": 2, "ca": 1}, "take": true, "clue": "thu", "lines": [
		"Bà húp một thìa, rồi đặt bát xuống rất khẽ.",
		"ba:Thằng Thuận nó hay nấu thế này. Cho tí gừng.",
		"ba:Con trai bà. Trời ơi, bà có một đứa con trai!",
		"ba:Lá thư... là bà nhờ cụ Đồ viết hộ, lúc bà còn nhớ. Bà sợ rằm này bà ra bến, không ai giỗ cho nó nữa.",
		"Bà khóc. Đến chiều, bà lại hỏi {anh} là ai.",
	]},
	# ───────── Chương 7: Tiếng mõ ─────────
	{"ch": 7, "at": "sau", "wait": true, "goal": "Cái mõ canh đê đã mất: hỏi bác Sáu Mộc", "lines": [
		"sau:Mõ nào? Đê có cần mõ đâu. Mười lăm năm không lũ.",
		"sau:...Sao tay bác cứ run thế này.",
		"sau:Gỗ mít còn một khúc. Đem cho bác 2 con cá đổi công, bác đẽo lại. Tay bác nhớ, đầu bác không.",
	]},
	{"ch": 7, "at": "sau", "goal": "Đưa bác Sáu 2 con cá để đẽo mõ", "need": {"ca": 2}, "take": true, "give": {"mo": 1}, "lines": [
		"Bác Sáu đẽo một mạch, không nhìn khúc gỗ lấy một lần.",
		"sau:Đúng cái mõ của ông Tuần đinh. Ông ấy gõ ba hồi là cả làng dậy.",
		"sau:Ông ấy... Thôi. Cầm lấy rồi đi đi.",
	]},
	{"ch": 7, "at": "mo_danh", "night": true, "goal": "Đêm, treo mõ lên điếm canh và gõ ba hồi", "need": {"mo": 1}, "take": true, "lines": [
		"Cốc. Cốc. Cốc.",
		"Cả làng im. Chó thôi sủa. Ếch thôi kêu.",
		"Từ màn sương, một người khoác áo tơi bước ra, người còn nhỏ nước.",
	]},
	{"ch": 7, "at": "cha", "night": true, "goal": "Nói chuyện với người gõ mõ", "clue": "mo", "lines": [
		"cha:Ai gõ đấy? Đến canh ba rồi à con?",
		"toi:...Bố?",
		"cha:Con ai mà lớn thế. Con bố bé lắm, cao đến đây thôi.",
		"cha:Bố dặn nó: canh ba bố chưa về thì gõ mõ cho làng dậy. Nó ngoan lắm, nó sẽ gõ.",
		"cha:Sao mãi bố không nghe thấy nhỉ?",
		"Gà gáy. Áo tơi đổ xuống đất, trống rỗng.",
	]},
	# ───────── Chương 8: Đêm nước đứng ─────────
	{"ch": 8, "at": "lanh", "wait": true, "goal": "Hỏi bà Mụ Lành, người đỡ đẻ cả làng", "lines": [
		"lanh:Bà đỡ cho ba đời. Bà không cần nhớ tên, bà nhớ cái rốn từng đứa.",
		"lanh:Đêm vỡ đê, bà vớt được có hai người. Còn lại trôi hết.",
		"lanh:Ai sai cắt đê thì bà không biết. Nhưng cái xẻng đêm ấy là xẻng nhà thằng Sáu.",
	]},
	{"ch": 8, "at": "sau", "goal": "Hỏi bác Sáu về đêm cắt đê", "lines": [
		"sau:Đêm ấy nước lên tới mặt đê chính. Cụ Khiêm bảo: không cắt thì mất cả làng.",
		"sau:Cắt phía xóm Bãi. Xóm nghèo, có ba chục nóc nhà.",
		"sau:Ông Thuận bảo gõ mõ cho người ta chạy đã. Cụ Khiêm không cho, sợ dân Bãi kéo lên giữ đê.",
		"sau:Bác cầm xẻng. Bác là đứa đào nhát đầu tiên.",
		"Bác Sáu úp mặt vào hai bàn tay đầy mùn cưa.",
	]},
	{"ch": 8, "at": "bai", "night": true, "goal": "Đêm, qua cầu tre sang xóm Bãi", "clue": "bai", "lines": [
		"luc:Nhà tôi ở đây. Chỗ anh chị đứng là cái giường.",
		"sen:Chúng tôi không đòi mạng ai. Chúng tôi đòi cái tên.",
		"luc:Không có tên thì không ai thắp hương. Không có hương thì không đi được.",
		"sen:Ông Thuận chạy sang gọi. Ông ấy cứu được chín đứa trẻ. Đến đứa thứ mười thì nước tới.",
		"luc:Làng bảo ông ấy cắt đê. Người chết có cãi được đâu.",
	]},
	# ───────── Chương 9: Đứa trẻ ngủ quên ─────────
	{"ch": 9, "at": "dau", "wait": true, "goal": "Tìm Đậu. Em ấy biết chuyện đêm đó", "lines": [
		"dau:Đêm ấy em đợi tiếng mõ. Bố anh chị bảo nghe mõ thì leo lên nóc nhà.",
		"dau:Em đợi mãi.",
		"dau:Anh chị không nhớ thật à? Ra điếm canh đi. Đêm, đứng đúng chỗ cũ.",
	]},
	{"ch": 9, "at": "mo_danh", "night": true, "goal": "Đêm, đứng ở điếm canh mà nhớ lại", "clue": "toi", "scene": [
		["scene_flood", "Mưa trắng trời. Bố buộc áo tơi, đặt cái dùi mõ vào tay đứa con chín tuổi."],
		["scene_flood", "\"Canh ba bố chưa về thì con gõ. Gõ thật to.\""],
		["scene_flood", "Sấm. Đứa bé sợ, chui vào đống rơm, bịt tai, rồi ngủ quên."],
		["scene_flood", "Lúc tỉnh dậy, trời đã sáng. Cái dùi vẫn khô trong tay."],
	], "lines": [
		"toi:Là tại mình.",
		"toi:Mình không gõ. Mẹ đưa mình đi, và mình để cả làng quên hộ.",
		"Dưới sông, ba mươi tám cái bóng cùng quay đầu lại nhìn.",
	]},
	# ───────── Chương 10: Cụ Khiêm ─────────
	{"ch": 10, "at": "tinh", "wait": true, "goal": "Không ngủ nổi. Lên chùa gặp sư cô", "lines": [
		"tinh:Đứa trẻ chín tuổi không giết ai cả. Người lớn cắt đê, rồi người lớn giấu.",
		"tinh:Con muốn chuộc thì đừng ôm lấy tội của người khác. Con đi đòi cho đúng người.",
		"tinh:Sớ khoá tên đốt rồi, nhưng cụ Khiêm là người giữ bản nháp. Cụ ấy không dám đốt nốt.",
	]},
	{"ch": 10, "at": "khiem", "goal": "Đối mặt với cụ Khiêm", "lines": [
		"khiem:{anh} muốn gì? Công lý? Công lý ăn được không?",
		"khiem:Một nghìn người làng trên, ba trăm... không, ba chục nóc xóm Bãi. Đêm ấy phải chọn.",
		"toi:Cụ chọn cả việc không cho gõ mõ.",
		"Cụ Khiêm im rất lâu.",
		"khiem:...Vợ tôi người xóm Bãi. Đêm ấy bà ấy về thăm mẹ.",
		"khiem:Tôi khoá tên để khỏi phải nhớ mình đã làm gì với bà ấy.",
		"khiem:Bản sớ ở dưới bát hương miếu cây đa. Đêm mà lấy. Ban ngày tôi không cho, vì ban ngày tôi không nhớ là mình muốn cho.",
	]},
	{"ch": 10, "at": "mieu", "night": true, "goal": "Đêm, lấy bản sớ dưới miếu cây đa", "clue": "so", "give": {"so": 1}, "lines": [
		"Tờ giấy dó còn nguyên. Ba mươi bảy cái tên, và một cái tên thứ ba mươi tám viết thêm, gạch đè nhiều lần.",
		"\"Lê Văn Thuận. Tội phá đê.\"",
		"Gốc đa rên lên như có người trở mình.",
	]},
	# ───────── Chương 11: Gom tên, sửa lễ ─────────
	{"ch": 11, "at": "do", "wait": true, "goal": "Đưa bản sớ cho cụ Đồ", "need": {"so": 1}, "lines": [
		"do:Mở khoá thì phải đọc đủ tên trước đông người, đêm rằm, ở bến.",
		"do:Cần giấy làm đèn hoa. Mỗi tên một đèn. Lão lo giấy, con lo tiền nến: 40 đồng.",
		"do:Và báo cho ông Tư chuẩn bị thuyền.",
	]},
	{"ch": 11, "at": "do", "goal": "Góp 40 đồng tiền nến cho cụ Đồ", "need": {"xu": 40}, "take": true, "give": {"den": 1}, "lines": [
		"do:Ba mươi tám chiếc đèn. Lão viết tên từng chiếc, tay không run nữa.",
		"do:Viết xong tên nào, lão nhớ ra mặt người ấy. Khổ thân lão. Đáng đời lão.",
	]},
	{"ch": 11, "at": "tu", "goal": "Nhờ ông Tư Chài lo thuyền", "lines": [
		"tu:Thuyền có. Ông chèo ra giữa dòng cho.",
		"tu:Ông nhớ ra rồi: đêm ấy ông cũng có thuyền. Ông buộc chặt vì sợ mất.",
		"tu:Lần này ông không buộc nữa.",
	]},
	# ───────── Chương 12: Rằm tháng Bảy ─────────
	{"ch": 12, "at": "ben", "night": true, "wait": true, "goal": "Đêm rằm: ra bến sông và chọn", "scene": [
		["scene_night", "Rằm tháng Bảy. Nước sông Vọng dâng ngang mặt bến."],
		["scene_night", "Cả làng lại ra đứng, mắt mở trừng. Bà nội đi đầu, chân đã chạm nước."],
		["scene_night", "{ten} cầm bản sớ trên tay. Cái mõ treo ngay cạnh. Phải chọn thôi."],
	], "lines": [], "choice": true},
]

const CLUES := {
	"bong": {"icon": "bong", "title": "Người đứng ở bến", "text": "Đêm, cả làng ra đứng quay mặt ra sông. Sáng không ai nhớ."},
	"anh": {"icon": "item_anh", "title": "Tấm ảnh bị cạo mặt", "text": "\"Thuận, vợ và con.\" Bố mình bị xoá khỏi ảnh và khỏi trí nhớ."},
	"bia": {"icon": "bia", "title": "Ba mươi bảy chỗ đục", "text": "Bia đình bị đục mất 37 tên. Có người cào: KHÔNG PHẢI CẢ."},
	"giapha": {"icon": "item_giapha", "title": "Khoá tên", "text": "Cụ Đồ khoá tên người chết vào gốc đa. Người sống quên, ngày thuộc về người sống, đêm thuộc về người bị quên."},
	"thu": {"icon": "item_thu", "title": "Ai gửi thư", "text": "Bà nhờ cụ Đồ viết, trước khi quên. Bà là cái tên sông đòi năm nay."},
	"mo": {"icon": "mo", "title": "Người gõ mõ", "text": "Bố vẫn đi canh mỗi đêm, chờ con gõ mõ."},
	"bai": {"icon": "luc", "title": "Xóm Bãi", "text": "Đê bị cắt để cứu làng trên. Bố chạy sang báo, cứu được chín đứa trẻ."},
	"toi": {"icon": "item_alert", "title": "Đêm ấy", "text": "Mình được dặn gõ mõ, nhưng sợ sấm và ngủ quên. Tội cắt đê không phải của mình."},
	"so": {"icon": "item_thu", "title": "Bản sớ gốc", "text": "37 tên người xóm Bãi, và tên bố bị gán tội phá đê."},
}

## Việc giúp riêng từng người: làm đủ cả thì làng mới chịu cùng thả đèn.
const FAVORS := {
	"hen": {"from": 3, "need": {"cai": 3}, "ask": "Cô đang thiếu 3 cây cải cho đám giỗ. Mà giỗ ai cô quên mất rồi.",
		"thanks": "Giỗ em gái cô! Nó lấy chồng xóm Bãi. Trời ơi, sao cô quên được nó..."},
	"tinh": {"from": 5, "need": {"rau": 4}, "ask": "Chùa hết rau. Cho nhà chùa 4 bó rau muống.",
		"thanks": "Đêm rằm nhà chùa sẽ tụng cho đủ từng tên. Không sót ai."},
	"tuan": {"from": 4, "need": {"ca": 4}, "ask": "Đi tuần đêm đói run. Kiếm cho tôi 4 con cá.",
		"thanks": "Tôi là một trong chín đứa bé ông Thuận cõng lên đê. Giờ tôi mới nhớ. Tôi đi cùng."},
	"lanh": {"from": 8, "need": {"bi": 2}, "ask": "Bà muốn nấu nồi chè bí cho lũ trẻ. 2 quả bí nhé.",
		"thanks": "Bà sẽ đọc tên từng đứa bà từng đỡ. Đọc bằng cái rốn, không cần sổ."},
	"sau": {"from": 8, "need": {"ca": 2, "rau": 2}, "ask": "Bác không nuốt nổi gì. Có rau với cá thì may ra: 2 bó rau, 2 con cá.",
		"thanks": "Bác sẽ đóng bè chở đèn. Và bác sẽ nói trước làng: nhát xẻng đầu là của bác."},
}

## Câu nói thường ngày theo chương: {người: [[chương từ, câu], ...]}.
const CHAT := {
	"ba": [[1, "Ăn gì chưa con? Gầy quá."], [2, "Mõ điểm rồi thì ở yên trong nhà."], [6, "Bà nhớ... bà nhớ cái gì ấy nhỉ. Con ngồi đây với bà."], [10, "Đêm qua bà mơ thấy bố con. Nó ướt hết."]],
	"khiem": [[1, "Về chơi thì về, đừng bới móc."], [4, "Bia đá cũ, có gì mà đọc."], [11, "Rằm này... tôi sẽ ra."]],
	"hen": [[1, "Rau tươi cá tươi đây! Bán cho cô đi."], [3, "Đậu nào? Làng này làm gì có đứa bé tên Đậu."], [8, "Cô hay mơ thấy nước. Nước ngọt lắm, cứ gọi cô xuống."]],
	"tu": [[1, "Cá sông Vọng béo lạ. Béo quá."], [4, "Đừng kéo lưới ban đêm. Lên toàn tóc."]],
	"dau": [[3, "Chơi trốn tìm không? Em trốn mười lăm năm rồi mà chưa ai tìm."], [9, "Lần này nhớ gõ nhé."]],
	"do": [[1, "Chữ nghĩa để thờ, không để hỏi."], [6, "Lão viết sớ cả đời, giờ nhìn giấy là sợ."]],
	"tinh": [[1, "Mô Phật. Đèn chùa thắp suốt đêm, sợ thì cứ lên."], [11, "Đừng cầu cho quên. Cầu cho chịu được."]],
	"sau": [[1, "Đóng quan tài nhiều hơn đóng giường. Lạ, làng có ai chết đâu."]],
	"lanh": [[1, "Uống nước lá vào cho mát. Đêm ngủ say, khỏi nghe."]],
	"tuan": [[1, "Tôi đi tuần đêm mà sáng dậy chẳng nhớ tuần được gì."], [4, "Ở gần đèn mà đi. Đèn là của người sống."]],
}

const CHAPTERS := ["", "Nắng quê", "Luật của đêm", "Cô bé ở bến", "Đếm người", "Gia phả bị cắt", "Cái bát thừa",
	"Tiếng mõ", "Đêm nước đứng", "Đứa trẻ ngủ quên", "Cụ Khiêm", "Ba mươi tám chiếc đèn", "Rằm tháng Bảy"]

const CHOICES := [
	{"id": "khoa", "title": "Đốt nốt bản sớ, giữ làng yên"},
	{"id": "mo", "title": "Gõ mõ, đọc đủ tên trước làng"},
	{"id": "thay", "title": "Thế chỗ bố làm người canh đêm"},
	{"id": "den", "title": "Cả làng cùng thả đèn"},
]

const ENDINGS := {
	"khoa": [
		["scene_night", "Lửa liếm hết ba mươi tám cái tên. Sông rút xuống. Bà nội quay vào nhà, hỏi tối nay ăn gì."],
		["scene_return", "Mùa ấy lúa trĩu bông. {ten} ở lại, trồng rau nuôi cá, cười nói với cả làng."],
		["scene_return", "Chỉ thỉnh thoảng nghe một đứa bé hỏi bi ve đâu. {ten} không hiểu nó hỏi ai.\nKẾT 1/4: Mùa Vàng"],
	],
	"mo": [
		["scene_flood", "Ba hồi mõ, muộn mười lăm năm. Cả làng giật mình tỉnh giữa bến."],
		["scene_night", "{ten} đọc từng tên. Đọc đến đâu, có người trong làng oà khóc đến đó."],
		["scene_return", "Năm sau mất mùa, đê phải đắp lại, cụ Khiêm lên huyện nhận tội. Bà nội nhớ đủ tên con cháu.\nKẾT 2/4: Ba Hồi Mõ"],
	],
	"thay": [
		["scene_night", "{ten} cởi áo tơi trên vai bố, khoác vào mình. \"Bố đi đi. Từ giờ con canh.\""],
		["scene_night", "Người gõ mõ nhìn con rất lâu, rồi mỉm cười: \"Lớn rồi.\""],
		["scene_flood", "Từ đó đêm nào làng cũng nghe đủ ba hồi. Không ai biết ai gõ.\nKẾT 3/4: Người Canh Đêm"],
	],
	"den": [
		["scene_lanterns", "Cô Hến thả đèn trước, gọi tên em. Rồi anh Tuần, bà Lành, sư cô, bác Sáu."],
		["scene_lanterns", "Cụ Khiêm quỳ xuống bến, tự đọc tên vợ, rồi tự nhận tội."],
		["scene_lanterns", "Bố đứng trên thuyền ông Tư, vẫy tay. {ten} gõ một tiếng mõ tiễn."],
		["scene_lanterns", "Trời sáng. Lần đầu sau mười lăm năm, đêm ở Trúc Vọng chỉ là đêm.\nKẾT 4/4: Quê Tôi"],
	],
}


static func fill(text: String, female: bool) -> String:
	return text.replace("{ten}", "Thương" if female else "Thành").replace("{anh}", "chị" if female else "anh")


static func chat(who: String, chapter: int) -> String:
	var line := ""
	for entry in CHAT.get(who, []):
		if chapter >= entry[0]:
			line = entry[1]
	return line
