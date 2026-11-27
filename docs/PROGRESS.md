# PROJECT PROGRESS & EXECUTION LEDGER — JX2 EVOLUTION STUDIO
**Dự án**: JX2 Evolution Studio  
**Mục tiêu Trọng tâm**: Khởi động Máy chủ Thật, Kết nối Client Thật, Đăng nhập In-Game Thành công  
**Cập nhật Lần cuối**: 2026-11-25 (Milestone M1 In-Progress)  

---

## 1. Bảng Trạng thái Tổng hợp Các Thành phần Dự án

| Thành phần | Trạng thái | Bằng chứng kiểm thử thực tế | Vấn đề & Kế hoạch giải quyết |
| :--- | :--- | :--- | :--- |
| **Môi trường macOS Host** | 🟢 **SẴN SÀNG** | Darwin Kernel 27.2.0, chip Apple M1 Pro (ARM64). Docker Desktop 29.4.0 đã khởi chạy thành công. | macOS APFS không chấp nhận ký tự byte non-UTF8 -> Đã cô lập bằng Git skip-worktree. |
| **Container Linux i386** | 🟢 **SẴN SÀNG** | Đã kéo image `i386/debian:10-slim`. Chạy lệnh `uname -m` trả về `i686` qua Rosetta 2 x86 translation. | Đã tạo sẵn `server-env/Dockerfile` và `docker-compose.yml`. |
| **Thư viện Phụ thuộc (Dependencies)** | 🟢 **SẴN SÀNG** | Kiểm tra `ldd` trên `KG_BishopD`, `KG_GoddessD`, `SO2RelayD`: 100% thư viện (`libc6`, `libstdc++6`, `zlib1g`) đều được giải quyết đầy đủ. | Không thiếu bất kỳ thư viện `.so` cơ bản nào của hệ điều hành Linux. |
| **Thực thi Daemon Gateway** | 🟢 **SẴN SÀNG** | Chạy thử nghiệm nhị phân `KG_GoddessD -v` trong container `linux/386`: Daemon khởi động thành công và xuất thông báo Kingsoft chuẩn. | Cần có database MariaDB chạy song song để daemon kết nối. |
| **Cơ sở dữ liệu (Database)** | 🟢 **SẴN SÀNG** | File [server-env/db/init.sql](file:///Users/tiodev/Downloads/jx2tls1/server-env/db/init.sql) đã được tạo sẵn, hợp nhất schema `paysys` và `jx2ib_database`, tạo sẵn tài khoản test `test01`/`1`. | Sẵn sàng nạp tự động khi container khởi động. |
| **Kịch bản Gameplay VNG** | 🟢 **SẴN SÀNG** | 14,170 file Lua trong `repos/Jx2Server/GameServer/script/` nguyên vẹn. | Cần điều chỉnh kịch bản Thương Hội và sự kiện theo đặc tả `specs/lotrinhsv12.xlsx` ở Phase 5. |
| **Tài nguyên Client & UI** | 🟡 **ĐANG CHUẨN BỊ** | Đầy đủ cấu trúc `package.ini`, `client/ui/`, các gói patch `update_c*.pak` trong `repos/Jx2-2014-Mod-TQDC`. | Cần một bản game client hoàn chỉnh (chứa `Spr.pak`, `so2game.exe`) để thử nghiệm in-game. |
| **Lõi GameServer (`SO2GameSvrD`)** | 🔴 **CRITICAL BLOCKER** | Kiểm tra `git log` commit `8684622` và `22a6298`: File binary `SO2GameSvrD1` (~282 MB) đã bị xóa khỏi Git LFS trong repository gốc. | **Cần cung cấp file binary `SO2GameSvrD` Linux 32-bit tương thích** đặt vào `repos/Jx2Server/GameServer/` để GameServer nạp map và in log FPS. |
| **Web Portal & Đăng ký** | 🟡 **ĐÃ CÓ CODE NGUỒN** | Source PHP hoàn chỉnh tại `repos/Jx2-2014-Mod-TQDC/server/html/` có thể dùng đăng ký ngay; thiết kế Next.js sẽ triển khai ở Phase 4. | Chờ server offline chạy ổn định trước khi nâng cấp portal mới. |
| **Hệ thống Nạp tiền (Billing)** | ⚪ **TẠM DỪNG (STAGED)** | Tuân thủ Rule 5: Chỉ triển khai mock sandbox ở Phase 7 sau khi server và gameplay đã hoạt động ổn định. | Chờ đầy đủ các cổng kiểm soát pháp lý G1. |

---

## 2. Kế hoạch Hành động Ngay tiếp theo

1. **Bước 1**: Khởi động cụm container `jx2-server` bằng Docker Compose để chạy trước MySQL, Goddess, Bishop và Relay.
2. **Bước 2**: Xác minh các port nội bộ `3306`, `5001`, `5632`, `5003` lắng nghe ổn định trên `127.0.0.1`.
3. **Bước 3**: Bổ sung binary `SO2GameSvrD` 32-bit vào `GameServer/` để kích hoạt vòng lặp game.
4. **Bước 4**: Cấu hình Client trỏ IP về `127.0.0.1:5632` và tiến hành đăng nhập nhân vật đầu tiên vào Ba Lăng Huyện.
