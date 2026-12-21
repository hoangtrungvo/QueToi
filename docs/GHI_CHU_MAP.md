# Ghi chú map 10 làng (villages.gd / region.gd)

## Cấu trúc dữ liệu một làng (`Villages.DEFS[id]`)
- `size` (100–130 ô), `start`, `tint`, `base` (nền), `path_tile`, `water_tile`, `yard`, `wall_sprite`, `side_wall`, `carve`, `pad_tile`, `extras` (đồ trong sân), `border` (cây viền), `decor`, `gate`, `market`, `people`, `animals`, `jobs`, `looks`, `layout`.
- `layout` là danh sách lệnh theo thứ tự. Lệnh nền chạy trong `_init`, lệnh vật chạy trong `_build`.
- Hình: `["r",x,y,w,h]`, `["b",cx,cy,rx,ry,seed,độ_gồ_ghề]`, `["p",[điểm]]`, `["l",[điểm],bề_rộng]` (đường cong Catmull-Rom).
- Lệnh nền: `ground`, `road` (tuỳ chọn ô lát thứ 3), `water`, `bridge`, `field` (lô ruộng Voronoi + bờ), `terrace` (ruộng bậc thang theo đường đồng mức).
- Lệnh vật: `prop`, `house`, `street` (nhà hai bên đường, có sân/rào/cổng), `hedge`, `ring` (luỹ tre quanh làng, chừa cổng), `row`, `grove`, `scatter` (`water`/`road` cho phép), `lamps`, `gate`, `wall`, `mount` (núi xa vẽ bằng noise: da/rung/xa/nui).
- Id điểm giữ nguyên: `v_gate`, `v_cho`, `v_jobN`, `x_vN`, `v_<npc>`, `v_kidN`, `v_trauN`, `x_vcau`.

## Kiểm tra tự động (tests/test_villages.gd)
Kích thước ≥100x76, không còn `world.issues` (vật đè đường/nước, đặt chồng), điểm không nằm trong vật cản, người đứng ở ô đi được, nhà ≥6, cửa nhà nối ra đường, không vật chắn trên đường, mọi điểm tới được, điểm cách nhau ≥24px, dựng <6 giây.

## Sprite chưa dùng / nên dùng thêm
Xem `docs/SPRITES_MOI.md`. Chưa đặt: các sprite hoạt động người (giã gạo, phơi nón, đan lát) mới chỉ dùng một phần; đồ lễ hội; hồ sen riêng cho Ngọc Mía; voi, sân phơi cà phê (chưa có sprite).

## Lệnh mới: hamlet
`["hamlet", [x,y,w,h], [tên nhà], số nhà, {tuỳ chọn nhà}]` rải nhà trong hình chữ nhật; mỗi nhà tự chọn cổng (nam/tây/đông) và tự mở lối ngắn nhất ra đường gần nhất (tối đa 18 ô). `street` giờ thử lại lệch dọc đường nếu nhà đặt không được, mỗi nhà có màu tint mái ngẫu nhiên. Lệnh `gate` luôn chạy trước. Cổng rào được giữ trống (keep) và nhà bị loại nếu cổng/lối ra chạm vật chắn.

## Số nhà hiện tại
Ngọc Mía 38, Ngõ Rơm 53, Đồng Vàng 43, Hội Gặt 28, Thốt Nốt 44, Hoàng Su 38, Mù Cang 40, Hồ Thông 36, Sông Nước 59, Tây Nguyên 52. Thời gian dựng (đo trong test) khoảng 0,9–1,8 giây mỗi làng.

## Còn tồn tại
- Sông Nước: nước phù sa đã đọc ra là nước (sóng, ghe, lục bình) nhưng ở toàn cảnh vẫn nâu như đất; đêm tối vì không có đèn.
- Tây Nguyên: sân nhà rông là mảng đất đỏ viền răng cưa; nhà rải khá đều.
- Hội Gặt có 28 nhà, ít nhất trong các làng.
- Núi xa vẽ bằng noise, vẫn hơi nhẹ.
- Lô ruộng Voronoi có đường viền nâu hơi đều.
