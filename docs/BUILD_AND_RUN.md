# BUILD AND RUN GUIDE — JX2 OFFLINE DEVELOPMENT SERVER
**Dự án**: JX2 Evolution Studio  
**Mục tiêu**: Hướng dẫn Chuẩn bị, Xây dựng và Khởi động Server Offline an toàn trên macOS (Apple Silicon M1 Pro)  
**Phiên bản**: 1.0 (Milestone M1)  

---

## 1. Yêu cầu Môi trường Phần cứng & Phần mềm

### 1.1. Máy Host (macOS Apple Silicon)
- **Hệ điều hành**: macOS 13+ (Đã kiểm tra trên macOS 27.2.1, nhân Darwin 27.2.0 ARM64).
- **Phần mềm bắt buộc**:
  - **Docker Desktop for Mac**: Đã cài đặt phiên bản 29.4.0+.
  - **Kích hoạt Rosetta 2 trong Docker Desktop**:
    - Mở *Docker Desktop -> Settings -> General*.
    - Bật tùy chọn: `Use Rosetta for x86/amd64 emulation on Apple Silicon`.
    - Tùy chọn này giúp các ứng dụng 32-bit Linux i386 chạy với hiệu năng gần như máy ảo x86 gốc.

---

## 2. Cấu trúc Môi trường Máy chủ Cô lập (`server-env/`)

Toàn bộ file triển khai máy chủ được đặt riêng tại `server-env/`, tuyệt đối không can thiệp vào `repos/`:

```
jx2tls1/server-env/
├── Dockerfile                  # Image Linux 32-bit i386 Debian 10 với glibc, libstdc++, MariaDB, Wine
├── docker-compose.yml          # Cấu hình container, ánh xạ volume và network loopback
├── db/
│   └── init.sql                # Script tạo database paysys & jx2ib_database với mật khẩu nội bộ an toàn
├── scripts/
│   └── start-server.sh         # Script tuần tự khởi động MariaDB -> Goddess -> Bishop -> Relay -> GameServer
└── logs/                       # Thư mục chứa log runtime của máy chủ
```

---

## 3. Quy trình Triển khai Chi tiết

### Bước 1: Khởi tạo CSDL Cục bộ An toàn
File CSDL mẫu [server-env/db/init.sql](file:///Users/tiodev/Downloads/jx2tls1/server-env/db/init.sql) đã được hợp nhất từ `repos/Jx2Server/Cs7/paysys.sql` và `jx2ib_database.sql`:
- CSDL `paysys`: Chứa bảng `account`. Đã tạo sẵn tài khoản test:
  - **Username**: `test01`
  - **Password**: `1`
- CSDL `jx2ib_database`: Chứa bảng `role`, `tong`, `fightteam`, `sharedatabase`.

### Bước 2: Build Image Linux 32-bit bằng Docker
Chạy lệnh sau tại thư mục gốc workspace:

```bash
cd server-env
docker compose build
```

*Quá trình build sẽ kéo image nền tảng `i386/debian:10-slim` và cài đặt toàn bộ thư viện 32-bit: `libc6`, `libstdc++6`, `zlib1g`, `mariadb-server`, `wine`.*

### Bước 3: Khởi động Cụm Máy chủ
Chạy lệnh:

```bash
docker compose up -d
```

### Bước 4: Kiểm tra Trạng thái Runtime và Log Dịch vụ
Kiểm tra container đang chạy:

```bash
docker ps -f name=jx2-evolution-server
```

Xem log tuần tự khởi động:

```bash
docker logs -f jx2-evolution-server
```

Kết quả mong đợi:
```
[JX2-INIT] 1. Khởi động dịch vụ MariaDB...
[JX2-INIT] 2. Kiểm tra và nạp CSDL ban đầu (paysys, jx2ib_database)...
[JX2-INIT] 3. Khởi động Data Daemon (KG_GoddessD)...
[JX2-INIT] KG_GoddessD đã được kích hoạt.
[JX2-INIT] 5. Khởi động Gateway / Auth Daemon (KG_BishopD)...
[JX2-INIT] KG_BishopD đã được kích hoạt.
[JX2-INIT] 6. Khởi động World Router Daemon (SO2RelayD)...
[JX2-INIT] SO2RelayD đã được kích hoạt.
```

---

## 4. Giải quyết Vấn đề Binary GameServer Thiếu

Khi khởi động đến Bước 7, script sẽ thông báo:
```text
[CRITICAL BLOCKER] SO2GameSvrD binary is MISSING in GameServer directory!
```

### Hướng giải quyết kỹ thuật:
1. File binary `SO2GameSvrD` là một file nhị phân ELF 32-bit độc lập biên dịch từ mã nguồn C++ của Kingsoft (kích thước gốc ~282 MB).
2. Khi người dùng bổ sung file binary này vào thư mục `repos/Jx2Server/GameServer/SO2GameSvrD`:
   - Phân quyền thực thi: `chmod +x repos/Jx2Server/GameServer/SO2GameSvrD`.
   - Khởi động lại container: `docker compose restart jx2-server`.
   - GameServer sẽ tự động nạp cấu hình `servercfg.ini`, biên dịch 14,170 script Lua trong `script/`, nạp bản đồ trong `maps_s.pak` và bắt đầu chu kỳ nhịp tim in log `[Jxonline2] FPS`.

---

## 5. Quy trình Dừng & Sao lưu Máy chủ

### Dừng máy chủ an toàn:
```bash
cd server-env
docker compose down
```

### Sao lưu CSDL:
```bash
docker exec jx2-evolution-server mysqldump -u root paysys > server-env/db/backup_paysys_$(date +%Y%m%d).sql
docker exec jx2-evolution-server mysqldump -u root jx2ib_database > server-env/db/backup_jx2ib_$(date +%Y%m%d).sql
```
