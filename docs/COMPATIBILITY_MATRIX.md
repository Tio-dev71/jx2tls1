# COMPATIBILITY MATRIX — JX2 EVOLUTION STUDIO
**Dự án**: JX2 Evolution Studio  
**Tài liệu**: Ma trận tương thích giữa 3 Repository đầu vào  
**Phiên bản**: 1.0 (Milestone M0)  

---

## 1. Bảng Ma trận So sánh Tính năng & Thành phần

| Thành phần / Tiêu chí | Repo A: `Jx2Server` | Repo B: `Jx2-CS7` | Repo C: `Jx2-2014-Mod-TQDC` | Đánh giá Tương thích & Quyết định Tích hợp | Phân loại |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Daemon: Goddess** (`KG_GoddessD`) | Có (`GameWay/Goddess`, 1.78 MB, ELF 32-bit) | Có (`Goddess`, 1.78 MB, ELF 32-bit) | Không có | **100% Trùng khớp**: Binary Goddess ở Repo A và B cùng hash/size. Sử dụng Repo A làm chuẩn. | [VERIFIED] |
| **Daemon: Bishop** (`KG_BishopD`) | Có (`GameWay/Bishop`, 3.34 MB, ELF 32-bit) | Không có | Không có | **Độc quyền Repo A**: Thành phần duy nhất có gateway routing binary đầy đủ. | [VERIFIED] |
| **Daemon: Relay** (`SO2RelayD`) | Có (`GameWay/Relay`, 3.47 MB, ELF 32-bit) | Không có | Không có | **Độc quyền Repo A**: Thành phần duy nhất có world master relay binary. | [VERIFIED] |
| **Daemon: GameServer** (`SO2GameSvrD`) | Bị thiếu (đã bị xóa khỏi Git LFS, size 282 MB) | Không có | Không có | **Lỗ hổng cốt lõi**: Cả 3 repo đều không có file binary `SO2GameSvrD` đang hoạt động. Cần khôi phục từ nguồn binary 32-bit tương thích. | [VERIFIED] |
| **CSDL: paysys** | Có (`Cs7/paysys.sql`, 4.7 KB) | Có (`paysys.sql`, 4.7 KB) | Schema nhúng trong PHP (`server.php`) | **Tương thích cao**: Bảng `account` ở A và B đồng nhất về cấu trúc cột (`username`, `password`, `active`, `locked`). | [VERIFIED] |
| **CSDL: jx2ib_database** | Có (`Cs7/jx2ib_database.sql`, 102 KB) | Có (`jx2ib_database.sql`, 102 KB) | Schema nhúng trong PHP | **Tương thích cao**: Bảng `role` với `FullInfo (BLOB)` đồng nhất. Cần kiểm tra version nhị phân của BLOB khi nạp bằng Goddess. | [VERIFIED] |
| **Script: Thương Hội** (`business_link_head.lua`) | Có bản gốc (`GameServer/script/task/tasklink/`) | Có bản mod Peter Meow Cute (`thuong hoi/`) | Có bản gốc 2014 (`server/gs/script/task/tasklink/`) | **Có thể kết hợp**: Bản mod của B cho phép tùy biến số lần làm nhiệm vụ (10.000 lần/ngày), có thể đưa vào thư viện adapter tùy chọn. | [VERIFIED] |
| **Script: Kinh Mạch** | Có (`Comment-jx2/Km6/meridian_*.lua`) | Có bản hoàn chỉnh (`KinhMach100/`) | Có bản 2014 | **Tích hợp có chọn lọc**: Repo B hoàn thiện hệ thống Kinh Mạch 100 tầng hơn, có thể chuyển thành mod module. | [VERIFIED] |
| **Script: Phụ bản & Event** | Có bản đầy đủ VNG (14,170 file) | Có bản mod (`tang kiem`, `thai hu`, `event`) | Có bản mod Tam Quan Đại Chiến (6,547 file) | **Xung đột phiên bản**: Không được ghi đè toàn bộ! Repo A là nền VNG chuẩn, Repo B là mod CS7, Repo C là mod TQDC 2014. Phải xây dựng hệ thống Patch độc lập. | [VERIFIED] |
| **Dữ liệu Item / TSV** | Có trong `GameServer/settings/` | Có bản mod (`settings_item/`, `item_attribute.txt`) | Có trong `client/settings/` & `server/gs/settings/` | **Rủi ro lệch ID**: Chỉnh sửa vật phẩm mới ở CS7 (đá quý, ngựa mới) nếu không có resource SPR ở client sẽ gây lỗi tàng hình hoặc crash client. | [VERIFIED] |
| **Tài nguyên Client & UI** | Không có client files | Không có client files | Có đầy đủ: `client/package.ini`, `client/ui/`, `client/settings/` | **Độc quyền Repo C**: Là nguồn tài nguyên duy nhất có cấu trúc thư mục client, danh mục UI và file cấu hình nạp gói client. | [VERIFIED] |
| **Gói dữ liệu PAK** | 3 file server (`settings_s.pak`, `maps_s.pak`, `serverlist.pak`) | Không có | 6 file client patch (`update_c_fixf3.pak`, `update_c4.pak`, v.v.) + 2 PAK 2023 | **Bổ trợ lẫn nhau**: Repo A cung cấp PAK cho server side; Repo C cung cấp PAK cho client side cùng file manifest `.pak.txt`. | [VERIFIED] |
| **Web Management** | Chưa có (chỉ có `setup_project_structure.sh` tạo khung trống) | Không có | Có sẵn web PHP đầy đủ (`server/html/`) | **Tái sử dụng ngay**: Web PHP từ Repo C có thể dùng để làm cổng đăng ký tài khoản nhanh cho server offline trong Milestone M1. | [VERIFIED] |

---

## 2. Phân tích Xung đột & Rủi ro khi Trộn Repository

### 2.1. Nguy cơ "Desync" giữa Client và Server (Data Drift)
- Trong JX2, các file bảng dữ liệu tĩnh trong thư mục `settings/` trên server (như `item_attribute.txt`, `skills.txt`, `npcs.txt`) **BẮT BUỘC PHẢI KHỚP** với các file trong gói PAK của client (`settings_c.pak` hoặc các gói update):
  - Nếu Server có item ID mới từ `Jx2-CS7/settings_item/other.txt` nhưng Client của `Jx2-2014-Mod-TQDC` không có thông tin sprite ID tương ứng trong `client/settings/item_attribute.txt`, client sẽ bị crash hoặc hiển thị item vô hình.
  - Nếu bản đồ (map ID) trên server khai báo trong `maps_s.pak` mà client không có file `.map` và `.pak` địa hình tương ứng, người chơi bước vào sẽ bị kẹt vĩnh viễn ở trạng thái "Đang tải bản đồ".
- **Kết luận kiến trúc**: Tuyệt đối không copy đè bừa bãi dữ liệu giữa 3 repository.

### 2.2. Xung đột Phiên bản Gameplay (CS7 vs 2014 TQDC)
- `Jx2-CS7` hướng tới lối chơi cày cuốc Chuyển Sinh cao cấp (CS7, Kinh Mạch 100 tầng, trang bị Hoàng Kim, Tướng Quân, Soái).
- `Jx2-2014-Mod-TQDC` hướng tới lối chơi cổ điển 2014 (Tam Quan Đại Chiến, giới hạn Chuyển Sinh thấp hơn, cân bằng môn phái theo chuẩn 2014).
- **Giải pháp**: Xây dựng server nền tảng theo chuẩn VNG nguyên bản (từ `Jx2Server`), sau đó đóng gói các tính năng của `CS7` và `TQDC` thành các **Gameplay Mod Packs** dạng cắm/rút (pluggable patches).

---

## 3. Thành phần Đề xuất Giữ lại & Tích hợp

```mermaid
flowchart LR
    subgraph RepoA ["Repo A: Jx2Server"]
        A1["Daemon Gateway (Bishop, Goddess, Relay)"]
        A2["Cấu hình Server (servercfg.ini, AutoRunServer)"]
        A3["Kịch bản gốc VNG (14,170 Lua scripts)"]
        A4["Server PAKs (maps_s.pak, settings_s.pak)"]
    end

    subgraph RepoB ["Repo B: Jx2-CS7"]
        B1["Mod Thương Hội (business_link_head.lua)"]
        B2["Hệ thống Kinh Mạch 100"]
        B3["Bảng tra cứu Lua API (LenhThongDung.txt)"]
        B4["Data Trang bị CS7 & Lệnh GM"]
    end

    subgraph RepoC ["Repo C: Jx2-2014-Mod-TQDC"]
        C1["Cấu trúc Client (package.ini, UI configs)"]
        C2["Client Patch PAKs & File Manifests (.pak.txt)"]
        C3["Web Portal PHP (Đăng ký, Nạp thẻ)"]
        C4["Mod Gameplay Tam Quan Đại Chiến"]
    end

    subgraph CoreTarget ["JX2 Evolution Studio Workspace"]
        T_Base["Base Server Engine (A1 + A2 + A3 + A4)"]
        T_Toolkit["Lua & Gameplay Toolkit (B3 + B1 + B2)"]
        T_Client["Client Asset Framework (C1 + C2)"]
        T_Web["Web Admin / Portal (C3 + New Manager)"]
    end

    RepoA --> T_Base
    RepoB --> T_Toolkit
    RepoC --> T_Client
    RepoC --> T_Web
```

### Chi tiết các phần tích hợp:
1. **Lõi Vận Hành (Base Server)**: Dùng toàn bộ cấu trúc thư mục, daemon gateway, script base của `Jx2Server`.
2. **Module Toolkit Gameplay**:
   - Trích xuất bảng tra cứu `LenhThongDung.txt` thành thư viện định nghĩa kiểu và tài liệu Lua API Studio.
   - Trích xuất `business_link_head.lua` làm module nghiên cứu đầu tiên cho "Thương Hội Assistant".
3. **Module Tài nguyên Client**:
   - Dùng `client/package.ini` và các gói `update_c*.pak` từ `Jx2-2014-Mod-TQDC` để phân tích cấu trúc nạp dữ liệu của client.
   - Dùng các file manifest `.pak.txt` làm tập dữ liệu mẫu để kiểm chứng bộ unpacker/packer PAK.
4. **Cổng Web Tạm thời**: Tái sử dụng `server/html` của `Jx2-2014-Mod-TQDC` cho việc đăng ký tài khoản nhanh khi dựng container thử nghiệm M1.
