# SPRITES MỚI (vn5–vn11 + ground3)

Trạng thái: **SẴN SÀNG** toàn bộ (đã cắt vào `assets/`, đã import Godot). Mọi sprite: nền trong suốt, **chân vật nằm ở đáy ảnh**. Chiều cao px là kích thước thật trong file (32px/ô). Ô chắn = số ô rộng gợi ý của vùng chắn ở chân (cao chắn 1 ô, nhà 2 ô); 0 = không chắn. Nguồn: `art_src/vn5..vn11.jpg`, cắt bởi `props2` trong `tools/make_sprites.py`.

Lưu ý: nhà Đường Lâm/ngói dùng cho Bắc Bộ; nhà trình tường cho Mông (KHÔNG phải nhà sàn); nhà sàn Thái cho Mù Cang; nhà rông/nhà dài cho Tây Nguyên; biệt thự Pháp cho Đà Lạt; mái lá cho Nam Bộ.


## Nhà & công trình Bắc Bộ — SẴN SÀNG — làng: ngocmia, ngorom, hoigat

| Tên mã | Mô tả | Kích thước px (r×c) | Loại | Chắn (rộng ô) |
|---|---|---|---|---|
| nha_bac_trang | Nhà ngói 3 gian tường vôi trắng, hiên, chum nước | 133×130 | nhà | 3 |
| nha_da_ong | Nhà tường đá ong nâu, ngói xám | 133×125 | nhà | 3 |
| nha_reu | Nhà cũ ngói phủ rêu xanh | 125×120 | nhà | 3 |
| cong_ngo_da_ong | Cổng ngõ hai trụ đá ong mái ngói ngắn | 87×100 | cổng | 1 |
| tuong_da_ong | Đoạn tường đá ong (nối 2-3 cái) | 62×60 | tường | 1 |
| tuong_voi_reu | Đoạn tường vôi rêu mái ngói úp | 75×70 | tường | 1 |
| cong_san_2tru | Cổng sân 2 trụ cánh gỗ | 98×90 | cổng | 1 |
| dinh_lang | Đình làng mái cong cột đỏ | 180×170 | nhà | 3 |
| da_co_thu | Đa cổ thụ rễ buông (điểm nhấn) | 243×230 | cây | 2 |
| gieng_da_ong | Giếng miệng đá ong, gầu tre | 43×48 | đồ vật | 1 |
| gian_to_hong | Giàn tơ hồng cam | 93×90 | cây | 1 |
| vai_tuong | Vại tương trên nền gạch | 51×40 | đồ vật | 1 |

## Đồng quê, mùa gặt — SẴN SÀNG — làng: dongvang, hoigat, ngorom

| Tên mã | Mô tả | Kích thước px (r×c) | Loại | Chắn (rộng ô) |
|---|---|---|---|---|
| cay_rom_tron | Cây rơm tròn | 84×90 | đồ vật | 2 |
| xe_cai_tien | Xe cải tiến chất rơm | 91×80 | đồ vật | 2 |
| nong_thoc | Nong thóc phơi | 64×36 | đồ vật | 1 |
| bep_rom | Bếp rơm có khói | 60×56 | đồ vật | 1 |
| rao_dam_but | Hàng rào dâm bụt (2 ô rộng) | 48×40 | cây | 1 |
| xe_dap_dung | Xe đạp tựa tường | 63×56 | đồ vật | 1 |
| ban_ghe_tre | Bàn ghế tre | 63×56 | đồ vật | 1 |
| be_nuoc_mua | Bể nước mưa xây gạch | 53×48 | đồ vật | 1 |
| cay_xoan | Cây xoan hoa tím (thân thẳng) | 113×160 | cây | 1 |
| choi_canh_lua | Chòi canh lúa 4 cột mái rơm | 101×130 | nhà | 1 |
| xe_trau_lua | Trâu kéo xe lúa | 112×90 | đồ vật | 2 |
| bo_lua_xep | Cụm bó lúa dựng chóp | 51×56 | đồ vật | 1 |

## Miền núi & Tây Nguyên — SẴN SÀNG — làng: taynguyen, mucang, hoangsu

| Tên mã | Mô tả | Kích thước px (r×c) | Loại | Chắn (rộng ô) |
|---|---|---|---|---|
| nha_rong_cao | Nhà rông mái lưỡi rìu cao, sàn cao (ô chắn: chỉ phần cột/gầm) | 164×220 | nhà | 3 |
| nha_dai_ede | Nhà dài Ê Đê 2 cầu thang | 173×140 | nhà | 4 |
| cay_neu | Cây nêu dải vải chim gỗ | 87×190 | đồ vật | 1 |
| kho_lua_cao | Kho lúa trên cột | 86×100 | nhà | 2 |
| che_ruou_can | Ché rượu cần | 53×56 | đồ vật | 1 |
| bo_cong_chieng | Bộ cồng chiêng treo giá | 64×70 | đồ vật | 2 |
| ca_phe_chin | Bụi cà phê hoa trắng quả đỏ | 53×56 | cây | 1 |
| nha_san_thai | Nhà sàn Thái mái mai rùa, gầm củi | 143×150 | nhà | 3 |
| con_nuoc | Cọn nước trên suối (đặt cạnh/trên nước) | 139×130 | đồ vật | 3 |
| nha_trinh_am_duong | Nhà trình tường mái âm dương rêu | 131×120 | nhà | 3 |
| cong_go_mai | Cổng gỗ mái ngói + tường đá khô | 82×90 | cổng | 2 |
| ngua_tho | Ngựa thồ gùi | 71×70 | đồ vật | 2 |

## Nam Bộ sông nước — SẴN SÀNG — làng: songnuoc

| Tên mã | Mô tả | Kích thước px (r×c) | Loại | Chắn (rộng ô) |
|---|---|---|---|---|
| nha_la_ba_gian | Nhà lá dừa 3 gian có võng | 144×130 | nhà | 4 |
| nha_san_dat_mui | Nhà sàn đước + cầu ván (đặt ven nước) | 230×150 | nhà | 4 |
| san_nuoc_ben | Sàn nước + bậc xuống | 81×70 | đồ vật | 2 |
| xuong_ba_la | Xuồng ba lá | 56×36 | đồ vật | 1 |
| ghe_thuong_ho | Ghe thương hồ có mui | 101×70 | đồ vật | 3 |
| cay_beo | Cây bẹo treo dứa dưa | 49×130 | đồ vật | 1 |
| dua_nuoc_cum | Cụm dừa nước | 48×56 | cây | 1 |
| dua_nghieng | Dừa nghiêng ra nước | 152×170 | cây | 1 |
| luc_binh | Thảm lục bình hoa tím | 52×36 | hoa | 1 |
| gian_phoi_ca | Giàn phơi cá khô | 79×80 | đồ vật | 2 |
| dam_duoc | Bụi đước rễ thở | 91×90 | cây | 2 |
| cau_khi_dai | Cầu khỉ tre (không chắn, đặt trên nước) | 55×44 | đồ vật | 1 |

## Khmer An Giang & Đà Lạt — SẴN SÀNG — làng: thotnot, hothong

| Tên mã | Mô tả | Kích thước px (r×c) | Loại | Chắn (rộng ô) |
|---|---|---|---|---|
| chua_khmer | Chùa Khmer mái tầng vàng đỏ Naga | 168×170 | nhà | 5 |
| thap_khmer | Tháp trắng Khmer | 56×110 | nhà | 1 |
| hang_thot_not | Hàng 3 thốt nốt | 197×190 | cây | 5 |
| nui_da | Núi đá xa (làm phông, hình chữ nhật) | 220×120 | phông | 0 |
| thot_not_hung_nuoc | Thốt nốt có thang tre ống hứng | 72×150 | cây | 1 |
| bep_nau_duong | Chảo nấu đường thốt nốt | 58×60 | đồ vật | 1 |
| bo_vang | Bò vàng | 51×46 | người/vật | 1 |
| biet_thu_phap | Biệt thự Pháp mái đỏ ống khói | 131×150 | nhà | 4 |
| biet_thu_nho | Nhà Pháp nhỏ tường kem | 98×100 | nhà | 3 |
| cong_vom_gach | Cổng vòm gạch Pháp | 100×110 | cổng | 3 |
| gian_hoa_giay_tim | Giàn hoa giấy tím trên cổng | 89×100 | cây | 3 |
| thong_ba_la_cao | Thông cao thân thẳng | 101×220 | cây | 1 |

## Sinh hoạt (người) — SẴN SÀNG — làng: mọi làng

| Tên mã | Mô tả | Kích thước px (r×c) | Loại | Chắn (rộng ô) |
|---|---|---|---|---|
| nguoi_gia_gao | Người giã gạo | 45×56 | người | 1 |
| nguoi_ganh_nuoc | Người gánh nước | 53×54 | người | 1 |
| ba_tem_trau | Bà ngồi têm trầu | 36×44 | người | 1 |
| ong_uong_che | Ông uống chè bên hiên | 62×64 | người | 2 |
| nguoi_dan_non | Người đan nón | 34×46 | người | 1 |
| gian_phoi_non | Giàn phơi nón lá | 65×50 | đồ vật | 2 |
| nguoi_xay_lua | Người xay lúa | 42×50 | người | 1 |
| nguoi_tho_xe_dap | Người dắt xe đạp thồ | 60×60 | người | 2 |
| tre_o_an_quan | Đám trẻ chơi ô ăn quan | 52×44 | người | 2 |
| co_tuong | Hai ông chơi cờ tướng | 64×54 | người | 2 |
| nguoi_ganh_lua | Người gánh lúa | 60×60 | người | 1 |
| nguoi_ban_rau | Người bán rau gánh | 62×58 | người | 2 |

## Hội làng & Đà Lạt — SẴN SÀNG — làng: hoigat, hothong

| Tên mã | Mô tả | Kích thước px (r×c) | Loại | Chắn (rộng ô) |
|---|---|---|---|---|
| dang_danh_du | Giàn đu tre | 93×120 | đồ vật | 3 |
| trong_hoi | Trống hội | 50×70 | đồ vật | 1 |
| gian_to_he | Gánh tò he | 71×80 | đồ vật | 2 |
| co_ngu_sac | Dây cờ ngũ sắc 2 cột | 105×100 | đồ vật | 3 |
| cam_tu_cau | Bụi cẩm tú cầu | 49×44 | hoa | 1 |
| mai_anh_dao | Mai anh đào | 129×130 | cây | 1 |
| cau_go_cong | Cầu gỗ cong qua hồ | 94×70 | đồ vật | 3 |
| thuyen_thien_nga | Thuyền thiên nga | 53×50 | đồ vật | 2 |
| xe_ngua | Xe ngựa Đà Lạt | 84×76 | đồ vật | 3 |
| rao_go_trang | Hàng rào gỗ trắng | 60×50 | tường | 2 |
| ghe_da_den | Ghế đá + đèn đường | 62×64 | đồ vật | 2 |
| nha_kinh_dau | Nhà kính dâu tây | 77×80 | nhà | 2 |

## Nền mới (ground3) — SẴN SÀNG — ô vuông 96×96, lặp được

| Tên mã | Mô tả | Làng |
|---|---|---|
| nuoc_phu_sa | Nước phù sa nâu đục | songnuoc |
| da_ong_nen | Nền đá ong rỗ cam nâu | ngocmia |
| san_dat_nen | Sân đất nện nâu nhạt | mọi làng Bắc |
| bun_ruong | Bùn ruộng nước có mạ non | dongvang, thotnot |
| co_kho | Cỏ khô vàng / lúa sau gặt đứng | hoigat, taynguyen |
| ruong_can | Ruộng sau gặt rạ rải | dongvang, ngorom |
| gach_xuong_ca | Gạch đỏ lát xương cá | ngocmia, hoigat (sân) |
| dat_xam_reu | Đất xám rêu xanh | hothong |
