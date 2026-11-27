# CLIENT COMPATIBILITY & INTEGRATION SPECIFICATION
**Dự án**: JX2 Evolution Studio  
**Mục tiêu**: Đặc tả Tương thích Game Client, Cấu trúc PAK và Kết nối In-Game  
**Phiên bản**: 1.0 (Milestone M2 Target)  

---

## 1. Yêu cầu Cốt lõi của Game Client JX2

Client game JX2 (`so2game.exe`) là ứng dụng Win32 Direct3D 8/9 cổ điển. Để kết nối thành công vào server thử nghiệm cục bộ, Client phải đáp ứng 3 điều kiện tương thích nghiêm ngặt:

1. **Protocol Matching**: Mã giao thức mạng giữa Client và Bishop/GameServer phải trùng khớp phiên bản packet header.
2. **Settings Synchronization (Đồng bộ Bảng Dữ liệu Tĩnh)**:
   - Các file trong `settings/` của Client (như `item_attribute.txt`, `npcs.txt`, `skills.txt`) phải đồng nhất hoàn toàn với file trên Server.
   - Nếu Server gửi gói tin thông báo nhân vật nhận một item có ID không tồn tại trong Client `item_attribute.txt`, Client sẽ bị crash ngay lập tức.
3. **Map & Asset Existence**:
   - Client phải có đầy đủ file địa hình `.map` và các file sprite hoạt cảnh `.spr` tương ứng với vị trí nhân vật đứng.

---

## 2. Cấu trúc Nạp Dữ liệu Client (`package.ini`)

Theo tài liệu kiểm chứng thực tế từ `repos/Jx2-2014-Mod-TQDC/client/package.ini` [VERIFIED], thứ tự ưu tiên nạp dữ liệu từ trên xuống dưới:

```ini
[Package]
Path=\data

0=update_c4.pak       # Bản vá cập nhật cấp cao nhất
1=update_c2.pak       # Bản vá tính năng
2=fixf3.pak           # Bản sửa lỗi hiển thị F3
3=maps_c_xoyo.pak     # Bản đồ phụ bản Tây Sơn
4=settings_c.pak      # Bảng dữ liệu cài đặt client
5=resource.pak        # Tài nguyên âm thanh và giao diện cơ sở
6=Ui.pak              # Giao diện người dùng
7=image.pak           # Hình ảnh tĩnh và texture
8=image_c.pak         # Hình ảnh bổ sung
9=UImage.pak          # Hình ảnh giao diện
10=Spr.pak            # Toàn bộ Sprite hoạt cảnh 2D nhân vật, quái vật, kỹ năng
11=sound.pak          # Hiệu ứng âm thanh combat
12=script_c.pak       # Script kịch bản phía client
13=music.pak          # Nhạc nền bản đồ (BGM)
14=font.pak           # Phông chữ hiển thị
15=update_c3.pak      # Bản vá dự phòng
```

### Quy tắc Nạp Gói:
- Engine của Client tìm kiếm file theo thứ tự từ chỉ số nhỏ (`0=...`) đến lớn (`15=...`).
- Nếu một file sprite hoặc cấu hình xuất hiện trong cả `update_c4.pak` và `Spr.pak`, file trong `update_c4.pak` sẽ được ưu tiên nạp. Điều này cho phép áp dụng các bản vá nâng cấp HD bằng cách đóng gói vào một file PAK riêng (VD: `update_hd.pak`) đặt ở vị trí ưu tiên `0=...` mà không cần ghi đè file gốc.

---

## 3. Cấu hình Kết nối Mạng (`server_list.ini`)

Để Client kết nối vào máy chủ offline chạy trên Docker macOS host:
Tại thư mục `client/settings/server_list.ini`, cập nhật địa chỉ IP trỏ về loopback hoặc IP LAN của máy Mac:

```ini
[List]
0=Test Server Local

[Server0]
Name=Server Test Offline
IP=127.0.0.1
Port=5632
Area=0
SubWorld=0
```

*Lưu ý: Nếu Client chạy trên một máy tính Windows riêng biệt trong cùng mạng LAN, thay `127.0.0.1` bằng địa chỉ IP mạng nội bộ của máy Mac (VD: `192.168.1.x`).*

---

## 4. Ma trận Kiểm thử Vào Game (In-Game Verification Checklist)

Khi server và client sẵn sàng, chuỗi kiểm thử in-game bắt buộc phải trải qua 10 bước xác nhận:

| Bước kiểm thử | Hành động kiểm tra | Tiêu chuẩn Đạt (Pass Criteria) | Trạng thái |
| :--- | :--- | :--- | :--- |
| **TC-01** | Khởi động Client `so2game.exe` | Client hiển thị màn hình đăng nhập, không báo lỗi thiếu file `.pak` | Chờ test |
| **TC-02** | Nhập tài khoản `test01` / `1` | Bishop xác thực với Paysys thành công, vào màn hình chọn nhân vật | Chờ test |
| **TC-03** | Tạo nhân vật mới | Đặt tên nhân vật, chọn môn phái, Goddess lưu `FullInfo` vào MySQL | Chờ test |
| **TC-04** | Đăng nhập vào bản đồ Tân thủ thôn | GameServer nạp map Ba Lăng Huyện, nhân vật xuất hiện đúng tọa độ | Chờ test |
| **TC-05** | Di chuyển (Movement) | Nhân vật di chuyển mượt mà, không giật lùi (rubber-banding) | Chờ test |
| **TC-06** | Tương tác NPC | Click NPC Tân Thủ Thôn, bảng hội thoại `Say` Lua hiển thị đúng menu | Chờ test |
| **TC-07** | Đánh quái & Dùng skill | Thi triển kỹ năng cơ bản, quái vật mất máu, animation SPR mượt mà | Chờ test |
| **TC-08** | Nhặt vật phẩm & Túi đồ | Quái rơi đồ theo drop table, nhặt vào hành trang hiển thị đúng icon | Chờ test |
| **TC-09** | Lưu dữ liệu (Persistence) | Thoát game, đăng nhập lại, cấp độ và vật phẩm trong túi đồ giữ nguyên | Chờ test |
| **TC-10** | Đồng thời 2 Client | 2 nhân vật gặp nhau, chat kênh Lân cận, mời tổ đội, mở giao dịch | Chờ test |
