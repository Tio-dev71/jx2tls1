# ARCHITECTURAL DECISIONS (ADRs) — JX2 EVOLUTION STUDIO
**Dự án**: JX2 Evolution Studio  
**Tài liệu**: Bản ghi các Quyết định Kiến trúc & Chiến lược Kỹ thuật  
**Phiên bản**: 1.0 (Milestone M0)  

---

## Danh mục Quyết định Kiến trúc

- [ADR-001](#adr-001-lựa-chọn-repository-nền-tảng-base-server-selection): Lựa chọn Repository nền tảng cho Server
- [ADR-002](#adr-002-chiến-lược-môi-trường-phát-triển-trên-macos-apple-silicon): Chiến lược môi trường phát triển trên macOS Apple Silicon
- [ADR-003](#adr-003-phương-án-xử-lý-lỗ-hổng-thiếu-gameserver-binary): Phương án xử lý lỗ hổng thiếu GameServer Binary (`SO2GameSvrD`)
- [ADR-004](#adr-004-nguyên-tắc-cô-lập-workspace-và-bất-biến-mã-nguồn-gốc): Nguyên tắc cô lập Workspace và bất biến mã nguồn gốc
- [ADR-005](#adr-005-giới-hạn-và-cơ-chế-can-thiệp-dữ-liệu-nhân-vật-fullinfo-blob): Giới hạn và cơ chế can thiệp dữ liệu nhân vật (`FullInfo` BLOB)
- [ADR-006](#adr-006-chiến-lược-pipeline-đồ-họa-hd-và-kiểm-chứng-round-trip): Chiến lược pipeline đồ họa HD và kiểm chứng round-trip

---

### ADR-001: Lựa chọn Repository Nền tảng (Base Server Selection)

- **Trạng thái**: Đã phê duyệt (Approved)
- **Bối cảnh**:
  - Có 3 repository đầu vào: `Jx2Server`, `Jx2-CS7`, và `Jx2-2014-Mod-TQDC`.
  - Cần xác định repository nào đóng vai trò là khung xương chính cho việc vận hành server, và các repo còn lại đóng vai trò gì.
- **Quyết định**:
  1. Chọn **`Jx2Server` làm Server Nền Tảng (Base Server)**:
     - Đây là repo duy nhất có đầy đủ cấu trúc hạ tầng Gateway (Bishop, Goddess, Relay), script quản trị mạng (`AutoRunServer`, `SetNewIP`, `Run Server`), và tài liệu hướng dẫn vận hành thực tế qua `bash_history`.
     - Chứa trọn vẹn 14,170 file Lua script theo chuẩn VNG nguyên bản.
  2. Chọn **`Jx2-CS7` làm Thư viện Gameplay & Tra cứu (Gameplay Reference & Mod Library)**:
     - Nguồn tham khảo chính cho hệ thống Thương Hội (`business_link_head.lua`), Kinh Mạch 100, và danh mục 72 hàm Lua API (`LenhThongDung.txt`).
  3. Chọn **`Jx2-2014-Mod-TQDC` làm Tài nguyên Client & Mẫu đóng gói (Client & PAK Reference)**:
     - Nguồn tham khảo cho cấu trúc thư mục Client (`package.ini`, UI, client settings), các gói patch PAK kèm manifest text `.pak.txt`, và hệ thống web đăng ký tài khoản PHP.
- **Hệ quả**:
  - Không được tự động trộn (merge) bừa bãi cả 3 repo thành 1 thư mục hỗn tạp. Giữ 3 repo làm baseline tham chiếu.

---

### ADR-002: Chiến lược Môi trường Phát triển trên macOS (Apple Silicon)

- **Trạng thái**: Đã phê duyệt (Approved)
- **Bối cảnh**:
  - Môi trường phát triển chính của người dùng là máy Mac Apple M1 Pro (ARM64).
  - Máy chủ JX2 bao gồm các daemon nhị phân đóng chuẩn **Linux x86 32-bit (i386)** có niên đại 2008-2014, phụ thuộc vào `glibc.i686` 2.6.9+ và Wine 32-bit.
  - Client game là ứng dụng Windows DirectX (`so2game.exe`).
- **Quyết định**:
  - **Mô hình 3 tầng (3-Tier Environment)**:
    1. **Tầng Host (macOS Native)**: Toàn bộ công cụ quản trị (FastAPI, React), công cụ phân tích kịch bản (Python Lua AST), công cụ xử lý hình ảnh (Real-ESRGAN, Pillow, OpenCV) và bộ parser PAK/SPR chạy 100% native trên macOS ARM64.
    2. **Tầng Server Runtime (Containerized Linux i386)**: Đóng gói máy chủ server JX2 trong Docker container sử dụng Docker Desktop with Rosetta 2 x86 emulation (`--platform linux/386`), giúp server chạy mượt mà, cô lập hoàn toàn với host và dễ dàng di chuyển.
    3. **Tầng Client Testing (Windows Virtualization)**: Sử dụng máy ảo Windows (Parallels Desktop hoặc UTM) hoặc một máy tính Windows riêng biệt trong cùng mạng LAN để chạy client test.
- **Hệ quả**:
  - Bảo vệ macOS host khỏi việc phải cài đặt các gói thư viện x86 legacy xung đột.
  - Đảm bảo tính tái lập (reproducibility) cao.

---

### ADR-003: Phương án Xử lý Lỗ hổng Thiếu GameServer Binary

- **Trạng thái**: Đã phê duyệt (Approved)
- **Bối cảnh**:
  - Qua kiểm tra chi tiết Git history của `Jx2Server`, file binary `SO2GameSvrD1` (kích thước ~282 MB) từng được theo dõi qua Git LFS tại commit `8684622` và sau đó đã bị xóa hoàn toàn ở commit `22a6298`.
  - Cụm server thiếu binary GameServer thì không thể nạp bản đồ và xử lý gameplay.
- **Quyết định**:
  - Trong Milestone M0: Ghi nhận chính xác lỗ hổng nhị phân này vào tài liệu, không che giấu hoặc giả định server đang tự chạy được.
  - Trong Milestone M1: Sưu tra và bổ sung binary `SO2GameSvrD` 32-bit Linux tương thích với bộ GameWay (từ các nguồn lưu trữ cộng đồng JX2 uy tín đã kiểm duyệt checksum), đặt vào vị trí server container cô lập và kiểm tra tính tương thích protocol với Bishop/Relay.
- **Hệ quả**:
  - Server chưa thể khởi động full gameplay in-game nếu chưa bổ sung binary GameServer. Tuy nhiên, toàn bộ logic script, CSDL và công cụ đồ họa có thể phát triển song song ngay lập tức.

---

### ADR-004: Nguyên tắc Cô lập Workspace và Bất biến Mã Nguồn Gốc

- **Trạng thái**: Đã phê duyệt (Approved)
- **Bối cảnh**:
  - Cần bảo toàn 3 repository gốc làm điểm mốc chuẩn (ground truth baseline).
  - Mọi can thiệp sửa đổi trực tiếp vào repo gốc sẽ làm mất khả năng diff, khó truy vết lỗi hồi quy và gây xung đột lịch sử Git.
- **Quyết định**:
  - Thư mục `repos/` là **Read-Only Baseline**:
    - `repos/Jx2Server`
    - `repos/Jx2-CS7`
    - `repos/Jx2-2014-Mod-TQDC`
  - Mọi sản phẩm mới, kịch bản tùy biến, công cụ độc lập và cấu hình server sẽ nằm trong không gian làm việc riêng của studio:
    - `docs/`: Toàn bộ tài liệu kỹ thuật, nghiên cứu, ADR.
    - `tools/`: Các công cụ tự phát triển (Thương Hội Assistant, PAK/SPR tools, Server Manager).
    - `patches/`: Các bản vá (patch files) cho kịch bản và dữ liệu, có thể áp dụng hoặc rollback bằng 1 lệnh.
    - `server-env/`: Cấu hình Docker, scripts khởi động cô lập.
- **Hệ quả**:
  - Đảm bảo an toàn 100%, không bao giờ làm hỏng baseline.

---

### ADR-005: Giới hạn và Cơ chế Can thiệp Dữ liệu Nhân vật (`FullInfo` BLOB)

- **Trạng thái**: Đã phê duyệt (Approved)
- **Bối cảnh**:
  - CSDL `jx2ib_database.role` lưu toàn bộ thông tin nhân vật (level, trang bị, nhiệm vụ, kỹ năng) trong cột nhị phân `FullInfo (BLOB)`.
- **Quyết định**:
  - **Không bao giờ can thiệp trực tiếp vào `FullInfo` bằng các câu lệnh SQL UPDATE tùy tiện**: Việc sửa byte trực tiếp trong BLOB mà không có checksum/struct alignment chính xác của C++ engine sẽ làm hỏng nhân vật (role corruption) và khiến Goddess crash khi đọc.
  - **Phương thức can thiệp hợp lệ**:
    1. Chỉnh sửa thuộc tính nhân vật, cấp vật phẩm, hoàn thành nhiệm vụ thông qua **Lệnh GM** hoặc **Kịch bản Lua in-game** (gọi các hàm `AddItem`, `SetTask`, `AddExp`, `AddMagic`).
    2. Sử dụng công cụ `transroletoold` của Kingsoft hoặc xây dựng module deserializer binary chuyên biệt sau khi dịch ngược đầy đủ struct `RoleData`.
- **Hệ quả**:
  - Tránh nguy cơ làm hỏng CSDL nhân vật trong quá trình phát triển.

---

### ADR-006: Chiến lược Pipeline Đồ họa HD và Kiểm chứng Round-Trip

- **Trạng thái**: Đã phê duyệt (Approved)
- **Bối cảnh**:
  - Nâng cấp hình ảnh JX2 bằng AI tiềm ẩn nguy cơ phá vỡ animation, mất alpha transparency và lệch điểm neo chân (foot sliding).
- **Quyết định**:
  - Thực hiện theo quy trình kiểm chứng nghiêm ngặt (Strict Round-Trip Protocol):
    1. Không nhảy ngay vào việc upscale hàng nghìn sprite.
    2. Trước tiên, phải giải mã thành công định dạng SPR và chứng minh khả năng chuyển đổi hai chiều: `SPR -> PNG + JSON -> SPR` mà không làm suy giảm chất lượng frame gốc.
    3. Thử nghiệm upscale trên 01 tập sprite mẫu đơn lẻ, nhân đúng tỷ lệ `OffsetX` và `OffsetY`.
    4. Kiểm tra in-game trên client: Phải xác nhận hình ảnh hiển thị đúng vị trí, không rung giật, không viền halo trước khi mở rộng xử lý batch.
- **Hệ quả**:
  - Ngăn ngừa việc tạo ra các asset hỏng gây crash client.
