# SERVER ARCHITECTURE — JX2 ONLINE ENGINE & OFFLINE TEST ENVIRONMENT
**Dự án**: JX2 Evolution Studio — Game Server Platform  
**Trạng thái**: Tài liệu Thiết kế Kiến trúc Máy chủ  
**Cập nhật**: 2026-11-25  

---

## 1. Mục tiêu Kiến trúc Máy chủ

Hệ thống máy chủ JX2 được thiết kế để:
1. **Giai đoạn phát triển**: Vận hành cô lập 100% trong môi trường máy chủ cục bộ (offline / loopback) trên macOS Host qua Linux i386 Container.
2. **Giai đoạn chuẩn bị Multiplayer**: Mở rộng hỗ trợ nhiều kết nối client đồng thời, kiểm soát tài nguyên, chống tấn công từ chối dịch vụ (DoS), chống hack speed/memory và chống trùng lặp tài sản (item duplication).
3. **Giai đoạn Online Release**: Tích hợp với Web Portal tài khoản, CSDL quản lý người dùng và cổng thanh toán hợp pháp.

---

## 2. Mô hình Đa Tiến trình (Distributed Multi-Process Model)

```mermaid
flowchart TD
    subgraph ClientZone ["Lớp Khách (Client Layer)"]
        ClientWin["Windows Client (so2game.exe)\nDirect3D 8/9 Engine\nCấu hình: settings/server_list.ini"]
    end

    subgraph EntryZone ["Lớp Cổng & Xác thực (Gateway & Auth)"]
        Bishop["KG_BishopD (Port: 5622, 5632)\nTiếp nhận socket ban đầu\nKiểm tra tài khoản & định tuyến GameServer"]
        Paysys["vzopaysys.exe (Port: 8000 via Wine)\nQuản lý session đăng nhập & thẻ cào/tiền tệ"]
    end

    subgraph PersistenceZone ["Lớp Dữ liệu (Persistence Layer)"]
        MySQL_Auth[("MySQL: paysys\nTable: account\nCột: username, password, active, locked")]
        MySQL_Game[("MySQL: jx2ib_database\nTable: role (FullInfo BLOB)\nTable: tong, fightteam, sharedatabase")]
        Goddess["KG_GoddessD (Port: 5001, 6001)\nDaemon duy nhất serialize/deserialize FullInfo BLOB"]
    end

    subgraph WorldZone ["Lớp Thế giới & Mô phỏng (World & GameServer)"]
        Relay["SO2RelayD (Port: 5003, 5004, 5005, 62205)\nWorld Master: Chat toàn cầu, Tổ đội, Bang hội, Chuyển map"]
        GS0["SO2GameSvrD0 (Port: 6660)\nSubWorld 0: Thành thị & Tân thủ thôn\nChạy Lua VM 5.0/5.1 (14,170 scripts)"]
        GS1["SO2GameSvrD1 (Port: 6661)\nSubWorld 1: Phụ bản (Tàng Kiếm, Thái Hư, Nhạn Môn Quan)"]
        GSN["SO2GameSvrD 2..6 (Port: 6662-6666)\nSubWorld mở rộng: Luyện công & Chiến trường"]
    end

    %% Kết nối từ Client
    ClientWin -->|1. TCP Handshake (Login)| Bishop
    ClientWin -->|4. TCP Game Traffic (World)| GS0
    ClientWin -->|4. Chuyển map sang Phụ bản| GS1

    %% Xác thực và định tuyến
    Bishop <-->|2. Xác thực Account| Paysys
    Paysys <-->|Truy vấn mật khẩu| MySQL_Auth
    Bishop <-->|3. Nạp danh sách Role| Goddess
    Goddess <-->|Đọc/Ghi Role BLOB| MySQL_Game
    Bishop <-->|Đăng ký người chơi vào GameServer| Relay

    %% Điều phối thế giới
    Relay <-->|Đồng bộ thế giới & Task cron| Goddess
    GS0 <-->|Heartbeat & Chuyển map| Relay
    GS1 <-->|Heartbeat & Chuyển map| Relay
    GSN <-->|Heartbeat & Chuyển map| Relay
```

---

## 3. Vai trò và Ranh giới các Dịch vụ

### 3.1. `KG_BishopD` (Gateway Daemon)
- **Kiến trúc**: Linux ELF 32-bit (`GameWay/Bishop/KG_BishopD`).
- **Nhiệm vụ**:
  - Lắng nghe kết nối TCP từ Client trên cổng 5632.
  - Gọi RPC sang Paysys (cổng 8000) để xác thực thông tin đăng nhập.
  - Lấy danh sách nhân vật từ Goddess (cổng 5001).
  - Trả về danh sách nhân vật cho Client hiển thị màn hình chọn nhân vật.
  - Khi người chơi chọn "Vào trò chơi", Bishop xác định GameServer nào đang giữ map hiện tại và gửi gói tin điều hướng (Redirect Packet) cho Client kết nối tới cổng của GameServer đó.

### 3.2. `KG_GoddessD` (Database Proxy Daemon)
- **Kiến trúc**: Linux ELF 32-bit (`GameWay/Goddess/KG_GoddessD`).
- **Nhiệm vụ**:
  - Giao tiếp độc quyền với MySQL database `jx2ib_database`.
  - Đóng gói (serialize) toàn bộ trạng thái nhân vật thành `FullInfo (BLOB)` khi lưu vào CSDL và giải nén (deserialize) khi nạp vào bộ nhớ GameServer.
  - Đảm bảo tính toàn vẹn của dữ liệu nhân vật, ngăn chặn các tác vụ SQL injection bên ngoài làm hỏng cấu trúc binary của nhân vật.

### 3.3. `SO2RelayD` (World Controller & Inter-Server Router)
- **Kiến trúc**: Linux ELF 32-bit (`GameWay/Relay/SO2RelayD`).
- **Nhiệm vụ**:
  - Đóng vai trò cầu nối liên lạc giữa các tiến trình GameServer độc lập.
  - Quản lý kênh chat liên map (Kênh Thế giới, Môn phái, Bang hội).
  - Xử lý cơ chế chuyển bản đồ (Map Transfer): Giữ phiên của người chơi khi rời khỏi Map A (do GS0 quản lý) để chuyển sang Map B (do GS1 quản lý) mà không bị mất kết nối mạng.
  - Quản lý lịch trình tự động toàn cục (chạy các kịch bản định thời trong `GameWay/Relay/RelaySetting/Task/`).

### 3.4. `SO2GameSvrD` (Game Simulation Core)
- **Kiến trúc**: Linux ELF 32-bit.
- **Nhiệm vụ**:
  - Trực tiếp chạy vòng lặp mô phỏng thế giới (vòng lặp tick ~18-20 FPS, ghi log `[Jxonline2] FPS`).
  - Quản lý bản đồ địa hình (va chạm collision, chướng ngại vật).
  - Tính toán công thủ, ngũ hành tương khắc, sát thương kỹ năng, bùa chú và hồi phục.
  - Chạy môi trường kịch bản nhúng Lua VM (nạp 14,170 file Lua trong `script/`).

---

## 4. Chuỗi Khởi động Bắt buộc (Startup Sequence)

```
1. MySQL / MariaDB (Port 3306)  ---> Sẵn sàng CSDL paysys & jx2ib_database
2. Paysys / vzopaysys (Port 8000) --> Sẵn sàng xác thực tài khoản
3. KG_GoddessD (Port 5001)       ---> Kết nối CSDL jx2ib_database thành công
4. KG_BishopD (Port 5632)        ---> Kết nối Paysys & Goddess thành công
5. SO2RelayD (Port 5003)         ---> Kết nối Goddess & Bishop thành công
6. SO2GameSvrD0..6 (Port 6660+)  ---> Đăng ký SubWorld vào Relay, nạp script & map
```

---

## 5. Hiện trạng Thành phần Nhị phân Thực tế trong Workspace

- **`KG_BishopD`**: **CÓ SẴN [VERIFIED]** (ELF 32-bit, size 3,341,027 bytes).
- **`KG_GoddessD`**: **CÓ SẴN [VERIFIED]** (ELF 32-bit, size 1,781,697 bytes).
- **`SO2RelayD`**: **CÓ SẴN [VERIFIED]** (ELF 32-bit, size 3,468,894 bytes).
- **`libKG_Angel.so`**: **CÓ SẴN [VERIFIED]** (ELF 32-bit, size 4,007,073 bytes).
- **`SO2GameSvrD`**: **BỊ THIẾU [VERIFIED]** do bị xóa khỏi Git LFS trong repository gốc (`8684622` -> `22a6298`). Đây là rào cản kỹ thuật cốt lõi cần giải quyết trước khi có thể vào game ở Giai đoạn 2.
