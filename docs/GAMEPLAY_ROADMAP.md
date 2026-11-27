# GAMEPLAY ROADMAP & SPECIFICATIONS BACKLOG
**Dự án**: JX2 Evolution Studio  
**Căn cứ dữ liệu**: Đặc tả từ `specs/lotrinhsv12.xlsx` và `specs/JX2_Server_Online_Roadmap.xlsx`  
**Định hướng**: Chuẩn hóa lối chơi theo phiên bản Võ Lâm Truyền Kỳ II năm 2008  
**Phiên bản**: 1.0  

---

## 1. Định hướng Thiết kế Gameplay (Core Design Philosophy)

1. **Chuẩn hóa 2008**: Máu nhân vật, lượng bạc tiêu hao khi học kỹ năng, cấp độ kỹ năng ở level 55 và 59 đưa về nguyên bản năm 2008 (không lạm phát chỉ số).
2. **Kinh tế Cân bằng**: Kiểm soát chặt chẽ nguồn ra của Vàng, Bạc, Kim Phiếu và Tiêu Dao Ngọc (TDN).
3. **Giới hạn Cày cuốc (Anti-Farm Limits)**: Giới hạn tối đa 4 tab/IP; giới hạn số lượt tham gia hoạt động hàng ngày để đảm bảo công bằng cho người chơi bận rộn.

---

## 2. Danh mục Hoạt động Gameplay (Feature Backlog trích xuất từ Excel)

| ID | Hoạt động / Tính năng | Nội dung chi tiết từ Excel | Lịch trình & Giới hạn | Phần thưởng chuẩn | Mức ưu tiên |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **GP-01** | **Chiến trường Nhạn Môn Quan** | Đua công trạng T2 - T7. Không giới hạn báo danh, nếu chênh lệch phe thì không vào được, cho phép reset báo danh để cân bằng phe. | T2 - T7 hàng tuần | - Thắng: 400k EXP, 10 Tiêu Dao Ngọc (TDN).<br>- Thua: 200k EXP, 5 TDN.<br>- Tích lũy 1000 KP đổi Voi tốc độ 60%.<br>- 500 điểm chiến trường đổi 01 Thẻ Uẩn Linh cấp 1. | **Cao (Phase 5)** |
| **GP-02** | **Chiến trường Pháo** | Đua công trạng Chủ Nhật. | Chủ Nhật hàng tuần | - Thắng: 400k EXP, 1 Bát Nhã Lớn.<br>- Thua: 200k EXP. | **Trung bình** |
| **GP-03** | **Boss Hoàng Kim Thế Giới** | Bỏ boss Thu Thí.<br>- T2, 4, 6: Boss Bắc Lục Lâm.<br>- T3, 5: Thương Thần.<br>- T7: Lãnh Hương Lăng. | 21:00 các ngày quy định (Sau khi có ít nhất 2 bang đua top) | - Kết liễu boss: 50-100 vàng + 2-4 điểm bang hội.<br>- Người có chức vụ mở rương boss mang về item Rương Boss ngẫu nhiên (10 Yếu Quyết, sách cao cấp, 1000-3000 kim phiếu).<br>- Túi boss: 100k EXP + 3 vàng. | **Cao (Phase 5)** |
| **GP-04** | **Thái Hư Ảo Cảnh** | Vượt ải bát quái: Càn (30k EXP), Ly (50k EXP), Khôn (10 DV), Khảm (1 Thiên Thạch), Chấn (Ngựa 20%), Cấn (Bát quái bài), Tốn (500k EXP). | Mở cả ngày | 1 set hoàn chỉnh: 1,000,000 EXP, 50 danh vọng, 50 sư môn, 500 công trạng. | **Cao (Phase 5)** |
| **GP-05** | **Tàng Kiếm Sơn Trang** | Vượt 7 ải Tàng Kiếm. Tiêu hao 1 Anh Hùng Thiếp (AHT) / 1 tài khoản / ngày. | Cả ngày, 1 lần / ngày | Mỗi ải: 100k EXP. Ải 7: thưởng thêm 200k EXP, 2 vàng, 2 Bát Nhã Lớn. Trả nhanh: 500k EXP. | **Cao (Phase 5)** |
| **GP-06** | **Nhiệm vụ Thương Hội** | Cần 2,000 Danh Vọng. Làm tại Vạn Mộc Thiền và Thất Tinh Động. Bạc thưởng = Cấp độ. | Cả ngày, tối đa 25 lượt / ngày | Hoàn thành 25 lượt: Nhận hiệu Kháng Tất Cả (KTC) +5%, Sinh Lực +5%. Mỗi nhiệm vụ nhận thêm 5 DV. Dùng Tiêu Dao Ngọc x2 tối đa 20 nhiệm vụ. | **Cao (Phase 5)** |
| **GP-07** | **Vận Tiêu Bang Hội** | Dời bản đồ vận tiêu qua Nhị Long Sơn. Đổi tiêu tốn 20 kim phiếu. Trả tiêu nhanh được 100% exp + 1/2 số lượng túi hàng. | Khai mở ở Giai đoạn 2 của server | - Tiêu thường: 100k EXP, 2 túi hàng.<br>- Tiêu Cơ Mật: 300k EXP, 6 túi hàng.<br>- Tiêu Hoàng Gia: 600k EXP, 12 túi hàng, 2 điểm bang hội.<br>- Cướp tiêu: Nhận 50% thưởng tương ứng (không giới hạn lượt cướp). | **Trung bình** |
| **GP-08** | **Hoạt động Thịt Nướng** | Yêu cầu cấp độ 50, danh vọng 1,000. Mỗi ngày 1 phái. Boss Niên Thú xuất hiện lúc 12:00 và 22:00. | 12:00 - 13:00<br>18:00 - 19:00<br>22:00 - 22:30 | 1 bàn: 20k EXP + 10 bạc (tối đa 2 lần/ngày). Nhận thêm: 5 TDN + 10,000 x Cấp độ EXP. (Trả nhanh: 4 TDN + 9,000 x Cấp độ EXP). | **Trung bình** |
| **GP-09** | **Trồng Cây Bát Nhã Lớn** | Thu hoạch mới tính lượt (bị cướp không mất lượt). Trồng đủ 16 cây nhận 6 vàng + 8 KTC.<br>- T2, 4, 6: Tây Thành Đô.<br>- T3, 5, 7: Bắc Tuyền Châu.<br>- Chủ Nhật: Không giới hạn map. | Tối đa 16 cây / ngày | EXP, 5 DV, 5 Sư Môn, Mật tịch giang hồ, Yếu quyết ngẫu nhiên. | **Cao (Phase 5)** |
| **GP-10** | **Nhiệm vụ Hằng Ngày** | Hoàn thành chuỗi: 5 Thương Hội, 1 Thịt Nướng, 1 Chiến Trường, Trồng 2 Cây Bát Nhã Lớn, Đăng nhập. | Cả ngày | Cấp độ x 10,000 EXP, 5 TDN khóa, 5 Tu Chân Yếu Quyết (VIP x2). | **Cao (Phase 5)** |
| **GP-11** | **Hỗ trợ Tân Thủ** | Thẻ Tân Thủ hỗ trợ nhân vật mới tạo đồ cơ bản, dược phẩm và cẩm nang tân thủ. | Ngay khi tạo nhân vật | Set đồ tân thủ, máu, mana, thổ địa phù. | **Thiết yếu (Phase 2)** |
| **GP-12** | **Cân bằng Chỉ số & Giới hạn IP** | - Máu nhân vật đưa về chuẩn 2008.<br>- Skill cấp 55, 59 chuẩn 2 thành.<br>- Giới hạn tối đa 4 client / 1 IP. | Áp dụng vĩnh viễn trên Server Engine | Tránh lạm phát tài nguyên, bảo vệ tính cân bằng của game. | **Thiết yếu (Phase 1)** |

---

## 3. Kế hoạch Triển khai theo Từng Giai đoạn Kịch bản

1. **Giai đoạn M1 - M2**: Kích hoạt Tân Thủ Thôn, Thẻ Tân Thủ (`thetanthu_1.lua`, `thetanthu_2.lua`), hệ thống môn phái cơ bản và giao diện NPC.
2. **Giai đoạn M5 (Gameplay Phase)**:
   - Tinh chỉnh `business_link_head.lua` để áp dụng đúng công thức 25 lượt/ngày và kiểm tra 2,000 Danh Vọng.
   - Cấu hình file cron task của Relay để tự động gọi boss Bắc Lục Lâm, Thương Thần, Lãnh Hương Lăng đúng 21:00 các ngày trong tuần.
   - Kiểm tra logic Thái Hư Ảo Cảnh và Tàng Kiếm Sơn Trang theo đúng mức tiêu hao 1 Anh Hùng Thiếp/ngày.
