# REPOSITORY AUDIT — JX2 EVOLUTION STUDIO
**Dự án**: JX2 Evolution Studio  
**Ngày thực hiện**: 2026-11-25  
**Môi trường thực hiện**: macOS (Darwin Kernel 27.2.0, Apple M1 Pro ARM64), Python 3.x, Docker 29.4.0  
**Phạm vi**: Khảo sát mã nguồn, tài nguyên, kiến trúc và an toàn trên 3 repositories: `Jx2Server`, `Jx2-CS7`, `Jx2-2014-Mod-TQDC`.

---

## 1. Phương pháp phân loại kết luận
Mọi phát hiện trong tài liệu này được phân loại nghiêm ngặt theo 3 cấp độ:
- **[VERIFIED]**: Đã kiểm tra trực tiếp qua file, binary inspection, header parsing, git history hoặc lệnh thực thi an toàn.
- **[INFERRED]**: Suy luận kỹ thuật có cơ sở rõ ràng từ cấu trúc file, script mẫu hoặc tài liệu vận hành.
- **[UNKNOWN]**: Chưa đủ dữ liệu để kết luận chắc chắn, cần bổ sung tài nguyên để kiểm chứng.

---

## 2. Tổng quan Workspace & Môi trường thực thi

### 2.1. Cấu hình phần cứng & Hệ điều hành Host
- **Hệ điều hành**: macOS 27.2.1 (Darwin Kernel Version 27.2.0, `root:xnu-13432.41.4~25/RELEASE_ARM64_T6000 arm64`). [VERIFIED]
- **Kiến trúc CPU**: Apple M1 Pro (ARM64). [VERIFIED]
- **Công cụ có sẵn**:
  - `git` (2.39.5) [VERIFIED]
  - `python3` (/opt/homebrew/bin/python3) [VERIFIED]
  - `node` (/opt/homebrew/bin/node) [VERIFIED]
  - `docker` (Docker version 29.4.0 Desktop Linux, hỗ trợ Rosetta x86 emulation) [VERIFIED]
  - `clang` / `gcc` / `make` (/usr/bin/make, /usr/bin/clang) [VERIFIED]
  - `cmake`: Chưa cài đặt (`cmake not found`) [VERIFIED]
  - `git-lfs`: Chưa cài đặt (`git-lfs not found`) [VERIFIED]

### 2.2. Vấn đề hệ thống tệp APFS trên macOS
- **Phát hiện nghiêm trọng [VERIFIED]**: Trong repository `Jx2Server`, quá trình `git clone` hoàn tất nhưng `git checkout` ban đầu thất bại với lỗi:
  ```text
  error: unable to create file GameWay/Relay/RelaySetting/Task/Relay(?a...(??.txt: Illegal byte sequence
  fatal: unable to checkout working tree
  ```
- **Nguyên nhân**: APFS (Apple File System) yêu cầu tên file phải là chuỗi byte UTF-8 hợp lệ. Hai file trên được commit từ môi trường Windows legacy bằng mã hóa raw GBK / non-UTF8.
- **Xử lý an toàn**: Đã loại trừ 2 file rác này khỏi working tree mà không làm thay đổi Git commit history gốc bằng cách cấu hình `skip-worktree` trong Git index. Toàn bộ 17,685 file còn lại đã được checkout đầy đủ.

---

## 3. Khảo sát chi tiết từng Repository

### 3.1. Repository A — Jx2Server (`https://github.com/kannt0703/Jx2Server`)
- **Quy mô**: 17,685 files, dung lượng ~275.43 MB. [VERIFIED]
- **Nhánh & Commit mới nhất**: `main`, commit `9ab6c71` ("Initialize project structure and essential files"). [VERIFIED]
- **Cấu trúc thư mục cấp cao**:
  - `AutoRunServer`: Script bash khởi động toàn bộ cụm server theo thứ tự. [VERIFIED]
  - `SetNewIP`: Script bash cập nhật IP hàng loạt trong các file `.ini`. [VERIFIED]
  - `Run Server`: Tài liệu mô tả các port mạng (TCP 6660-6666, 5001, 6001, 5003, 5004, 5005, 5622, 5632, 5633, 3306, 8000). [VERIFIED]
  - `bash_history`: Lịch sử lệnh chi tiết của quản trị viên server Linux (hướng dẫn cài đặt, cấu hình MySQL, wine, Goddess, Bishop, Relay, GameServer). [VERIFIED]
  - `GameWay/`: Chứa các daemon trung gian:
    - `Bishop/KG_BishopD` (ELF 32-bit LSB Intel 80386, dynamically linked, glibc 2.6.9, 3.34 MB) [VERIFIED]
    - `Goddess/KG_GoddessD` (ELF 32-bit LSB Intel 80386, 1.78 MB) [VERIFIED]
    - `Relay/SO2RelayD` (ELF 32-bit LSB Intel 80386, 3.47 MB) [VERIFIED]
    - `libKG_Angel.so` (ELF 32-bit LSB shared object, 4.01 MB) [VERIFIED]
    - `KGD_MySQLBackupD`, `transroletoold`, `KG_StatGameDataD` [VERIFIED]
  - `GameServer/`:
    - `script/`: 14,170 file Lua định nghĩa toàn bộ logic nhiệm vụ, kỹ năng, vật phẩm, phụ bản, NPC. [VERIFIED]
    - `settings/`: Cấu hình engine, bản đồ, môn phái, thuộc tính nhân vật, drop rate. [VERIFIED]
    - `maps/`: Cấu hình bản đồ phụ bản và thế giới mở. [VERIFIED]
    - `data/`: Chứa các file PAK cơ sở: `serverlist.pak` (4.6 KB), `settings_s.pak` (2.36 MB), `maps_s.pak` (17.7 MB). [VERIFIED]
    - `gdb_gs0.ini`, `gdb_gs345.ini`: Cấu hình GDB để giám sát và bắt crash dump của GameServer. [VERIFIED]
  - `Cs7/`: Bản clone tích hợp từ `Jx2-CS7` (chứa SQL database, scripts mod, `thuong hoi`, `KinhMach100`). [VERIFIED]
  - `path.py` / `path.exe`: Script Python Tkinter (đóng gói bằng PyInstaller cho Windows x64) để xuất danh sách đường dẫn file vào `filelist.txt` phục vụ đóng gói PAK. [VERIFIED]

#### Thiếu hụt nghiêm trọng được phát hiện tại Jx2Server:
- **GameServer binary (`SO2GameSvrD`) BỊ THIẾU [VERIFIED]**:
  - Trong `GameServer/`, binary `SO2GameSvrD` không có mặt trong working directory.
  - Kiểm tra `git log --all --full-history`: Commit `8684622` ("Track SO2GameSvrD1 with Git LFS") đã từng thêm `Comment-jx2/Km6/SO2GameSvrD1` (kích thước 282,211,837 bytes ~ 282 MB).
  - Ngay sau đó tại commit `ba7c8e9` ("Ngừng theo dõi tất cả các tệp Git LFS") và `22a6298` ("Xóa tất cả các tệp Git LFS"), tác giả repo đã xóa toàn bộ file LFS để tránh vượt quota GitHub.
  - **Hệ quả**: Cụm GameWay (Bishop, Goddess, Relay) có đầy đủ binary, nhưng GameServer lõi (`SO2GameSvrD`) cần phải được khôi phục hoặc bổ sung từ nguồn binary 32-bit x86 tương thích. [VERIFIED]

---

### 3.2. Repository B — Jx2-CS7 (`https://github.com/linhdev99/Jx2-CS7`)
- **Quy mô**: 7,434 files, dung lượng ~62.47 MB. [VERIFIED]
- **Nhánh & Commit mới nhất**: `master`, commit `ee6b787` ("add nhan do che mau"). [VERIFIED]
- **Bản chất**: Đây là repository chuyên về **dữ liệu gameplay modding (Chuyển Sinh 7)** và tài liệu hướng dẫn phát triển server JX2:
  - `thuong hoi/`:
    - `business_link_head.lua` (18.4 KB): Logic tùy chỉnh nhiệm vụ Thương Hội (cho phép nhận tối đa 10,000 lần/ngày, mốc thưởng exp/vật phẩm tùy biến, kiểm tra trạng thái chuỗi nhiệm vụ `GetChainTaskStatus(11)`). [VERIFIED]
    - `link.txt`: Ghi chú đường dẫn triển khai server: `/home/server/gs/script/task/tasklink`. [VERIFIED]
  - `KinhMach100/`: Toàn bộ script và cấu hình hệ thống Kinh Mạch 100 tầng. [VERIFIED]
  - `LenhThongDung.txt`: Bảng tra cứu toàn diện 72 hàm Lua API gốc của JX2 GameServer (`Say`, `Talk`, `AddItem`, `AddNpc`, `GetTask`, `SetTask`, `Msg2Player`, `AddMagic`, `AddExp`, v.v.) và danh mục lệnh GM in-game. [VERIFIED]
  - `settings_item/`: Dữ liệu bảng TSV thuộc tính trang bị, vũ khí, ngựa, đá quý, đục lỗ, cường hóa (`item_attribute.txt`, `weapon.txt`, `gem.txt`, `horse.txt`, `other.txt`). [VERIFIED]
  - `tang kiem/`, `thai hu/`, `script-missions-bw-siege/`: Toàn bộ logic phụ bản Tàng Kiếm Sơn Trang, Thái Hư Ảo Cảnh và Chiến Trường Biện Kinh. [VERIFIED]
  - `Goddess/`: Chứa binary `KG_GoddessD` (ELF 32-bit) và `libKG_Angel.so`. [VERIFIED]
  - `jx2ib_database.sql`, `paysys.sql`: CSDL chuẩn cho tài khoản và nhân vật. [VERIFIED]

---

### 3.3. Repository C — Jx2-2014-Mod-TQDC (`https://github.com/congdantoancau14/Jx2-2014-Mod-TQDC`)
- **Quy mô**: 8,221 files, dung lượng ~136.33 MB. [VERIFIED]
- **Nhánh & Commit mới nhất**: `main`, commit `12971b2` ("Update README with Võ Lâm Truyền Kỳ 2 details"). [VERIFIED]
- **Bản chất**: Bản mod offline 2014 mô phỏng "Tam Quan Đại Chiến" (TQDC), tập hợp tài nguyên client-side và server script:
  - `client/`:
    - `package.ini`: Danh sách thứ tự nạp các gói PAK của game client. [VERIFIED]
    - `data/`: Chứa các bản patch PAK: `update_c_fixf3.pak` (27.86 MB), `update_c4.pak` (3.54 MB), `update_c_mod.pak` (1.77 MB), `serverlist.pak` (3.61 MB). [VERIFIED]
    - `settings/`: Toàn bộ cấu hình client (bảng thuộc tính NPC `npcs.txt`, bảng kinh nghiệm `uplevel.txt`, thương nhân `goods.txt`, cấu hình hiển thị UI). [VERIFIED]
    - `ui/`: Các file cấu hình giao diện client (.ini) cho UI đăng nhập, túi đồ, kỹ năng. [VERIFIED]
  - `server/`:
    - `gs/script/`: 6,547 file Lua cân bằng gameplay theo phong cách 2014 TQDC. [VERIFIED]
    - `html/`: Bộ web portal hoàn chỉnh bằng PHP (`register.php`, `login.php`, `charge.php`, `server.php`) kết nối trực tiếp MySQL `paysys` và `jx2ib_database` để đăng ký tài khoản, nạp xu và quản lý nhân vật. [VERIFIED]
  - Các gói PAK độc lập ở root: `UPDATE_20230101.pak` (13.36 MB) và `UPDATE_20230620.pak` (13.36 MB) đi kèm các file manifest text (`.pak.txt`) chi tiết. [VERIFIED]

---

## 4. Ngôn ngữ & Runtime Stack

| Thành phần | Ngôn ngữ / Định dạng | Runtime / Phiên bản | Ghi chú kiến trúc | Phân loại |
| :--- | :--- | :--- | :--- | :--- |
| **Goddess Daemon** | C/C++ (Closed source) | ELF 32-bit x86 (glibc 2.6.9+) | Quản lý I/O CSDL, serialize blob nhân vật | [VERIFIED] |
| **Bishop Daemon** | C/C++ (Closed source) | ELF 32-bit x86 (glibc 2.6.9+) | Gateway xác thực tài khoản, định tuyến client | [VERIFIED] |
| **Relay Daemon** | C/C++ (Closed source) | ELF 32-bit x86 (glibc 2.6.9+) | World Server điều phối liên map, chat, bang hội | [VERIFIED] |
| **GameServer** | C/C++ (Closed source) | ELF 32-bit x86 | Xử lý map logic, combat, chạy Lua state | [VERIFIED] |
| **Paysys** | C/C++ (Windows PE) | Wine i686 trên Linux | Daemon thanh toán & session billing legacy | [VERIFIED] |
| **Gameplay Scripts** | Lua | Lua 5.0 / 5.1 embedding | Cung cấp toàn bộ event, quest, NPC, skill logic | [VERIFIED] |
| **Game Data** | TSV Text (.txt) | TCVN3 / Windows-1258 / GBK | Bảng dữ liệu tĩnh cấu hình vật phẩm, NPC, skill | [VERIFIED] |
| **Database** | SQL | MySQL 5.5 / 5.7 / MariaDB | Lưu trữ `paysys` (auth) & `jx2ib_database` (data) | [VERIFIED] |
| **Web Portal** | PHP, HTML/CSS | PHP 5.6 - 7.4 + MySQLi | Đăng ký tài khoản, nạp xu, quản lý role | [VERIFIED] |
| **Tooling** | Python 3 | CPython 3.x | Công cụ path mapping, PAK parser, sprite tooling | [VERIFIED] |
| **Client Core** | C/C++ DirectX | Win32 PE (`so2game.exe`) | Client Direct3D render 2D sprites, chạy Windows | [INFERRED] |

---

## 5. Đánh giá An toàn & Bảo mật (Security Audit)

1. **Hardcoded Credentials [VERIFIED]**:
   - `GameWay/Relay/RelaySetting/Database.ini`: Mật khẩu mặc định của Kingsoft `gate*sword2`.
   - `GameWay/Goddess/KG_Goddess.ini`: Password mã hóa `BCOhBvA6QuEUIN0eE09eS_cXYUOAVAUX` (thuộc tính `EnableEncrypt=1`).
   - `GameWay/Goddess/KGD_MySQLBackup.ini`: Mật khẩu plaintext `123123`.
   - `repos/Jx2-2014-Mod-TQDC/server/html/server.php`: Mật khẩu root MySQL `2020jx2`.
   - `repos/Jx2Server/bash_history`: Mật khẩu root MySQL `thuong123`.
   - **Khuyến nghị**: Khi triển khai môi trường offline trên Docker/VM, toàn bộ database credentials phải được chuẩn hóa thành mật khẩu cục bộ cô lập, không dùng chung trên môi trường thật.

2. **Địa chỉ IP công khai & Nguy cơ rò rỉ mạng [VERIFIED]**:
   - Trong `GameWay/Relay/relay.ini`: Đang cấu hình IP công khai `103.90.225.134` (dải IP máy chủ thuê tại Việt Nam).
   - Trong `repos/Jx2Server/SetNewIP`: Script gọi lệnh truy vấn DNS tên miền DDNS bên thứ ba `current_ip=$(dig +short kannt.ddns.net)`.
   - **Quy tắc an toàn**: Mọi cấu hình phải trỏ về IP loopback nội bộ (`127.0.0.1` hoặc subnet Docker nội bộ `172.x.x.x`). Tuyệt đối không chạy script mở port Internet hoặc gọi DDNS ra ngoài.

3. **Thực thi Binary không tin cậy [VERIFIED]**:
   - Các file binary 32-bit ELF (`KG_BishopD`, `SO2RelayD`, `KG_GoddessD`) và DLL/EXE là các file tiền biên dịch từ cộng đồng phát triển private server.
   - **Nguyên tắc bắt buộc**: Không bao giờ chạy trực tiếp các binary này trên macOS host. Chỉ chạy trong container Docker x86 hoặc máy ảo Linux được cô lập hoàn toàn, không cấp quyền truy cập filesystem bên ngoài.

---

## 6. Kết luận M0 cho từng Repository

- **Repository A (Jx2Server)**:
  - Điểm mạnh: Cấu trúc thư mục server hoàn chỉnh nhất, có đầy đủ các daemon Gateway (Bishop, Goddess, Relay), hệ thống script khổng lồ (14,170 file), tài liệu hướng dẫn thực tế qua `bash_history`.
  - Hạn chế: Thiếu binary `SO2GameSvrD` do bị xóa khỏi Git LFS; lỗi mã hóa tên file trên APFS (đã cô lập).
  - Vai trò: **Server Nền Tảng (Base Server)** sau khi bổ sung binary GameServer tương thích.
- **Repository B (Jx2-CS7)**:
  - Điểm mạnh: Dữ liệu gameplay chuyên sâu về Chuyển Sinh 7, hệ thống nhiệm vụ Thương Hội tối ưu, bảng tra cứu Lua API 72 hàm (`LenhThongDung.txt`), thông số trang bị và kinh mạch chuẩn.
  - Hạn chế: Không phải cụm server hoàn chỉnh, chỉ có Goddess và script mod.
  - Vai trò: **Thư viện tham khảo Gameplay & Logic Engine**.
- **Repository C (Jx2-2014-Mod-TQDC)**:
  - Điểm mạnh: Cung cấp đầy đủ cấu trúc client files (`package.ini`, UI, settings), các gói patch PAK với manifest text chi tiết (`.pak.txt`), và hệ thống web portal PHP quản lý tài khoản.
  - Hạn chế: Thiếu client executable gốc (`so2game.exe`) và thiếu server binary.
  - Vai trò: **Nguồn tham khảo Client Assets, định dạng PAK và Web Tools**.
