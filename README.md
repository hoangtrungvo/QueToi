# Quê Tôi

Game 2D top-down ở làng quê Bắc Bộ: trồng rau, nuôi cá, câu cá, ngày rực rỡ, đêm u ám. Cốt truyện ở `COT_TRUYEN.md`.

## Chạy
Mở file `build\QueToi.exe`, hoặc chạy từ mã nguồn:
```powershell
& "D:\Godot_v4.8-stable_win64.exe" --path "D:\2D\QueToi"
```
Xuất lại file .exe:
```powershell
& "D:\Godot_v4.8-stable_win64_console.exe" --headless --path "D:\2D\QueToi" --export-release Windows build/QueToi.exe
```

## Mười làng xa
Ở cổng Trúc Vọng bấm E ("Đường đi xa") để chọn làng, đi mất vài giờ, lần đầu ghé được 10 đồng lộc đường. Mỗi làng là một bản đồ riêng: Ngọc Mía (cổng gạch, nhà ngói rêu), Ngõ Rơm, Đồng Vàng, Hội Gặt (Bắc Bộ), Thốt Nốt và Sông Nước (miền Tây), Hoàng Su (ruộng bậc thang), Mù Cang (nhà sàn, guồng nước), Hồ Thông và buôn Tây Nguyên (nhà rông). Trong làng: nói chuyện (có lời đồn liên quan Trúc Vọng), làm việc thuê theo mùa (gặt, câu, hái) mỗi việc một lần mỗi ngày, bán nông sản giá cao ở chợ riêng. Làng nào cũng có trẻ con chạy nhảy (thả diều, bắn bi, thổi sáo, lùa vịt), bé cưỡi trâu thổi sáo, bé dắt trâu, bé câu cá, cò trắng đậu ruộng (lại gần là bay), bướm, đàn chim bay ngang, lúa và hoa dại lay theo gió, cây phượng, cây gạo. Dữ liệu các làng nằm ở `scripts/villages.gd`.

## Thời tiết
Chu kỳ tám ngày: nắng (bóng mây), gió (lá bay), mưa, nắng, sương mù, nắng, giông (sấm chớp), nắng.

## Phím
WASD/mũi tên đi · Shift chạy · E/Space làm việc · 1–7 dụng cụ · Q đổi giống rau · G tặng quà · I tay nải · M bản đồ · J sổ việc (A/D đổi trang) · F5 lưu · Esc menu

## Cách chơi
- Dấu chấm than và dòng góc phải cho biết việc chính đang cần làm.
- Vườn đất khô (rau muống, cải, ớt, bí, cà tím): cuốc, gieo, tưới, gặt. Ngày mưa và giông khỏi tưới.
- Ruộng lúa: đầu game đồng là đất hoang. Cuốc để khai, cầm xẻng (7) đào mương từ sông hoặc ao tới ruộng; nước tràn sang các khóm đã khai kề nhau. Có nước mới cấy và lớn, 3 đêm thì gặt. Đào lại một ô mương để lấp.
- Thửa gần ao (phía nam ao cá) chỉ cần đào một ô là có nước.
- Ao: thả cá giống, mỗi ngày cho ăn bèo, đủ 3 ngày thì kéo được 5 con.
- Câu cá: quăng, đợi cắn, bấm E, rồi giữ E để giữ con cá trong thanh xanh.
- Chuồng gà: cho ăn lúa, hôm sau nhặt trứng. Bếp trong nhà: cải và cá thành bát canh.
- Tặng quà mỗi người một lần một ngày, đúng món thích được gấp đôi.
- Đêm: từ chương 2 có kẻ ướt đi tìm người ngoài vùng đèn. Sân nhà bà là chỗ an toàn.

## Sửa và thử
- Câu chuyện nằm hết trong `scripts/story.gd`: thêm một dòng vào `STEPS` là có thêm một bước.
- Hình: ảnh gốc ở `art_src/`, cắt bằng `python tools/make_sprites.py`.
- Thử luật và cốt truyện: `tests/test_game.gd`; chơi tự động trong làng: `tests/test_play.gd`.
```powershell
& "D:\Godot_v4.8-stable_win64_console.exe" --headless --path "D:\2D\QueToi" -s tests/test_play.gd
```
