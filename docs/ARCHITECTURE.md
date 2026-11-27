# ARCHITECTURE SPECIFICATION — JX2 EVOLUTION STUDIO
**Dự án**: JX2 Evolution Studio  
**Tài liệu**: Kiến trúc Hệ thống, Quy trình Dịch vụ và Cơ chế Vận hành JX2  
**Phiên bản**: 1.0 (Milestone M0)  

---

## 1. Sơ đồ Kiến trúc Tổng thể (System Architecture)

Hệ thống máy chủ JX2 (Kiếm Hiệp Tình Duyên II) sử dụng kiến trúc phân tán đa tiến trình (multi-process distributed architecture) chia thành 3 lớp: **Client Layer**, **Gateway & Control Layer**, và **World & Game World Layer**.

```mermaid
flowchart TD
    subgraph ClientLayer ["Client Layer (Windows Win32)"]
        Client["so2game.exe (Direct3D 8/9 Engine)\nNạp PAK: Spr.pak, Ui.pak, maps_c.pak\nKết nối TCP"]
    end

    subgraph GatewayLayer ["Gateway & Authentication Layer (Linux x86)"]
        Bishop["KG_BishopD (Port: 5622, 5632)\nGateway xác thực & định tuyến client"]
        Paysys["vzopaysys.exe (Wine x86, Port: 8000)\nQuản lý phiên đăng nhập & tài khoản"]
        Goddess["KG_GoddessD (Port: 5001, 6001)\nQuản lý I/O CSDL, serialize FullInfo BLOB"]
    end

    subgraph DatabaseLayer ["Persistence Layer (MySQL / MariaDB)"]
        MySQL_Paysys[("DB: paysys\nTable: account (Mật khẩu, trạng thái lock)")]
        MySQL_Game[("DB: jx2ib_database\nTables: role (FullInfo BLOB), tong, fightteam")]
    end

    subgraph WorldLayer ["World & Simulation Layer (Linux x86)"]
        Relay["SO2RelayD (Port: 5003, 5004, 5005, 62205)\nWorld Server: Chat, Tổ đội, Bang hội, Chuyển map"]
        GS0["SO2GameSvrD (Port: 6660)\nSubWorld GS0: Map thành thị, Tân thủ thôn\nChạy Lua VM 5.0/5.1"]
        GS1["SO2GameSvrD (Port: 6661)\nSubWorld GS1: Map phụ bản, Tàng Kiếm, Thái Hư"]
        GSN["SO2GameSvrD (Port: 6662-6666)\nSubWorld GS 2..6: Chiến trường, Luyện công"]
    end

    %% Client Connections
    Client -->|TCP: 5632 Xác thực| Bishop
    Client -->|TCP: 6660-6666 Kết nối trực tiếp SubWorld| GS0
    Client -->|TCP: 6660-6666| GS1

    %% Gateway & Auth flow
    Bishop <-->|TCP: 8000 Kiểm tra Account| Paysys
    Bishop <-->|TCP: 5001 Tra cứu Role & Group| Goddess
    Bishop <-->|TCP: 5003 Định tuyến người chơi| Relay

    %% Database connections
    Paysys <-->|TCP: 3306 SQL| MySQL_Paysys
    Goddess <-->|TCP: 3306 SQL| MySQL_Game

    %% World & GameServer inter-communication
    Relay <-->|IPC / TCP Đồng bộ nhân vật| Goddess
    GS0 <-->|TCP: 5004 Đồng bộ trạng thái thế giới| Relay
    GS1 <-->|TCP: 5004| Relay
    GSN <-->|TCP: 5004| Relay
```

---

## 2. Chi tiết các Thành phần Dịch vụ (Service Components)

### 2.1. Client (`so2game.exe`)
- **Môi trường**: Windows 32-bit (chạy tốt trên Windows 7/10/11 qua DirectX 9). [INFERRED]
- **Nhiệm vụ**:
  - Đọc cấu hình từ `settings/server_list.ini` để lấy danh sách IP và Port của `KG_BishopD`.
  - Nạp các file lưu trữ `.pak` theo thứ tự ưu tiên trong `package.ini`.
  - Hiển thị đồ họa 2D isometric sprite với engine Direct3D.
  - Gửi các gói tin TCP (mã hóa header gói tin mạng của Kingsoft) tới Bishop để login, sau đó chuyển sang socket kết nối trực tiếp với GameServer instance đang sở hữu map của nhân vật.

### 2.2. Gateway / Bishop (`KG_BishopD`)
- **Định dạng file**: ELF 32-bit LSB executable, Intel 80386 (`GameWay/Bishop/KG_BishopD`). [VERIFIED]
- **Port mặc định**: TCP 5622, 5632, 5633, 60859. [VERIFIED]
- **Nhiệm vụ**:
  - Tiếp nhận kết nối đầu tiên từ game client.
  - Chuyển tiếp thông tin đăng nhập sang Paysys qua cổng 8000 để xác thực mật khẩu.
  - Yêu cầu Goddess nạp danh sách nhân vật thuộc tài khoản từ CSDL.
  - Khi người chơi chọn nhân vật và bấm vào game, Bishop điều phối với Relay để chọn GameServer phù hợp và trả về IP/Port của GameServer cho Client chuyển socket.

### 2.3. Billing & Auth / Paysys (`vzopaysys.exe`)
- **Định dạng file**: Windows PE32 executable chạy qua Wine trên Linux (hoặc chạy trực tiếp trên Windows Server). [VERIFIED]
- **Port mặc định**: TCP 8000. [VERIFIED]
- **CSDL kết nối**: MySQL database `paysys`, bảng `account`.
- **Nhiệm vụ**:
  - Kiểm tra trạng thái tài khoản (`active`, `locked`).
  - Xác thực mật khẩu đăng nhập (MD5 băm hoặc mã hóa chuỗi tùy phiên bản).
  - Quản lý phiên giao dịch tiền tệ/xu ingame.

### 2.4. Data Daemon / Goddess (`KG_GoddessD`)
- **Định dạng file**: ELF 32-bit LSB executable (`GameWay/Goddess/KG_GoddessD`). [VERIFIED]
- **Port mặc định**: TCP 5001, 6001, 60094. [VERIFIED]
- **CSDL kết nối**: MySQL database `jx2ib_database`, bảng `role`, `tong`, `fightteam`, `sharedatabase`. [VERIFIED]
- **Cơ chế lưu trữ đặc biệt [VERIFIED]**:
  - Dữ liệu nhân vật trong bảng `role` không lưu dưới dạng các cột phân tán thông thường mà được đóng gói trong một trường nhị phân duy nhất: `FullInfo (BLOB)`.
  - `FullInfo` chứa nhị phân serialized của: tọa độ, trang bị mặc trên người, hành trang, rương đồ, kỹ năng học được, trạng thái nhiệm vụ (`Task`, `TaskTemp`), điểm kinh mạch, danh hiệu, chỉ số thuộc tính.
  - Chỉ duy nhất `KG_GoddessD` và `SO2GameSvrD` có thuật toán serialize/deserialize nhị phân cho `FullInfo`. Mọi thao tác can thiệp trực tiếp bằng SQL chỉ áp dụng được cho thông tin metadata (`RoleName`, `Account`, `GroupName`).

### 2.5. World Router / Relay (`SO2RelayD`)
- **Định dạng file**: ELF 32-bit LSB executable (`GameWay/Relay/SO2RelayD`). [VERIFIED]
- **Port mặc định**: TCP 5003, 5004, 5005, 62205. [VERIFIED]
- **Nhiệm vụ**:
  - Đóng vai trò World Master: Quản lý danh sách các GameServer đang online.
  - Quản lý kênh chat toàn thế giới (Thế giới, Môn phái, Bang hội, Mật).
  - Quản lý danh sách bạn bè, tổ đội (party), bang hội (tong).
  - Điều phối chuyển bản đồ (Map Transfer): Khi nhân vật bước vào portal chuyển map sang một SubWorld do GameServer khác quản lý, Relay lưu giữ trạng thái chuyển tiếp và đồng bộ thông tin.
  - Quản lý các task logic toàn cục (chạy các script trong `GameWay/Relay/RelaySetting/Task/` theo lịch cron). [VERIFIED]

### 2.6. Simulation & Combat / GameServer (`SO2GameSvrD`)
- **Định dạng file**: ELF 32-bit LSB executable (chạy phân tán `SO2GameSvrD0` đến `SO2GameSvrD6`). [VERIFIED]
- **Port mặc định**: TCP 6660 đến 6666. [VERIFIED]
- **Nhiệm vụ**:
  - Chịu trách nhiệm trực tiếp về vòng lặp game (Game Loop, tick rate ~18-20 FPS hiển thị `[Jxonline2] FPS`). [VERIFIED]
  - Quản lý va chạm bản đồ (collision), di chuyển, tầm nhìn (AOI - Area of Interest).
  - Tính toán sát thương chiến đấu, ngũ hành tương khắc, trạng thái bùa chú (buff/debuff).
  - Nhúng trình thông dịch Lua VM (Lua 5.0/5.1) để thực thi toàn bộ logic kịch bản trong thư mục `script/`. [VERIFIED]
  - Đọc và nạp các bảng dữ liệu tĩnh TSV (`npcs.txt`, `goods.txt`, `item_attribute.txt`, `skills.txt`) từ thư mục `settings/`. [VERIFIED]

---

## 3. Quy trình Khởi động & Phụ thuộc (Startup Order & Dependency Graph)

Căn cứ theo `AutoRunServer` và `bash_history` [VERIFIED], quy trình khởi động đúng tiêu chuẩn yêu cầu tuân thủ nghiêm ngặt thứ tự sau:

```mermaid
sequenceDiagram
    autonumber
    participant DB as MySQL (3306)
    participant PS as Paysys (Wine :8000)
    participant GD as KG_GoddessD (:5001)
    participant BS as KG_BishopD (:5632)
    participant RL as SO2RelayD (:5003)
    participant GS as SO2GameSvrD (:6660)

    Note over DB: Khởi động MySQL / MariaDB
    DB-->>GD: Sẵn sàng kết nối
    DB-->>PS: Sẵn sàng kết nối
    
    Note over GD: Khởi động KG_GoddessD
    GD->>DB: Kết nối CSDL jx2ib_database
    
    Note over PS: Khởi động vzopaysys.exe qua Wine
    PS->>DB: Kết nối CSDL paysys

    Note over BS: Khởi động KG_BishopD (sleep 10s)
    BS->>PS: Kết nối cổng 8000 (Account Verification)
    BS->>GD: Kết nối cổng 5001 (Role Directory)

    Note over RL: Khởi động SO2RelayD (sleep 10s)
    RL->>GD: Đồng bộ dữ liệu thế giới
    RL->>BS: Đăng ký gateway routing

    Note over GS: Khởi động SO2GameSvrD0..6 (sleep 10s)
    GS->>RL: Đăng ký SubWorld ID & Port (6660)
    GS->>GD: Đồng bộ cache cấu hình
    GS->>GS: Nạp maps.pak, settings, compile Lua scripts
    Note over GS: Bắt đầu in [Jxonline2] FPS
```

---

## 4. Lua Scripting Architecture & Engine Host Interface

Kiến trúc kịch bản của JX2 dựa trên mô hình nhúng C-Host/Lua-Client:
1. **Engine Core**: `SO2GameSvrD` khởi tạo một hoặc nhiều `lua_State`.
2. **C-Functions Binding [VERIFIED]**: Engine đăng ký sẵn khoảng 72-100 hàm C toàn cục vào Lua state (ghi lại trong `LenhThongDung.txt`):
   - **Giao diện hội thoại**: `Say(strQuestion, nChoices, strChoice1, strChoice2, ...)` — hiển thị menu NPC; `Talk(nLevel, strFunc, strContent)` — hiển thị hội thoại không lựa chọn.
   - **Hệ thống dữ liệu nhiệm vụ**: `SetTask(nTaskID, nValue)`, `GetTask(nTaskID)` — lưu giá trị nhiệm vụ vĩnh viễn vào `FullInfo` BLOB; `SetTaskTemp(nTaskID, nValue)`, `GetTaskTemp(nTaskID)` — lưu giá trị tạm thời trong phiên chơi.
   - **Thao tác hành trang & vật phẩm**: `AddItem(nGenre, nDetail, nParticular, nLevel, nSeries, nLuck)` — cấp vật phẩm; `DelItem(nItemID)` — xóa vật phẩm; `HaveItem(nItemID)` — kiểm tra vật phẩm; `GetItemCount(nItemID)` — đếm số lượng.
   - **Kỹ năng & Môn phái**: `AddMagic(nSkillID, nLevel)`, `DelMagic(nSkillID)`, `SetFaction(nFactionID)`, `GetFaction()`.
   - **NPC & Thực thể**: `AddNpc(nTemplateID, nLevel, nSubWorldID, nX, nY)`, `SetNpcScript(nNpcIndex, strScriptPath)`.
   - **Mạng & Thông báo**: `Msg2Player(strMsg)`, `Msg2Team(strMsg)`, `Msg2SubWorld(strMsg)`.
3. **Include Pattern [VERIFIED]**:
   - Sử dụng cú pháp `Include("\\script\\path\\to\\file.lua")` để nạp các thư viện dùng chung.
   - Các file `*_head.lua` (như `business_link_head.lua`, `shinynight_head.lua`) đóng vai trò là header chứa hằng số, bảng cấu hình giải thưởng và hàm tiền xử lý.

---

## 5. Cấu trúc Bảng Dữ liệu Tĩnh (Settings TSV Engine)

Hầu hết logic tính toán chỉ số trong JX2 không bị hardcode trong binary C++ mà được cấu hình trong các file TSV (.txt):
- `settings/item/item_attribute.txt`: Bảng định nghĩa toàn bộ thuộc tính trang bị (công kích, nội lực, sinh lực, phòng ngự, tốc độ di chuyển, hiệu ứng bùa).
- `settings/npc/npcs.txt`: Bảng định nghĩa sinh lực, ngũ hành phòng ngự, ngũ hành tấn công, tốc độ di chuyển, model resource ID (`NpcResType`) cho từng NPC.
- `settings/item/goods.txt` & `buysell.txt`: Bảng danh mục hàng hóa của tất cả shop NPC trong game.
- `settings/player/uplevel.txt`: Bảng điểm kinh nghiệm cần thiết cho từng cấp độ từ level 1 đến 99, cấp độ Chuyển Sinh 1 đến Chuyển Sinh 7.
- **Quy tắc sửa đổi an toàn**: Mọi chỉnh sửa gameplay về trang bị, môn phái, exp, shop ưu tiên sửa đổi trên các file TSV và Lua script, không cần can thiệp binary.

---

## 6. Chiến lược Môi trường Phát triển trên macOS (Apple Silicon)

Do toàn bộ daemon máy chủ (`KG_BishopD`, `KG_GoddessD`, `SO2RelayD`, `SO2GameSvrD`) là mã nhị phân **ELF 32-bit x86 (i386)** của Linux và client là **Win32 Direct3D**:

| Môi trường | Nền tảng | Công nghệ | Mục đích |
| :--- | :--- | :--- | :--- |
| **Host (macOS M1 Pro)** | macOS ARM64 Native | Python 3, Node.js, Vite/React, FastAPI | Phát triển công cụ Quản trị, Script Studio, PAK/SPR Decoder, HD Upscaling Pipeline. |
| **Server Runtime Container** | Linux x86 Emulation | Docker Desktop x86 container (`i386/ubuntu` hoặc CentOS 6/7 i686) với Rosetta 2 | Khởi động và vận hành cụm server offline (MySQL, Goddess, Bishop, Relay, GameServer). |
| **Client Test Environment** | Windows Win32 | Máy ảo Windows x64 (Parallels/UTM) hoặc máy Windows vật lý riêng | Chạy client `so2game.exe` để kiểm thử round-trip in-game và xác nhận hiển thị hình ảnh SPR. |
