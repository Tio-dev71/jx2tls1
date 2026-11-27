# NETWORK & SECURITY SPECIFICATION — JX2 MULTIPLAYER & ONLINE ARCHITECTURE
**Dự án**: JX2 Evolution Studio  
**Mục tiêu**: Thiết kế Bảo mật Mạng, Ngăn chặn Tấn công, Chống Dupe và Cô lập Dịch vụ  
**Phiên bản**: 1.0  

---

## 1. Bản đồ Cổng Mạng & Ranh giới Cô lập (Network Isolation Map)

Hệ thống phân định nghiêm ngặt giữa **Cổng Công khai (Public Ingress)** và **Cổng Nội bộ Tuyệt mật (Private Internal)**:

| Cổng | Giao thức | Dịch vụ | Phân vùng | Quyền truy cập |
| :--- | :--- | :--- | :--- | :--- |
| **5632** | TCP | `KG_BishopD` | Cổng Công khai (Public) | Mở cho Client Game kết nối xác thực đăng nhập |
| **6660-6666** | TCP | `SO2GameSvrD0..6` | Cổng Công khai (Public) | Mở cho Client Game kết nối truyền nhận luồng game |
| **80 / 443** | TCP | Web Portal (Next.js/Nginx) | Cổng Công khai (Public) | Mở cho trình duyệt truy cập website đăng ký / nạp thẻ |
| **3306** | TCP | MySQL / MariaDB | **NỘI BỘ TUYỆT ĐỐI (Private)** | Chỉ cho phép localhost / mạng container truy cập |
| **5001, 6001** | TCP | `KG_GoddessD` | **NỘI BỘ TUYỆT ĐỐI (Private)** | Chỉ cho phép Bishop, Relay và GameServer gọi |
| **5003, 5004** | TCP | `SO2RelayD` | **NỘI BỘ TUYỆT ĐỐI (Private)** | Chỉ cho phép GameServer đăng ký SubWorld |
| **8000** | TCP | Paysys (`vzopaysys.exe`) | **NỘI BỘ TUYỆT ĐỐI (Private)** | Chỉ cho phép Bishop và Web backend gọi xác thực |
| **22 / 3389** | TCP | SSH / Remote Desktop | **BẢO VỆ VPN / IP BẠCH** | Giới hạn IP quản trị viên duy nhất |

---

## 2. Các Biện pháp Bảo vệ An ninh Bắt buộc

### 2.1. Quy tắc Mạng Cục bộ (Zero Public Trust)
- Trong giai đoạn phát triển offline (Giai đoạn 0 đến Giai đoạn 2):
  - Toàn bộ service liên kết (bind) tới `127.0.0.1` hoặc subnet Docker nội bộ (`172.x.x.x`).
  - Không cấu hình port forwarding trên router, không mở DMZ, không sử dụng tên miền Dynamic DNS (`*.ddns.net`).

### 2.2. Kiểm soát Tấn công Bão hòa (DoS / DDoS & Rate Limiting)
- Triển khai tường lửa mềm (Firewall) hoặc Reverse Proxy phía trước Gateway Bishop:
  - Giới hạn số lượng kết nối TCP mới trên mỗi IP (Max Connection Rate: tối đa 5 kết nối / giây).
  - Giới hạn số lượng tài khoản đăng nhập đồng thời trên 1 IP (Theo đặc tả `specs/lotrinhsv12.xlsx`: **Tối đa 4 tab game / 1 IP**).
  - Tự động chặn tạm thời (Ban IP trong 15 phút) các IP cố tình quét cổng hoặc gửi gói tin rác (SYN flood).

### 2.3. Chống Gian lận và Nhân đôi Tài sản (Anti-Dupe & Economy Integrity)
Lịch sử game JX2 từng gặp nhiều lỗi nhân đôi vật phẩm (dupe đồ) do cơ chế bất đồng bộ khi lưu dữ liệu hoặc ngắt kết nối đột ngột:
1. **Crash Rollback Exploitation**:
   - Khi GameServer bị crash đột ngột, nhân vật bị rollback về thời điểm lưu gần nhất nhưng người nhận giao dịch ở server khác đã nhận được đồ.
   - **Giải pháp**: Bật chế độ `AutoSaveRole` định kỳ 5 phút/lần và kích hoạt sự kiện lưu cưỡng bức ngay khi kết thúc phiên giao dịch (Trade Finalized Event).
2. **Packet Replay Attack**:
   - Các công cụ can thiệp gói tin (như WPE Pro) cố gắng gửi lại gói tin nhận thưởng nhiệm vụ Thương Hội hoặc click mở rương.
   - **Giải pháp**: Toàn bộ logic phần thưởng trong Lua script phải kiểm tra biến trạng thái nhiệm vụ `GetTask()` và `SetTask()` ngay lập tức ở đầu hàm trước khi gọi `AddItem()` hoặc `AddExp()`.

---

## 3. Quản lý Mật khẩu & Thông tin Nhạy cảm

- **Xoay vòng mật khẩu (Credential Rotation)**:
  - Tuyệt đối loại bỏ toàn bộ mật khẩu mặc định tìm thấy trong repo (`gate*sword2`, `thuong123`, `2020jx2`, `123123`).
  - Sử dụng chuỗi mật khẩu ngẫu nhiên có độ dài tối thiểu 24 ký tự cho tài khoản root MySQL và kết nối Goddess.
- **Mã hóa thông tin người chơi**:
  - Mật khẩu tài khoản trong CSDL `paysys` được băm bằng thuật toán an toàn (bcrypt / argon2id ở tầng website hoặc muối MD5 chuẩn của engine).
