# GRAPHICS RESEARCH & ASSET PIPELINE — JX2 EVOLUTION STUDIO
**Dự án**: JX2 Evolution Studio  
**Tài liệu**: Nghiên cứu Định dạng SPR/PAK, Graphics Engine và Pipeline Nâng cấp HD  
**Phiên bản**: 1.0 (Milestone M0)  

---

## 1. Nghiên cứu Định dạng Gói Lưu trữ (PAK File Format Reverse Engineering)

Dựa trên phân tích nhị phân thực tế trên các file `UPDATE_20230620.pak`, `serverlist.pak`, `settings_s.pak`, `update_c4.pak` [VERIFIED]:

### 1.1. Cấu trúc Header chính (32 bytes)
Mỗi file PAK của Kingsoft bắt đầu bằng một khối header cố định 32 bytes (Little-Endian):

```
Offset  Type     Field            Mô tả / Giá trị kiểm chứng thực tế
0x00    char[4]  magic            Luôn là "PACK" (0x50, 0x41, 0x43, 0x4B)
0x04    uint32   file_count       Tổng số file được lưu (VD: 7,626 trong UPDATE_20230620.pak)
0x08    uint32   index_offset     Vị trí byte bắt đầu của Bảng Chỉ mục (Index Table)
0x0C    uint32   data_offset      Vị trí byte bắt đầu của Khối Dữ liệu (thường là 0x20 = 32)
0x10    uint32   crc              Giá trị kiểm tra toàn vẹn CRC32 của gói
0x14    uint32   pak_time_save    Dấu thời gian đóng gói (Unix timestamp hex)
0x18    uint8[8] reserved         Vùng đệm dự phòng (luôn điền 0x00)
```

### 1.2. Cấu trúc Bảng Chỉ mục (Index Table Entry - 16 bytes)
Tại vị trí `index_offset`, có một mảng gồm `file_count` bản ghi, mỗi bản ghi chiếm chính xác 16 bytes:

```
Offset  Type     Field            Mô tả / Giá trị kiểm chứng thực tế
0x00    uint32   id               Hash/CRC của đường dẫn file (VD: 0x00183e7e)
0x04    uint32   offset           Vị trí byte bắt đầu dữ liệu file trong khối data
0x08    uint32   size             Kích thước file thực tế khi giải nén (uncompressed size)
0x0C    uint32   in_pak_size_flag Kích thước nén trong PAK và cờ nén (compression flags)
```

### 1.3. Cơ chế Nén và Danh mục File (Manifest)
1. **Thuật toán nén [VERIFIED]**:
   - `ComprFlag = 0`: Dữ liệu thô không nén (Uncompressed / Stored).
   - `ComprFlag = 4`: Thuật toán nén từ điển dựa trên biến thể LZSS / LZO của Kingsoft.
2. **Không lưu đường dẫn chuỗi (Pathless Design) [VERIFIED]**:
   - File PAK **không lưu tên đường dẫn bằng chữ** trong bảng chỉ mục, mà chỉ lưu hash 32-bit `id`.
   - Client engine khi cần nạp file `\script\skill\skill.lua` sẽ tính hash của chuỗi đường dẫn đó rồi tìm kiếm nhị phân trong bảng index table để lấy offset.
   - Do đó, các file manifest `.pak.txt` (như `UPDATE_20230620.pak.txt`) là **vô cùng quý giá** vì chúng cung cấp bảng tra cứu ngược giữa 32-bit Hash ID và chuỗi đường dẫn nguyên bản.

---

## 2. Nghiên cứu Định dạng Sprite Hoạt cảnh (SPR Format Analysis)

Game 2.5D của Kingsoft (JX1, JX2) sử dụng định dạng `.spr` chuyên biệt để biểu diễn nhân vật, quái vật, kỹ năng võ công, hiệu ứng bùa chú và môi trường:

### 2.1. Cấu trúc Logic của một Sprite JX2
1. **Hướng di chuyển (Directions)**:
   - Nhân vật/thú cưỡi: Thường có 8 hướng hoặc 16 hướng chuyển động (isometric angle).
   - Hiệu ứng kỹ năng / đồ vật tĩnh: Thường có 1 hướng duy nhất.
2. **Khung hình hoạt cảnh (Frames per Direction)**:
   - Mỗi hướng chứa một chuỗi các frame kế tiếp (VD: hành động chạy gồm 8-12 frames, xuất chiêu 15-20 frames, đứng thở 6-8 frames).
   - Tốc độ khung hình (Interval / Frame Rate) được khai báo trong header hoặc file cấu hình `npcres`.
3. **Bảng màu (Palette & Color Depth)**:
   - Hầu hết sprite cổ điển JX2 dùng bảng màu 8-bit (256 màu indexed palette) kèm palette table 768 hoặc 1024 bytes (RGB/RGBA).
   - Các bản nâng cấp đồ họa sau này hỗ trợ sprite 16-bit (ARGB4444 hoặc RGB565 có color keying).
4. **Hệ số Căn chỉnh Khung hình (Anchor Points & Offsets) [QUAN TRỌNG]**:
   - Mỗi frame trong file SPR đều lưu cặp tọa độ: `OffsetX`, `OffsetY` cùng `CenterX`, `CenterY`.
   - Đây là điểm tựa (chân nhân vật tiếp đất hoặc chuôi kiếm nối vào tay nhân vật).
   - **Rủi ro chí mạng khi upscale ảnh**: Nếu dùng AI phóng to ảnh 2× mà không nhân đôi chính xác `OffsetX`, `OffsetY` và không điều chỉnh điểm neo, nhân vật trong game sẽ bị trượt chân trên mặt đất (sliding footwork), hình ảnh bị rung lắc (jittering) hoặc vũ khí bị lệch khỏi tay cầm.

---

## 3. Rào cản Kỹ thuật của Graphics Engine JX2

Do client `so2game.exe` là mã nhị phân đóng và không có source code của Graphics Renderer, các giới hạn sau cần được lưu ý rõ ràng:

1. **Phân biệt 3 Cấp độ Độ phân giải**:
   - **Asset Resolution**: Kích thước pixel thực tế của từng frame sprite (VD: nhân vật cao 120px).
   - **Render Resolution**: Độ phân giải khung nhìn của cửa sổ game (mặc định client JX2 2014 là 800×600 hoặc 1024×768).
   - **UI Scaling**: Tỷ lệ co giãn của giao diện túi đồ, thanh máu, minimap.
2. **Giới hạn Kích thước Texture (Texture Dimension Limit)**:
   - Renderer cổ điển Direct3D 8/9 của Kingsoft thường cấp phát surface bộ nhớ theo kích thước lũy thừa 2 (Power of Two: 64×64, 128×128, 256×256, 512×512).
   - Nếu frame sprite sau khi upscale vượt quá kích thước bộ đệm surface tối đa được khai báo trong engine, client sẽ bị lỗi `Out of Surface Memory` hoặc vỡ hình (texture clipping).
3. **Hiện tượng Viền Đen / Nhiễu Alpha (Alpha Bleed & Fringe)**:
   - Khi sprite có nền trong suốt (color key hoặc 1-bit alpha) được phóng to bằng mạng nơ-ron (như Real-ESRGAN), thuật toán nội suy dễ làm các pixel màu đen của nền lem vào đường viền của nhân vật, tạo ra viền đen răng cưa rất xấu khi hiển thị trên nền cỏ hoặc nền tuyết trong game.

---

## 4. Thiết kế Pipeline Nâng cấp Đồ họa (HD Asset Pipeline)

Quy trình chuẩn hóa 9 bước để nâng cấp tài nguyên đồ họa một cách an toàn và không gây lỗi runtime:

```mermaid
flowchart TD
    S1["1. EXTRACT\nTrích xuất file .spr từ PAK"] --> S2["2. DECODE\nPhân tích header, tách Frame, Palette, Anchor"]
    S2 --> S3["3. PREVIEW & EXPORT\nXuất chuỗi frame PNG 32-bit có Alpha và metadata JSON"]
    S3 --> S4["4. AI UPSCALE\nÁp dụng Real-ESRGAN / Waifu2x (2× / 4×)"]
    S4 --> S5["5. POST-PROCESS & CLEAN\nLọc viền alpha, khử nhiễu màu, giữ nguyên tỷ lệ"]
    S5 --> S6["6. ANCHOR RESCALING\nNhân tỷ lệ OffsetX, OffsetY theo hệ số phóng đại"]
    S6 --> S7["7. ENCODE SPR\nĐóng gói lại frame thành file .spr mới"]
    S7 --> S8["8. REPACK PAK\nTạo gói PAK cập nhật (update_hd.pak)"]
    S8 --> S9["9. VALIDATION & TEST\nKiểm thử in-game: độ mượt, căn chân, không crash"]
```

### Tiêu chuẩn Nghiệm thu Khắt khe (Validation Criteria):
- **Không mất Alpha**: Nền trong suốt phải tuyệt đối sạch, không có viền halo đen.
- **Không lệch Anchor**: Frame animation khi lặp vòng (loop) phải đứng vững trên cùng một tọa độ chân tiếp đất.
- **Bảo toàn Số lượng Frame**: Số lượng frame và số hướng phải khớp 100% với header gốc.
- **Khả năng Khôi phục**: Toàn bộ asset gốc được giữ nguyên trong thư mục snapshot, file PAK mới được nạp theo cơ chế ưu tiên trong `package.ini` mà không can thiệp đè file gốc của client.

---

## 5. Kiến trúc Công cụ JX2 HD Studio (Milestone M3 & M4 MVP)

Để phục vụ phát triển trên macOS:
- **Backend Core**: Python 3 kết hợp `Pillow`, `opencv-python-headless`, `numpy`, và model Real-ESRGAN (chạy trên CPU hoặc Apple Silicon Metal qua PyTorch MPS).
- **Frontend UI**: Ứng dụng Desktop chạy nền Web cục bộ (FastAPI backend + React/Canvas viewer) hoặc script CLI có viewer trên trình duyệt:
  - Cho phép kéo thả xem sprite, phát chuyển động animation theo từng hướng.
  - Hiển thị hồng tâm (crosshair) đánh dấu tọa độ Anchor point.
  - Thanh trượt so sánh Before/After sau khi upscale.
  - Nút xuất file PNG/JSON và nút đóng gói lại file SPR.
