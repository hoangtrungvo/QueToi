# NGHIÊN CỨU LÀNG QUÊ VIỆT NAM cho game "Quê Tôi"

Tài liệu cho hai người dùng: **agent vẽ sprite** và **agent dựng bản đồ**. Viết bằng lời tổng hợp, không chép nguyên văn nguồn.

**Quy ước độ tin cậy:** `[N]` = có nguồn trong mục 15 xác nhận; `[K]` = kiến thức chung về văn hoá/kiến trúc Việt Nam, nguồn tìm được không xác nhận trực tiếp (nên coi là gợi ý hợp lý, không phải số liệu). Kích thước sprite theo ô 16px logic; người cao ~2 ô.

## Mục lục
1. [Nguyên lý chung của làng Việt](#1-nguyên-lý-chung-của-làng-việt)
2. [Làng 1 – ngocmia: Đường Lâm](#2-làng-1--ngocmia-làng-cổ-bắc-bộ-kiểu-đường-lâm)
3. [Làng 2 – ngorom: ngõ làng mùa gặt](#3-làng-2--ngorom-ngõ-làng-đồng-bằng-bắc-bộ-mùa-gặt)
4. [Làng 3 – dongvang: đồng lúa chín](#4-làng-3--dongvang-đồng-lúa-chín-đbsh)
5. [Làng 4 – hoigat: sân phơi, hội làng](#5-làng-4--hoigat-làng-mùa-gặt-sân-phơi-hội-làng)
6. [Làng 5 – thotnot: An Giang/Tri Tôn](#6-làng-5--thotnot-an-giangtri-tôn)
7. [Làng 6 – hoangsu: Hoàng Su Phì](#7-làng-6--hoangsu-hoàng-su-phì)
8. [Làng 7 – mucang: Mù Cang Chải](#8-làng-7--mucang-bản-mù-cang-chải)
9. [Làng 8 – hothong: Đà Lạt](#9-làng-8--hothong-đà-lạt)
10. [Làng 9 – songnuoc: Nam Bộ sông nước](#10-làng-9--songnuoc-nam-bộ-sông-nước)
11. [Làng 10 – taynguyen: buôn Tây Nguyên](#11-làng-10--taynguyen-buôn-tây-nguyên)
12. [Bảng quy tắc dựng bản đồ làng Việt](#12-bảng-quy-tắc-dựng-bản-đồ-làng-việt)
13. [Bảng sprite ưu tiên cho cả 10 làng](#13-bảng-sprite-ưu-tiên-cho-cả-10-làng)
14. [Lỗi phổ biến các map hiện tại có thể đang mắc](#14-lỗi-phổ-biến-các-map-hiện-tại-có-thể-đang-mắc)
15. [Nguồn đã dùng](#15-nguồn-đã-dùng)

Ghi chú về tài sản hiện có (đọc từ `scripts/villages.gd` và thư mục `assets/`): đã có `nha_ngoi, nha_san, nha_trinh, nha_nuoc, nha_rong, cong_gach, da_co, gieng, rom_to, chum, met, rao, tre, cau, chuoi, xoai, dua, thotnot, thong, hoagiay, guong, xuong, ghe_cho, ben_go, cau_khi, cot_co, cot_rong, gian, da_xep, bo_lua, ban_tho, dinh, mieu, quan, trau, vit, ga, cho, kid1-6...`; nền: `grass, path, brick, water, plank, lua_chin, lua_xanh, duong_rom, ho, dat_do, da_phien, cat, da_xanh`. Mỗi làng hiện chỉ có **1 loại nhà** lặp đi lặp lại (`nha_ngoi` ×5 ở ngocmia, `nha_san` ×4 ở taynguyen...) → cảm giác "rập khuôn". Nên có biến thể (xem từng làng).

---

## 1. Nguyên lý chung của làng Việt

**Bắc Bộ (làng 1-4):** làng là một cụm khép kín, bao quanh bằng **luỹ tre** dày; có một hoặc hai **cổng làng** (trước/sau), cổng mang tên làng và câu đối; **cây đa** thường ở cổng, đình hoặc giữa làng; **đường chính nối cổng tới đình**; **giếng** ở trước làng hoặc giữa làng, thường gần đình/chùa/đền (coi là "con mắt" của làng); **ao** (cá, sen) nằm trước đình hoặc rải trong xóm, dân giặt vo gạo, thả bèo; **ngõ lát gạch** đan xen dẫn vào các xóm; **vườn cây ăn quả** sau nhà; **ruộng nằm ngoài luỹ tre**, không nằm giữa phố. Nhà quay mặt vào sân/ngõ, chính nhà ba gian hai chái, thường lệch hướng nam/đông nam [N: vovworld, vov5, vnexpress Đường Lâm; K cho hướng nam].

**Hệ quả cho map:** làng = *cụm dày* (nhà, ao, cây sát nhau) + *khoảng trống lớn* (ruộng) bao quanh. Map hiện tại rải nhà thưa đều giữa nền cỏ → trông như công viên chứ không phải làng.

**Miền núi:** nhà dựa lưng vào núi/đồi, mặt nhìn thung lũng; ruộng bậc thang nằm trên sườn dốc *phía trên hoặc bao quanh bản*; nhà người Thái ở thấp gần suối, nhà người Mông ở cao [N: vnexpress ruộng bậc thang Tây Bắc].

**Nam Bộ:** làng chạy **dọc sông/kênh** thành tuyến, nhà quay mặt ra nước (hoặc ra đường lộ nếu có), phía sau là vườn; ít chú trọng hướng nhà hơn Bắc Bộ [N: tapchixaydung].

**Tây Nguyên:** buôn vây quanh **nhà rông (hoặc nhà chung)** ở giữa, nhà ở xếp quanh, cây nêu dựng ở sân giữa [N: nhandan].

---

## 2. Làng 1 – ngocmia: làng cổ Bắc Bộ kiểu Đường Lâm

**(a) Bố cục.** Đường Lâm (Sơn Tây, Hà Nội) có cả trăm nhà cổ xây bằng đá ong; đường làng và ngõ **hẹp, vừa đủ xe đạp**, ngõ lát đá/gạch; cổng làng Mông Phụ kiểu "thượng gia hạ môn" (dưới là cổng, trên là gác nhà) nằm dưới cây đa hơn 300 năm; **đình Mông Phụ có sân thấp hơn mặt đất xung quanh**, nước mưa thoát qua hai cống như "râu rồng"; đình bố cục chữ Công (nghi môn → sân → đại đình, hai bên tả/hữu mạc). Giếng cổ miệng ghép bằng tảng đá ong sần, **không xây kè** [N: vnexpress Hồn quê; baodautu; tapchicongthuong]. Chuẩn bố cục: *cổng + cây đa → đường vào → đình + sân + ao trước đình → xóm nhà trong ngõ → luỹ tre → ruộng*. Ngõ rẽ vuông góc với đường chính, có đoạn **gãy khúc**, không thẳng như bàn cờ.

**(b) Nhà.** Nhà **ba gian hai chái hoặc 5-7 gian**, tường xây đá ong (nâu sẫm, mặt sần), hoặc gạch nung + vôi; mái ngói mũi/ngói ta thấp, dốc nhẹ, **hai đầu hồi**, nóc có bờ nóc; hiên rộng, cột gỗ, cửa bức bàn; **sân gạch phía trước, "nội tự ngoại khách"** (sân nhà thấp hơn mặt ngõ); cổng nhỏ xây gạch hoặc cổng gỗ mái ngói; tường bao đá ong cao ngang vai-đầu người; có **bể nước mưa, vại tương phơi sân, giàn tơ hồng/giàn mướp** [N: vnexpress; K cho chi tiết mái].

**(c) Thực vật.** Đa (cổng/đình, rễ buông), tre (luỹ làng, cụm cao 2-3 ô), cau, mít, chuối sau nhà, bưởi, hồng, ổi, giàn tơ hồng vàng cam phủ sân/tường, cúc, hoa giấy trước ngõ, sen ao. Mít/xoài trước nhà là *cây cổ thụ*, không phải cây lẻ tẻ.

**(d) Màu.** Nâu trầm đá ong, xám bạc cổng gỗ cũ, rêu xanh trên ngói, xanh đậm tre [N]. Ban ngày nắng dịu hơi vàng; chiều nắng xiên cam đỏ trên đá ong; tối đèn dầu vàng trong nhà.

**(e) Sinh hoạt.** Làm tương (vại tương phơi sân), nấu kẹo/bánh, giã gạo, quét sân, phơi rơm, hàng nước chè đầu cổng, ông bà ngồi hiên uống nước vối, nón lá, gánh [N tương; K còn lại].

**(f) Trẻ con/gia súc.** Chơi ô ăn quan, đánh đáo, nhảy dây, bắn bi, đánh chuyền, thả diều ngoài cánh đồng bên ngoài luỹ tre [N chung]. Gà, chó, mèo trên mái, trâu thường ở ngoài ruộng hoặc chuồng sau nhà, **không đi lang thang giữa sân đình**.

**(g) Hay làm sai.** Cổng làng dựng *giữa đồng* không gắn với luỹ tre; cổng không có cây đa; đình không có sân và ao; giếng xây miệng tròn bê tông; nhà lát đá xanh toàn bộ (trong khi đá ong mới là biểu tượng); mọi nhà **cùng 1 sprite, cùng hướng**; ao hình chữ nhật hoàn hảo (ao thật méo, bờ cỏ lổm nhổm); đường rộng 2-3 ô như đường ôtô (đường Đường Lâm chỉ đủ xe đạp ≈ **1-1,5 ô**).

**(h) Sprite thiếu (ngocmia).**
1. `tuong_da_ong` – đoạn tường đá ong cao ~1 ô, nâu sẫm lổ chỗ, có chân rêu (tiled, dài 2 ô).
2. `cong_ngo_da_ong` – cổng ngõ nhỏ: hai trụ đá ong + mái ngói ngắn, cao ~2,5 ô, rộng 2 ô.
3. `dinh_lang` – đình mái ngói cong 3 gian, cột gỗ, cao ~5 ô, rộng 7 ô (có sprite `dinh` nhưng kiểm tra kiểu mái cong và sân).
4. `san_dinh_ao` – ao trước đình bờ đá, vài lá sen (tile 6×4).
5. `gieng_da_ong` – giếng miệng ghép đá ong, gầu tre, cao ~1 ô.
6. `gian_to_hong` – giàn tơ hồng cam phủ khung tre, cao ~2 ô.
7. `vai_tuong` – 3 vại tương trên sân, ~1 ô.
8. `nha_ngoi_ba_gian_dau_hoi` – biến thể nhà ngói nhìn nghiêng, có hiên + chum nước, cao ~4 ô.
9. `be_nuoc_mua` – bể nước mưa xây gạch, ~1 ô.
10. `cay_da_co_thu` – đa cổ rễ buông, cao ~6 ô, tán 6 ô.
11. `cong_duong_ngo_gach` – tile lát gạch đỏ xương cá ngõ.

---

## 3. Làng 2 – ngorom: ngõ làng đồng bằng Bắc Bộ mùa gặt

**(a) Bố cục.** Làng xếp theo *ngõ*: một trục ngõ chính cong nhẹ, nhiều ngõ nhánh cụt; hai bên là **tường gạch/vôi** của từng nhà, cổng sân nhìn ra ngõ. Ở mùa gặt, **rơm, thóc trải khắp đường làng** để phơi hoặc cho xe cán [N: vnexpress Hà Nội mùa lúa chín]. Nhà *xếp sát hai bên ngõ*, không rời rạc giữa cỏ. Hiện map có trục dọc dài 40 ô và ngang 36 ô rộng 3-5 ô — quá rộng cho ngõ.

**(b) Nhà.** Nhà cấp 4 mái ngói đỏ-nâu bạc, tường gạch trát vôi **loang rêu, bong tróc**, cổng sân xây gạch hai trụ (cánh gỗ hoặc sắt), mái hiên chè, bếp rơm riêng bên chái, vườn chuối sau. Tường bao ~1,5 ô cao, đỉnh tường có mảnh sành/ngói úp [K].

**(c) Thực vật.** Chuối (cụm sau nhà), tre, xoan, cau, mít, bưởi, ổi, dâm bụt làm hàng rào, rau muống/ao bèo, hoa mười giờ. Cây ở mặt ngõ thường là **xoan, phượng, bàng** che bóng.

**(d) Màu.** Vàng rơm + xám vôi + đỏ ngói bạc + xanh rêu. Buổi chiều nắng xiên làm rơm óng vàng, bóng đổ xanh lam-tím.

**(e) Sinh hoạt.** Gánh lúa, xe cải tiến/xe đạp thồ rơm, đập lúa, đạp lúa, xay lúa, rê thóc dưới gió, quạt, cào rơm, đun bếp rơm (khói bay trên mái), phơi thóc trên nong, nia, cót; rơm **đánh đống tròn thành cây rơm** ở góc sân/đầu vườn [N: vnexpress; K].

**(f) Trẻ con/gia súc.** Trẻ chạy nhảy, nằm lăn trên đống rơm, đá cầu, chơi chuyền, thả diều; chó nhà, gà bới rơm, vịt từ ao, trâu **chỉ xuất hiện khi dắt đi/về qua ngõ**, buổi sáng và chiều.

**(g) Sai thường gặp.** Phủ `duong_rom` thành *toàn bộ mặt đường đều nhau* (thật ra rơm dày ở giữa, mỏng ở mép, chồng lên gạch/đất); đường thẳng tắp hai trục vuông góc; nhà đặt giữa đường thay vì lùi sau tường; không có tường bao nên chẳng ra "ngõ"; rơm_to rải đều không có quy tắc.

**(h) Sprite thiếu (ngorom).**
1. `tuong_gach_voi_reu` – đoạn tường gạch vôi rêu, 1,5 ô cao, tile ngang 2 ô.
2. `cong_san_gach_2_tru` – cổng sân hai trụ, cánh gỗ, 2×2 ô.
3. `cay_rom_tron` – cây rơm hình nón tròn, ~2,5 ô cao (có `rom_to`, cần biến thể).
4. `xe_cai_tien_cho_rom` – xe thồ chất rơm/thóc, 2×1,5 ô.
5. `nong_thoc_phoi` – nong tròn đầy thóc, ~1 ô (tile).
6. `bep_rom_khoi` – bếp rơm với khói, 1 ô.
7. `hang_rao_dam_but` – hàng rào dâm bụt, 1 ô × 2.
8. `xe_dap_dung` – xe đạp tựa tường, 1,2 ô.
9. `ban_tre_ghe_mat` – bộ bàn ghế tre ngoài hiên, 1,5 ô.
10. `ao_bem_beo_ngo` – ao nhỏ bèo xanh, bờ đất.
11. `phuong_xoan` – cây xoan/bàng che ngõ, cao 5 ô.

---

## 4. Làng 3 – dongvang: đồng lúa chín đồng bằng sông Hồng

**(a) Bố cục.** Ruộng chia **thửa vuông-vức-không-đều**, ngăn bằng **bờ ruộng hẹp (≈ 0,5 ô)** quanh co, đường làng bằng đất/đá chạy dọc **mương thuỷ lợi**, có **con đê/đường bờ cao hơn mặt ruộng**. Làng nằm *thành đảo xanh* (tre, cây) giữa biển lúa, cách nhau bởi cánh đồng. Chòi canh/lều trông lúa (cao, mái lá/rơm, 4 cột) dựng *giữa đồng* hoặc cạnh bờ mương. Núi xa chỉ hiện ở chân trời (không ở sát đồng bằng sông Hồng, trừ vùng Ba Vì/Tam Đảo) [K].

**(b) Nhà.** Không nhiều nhà trong khung hình; nhà thấy ở xa là cụm mái ngói đỏ sau luỹ tre. **Chỉ vài nhà** cạnh đường vào làng; không rải nhà khắp ruộng.

**(c) Thực vật.** Lúa (vàng chín cong đòn; mới gặt thì gốc rạ nâu), cỏ bờ, **cây đơn lẻ** trên bờ (xoan, đa, bàng, gạo) cho bóng nghỉ, chuối quanh nhà, bèo trên mương, hoa dại, cò trắng. Hoàng hôn: bầu trời cam-hồng.

**(d) Màu.** Vàng óng + xanh non ruộng chưa chín xen lẫn (vì gieo không đều [N: tuyến Tà Pạ cũng thế]), bầu trời xanh nhạt, tre xanh sẫm, bóng đổ xanh lam; chiều vàng cam. Sau gặt chuyển nâu rạ [N].

**(e) Sinh hoạt.** Gặt bằng liềm, đập lúa bằng giằn/máy đập, gánh bó lúa trên đòn gánh, xe thồ, phơi rạ, trâu cày, nghỉ trưa dưới chòi, mang cơm ra đồng, mũ/nón lá, áo bà ba nâu, khăn mỏ quạ [K; N: vần công trong mùa gặt].

**(f) Trẻ con/gia súc.** Thả diều trên bờ đê, bắt cua/ốc ngoài ruộng sau gặt, đuổi chuồn chuồn; trâu ngâm mương, cò đứng sau lưng trâu; vịt chạy đồng.

**(g) Sai thường gặp.** Lúa rải **crop_lua_2 ngẫu nhiên** kiểu chấm rời (140 cây trên cả map) trông như hoa dại, không phải ruộng liền thửa; không có bờ ruộng thấy rõ; **đường quanh co vẽ bằng mảng chéo bậc thang** (paths đang là hình chéo nhiều đoạn) khiến góc cạnh; ruộng và cỏ trộn lẫn; nhà nước (`nha_nuoc`, mái lá) ở đồng bằng Bắc; trâu "ngâm mình" nhưng chỉ có nước 8×5 ô ở góc, không phải mương nối.

**(h) Sprite thiếu (dongvang).**
1. `thua_ruong_lua_chin` – tile lúa chín liền thửa 2×2 ô, có bông cong (thay cho chấm rời).
2. `bo_ruong_co` – tile bờ ruộng cỏ hẹp nâu-xanh (ngang + dọc + góc).
3. `choi_canh_lua` – chòi canh 4 cột mái rơm, cao ~3,5 ô.
4. `muong_nuoc_tuoi` – tile mương nhỏ có bờ cỏ.
5. `cau_ban_tre_ngan` – cầu ván tre qua mương, 2×1 ô.
6. `bu_nhin_dong` – bù nhìn (đã có `bu_nhin`; cần nhìn đúng nón + áo).
7. `bo_lua_gat_xep` – bó lúa gặt dựng thành cụm chóp, ~1 ô.
8. `xe_trau_cho_lua` – xe trâu chở lúa, 3×2 ô.
9. `co_trang_bay` – đàn cò (animation), ~0,7 ô.
10. `cay_xoan_don` – cây đơn lẻ trên bờ, 4 ô.
11. `tram_bom_nuoc` – trạm bơm nhỏ gạch, 2 ô.

---

## 5. Làng 4 – hoigat: làng mùa gặt, sân phơi, hội làng

**(a) Bố cục.** **Sân đình / sân hợp tác xã** là *khoảng trống lớn lát gạch hoặc đất nện* ở giữa/đầu làng, bên cạnh cây đa và đình; thóc phơi trải ở đó, lúc hội thì dùng làm sân chơi. Cổng làng nhỏ ở mép luỹ tre. Ruộng sau luỹ tre. Có **cột cờ/cây nêu** ở sân đình trong hội. Đình, đa, ao thành cụm [N: sân phơi nay bị thay bằng lòng đường – nghĩa là sân phơi từng là *khoảng trống riêng của làng*; N vietnam.vn].

**(b) Nhà.** Như làng 1-2, nhưng *mỗi nhà có sân phơi riêng* trước nhà (sân gạch 3×4 ô) – nơi phơi thóc, nong nia. Có nhà mái bằng sau này nhưng game nên giữ ngói.

**(c) Thực vật.** Đa, xoan, phượng, mít, soài; cờ hội; **hoa giấy, cúc vàng** trang trí.

**(d) Màu.** Vàng thóc, đỏ cờ, nâu gạch, xanh tre; cờ ngũ sắc.

**(e) Sinh hoạt.** Phơi thóc, đảo thóc bằng cào gỗ, rê thóc, quạt, sàng sảy; hội: kéo co, đánh đu, chọi gà, thi nấu cơm, hát chèo/ca trù, múa rối nước tại ao đình, trống hội; hàng gánh bánh trôi, kẹo kéo, tò he, đèn kéo quân (tuỳ mùa) [N kéo co/ đánh đu/ tò he; K còn lại].

**(f) Trẻ con.** Đánh đáo, nhảy dây, ô ăn quan, thả diều thi, nặn tò he, chạy chơi lăn trên rơm [N].

**(g) Sai thường gặp.** Sân phơi *nằm trong ruộng* (đã đặt `duong_rom` zone ở y=30-37, nằm gần mép nam, ổn nhưng không có tường/cột); không có đình dù là hội làng; cờ chỉ 1 cột cờ; cổng dựng 1 mình trên đường vào, không có luỹ tre nối hai bên; thóc phơi chỉ là bó lúa `bo_lua` chứ không có nong/thảm.

**(h) Sprite thiếu (hoigat).**
1. `san_phoi_thoc_vang` – tile thóc vàng trải trên gạch, 2×2 (có vệt cào).
2. `cao_go_dao_thoc` – cào gỗ cán dài, tựa tường, 1,5 ô.
3. `nong_nia_chong` – chồng nong/nia, 1,2 ô.
4. `co_ngu_sac_dinh` – cờ hội treo dây, 3 ô ngang.
5. `dang_danh_du` – giàn đu tre, 4 ô cao.
6. `san_keo_co` – dây thừng kéo co + vạch, 4×1 ô.
7. `gian_hang_to_he` – gánh tò he/kẹo, 1,5×2.
8. `trong_hoi` – trống lớn trên giá, 1,5 ô.
9. `ban_tho_hoi` – bàn thờ/cỗ hội, 2×1,5.
10. `cot_co_cao` – cột cờ cao 6 ô.
11. `ao_dinh_mua_roi` – ao + nhà thuỷ đình (nếu muốn).

---

## 6. Làng 5 – thotnot: An Giang/Tri Tôn

**(a) Bố cục.** Vùng **Bảy Núi (Thất Sơn)**: núi đá mọc **đột ngột giữa đồng bằng phẳng**; ruộng trũng bao quanh núi; **hàng thốt nốt** dọc bờ ruộng, bờ mương, ven đường; **chùa Khmer** (Nam tông) tựa lưng vào núi, nhà dân Khmer quanh chùa; kênh (Vĩnh Tế) và mương dẫn nước; cụm **cây trâm** trên đất cao xen ruộng [N: vnexpress Tà Pạ]. Lúa chín không đồng loạt nên **thửa vàng xen thửa xanh** [N: nongnghiepmoitruong].

**(b) Nhà.** Nhà người Khmer: nhà sàn gỗ thấp hoặc nhà đất mái ngói/tôn, **sân rộng**, hàng rào cây (dâm bụt/xương rồng/chè); mái ngói đỏ nhạt hoặc lá thốt nốt/lá dừa. Chùa Khmer: mái nhiều tầng, đầu hồi nhọn **hình rắn thần Naga**, màu vàng-đỏ-trắng, tháp nhỏ (Sa-la) [K; N: chùa Soài So].

**(c) Thực vật.** **Thốt nốt** (thân thẳng cao 8-15 m, tán hình quạt lớn ở đỉnh, thường mọc *theo hàng*, không rải đều), trâm, dừa, xoài, me, bông súng/sen ở ao, cỏ gấu, lục bình trên kênh.

**(d) Màu.** Xanh rộng + vàng sau gặt + nâu đất; **bầu trời mênh mông xanh sáng**, mây trắng; núi xanh xám mờ; thốt nốt xanh olive; chùa vàng nổi bật.

**(e) Sinh hoạt.** Trèo thốt nốt lấy nước (ống tre buộc vào cuống buồng), **nấu đường thốt nốt**, làm bánh bò thốt nốt, gặt vần công [N], đi xuồng/ghe nhỏ trên kênh, chăn bò (bò Bảy Núi), sư Khmer đắp y cam đi khất thực [K].

**(f) Trẻ con/gia súc.** Bò (nhiều hơn trâu ở vùng Khmer), vịt chạy đồng, gà; trẻ chơi nhảy sông, bắt cá đồng, thả diều, đá cầu.

**(g) Sai thường gặp.** **Thốt nốt rải ngẫu nhiên** 26 cây khắp map (thật ra *hàng thẳng ven bờ*, nhóm 3-6 cây); không có núi (đồng bằng phẳng + núi đột ngột là đặc trưng); không có chùa Khmer; `nha_nuoc` mái lá không đặc trưng cho Khmer; cầu `ben_go` và `xuong` quá nhiều; **toàn bộ nền `lua_xanh` đơn điệu** (cần thửa vàng xen xanh).

**(h) Sprite thiếu (thotnot).**
1. `nui_da_thot_not` – dãy núi đá xa, xám-xanh, 12×5 ô (để nền).
2. `chua_khmer` – chùa Khmer mái tầng vàng-đỏ, đầu hồi Naga, cao ~6 ô, rộng 9 ô.
3. `thap_khmer_nho` – tháp trắng nhỏ, cao 3,5 ô.
4. `hang_thot_not` – nhóm 3 thốt nốt thẳng hàng, mỗi cây cao 6-7 ô.
5. `thot_not_non` – thốt nốt nhỏ, 3 ô.
6. `ong_hung_nuoc_thot_not` – ống tre buộc trên cây + thang tre, ~2 ô.
7. `bep_nau_duong` – chảo nấu đường thốt nốt, 2×1,5.
8. `nha_san_khmer` – nhà sàn gỗ Khmer, mái ngói, cao ~4 ô.
9. `bo_vang` – bò vàng (đứng/nằm), 1,5×1.
10. `xuong_nho_kenh` – xuồng nhỏ ven kênh.
11. `cay_tram_cum` – cụm trâm tán thấp, 3 ô.
12. `thua_lua_vang_xen_xanh` – tile hai màu lúa.

---

## 7. Làng 6 – hoangsu: Hoàng Su Phì

**(a) Bố cục.** Ruộng bậc thang **ôm sườn núi thành đường đồng mức cong**, mỗi bậc cao 0,5-1 ô; bản **nằm thưa trên các sườn thoải/mỏm đồi giữa bậc thang**, nhà nằm xen kẽ ruộng (bản Luốc có >160 ha ruộng xen khu làng) [N: baohatinh/mia]; suối chảy giữa; rừng cây **ở đỉnh núi**. Mùa nước đổ (cuối T5-đầu T6): bậc thang gương nước; mùa lúa chín (cuối T9-đầu T10): vàng [N].

**(b) Nhà.** Dân tộc Dao, La Chí, Nùng, Mông. Nhà **trình tường** (tường đất nện dày 40-60 cm, cao 2-3 m) của người Mông/Dao/Lô Lô; mái **ngói âm dương** hoặc **tranh/cọ** (bản Phùng có nhà lợp lá cọ của người Dao [N]); hai cửa (chính + phụ), cửa chính mở vào trong, **không dùng bản lề sắt**, ít cửa sổ; nhà **dựa lưng vào núi**; sân bao tường đá khô 200-300 m² với **cổng gỗ có mái**; trồng đào, mận, lê [N: vietnamplus]. Người Dao và Tày ở Hoàng Su Phì cũng ở nhà sàn [N: vjol].

**(c) Thực vật.** Lúa bậc thang, ngô (sau gặt), đào/mận/lê quanh nhà, thông/sa mộc ở đỉnh núi, tre, cây dẻ, hoa dại; sương mù.

**(d) Màu.** Nâu đất trình tường, xám nâu ngói âm dương rêu, xanh/vàng ruộng, **xanh lam xám sương**; nước đổ thì ánh bầu trời trong ruộng; mùa lúa chín vàng + nâu.

**(e) Sinh hoạt.** Gùi trên lưng (không gánh đòn), cày trâu bậc thang, dẫn nước bằng máng tre, phơi ngô treo gác bếp, rượu ngô, vải chàm, khâu thổ cẩm, phơi lanh; chợ phiên.

**(f) Trẻ con/gia súc.** Trẻ cõng em, đánh quay, đẩy gậy, chơi cà kheo; trâu, dê, ngựa thồ, lợn đen, gà; gia súc **ở chuồng bên hông nhà hoặc dưới gầm sàn** (nhà sàn).

**(g) Sai thường gặp.** **Bậc thang chia băng ngang thẳng** ("bands" 3 hàng ngang, đồng màu xen kẽ) — thực tế là các đường *cong đồng mức*, bậc rộng hẹp khác nhau; nhà `nha_trinh` đặt trên *đường đất đỏ ở đáy*, không nằm "dựa lưng vào núi"; không có tường đá khô quanh sân; đường thẳng cắt qua sườn núi; **thông** ngay trong ruộng; không có suối/máng nước; không có núi dốc nền (thiếu cảm giác độ cao).

**(h) Sprite thiếu (hoangsu).**
1. `nha_trinh_tuong_mai_am_duong` – biến thể mái ngói âm dương rêu, 2 cửa, cao ~4 ô.
2. `nha_trinh_mai_co_tranh` – biến thể mái tranh/cọ.
3. `cong_go_mai_nho` – cổng gỗ có mái, 2,5×2.
4. `tuong_da_khop_san` – tường đá khô quanh sân, tile.
5. `bac_thang_cong_dong_muc` – tile bậc thang góc/cong (4 hướng).
6. `mang_tre_dan_nuoc` – máng tre dẫn nước, 2×1.
7. `gac_bep_phoi_ngo` – gác treo ngô dưới mái, 1,5.
8. `guong_mong_lung_gui` – NPC gùi (đã có người), gùi tre 1 ô.
9. `cay_dao_mai_nha` – cây đào/mận trước nhà (hoa hồng nhạt), cao 3 ô.
10. `trau_bac_thang` – trâu đang cày, 2×1.
11. `bia_dat_so_do` – cột/lúa phơi, 1 ô.
12. `suoi_nho_da_phien` – tile suối nhỏ đá phiến.

---

## 8. Làng 7 – mucang: bản Mù Cang Chải

**(a) Bố cục.** Ruộng bậc thang của người Mông ở La Pán Tẩn, Dế Xu Phình, Chế Cu Nha; ở La Pán Tẩn địa hình bằng hơn, **ruộng ôm sát bản, suối chảy giữa** [N: mia]. Nhà người **Thái ở thấp gần sông/suối**, nhà người Mông ở cao [N: vnexpress]. Bản người Thái: nhà sàn **xếp thành dãy** theo hướng suối, đường đất giữa các nhà, có **khu sân chung**, cổng bản; nước chảy qua máng/rãnh, **guồng nước (cọn nước)** đặt trên suối cạnh bản [K cho guồng/cọn; nguồn tìm được không xác nhận].

**(b) Nhà.** *Nhà sàn Thái*: sàn gỗ cao 1,5-2 m trên **cột gỗ tròn đặt đá kê**, mái hình **mai rùa** (hai đầu hồi bo tròn) lợp ngói hoặc tranh/gianh; gầm sàn nuôi gia súc/để củi, cối giã gạo; cầu thang ở đầu hồi, có hiên/sàn phơi (sàn ‘chan’) ở trước, 2 cầu thang. *Nhà Mông*: nhà đất/trình tường, mái ngói, lưng dựa núi (giống Hoàng Su) [K; N chung].

**(c) Thực vật.** Lúa nương/lúa bậc thang, ngô, tre/nứa, chuối, đào rừng (xuân), cây hồng, **cây to trên đỉnh núi là rừng pơ mu**, hoa dại.

**(d) Màu.** Mùa lúa chín (cuối T9-T10): *"những con sóng vàng, núi vàng"* [N]; mùa đổ nước: gương nước phản xạ; sương mù trắng xám buổi sáng; nhà gỗ nâu sẫm; váy áo màu thổ cẩm đỏ-xanh-vàng.

**(e) Sinh hoạt.** Cọn nước múc nước đổ vào máng; giã gạo bằng chày/cối (thuỷ lực); gùi lúa; phơi lúa trên sàn trước nhà; khèn, múa xoè (Thái), múa khèn (Mông); dệt thổ cẩm; rượu cần.

**(f) Trẻ con/gia súc.** Đánh quay, ném còn (Thái), đi cà kheo, đá cầu, hái hoa; trâu, ngựa, dê, gà, lợn, chó; **gà/lợn ở gầm sàn**; trâu ở chuồng cạnh nhà.

**(g) Sai thường gặp.** Gọi chung "nhà sàn" cho cả Mông (không ở nhà sàn); tên NPC Mông (Mế Giàng, Páo) ở nhà sàn Thái; **guồng nước đặt trên đất khô giữa bản** thay vì nằm trên suối; bậc thang là băng ngang; trâu ở đường đất; nhà dạng sàn nhưng **vẫn có cỏ xanh phủ cả chân sàn** (cần gầm sàn tối, vài đồ vật).

**(h) Sprite thiếu (mucang).**
1. `nha_san_thai_mai_rua` – nhà sàn mái mai rùa, cao ~5 ô, rộng 7 ô, gầm cột nhìn thấy.
2. `cau_thang_go_hien_san` – cầu thang + sàn trước, 2×2.
3. `con_nuoc_guong` – cọn nước lớn, đường kính ~4 ô, trên dòng suối.
4. `mang_nuoc_tre_dai` – máng nước tre 6×1 ô tile.
5. `coi_gia_gao_thuy_luc` – cối giã gạo đòn bẩy nước, 3×1,5.
6. `san_phoi_lua_go` – sàn phơi gỗ, 3×2.
7. `gau_san_cui_cho` – gầm sàn có củi/gà, overlay.
8. `ngua_tho` – ngựa thồ, 2×1,2.
9. `gui_tre_lung` – gùi tre đặt đất, 1 ô.
10. `bap_ngo_treo` – ngô treo xà, 1,5 ô.
11. `cay_pomu_cao` – cây pơ mu cao 7 ô cho sườn núi.
12. `ruong_bac_thang_cong` – tile bậc thang cong (dùng chung với hoangsu).

---

## 9. Làng 8 – hothong: Đà Lạt

**Lưu ý lớn:** trong `villages.gd`, mô tả "Tây Nguyên · hồ xanh, đồi thông..." hơi nhầm; Đà Lạt thuộc Lâm Đồng, **cao nguyên Lâm Viên**, khí hậu mát, văn hoá khác buôn làng. Nên đổi nhãn region thành "Lâm Đồng/Đà Lạt".

**(a) Bố cục.** Thành phố-làng trên **đồi thoải**; Đà Lạt có >1.300 công trình/biệt thự Pháp phần lớn xây từ **1920-1930**, nằm rải trên đồi; hồ ở đáy thung lũng, đường **cong theo triền đồi**, nhà **bậc thang theo sườn**, lát đá hoặc nhựa; có **cụm biệt thự 15-17 căn trên một đồi** [N: vov, baophapluat, vnexpress]. Rừng thông bao quanh; hồ có cầu gỗ, ven hồ là đường dạo, bờ cỏ, nhà thuyền.

**(b) Nhà.** Biệt thự Pháp: **mái ngói đỏ dốc**, ống khói, tường sơn trắng/vàng kem/gạch lộ, cửa gỗ cổ kiểu Pháp, cổng vòm cung, tường gạch loang lổ rêu [N: vnexpress]; hiên, ban công; lối đi lát đá; hàng rào gỗ/sắt thấp; vườn hoa phía trước; có hồ bơi ngoài trời ở khu nghỉ. Nhà dân thường: tường gạch, mái tôn/ngói màu, hiên hoa.

**(c) Thực vật.** **Thông ba lá** (thân thẳng cao, tán phía trên – không phải tán tròn), **mai anh đào** (hoa hồng, nở ~10 ngày quanh Tết, ~cuối T12-giữa T1) [N: vinwonders/vnexpress], **cẩm tú cầu** (đầu xuân, xanh-tím-hồng), hoa giấy (giàn trước cổng, tím/hồng/đỏ), phượng tím (hè), lavender, hoa cải, hoa hồng, cúc, dã quỳ (T11-12), hồng/dâu tây ở vườn.

**(d) Màu.** Mát: xanh thông thẫm, đỏ ngói, hồng-tím hoa, **sương mù trắng sữa buổi sáng**, nắng nhẹ trong; chiều tím-hồng; đêm lạnh có đèn vàng.

**(e) Sinh hoạt.** Ngắm hoa, du lịch, chèo thuyền hồ, đi ngựa, bán dâu/atiso/hồng, bán len, xe ngựa, ngồi cà phê.

**(f) Trẻ con/gia súc.** Chơi ven hồ, đạp xe, thả diều; **không có trâu** (rất ít); ngựa kéo xe, chó, mèo, vịt/thiên nga hồ.

**(g) Sai thường gặp.** **Đường `dat_do` đỏ như Tây Nguyên** (Đà Lạt chủ yếu đường nhựa/đá, đất xám nâu); `nha_nuoc` (nhà mái lá) và `chuoi` ở Đà Lạt; **nhà `nha_ngoi` kiểu Bắc Bộ** (mái ngói hiên rộng) thay vì villa Pháp; hoa giấy chỉ là cụm bụi rời, không thành giàn; thông 36 cây rải ngẫu nhiên; hồ hình chữ nhật 36×10 (hồ thật có bờ **uốn mềm, khúc khuỷu**); không có độ cao/đồi; "ben_go" bến thuyền trông hồ như ao.

**(h) Sprite thiếu (hothong).**
1. `biet_thu_phap_mai_do` – biệt thự mái ngói đỏ dốc + ống khói, cao ~5 ô, rộng 7 ô.
2. `biet_thu_phap_nho` – biến thể nhỏ, tường kem.
3. `cong_vom_gach_phap` – cổng vòm cung, 3×3.
4. `gian_hoa_giay_tim` – giàn hoa giấy trên cổng, 3×2.
5. `thong_ba_la_cao` – thông thẳng cao 8 ô, tán trên.
6. `cum_cam_tu_cau` – bụi cẩm tú cầu xanh-hồng, 1,5.
7. `mai_anh_dao_no` – cây mai anh đào hoa hồng, 4 ô.
8. `cau_go_cong_ho` – cầu gỗ cong, 6×2.
9. `thuyen_thien_nga` – thuyền thiên nga/đạp vịt, 2×1.5.
10. `xe_ngua_da_lat` – xe ngựa, 3×2.
11. `hang_rao_go_trang` – hàng rào gỗ trắng thấp, tile.
12. `ghe_da_ven_ho` – ghế đá + đèn đường kiểu cổ, 1,2×2.
13. `vuon_dau_tay_nha_kinh` – luống dâu/nhà kính nhỏ.

---

## 10. Làng 9 – songnuoc: Nam Bộ sông nước

**(a) Bố cục.** Làng phát triển **theo tuyến dọc sông/kênh/rạch** [N: stdjssh]; nhà **quay mặt ra nước hoặc ra đường lộ** [N: tapchixaydung]; trước nhà: **sàn nước/bến nước** (tắm giặt, vo gạo, rửa rau – nơi nhà và sông giao nhau [N: sggp]), neo xuồng; sau nhà: vườn cây ăn trái (dừa, chôm chôm, bưởi, xoài, mận), ao; **cầu khỉ** (một thanh tre nhỏ + tay vịn tre) qua kênh ở nhiều chỗ [N: kienthuc]; chợ nổi nằm trên sông lớn (Cái Răng ở Cần Thơ; chợ nổi Cà Mau trên sông Gành Hào, cao điểm 4-6h sáng, **cây bẹo** treo hàng trên sào [N: mia, doanhnhanplus]). Làng không ra khỏi đường thuỷ: **mọi chỗ ở đều tiếp giáp nước**.

**(b) Nhà.** Nhà truyền thống ba gian (hai chái), khung gỗ/tràm, **vách lá dừa**, mái lá dừa nước (chằm lá) hoặc ngói âm dương, sàn đất hoặc **sàn gỗ cách nước 1-1,5 m** với nhà sàn Xóm Mũi [N: vietnamnet, doanhnhanplus]; cột đước/tràm; hiên rộng thông gió; mái thấp dốc để chống nắng mưa; nhà có thể không cửa (xóm nhà không cửa ở Đất Mũi) [N]; ngoài ra: nhà lá + cầu tre + xuồng; nhà cổ Nam Bộ mái ngói âm dương, hoa văn gỗ chạm, sân gạch tàu.

**(c) Thực vật.** **Dừa** (thân cong nghiêng ra nước, 8-12 m), **dừa nước** (cụm lá thẳng mọc mép nước), chuối, đước/mắm/bần (Cà Mau, rễ thở), bèo lục bình tím nhạt trôi, sen, mướp/bầu bí giàn, xoài, chôm chôm, mận, mít, hoa mai vàng (Tết), hoa dâm bụt, bông súng, rau muống.

**(d) Màu.** **Nước phù sa nâu đục** (không xanh dương), cây xanh đậm, mái lá nâu vàng, ghe sơn xanh/đỏ/trắng, trái cây rực (dứa vàng, thanh long hồng); nắng gắt trưa; sáng sớm sương; chiều vàng đỏ.

**(e) Sinh hoạt.** Chèo xuồng, bán hàng trên ghe, chợ nổi, rao hàng bằng cây bẹo, thả lưới, câu cá, đóng đáy, chằm lá, nấu bánh xèo, làm bánh tráng, phơi cá/khô, hái trái, treo võng dưới hiên, nghe vọng cổ.

**(f) Trẻ con/gia súc.** Bơi lội, nhảy cầu, bắt cá, bắn bi, đá dế, chơi cò cò; vịt (đông nhất), gà, chó, **không phải trâu giữa chợ**; heo; trâu ít ở đồng vườn sau.

**(g) Sai thường gặp.** **`path_tile = plank` toàn bộ đường** (thật ra phần lớn là đường đất/đá, ván chỉ ở **cầu và bến**); nước **xanh** như hồ thay vì nâu đục; **đường ngang chữ L cắt đôi làng** thay vì chạy song song sông; nhà không có sàn nước; nhà 4 chiếc đều `nha_nuoc` giống nhau; cầu khỉ chỉ ở 1-2 chỗ; ghe nằm rải rác trong sông không sắp xếp tại bến; "chợ nổi" chỉ có `quan` (sạp) trên đất, không có nhiều ghe tụ hội; dừa **thẳng tắp** thay vì nghiêng cong.

**(h) Sprite thiếu (songnuoc).**
1. `nha_la_ba_gian` – nhà lá hai chái, mái lá dừa, hiên, cao ~4 ô.
2. `nha_san_dat_mui` – nhà sàn cột đước, cao ~4,5 ô, rộng 6.
3. `san_nuoc_ben` – sàn nước + bậc xuống nước, 3×2.
4. `cau_khi_tre_dai` – cầu khỉ 6×1 ô (tile).
5. `xuong_ba_la` – xuồng ba lá (nằm ngang/dọc), 3×1.
6. `ghe_thuong_ho_mui` – ghe thương hồ có mui, 5×2.
7. `cay_beo_sao_hang` – cây bẹo treo dưa/thơm, cao 4 ô.
8. `dua_nuoc_cum` – cụm dừa nước mép sông, 2×2.
9. `dua_nghieng` – dừa cong ra mặt nước, cao 8 ô.
10. `bap_lau_luc_binh` – thảm lục bình trôi, 2×1.
11. `gian_muop_bau` – giàn mướp (đã có `gian`; thêm trái).
12. `vong_hien_nha` – võng mắc hiên, 1,5×1.
13. `be_phoi_tra_ca` – giàn phơi cá/khô, 2.
14. `dam_duoc_ban_roi` – bụi đước/bần rễ thở, 2×2.

---

## 11. Làng 10 – taynguyen: buôn Tây Nguyên

**(a) Bố cục.** **Nhà rông** (Ba Na, Gia Rai, Xơ Đăng) là *công trình cao nhất và ở trung tâm sân chung*; nhà ở xếp quanh; **cây nêu dựng trước sân nhà rông/nhà chung**, trung tâm lễ hội [N: nhandan Cơ Ho]; với người Ê Đê: **nhà dài** (xây theo **trục bắc-nam** [N: nhandan]) xếp song song nối tiếp nhau, mỗi buôn có một nhà chung. Vùng đất đỏ bazan, cao ~600 m, hai mùa mưa-khô; mùa khô (T11-T4) cảnh đẹp nhất [N]. Cà phê là cây nổi bật (Buôn Ma Thuột thủ phủ) [N]; Buôn Đôn có rừng khộp [N].

**(b) Nhà.**
*Nhà rông*: mái cao hình **lưỡi rìu/lưỡi búa** vươn thẳng lên trời (Gia Rai mảnh như rìu dựng ngược, Ba Na mềm hơn) [N]; cao 8-20 m (có nhà 15-16 m), dài ~10 m rộng 4-6 m, **sàn cao** trên cột gỗ, **12 cột lớn** (cột giữa cao 7 m), không xi măng/sắt; đầu cầu thang chạm **rau dớn (Ba Na)** hoặc **quả bầu (Gia Rai)** [N]; mái tranh, cầu thang thẳng một lối; hai đầu mái trang trí hình cánh chim/sừng.
*Nhà dài Ê Đê*: mái tranh, đỉnh mái cách sàn 4-5 m, **sàn và vách bằng phên nứa**, lòng nhà rộng 4,5-5,5 m; **gầm sàn cao hơn 1 m** nuôi trâu, bò, lợn, gà [N]; **hai cầu thang trước nhà**: khách và chủ, mỗi cầu 5-7 bậc, đầu cầu chạm **trăng lưỡi liềm + hai bầu tròn** (mẫu hệ) [N]; trong nhà: ghế dài **Kpan** (một khúc gỗ dài tới 20 m), cồng chiêng, ché rượu cần, sừng trâu [N].
*Nhà sàn Ba Na, Xơ Đăng*: nhỏ hơn, mái tranh dốc, sàn cao ~1,5-2 m.

**(c) Thực vật.** Cà phê (hoa trắng đầu mùa khô ~T2-3 [K, nguồn không xác nhận], quả đỏ chín T10-12), tiêu, bơ, sầu riêng, chuối, mít, xoài, **cây bông gòn/cây kơ-nia** thân to trong buôn, rừng khộp lá rụng mùa khô, cỏ tranh, hoa dã quỳ.

**(d) Màu.** **Đất đỏ cam bazan** là nền chủ đạo (đường, sân, rãnh), mái tranh vàng nâu, gỗ nâu sẫm, cà phê xanh đậm; thổ cẩm đỏ-đen-trắng; trời xanh sáng mùa khô; mùa mưa xanh thẫm; nắng chiều đỏ rực trên đất đỏ.

**(e) Sinh hoạt.** Đánh cồng chiêng (UNESCO) [N], múa xoang, uống rượu cần quanh ché, hái cà phê, phơi cà phê trên sân, dệt thổ cẩm, đan gùi, săn bắt/hái rừng, voi (Buôn Đôn), lễ đâm trâu/mừng lúa mới (cây nêu 4 nhánh/1 nhánh [N]).

**(f) Trẻ con/gia súc.** Đánh quay (con quay gỗ), kéo co, đi cà kheo, chơi trốn tìm, tắm suối; trâu, bò, lợn, gà, chó; **gia súc ở gầm sàn** hoặc buộc cột; voi nhà ở Buôn Đôn.

**(g) Sai thường gặp.** Chỉ có 4 `nha_san` lặp lại cho Ê Đê, Ba Na…; `nha_rong` quá thấp/nhỏ so với nhà ở (6 ô vs ~12-16 ô); nhà dài Ê Đê không có (nhà phải dài ≥ 8-15 ô); **cây nêu 1 chiếc thấp**, không bố trí giữa sân; **chuối và xoài** thay cà phê; đường đất đỏ chỉ là `path`; `base = dat_do` toàn bộ nhưng chỉ có 3 bãi cỏ (đúng hướng, nhưng cần cỏ tranh khô vàng); hồ/suối là ô chữ nhật; không có gầm sàn nuôi gia súc.

**(h) Sprite thiếu (taynguyen).**
1. `nha_rong_cao_luoi_riu` – nhà rông mái cao 12 ô, rộng 8 ô, sàn cao, cầu thang.
2. `nha_dai_e_de` – nhà dài tranh 14×5 ô, sàn cao 1,5 ô, 2 cầu thang trăng lưỡi liềm.
3. `cay_neu_che_cao` – cây nêu cao 8 ô, dải vải, chim gỗ.
4. `cot_neu_tho_cam` – cột nêu nhỏ trang trí.
5. `nha_san_ba_na_nho` – nhà sàn nhỏ mái tranh dốc.
6. `kho_lua_san_cao` – kho lúa trên cột (có rào chuột), 2×3.
7. `che_ruou_can` – ché rượu cần + cần, 1×1.
8. `bo_cong_chieng` – bộ cồng chiêng treo giá, 2×1.5.
9. `cay_ca_phe_chin` – bụi cà phê hoa trắng/quả đỏ, 1.5.
10. `san_phoi_ca_phe` – sân phơi cà phê, tile.
11. `cay_ko_nia_bong_gon` – cây thân to trong buôn, 6 ô.
12. `gui_dan_ban` – gùi, giỏ đan, 1.
13. `voi_nha_nho` – voi buôn (nếu Buôn Đôn), 4×3.

---

## 12. Bảng quy tắc dựng bản đồ làng Việt

| # | Quy tắc | Áp dụng |
|---|---|---|
| 1 | **Làng = cụm dày + khoảng trống lớn.** Nhà, cây, ao, giếng, đình, chùa tập trung trong vòng bao; ruộng nằm ngoài. Đừng rải đều toàn map. | Mọi làng |
| 2 | **Đường chính 1-1,5 ô** (Bắc Bộ), ngõ 1 ô; đường vào làng có thể 2 ô. Không dùng dải rộng 3-5 ô. | Bắc Bộ |
| 3 | **Không đường thẳng tuyệt đối.** Đường gãy 1-2 khúc, bờ ruộng uốn lượn; dùng điểm dừng (đa, giếng, ao) làm lý do đổi hướng. | Mọi làng |
| 4 | **Lũy tre bao quanh làng Bắc Bộ**, chỉ chừa cổng; cổng luôn đi kèm cây đa/cây lớn, không đặt cổng giữa đồng trơ. | Bắc Bộ |
| 5 | **Nhà quay mặt ra ngõ/sân (Bắc), ra nước (Nam), lưng dựa núi (Mông/Dao), mặt xuống thung lũng.** Không quay lưng vào đường. | Mọi làng |
| 6 | **Mỗi nhà có "bộ đồ đi kèm":** sân, cổng/rào, 1-2 chum/vại, cây (chuối/cau/mít), vật phơi. Không để nhà trần giữa cỏ. | Mọi làng |
| 7 | **Ít nhất 2-3 biến thể nhà/mỗi làng** (to-nhỏ, hai hướng, hai màu mái); đừng lặp 5 lần một sprite. | Mọi làng |
| 8 | **Ao/hồ có bờ cong, không hình chữ nhật.** Bờ cỏ lổm nhổm, vài cây thuỷ sinh. | Mọi làng |
| 9 | **Cây ở nhóm, theo chức năng:** tre thành luỹ, chuối sau nhà, đa ở cổng/đình, thốt nốt thẳng hàng ven bờ, thông thành khoảnh theo sườn đồi. Hạn chế `scatter` ngẫu nhiên đều. | Mọi làng |
| 10 | **Ruộng là thửa liền, bờ thấy rõ (0,5 ô)**; không rải cây lúa lẻ từng chấm. Trên nền ruộng, cho vài thửa khác màu (xanh/vàng) [N: gieo không đồng loạt]. | Ruộng |
| 11 | **Ruộng bậc thang = đường cong đồng mức**, mép tường đá/đất; không dùng băng ngang thẳng. Nhà nằm *trên mỏm, giữa các bậc*, không ở đáy phẳng. | Hoàng Su, Mù Cang |
| 12 | **Trâu bò gần chuồng/ruộng/mương/bờ ao**, không đi giữa sân đình hay chợ (trừ lúc dắt đi). Vịt gần nước, gà gần sân/rơm. | Mọi làng |
| 13 | **Đường chính phải có điểm đến** (đình, chợ, bến nước, nhà rông). Đoạn cụt cho phép nhưng phải kết thúc bằng cổng nhà/ao/giếng. | Mọi làng |
| 14 | **Sử dụng tile nền theo vùng:** Bắc = đất nâu + cỏ + gạch; Nam = đất nâu + ván ở cầu/bến; Tây Nguyên = đỏ bazan; Đà Lạt = cỏ xanh + đá xám. Không dùng `dat_do` cho Đà Lạt, không dùng `plank` cho cả đường Nam Bộ. | Mọi làng |
| 15 | **Sắp xếp theo độ cao nhìn (y-sort) và để hở nền dưới gầm sàn.** Nhà sàn có gầm tối (gia súc, củi), không phủ cỏ giữa cột. | Nhà sàn |
| 16 | **Đặt "điểm nhấn thị giác" 1-2 vật rất lớn mỗi map** (cây đa, nhà rông, chùa Khmer, biệt thự) để người chơi nhận ra bản sắc từ xa. | Mọi làng |
| 17 | **Mùa/giờ:** gặt = vàng cam; sáng = sương xanh; chiều = nắng xiên, bóng dài xanh lam-tím; đừng chỉ đổi tint toàn cục, thêm bóng đổ. | Mọi làng |

---

## 13. Bảng sprite ưu tiên cho cả 10 làng

Độ quan trọng: **A** = sửa đúng bản sắc, tác động lớn; **B** = tăng độ sống/đa dạng; **C** = chi tiết thêm. Chiều cao theo ô (người = 2 ô).

| Ưu tiên | Tên mã | Mô tả cho người vẽ | Cao (ô) | Làng |
|---|---|---|---|---|
| A | `thua_ruong_lua_chin` | Tile lúa chín liền thửa, bông cong, 2×2, có biến thể xanh | tile | dongvang, hoigat, hoangsu |
| A | `bo_ruong_co` | Tile bờ ruộng hẹp (thẳng/góc), cỏ + đất | tile | nhiều |
| A | `cong_ngo_da_ong` | Cổng ngõ hai trụ đá ong + mái ngói ngắn | 2,5 | ngocmia, ngorom |
| A | `tuong_da_ong` / `tuong_gach_voi_reu` | Tường rào đá ong và tường vôi rêu, tile 2×1 | 1-1,5 | ngocmia, ngorom |
| A | `nha_ngoi_ba_gian_dau_hoi` | Nhà ngói Bắc Bộ, hiên + chum, 3 biến thể | 4 | ngocmia, ngorom, hoigat |
| A | `cay_da_co_thu` | Đa cổ rễ buông, tán rộng | 6 | ngocmia, hoigat |
| A | `nha_rong_cao_luoi_riu` | Nhà rông mái cao 12 ô, sàn cao, cầu thang chạm | 12 | taynguyen |
| A | `nha_dai_e_de` | Nhà dài tranh, 2 cầu thang trăng, sàn cao | 4,5 (dài 14) | taynguyen |
| A | `cay_neu_che_cao` | Cây nêu cao, dải vải, chim gỗ | 8 | taynguyen |
| A | `nha_san_thai_mai_rua` | Nhà sàn Thái mái mai rùa, gầm cột | 5 | mucang |
| A | `con_nuoc_guong` | Cọn nước lớn trên suối | 4 | mucang |
| A | `nha_trinh_tuong_mai_am_duong` | Tường đất dày, mái âm dương rêu, 2 cửa | 4 | hoangsu |
| A | `bac_thang_cong_dong_muc` | Tile bậc thang cong 4 hướng, tường đất/đá | tile | hoangsu, mucang |
| A | `biet_thu_phap_mai_do` | Biệt thự mái đỏ dốc, ống khói, ban công | 5 | hothong |
| A | `chua_khmer` | Chùa Khmer mái tầng vàng đỏ, Naga | 6 | thotnot |
| A | `hang_thot_not` | Hàng 3 thốt nốt thẳng | 6-7 | thotnot |
| A | `nui_da_thot_not` | Núi đá xa 12×5 | 5 | thotnot |
| A | `nha_la_ba_gian` / `nha_san_dat_mui` | Nhà lá và nhà sàn đước ven kênh | 4-4,5 | songnuoc |
| A | `san_nuoc_ben` | Sàn nước + bậc xuống | 2 | songnuoc |
| A | `xuong_ba_la` / `ghe_thuong_ho_mui` | Xuồng ba lá và ghe có mui | 1-2 | songnuoc |
| A | `cau_khi_tre_dai` | Cầu khỉ tre dài, tile | 1 | songnuoc |
| B | `san_phoi_thoc_vang` | Thảm thóc trên sân gạch, vệt cào | tile | hoigat, ngorom |
| B | `nong_nia_chong` / `nong_thoc_phoi` | Nong nia tròn đầy thóc, chồng nong | 1 | hoigat, ngorom |
| B | `cay_rom_tron` | Cây rơm tròn nón | 2,5 | ngorom, hoigat |
| B | `dinh_lang` + `san_dinh_ao` | Đình mái cong, sân thấp, ao | 5 | ngocmia, hoigat |
| B | `gieng_da_ong` | Giếng miệng đá ong, không kè | 1 | ngocmia |
| B | `choi_canh_lua` | Chòi 4 cột mái rơm | 3,5 | dongvang |
| B | `xe_trau_cho_lua` | Xe trâu chở lúa | 2 | dongvang |
| B | `muong_nuoc_tuoi` | Mương nhỏ bờ cỏ | tile | dongvang |
| B | `thong_ba_la_cao` | Thông cao thân thẳng | 8 | hothong |
| B | `gian_hoa_giay_tim` | Giàn hoa giấy tím/hồng trên cổng | 2-3 | hothong |
| B | `cau_go_cong_ho` | Cầu gỗ cong qua hồ | 2 | hothong |
| B | `cay_beo_sao_hang` | Cây bẹo treo hàng | 4 | songnuoc |
| B | `dua_nghieng` / `dua_nuoc_cum` | Dừa cong ra nước, dừa nước mép sông | 8 / 2 | songnuoc |
| B | `bap_lau_luc_binh` | Thảm lục bình | tile | songnuoc |
| B | `bo_cong_chieng`, `che_ruou_can` | Cồng chiêng + ché | 1,5 | taynguyen |
| B | `cay_ca_phe_chin` | Bụi cà phê quả đỏ/hoa trắng | 1,5 | taynguyen |
| B | `kho_lua_san_cao` | Kho lúa trên cột | 3 | taynguyen, mucang |
| B | `cong_go_mai_nho` + `tuong_da_khop_san` | Cổng gỗ mái, tường đá khô | 2 | hoangsu |
| B | `mang_nuoc_tre_dai` | Máng tre dài | tile | hoangsu, mucang |
| B | `ngua_tho` | Ngựa thồ có yên | 2 | hoangsu, mucang |
| B | `ong_hung_nuoc_thot_not` + `bep_nau_duong` | Hứng nước & nấu đường | 2 | thotnot |
| B | `bo_vang` | Bò vàng | 1,5 | thotnot |
| C | `xe_dap_dung`, `ban_tre_ghe_mat`, `hang_rao_dam_but` | Đồ phụ cho sân/ngõ | 1,2 | ngorom |
| C | `gian_to_hong`, `vai_tuong`, `be_nuoc_mua` | Chi tiết sân nhà Đường Lâm | 1-2 | ngocmia |
| C | `co_trang_bay`, `bu_nhin_dong`, `bo_lua_gat_xep` | Chi tiết ruộng | 0,7-2 | dongvang |
| C | `dang_danh_du`, `san_keo_co`, `trong_hoi`, `gian_hang_to_he` | Đồ hội làng | 2-6 | hoigat |
| C | `xe_ngua_da_lat`, `thuyen_thien_nga`, `cum_cam_tu_cau`, `mai_anh_dao_no` | Đà Lạt | 1-4 | hothong |
| C | `vong_hien_nha`, `be_phoi_tra_ca`, `dam_duoc_ban_roi` | Nam Bộ | 1-2 | songnuoc |
| C | `san_phoi_ca_phe`, `gui_dan_ban`, `voi_nha_nho` | Tây Nguyên | 1-4 | taynguyen |

---

## 14. Lỗi phổ biến các map hiện tại có thể đang mắc

(Suy ra từ đọc dữ liệu `villages.gd`; chưa chạy game.)

1. **Rải ngẫu nhiên:** `scatter` (tre, chuối, thốt nốt, thông, hoa giấy, lúa) phân phối đều → không ra "cụm"/"luỹ"/"hàng".
2. **Một sprite nhà lặp lại** (`nha_ngoi` ×5-6, `nha_san` ×4, `nha_nuoc` ×4), cùng hướng.
3. **Đường quá rộng** (3-5 ô) và thẳng ngang/dọc, với nhiều làng dùng `paths` hình chữ thập.
4. **Nhà không có "đồ đi kèm"**; không có tường/rào/sân quanh nhà; ngõ không có tường kẹp hai bên.
5. **Ruộng = chấm lúa rời** (`crop_lua_*` 80-160 cây) thay vì thửa liền có bờ.
6. **Bậc thang bằng băng ngang** (bands) thay vì đường cong; nhà đặt đáy phẳng.
7. **Hồ/ao chữ nhật**, không bờ cong (hothong 36×10, thotnot 14×6, dongvang 8×5).
8. **Nền sai vùng:** `dat_do` ở Đà Lạt; `plank` làm toàn bộ đường Nam Bộ; `lua_xanh` toàn nền ở An Giang; thiếu núi ở Tri Tôn.
9. **Văn hoá lẫn lộn:** Mù Cang gọi "nhà sàn" cho Mông (Thái mới ở sàn); "Hồ Thông" ghi vùng Tây Nguyên; chuối + xoài trong buôn thay vì cà phê; nhà mái lá dùng cho Đà Lạt/Bắc Bộ.
10. **Nhà rông/đình/chùa nhỏ quá** so với nhà ở; cây nêu chỉ 1 cái thấp.
11. **Thiếu "điểm nhấn" bản sắc:** không có cây đa lớn ở cổng, không có chùa Khmer, không có cọn nước trên suối, không có cầu khỉ/sàn nước dọc kênh.
12. **Gia súc đứng giữa đường/sân** thay vì ở chuồng/ruộng/bờ ao.

---

## 15. Nguồn đã dùng

*Ghi chú:* công cụ tìm kiếm trả về bài tổng hợp từ các URL dưới đây; mục `[K]` ở trên là kiến thức chung của người viết khi nguồn không xác nhận; số liệu kích thước/độ cao nhà rông, diện tích ruộng giữa các nguồn không thống nhất – nên coi là ước lượng.

**Bố cục làng Bắc Bộ, Đường Lâm**
- https://vovworld.vn/colorful-vietnam-vietnams-54-ethnic-groups/structure-of-traditional-viet-village-1122285.vov5
- https://vov5.vov.gov.vn/village-life/typical-characteristics-of-villages-in-northern-vietnam-1458882.vov5
- https://vov5.vov.gov.vn/village-life/village-and-components-to-make-vietnamese-villages-look-1448561.vov5
- https://vnexpress.net/hon-que-moc-mac-o-lang-co-duong-lam-2950809.html
- https://vnexpress.net/nhung-net-co-duong-lam-3105263.html
- https://baodautu.vn/duong-lam---lang-viet-co-dau-tien-duoc-xep-hang-di-tich-quoc-gia-d135277.html
- https://tapchicongthuong.vn/ve-xu-doai-tham--lang-co-ap-hai-vua-74073.htm
- https://thuonghieucongluan.com.vn/hon-viet-trong-sac-mau-duong-lam-a129693.html
- https://vnexpress.net/ha-noi-mua-lua-chin-2198326.html
- https://www.vietnam.vn/dac-san-ngay-mua
- https://nongnghiepmoitruong.vn/coi-xay-lua-d326378.html
- https://baonghean.vn/en/o-dau-nong-nia-dan-sang-10070611.html

**Trò chơi dân gian, đời sống**
- https://baonghean.vn/en/tro-ve-tuoi-tho-qua-nhung-tro-choi-dan-gian-10121655.html
- https://vnexpress.net/tro-choi-thoi-tho-au-3261585.html
- https://vnexpress.net/canh-dieu-con-khong-2247599.html
- https://vnexpress.net/net-moc-mac-cua-tre-em-nong-thon-2196469.html

**Tri Tôn / An Giang**
- https://vnexpress.net/mua-lua-chin-tren-thung-lung-ta-pa-4991242.html
- https://vnexpress.net/mua-vang-o-an-giang-4830065.html
- https://nongnghiepmoitruong.vn/bay-nui-tag43593/
- https://news.laodong.vn/du-lich/kham-pha/tri-ton-lap-lanh-huyen-tich-mien-bien-vien-an-giang-1445949.html

**Hoàng Su Phì, nhà trình tường**
- https://www.vietnamplus.vn/doc-dao-kien-truc-nha-trinh-tuong-cua-nguoi-mong-post169923.vnp
- https://www.vietnamplus.vn/doc-dao-nhung-ngoi-nha-trinh-tuong-cua-nguoi-dan-toc-lo-lo-post1068385.vnp
- https://nhandan.vn/doc-dao-kien-truc-nha-trinh-tuong-mai-am-duong-cua-nguoi-dao-tien-o-cao-bang-post826546.html
- https://vjol.vista.gov.vn/tapchiviendantochoc/article/view/128226
- https://baohatinh.vn/hoang-su-phi-diem-hen-mua-nuoc-do-post268377.html
- https://mia.vn/cam-nang-du-lich/hoang-su-phi-ngo-ngang-ve-dep-ruong-bac-thang-mua-lua-chin-3602
- https://vnexpress.net/cung-duong-lua-thang-10-o-hoang-su-phi-3287795.html
- https://www.vietnamplus.vn/mua-vang-trai-song-o-hoang-su-phi-post1141095.vnp

**Mù Cang Chải**
- https://vnexpress.net/lua-chin-dat-vang-ruong-bac-thang-tay-bac-2244189.html
- https://mia.vn/cam-nang-du-lich/du-lich-mu-cang-chai-20639
- https://vnexpress.net/mu-cang-chai-mua-nuoc-do-4109090.html

**Đà Lạt**
- https://vnexpress.net/biet-thu-co-giua-ngan-thong-2935144.html
- https://vov.vn/du-lich/nhung-cong-trinh-kien-truc-dac-biet-o-da-lat-ban-khong-the-bo-qua-786211.vov
- https://baophapluat.vn/kien-truc-co-hon-pho-da-lat-post95106.html
- https://vinwonders.com/vi/bai-viet-du-lich/hoa-da-lat/
- https://vnexpress.net/mua-xuan-den-da-lat-san-hoa-2943515.html

**Nam Bộ sông nước**
- https://media.tapchixaydung.vn/mediav2/upload/pdf/2021/12/24/04.-truong-thi-thanh-truc_24122021103950.pdf
- https://vietnamnet.vn/en/special-houses-in-southwestern-vietnam-E163462.html
- https://www.sggp.org.vn/noi-goi-ghem-mot-doi-thuong-post872458.html
- https://kienthuc.net.vn/kho-tri-thuc/kham-pha-dieu-thu-vi-chi-co-the-gap-tren-cac-cung-duong-mien-tay-1906945.html
- https://doanhnhanplus.vn/dua-nuoc-goi-nho-hon-que-529360.html
- https://vnexpress.net/xom-nha-khong-cua-o-dat-mui-4069894.html
- https://mia.vn/cam-nang-du-lich/cho-noi-ca-mau-net-doc-dao-cua-mien-tay-song-nuoc-9897
- https://en.wikipedia.org/wiki/C%C3%A1i_R%C4%83ng_Floating_Market

**Tây Nguyên**
- https://nhandan.vn/kien-truc-doc-dao-nha-dai-truyen-thong-cua-nguoi-e-de-post746302.html
- https://nhandan.vn/ocop/trai-nghiem-khong-gian-nha-dai-cua-nguoi-e-de-post928092.html
- https://nhandan.vn/ocop/le-dung-cay-neu-cua-nguoi-co-ho-post801924.html
- https://nhandan.vn/ocop/nha-rong-bieu-tuong-o-lang-kon-ro-bang-2-post956167.html
- https://nhandan.vn/nha-rong-va-nha-rong-van-hoa-post383934.html
- https://daidoanket.vn/thang-ba-tay-nguyen-10275834.html
- https://daidoanket.vn/huong-vi-cao-nguyen-10257363.html
- https://special.nhandan.vn/khong-gian-van-hoa-Tay-Nguyen/index.html

*Hạn chế nghiên cứu:* ảnh/hình minh hoạ không xem được; một số phần (nhà sàn Thái, cọn nước, hoa cà phê, nhà trình tường chi tiết ở Hoàng Su Phì, nhà Khmer) chỉ xác nhận một phần hoặc gián tiếp. Nên kiểm tra thêm bằng ảnh tham khảo khi vẽ.
