# ROADMAP & EXECUTION PLAN — JX2 EVOLUTION STUDIO
**Dự án**: JX2 Evolution Studio  
**Tài liệu**: Lộ trình Phát triển và Kế hoạch Thực thi Kỹ thuật  
**Phiên bản**: 1.0 (Milestone M0)  

---

## 1. Tổng quan Lộ trình Milestones

Lộ trình được thiết kế theo mô hình xoắn ốc (spiral development), đi từ nghiên cứu tĩnh, thiết lập môi trường cô lập, xây dựng công cụ phát triển, giải mã tài nguyên đồ họa, và tiến tới mở rộng gameplay toàn diện.

```mermaid
flowchart LR
    M0["M0: Audit & Docs\n(Hoàn thành)"] --> M1["M1: Server Foundation\n(Docker x86 / VM)"]
    M1 --> M2["M2: Gameplay & Lua\n(Thương Hội Assistant)"]
    M2 --> M3["M3: SPR/PAK Tools\n(Viewer & Parser)"]
    M3 --> M4["M4: AI HD Graphics\n(Real-ESRGAN MVP)"]
    M4 --> M5["M5: Server Manager\n(FastAPI + React UI)"]
    M5 --> M6["M6: Gameplay Expansion\n(Boss, Event, PvP)"]
    M6 --> M7["M7: Test & Polish\n(Stress & Integration)"]
```

---

## 2. Chi tiết từng Milestone

### Milestone M0 — Repository Audit & Documentation [HOÀN THÀNH]
- **Mục tiêu**: Khảo sát toàn diện 3 repositories, phân tích nhị phân, phát hiện lỗ hổng thiếu binary, giải mã cấu trúc PAK/SPR và thiết lập nguyên tắc kiến trúc.
- **Kết quả bàn giao**:
  - `docs/REPOSITORY_AUDIT.md`: Đánh giá chi tiết file, binary, bảo mật.
  - `docs/ARCHITECTURE.md`: Sơ đồ kiến trúc 3 lớp, luồng kết nối, chuỗi khởi động.
  - `docs/COMPATIBILITY_MATRIX.md`: Ma trận tương thích và xung đột giữa 3 repos.
  - `docs/GRAPHICS_RESEARCH.md`: Đặc tả header PAK, SPR logic và HD pipeline.
  - `docs/ROADMAP.md`: Kế hoạch thực thi từ M0 đến M7.
  - `docs/DECISIONS.md`: Báo cáo quyết định kiến trúc (ADRs).
  - `AGENTS.md`: Chỉ dẫn cho các phiên làm việc Codex tiếp theo.

---

### Milestone M1 — Offline Server Foundation
- **Mục tiêu**: Xây dựng môi trường máy chủ JX2 offline cô lập có thể khởi động và vận hành hoàn chỉnh trên macOS.
- **Nhiệm vụ chính**:
  1. Xây dựng môi trường Linux i386 trên Docker Desktop macOS (dùng image CentOS 7 i686 hoặc Ubuntu 18.04 i386 với hỗ trợ Rosetta 2 emulation).
  2. Cài đặt các thư viện phụ thuộc: `glibc.i686`, `zlib.i686`, `libstdc++.i686`, MySQL 5.7 / MariaDB, Wine 32-bit.
  3. Khôi phục/bổ sung binary GameServer 32-bit (`SO2GameSvrD`) tương thích với GameWay của `Jx2Server`.
  4. Nạp schema CSDL `paysys` và `jx2ib_database`. Cấu hình IP nội bộ `127.0.0.1` / container networking.
  5. Kiểm tra chuỗi khởi động: Goddess -> Paysys -> Bishop -> Relay -> GameServer 0..6. Xác nhận in log `[Jxonline2] FPS`.
- **Tiêu chí nghiệm thu (Acceptance Criteria)**:
  - Tất cả các tiến trình chạy ổn định trong container, không crash.
  - Client Windows từ máy ảo kết nối thành công, tạo tài khoản và đăng nhập vào nhân vật ở Ba Lăng Huyện.
- **Rủi ro**: Tốc độ giả lập x86 32-bit trên macOS ARM64; tính tương thích của GameServer binary.

---

### Milestone M2 — Gameplay & Lua Toolkit (Thương Hội Assistant)
- **Mục tiêu**: Xây dựng bộ công cụ tra cứu, phân tích và tùy biến kịch bản gameplay, tập trung đầu tiên vào hệ thống nhiệm vụ Thương Hội.
- **Nhiệm vụ chính**:
  1. Phân tích toàn bộ logic `business_link_head.lua` (từ `Jx2-CS7/thuong hoi` và `Jx2Server`).
  2. Bóc tách danh mục NPC nhận nhiệm vụ, các loại nhiệm vụ (tìm đồ, đánh quái, giao thư, mua hàng), bảng phần thưởng theo chuỗi.
  3. Xây dựng công cụ Python CLI/API **Thương Hội Assistant**:
     - Mô phỏng chuỗi 10, 100, 1000 nhiệm vụ để thống kê xác suất ra vật phẩm, lượng EXP nhận được, chi phí tiêu hao.
     - Kiểm tra cú pháp và validate các hàm Lua API đối chiếu với `LenhThongDung.txt`.
  4. Thiết kế cơ chế tạo nhiệm vụ mới từ template mẫu.
- **Tiêu chí nghiệm thu**:
  - Chạy mô phỏng tính toán kinh tế Thương Hội hoàn chỉnh.
  - Script Thương Hội tùy biến nạp vào server chạy trơn tru không báo lỗi cú pháp.

---

### Milestone M3 — SPR/PAK Research & Tooling
- **Mục tiêu**: Xây dựng bộ công cụ đọc, xuất và đóng gói định dạng tài nguyên của Kingsoft trên macOS.
- **Nhiệm vụ chính**:
  1. Phát triển thư viện Python `jx2pak`:
     - Giải nén file PAK (đọc header 32 bytes, index table 16 bytes/file, giải nén thuật toán biến thể LZSS/LZO).
     - Khả năng tra cứu tên file dựa trên manifest `.pak.txt`.
     - Đóng gói (repack) thư mục thành file PAK hợp lệ kèm tính toán CRC.
  2. Phát triển thư viện Python `jx2spr`:
     - Đọc cấu trúc SPR (header, hướng, frame count, palette table, offset table).
     - Xuất frame thành chuỗi ảnh PNG 32-bit có kênh Alpha và file `metadata.json` lưu `OffsetX`, `OffsetY`.
     - Bộ nén (encoder) chuyển ngược chuỗi ảnh PNG + JSON thành file `.spr`.
  3. Thử nghiệm round-trip (SPR -> PNG -> SPR) và kiểm tra tính toàn vẹn byte-level.
- **Tiêu chí nghiệm thu**:
  - Xuất thành công một bộ sprite hoàn chỉnh ra PNG xem được trên macOS.
  - Đóng gói lại vào PAK và nạp vào client mà không gây crash hay lỗi hiển thị.

---

### Milestone M4 — AI HD Graphics MVP
- **Mục tiêu**: Nâng cấp chất lượng hình ảnh một nhóm sprite thực tế lên 2× / 4× bằng AI mà vẫn bảo toàn chuyển động và tỷ lệ gốc.
- **Nhiệm vụ chính**:
  1. Chọn nhóm sprite mục tiêu thử nghiệm: 01 bộ giáp nhân vật (16 hướng) hoặc 01 bộ hiệu ứng chiêu thức (VD: Long Chiến Vu Dã hoặc Thiên Ngoại Lưu Tinh).
  2. Chạy pipeline upscale bằng Real-ESRGAN (model chuyên cho anime/game 2D).
  3. Áp dụng thuật toán làm sạch viền alpha (Alpha defringe & color clamping).
  4. Tự động nhân đôi tọa độ điểm neo: `new_offset = round(old_offset * scale_factor)`.
  5. Đóng gói thành bản patch `update_hd.pak` và đưa vào client kiểm thử in-game.
- **Tiêu chí nghiệm thu**:
  - Hình ảnh sắc nét rõ rệt, không mờ nhòe.
  - Không có viền đen halo quanh nhân vật.
  - Chuyển động bước chân không bị trượt, không bị lệch vị trí cọc chiêu thức.

---

### Milestone M5 — JX2 Server Manager (Dashboard Quản trị)
- **Mục tiêu**: Xây dựng dashboard quản trị hiện đại, an toàn và trực quan cho máy chủ offline.
- **Stack công nghệ**: FastAPI (Python 3 backend) + React/TypeScript + TailwindCSS (Frontend).
- **Tính năng chính**:
  1. **Server Observability**: Giám sát trạng thái CPU/RAM của container, kiểm tra cổng mạng đang lắng nghe (5001, 5632, 5003, 6660-6666).
  2. **Log Streaming**: Đọc và lọc log thời gian thực từ `logs/gdb_crash.log`, `GameWay/Relay/IBLog/`, log GameServer.
  3. **Quản lý Tài khoản & Nhân vật**: Tạo tài khoản, khóa/mở khóa, tra cứu nhân vật, nạp xu offline.
  4. **Backup & Snapshot**: Tạo bản sao lưu CSDL và file cấu hình với 1 click.
  5. **Lua Hot-Reload / Script Manager**: Quản lý các file script nhiệm vụ, kiểm tra diff trước khi cập nhật vào server.
  6. **Audit Logging**: Mọi hành vi can thiệp của GM đều được ghi nhật ký bất biến.
- **Tiêu chí nghiệm thu**:
  - Giao diện chạy mượt trên trình duyệt macOS (`http://localhost:8080`), điều khiển được container server.

---

### Milestone M6 — Gameplay Expansion
- **Mục tiêu**: Mở rộng các tính năng gameplay mới thông qua hệ thống kịch bản Lua.
- **Nội dung**:
  - Nhiệm vụ hằng ngày mới với phần thưởng cân bằng.
  - Boss thế giới xuất hiện theo lịch trình cron thông qua Relay task scheduler.
  - Phụ bản tùy biến (Tàng Kiếm, Thái Hư với độ khó nâng cao).
  - Hệ thống danh hiệu và phần thưởng xếp hạng tuần/tháng.

---

### Milestone M7 — Integration & Performance Testing
- **Mục tiêu**: Kiểm tra độ bền bỉ, tính ổn định và hiệu năng của toàn bộ hệ sinh thái.
- **Nội dung**:
  - Chạy mô phỏng tải (stress test kết nối).
  - Kiểm tra rò rỉ bộ nhớ (memory leak) của GameServer khi chạy liên tục 48 giờ.
  - Đánh giá FPS của client khi hiển thị nhiều sprite HD cùng lúc.
  - Đóng gói toàn bộ dự án thành bộ công cụ độc lập, có tài liệu hướng dẫn bàn giao.
