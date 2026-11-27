# GRAPHICS ENHANCEMENT ROADMAP — IN-GAME CLIENT ASSETS
**Dự án**: JX2 Evolution Studio  
**Mục tiêu**: Nghiên cứu & Cải thiện Chất lượng Hình ảnh Client JX2 Thực tế  
**Phiên bản**: 1.0  

---

## 1. Mục tiêu Cải tiến Hình ảnh In-Game

Không dừng lại ở việc xây dựng tool xử lý ảnh bên ngoài, mục tiêu cốt lõi là **nâng cấp trải nghiệm thị giác trực tiếp bên trong cửa sổ game client `so2game.exe`**, bảo đảm:
- Nhân vật, vũ khí và hiệu ứng chiêu thức sắc nét trên màn hình độ phân giải cao (1080p, 2K, 4K).
- Giữ trọn vẹn phong cách mỹ thuật thủy mặc cổ điển và tốc độ khung hình (animation pacing) năm 2008.
- Tuyệt đối không gây lỗi trượt chân (foot sliding), giật frame hay rò rỉ bộ nhớ đồ họa.

---

## 2. Đánh giá Ba Phương án Kỹ thuật (Technical Evaluation)

| Tiêu chí so sánh | Phương án A: AI Asset Upscale & Repack | Phương án B: Patch Direct3D Client Renderer | Phương án C: Xây dựng Client / Engine Mới |
| :--- | :--- | :--- | :--- |
| **Bản chất kỹ thuật** | Giải nén SPR gốc -> Phóng to 2×/4× bằng Real-ESRGAN -> Nhân đôi tọa độ Anchor -> Đóng gói lại vào PAK. | Hook vào `so2game.exe`, nâng độ phân giải viewport từ 800×600 lên 1920×1080, sửa camera frustum. | Viết lại hoàn toàn game client bằng C++/DirectX 11 hoặc Unity/Godot, chỉ đọc file dữ liệu server. |
| **Tính khả thi** | **RẤT CAO [VERIFIED]**: Đã giải mã được header PAK và cấu trúc file. Có thể thực hiện ngay mà không cần source C++. | **TRUNG BÌNH [INFERRED]**: Đòi hỏi kỹ thuật dịch ngược (Reverse Engineering) ASM x86 phức tạp trên `so2game.exe`. | **THẤP / DÀI HẠN**: Tốn hàng nghìn giờ kỹ thuật, nguy cơ không đồng bộ animation và combat timing với server. |
| **Chi phí & Rủi ro** | Rủi ro kích thước texture vượt quá bộ đệm surface của engine cũ. Chi phí thấp. | Rủi ro crash trên các card đồ họa mới. Cần thời gian bypass anti-cheat/packer của client. | Chi phí cực lớn, làm chậm tiến độ đưa server vào hoạt động. |
| **Quyết định Studio** | **ƯU TIÊN HÀNG ĐẦU (PRIMARY PATH)** cho giai đoạn này. | Nghiên cứu bổ trợ sau khi hoàn thành Phase 2. | **LOẠI BỎ** ở giai đoạn hiện tại theo Rule 3 (Reuse before Rewrite). |

---

## 3. Phạm vi Thử nghiệm Đầu tiên (Scope of Initial Graphics Test)

Trước khi thực hiện hàng loạt trên toàn bộ dữ liệu game, một tập hợp 4 thành phần mẫu đại diện sẽ được kiểm chứng round-trip:

```mermaid
flowchart LR
    A["1. Sprite Nhân vật\n(01 bộ ngoại trang 16 hướng)"] --> Test["Quy trình Kiểm chứng:\n1. Tách Frame & Anchor\n2. Real-ESRGAN 2×\n3. Khử viền đen Alpha\n4. Căn chỉnh Offset\n5. Đóng gói update_hd.pak"]
    B["2. Hiệu ứng Kỹ năng\n(Thiên Ngoại Lưu Tinh)"] --> Test
    C["3. Thành phần Giao diện\n(Khung máu/mana & Icon túi đồ)"] --> Test
    D["4. Địa hình Bản đồ\n(01 mảng gạch Ba Lăng Huyện)"] --> Test
    Test --> InGame["Kiểm tra In-Game Client Windows:\n- Mượt mà, không giật\n- Chân bám đất đúng tọa độ\n- Không viền răng cưa"]
```

---

## 4. Tiêu chuẩn Kỹ thuật khi Xử lý Sprite (SPR Technical Rules)

1. **Bảo toàn Kênh Alpha (No Alpha Bleed)**:
   - Các thuật toán AI nội suy thông thường dễ làm pixel màu đen của nền trong suốt tràn vào viền trang phục (hiện tượng viền đen halo).
   - Bắt buộc áp dụng bước tiền xử lý tách kênh Alpha thành mặt nạ đen trắng (Alpha Matte), upscale độc lập kênh màu (RGB) và kênh Alpha (A), sau đó khử răng cưa viền trước khi ghép lại.
2. **Nhân đôi Điểm neo Khung hình (Anchor Scaling)**:
   - Công thức: `New_OffsetX = Old_OffsetX * ScaleFactor` và `New_OffsetY = Old_OffsetY * ScaleFactor`.
   - Nếu frame kích thước tăng gấp đôi mà điểm neo không đổi, nhân vật sẽ bị lệch tâm và vũ khí bay lơ lửng ngoài bàn tay.
3. **Giới hạn Khung Surface (Power-of-Two Allocation)**:
   - Kiểm tra chiều rộng và chiều cao frame sau khi upscale không vượt quá 512×512 pixel đối với sprite đơn để tránh vượt giới hạn cấp phát texture của Direct3D 8/9.
