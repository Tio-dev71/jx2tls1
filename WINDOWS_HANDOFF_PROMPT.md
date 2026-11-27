# JX2 Evolution Studio — Windows Setup & Handoff Prompt

Tài liệu này dùng để mang toàn bộ dự án sang máy **Windows** (máy mới chưa có Docker, chưa có môi trường/thư viện) để hoàn thiện **2 việc cuối cùng** và kết nối **Client JX2 thật** vào game.

---

## Phần 1: Chuẩn bị môi trường trên máy Windows (làm trước khi chạy)

1. **Cài đặt Git for Windows**: https://git-scm.com/download/win
2. **Cài đặt WSL2 + Docker Desktop for Windows**:
   - Mở PowerShell (Administrator) chạy:
     ```powershell
     wsl --install
     ```
     (Restart máy nếu được yêu cầu).
   - Cài **Docker Desktop for Windows**: https://www.docker.com/products/docker-desktop/ (bật WSL2 backend trong Settings).
3. **Clone repo chính và 3 repo baseline (vì `repos/` bị ignore trên GitHub)**:
   ```powershell
   git clone https://github.com/Tio-dev71/jx2tls1.git
   cd jx2tls1

   mkdir repos
   git clone https://github.com/kannt0703/Jx2Server.git repos/Jx2Server
   git clone https://github.com/linhdev99/Jx2-CS7.git repos/Jx2-CS7
   git clone https://github.com/congdantoancau14/Jx2-2014-Mod-TQDC.git repos/Jx2-2014-Mod-TQDC
   ```
   *(Lưu ý: Trên Windows không cần tạo symlink `references -> repos` nếu không bật Developer Mode, nhưng các script Docker trong `server-env/docker-compose.yml` mount trực tiếp `../repos/Jx2Server/...` nên chỉ cần thư mục `repos/` đầy đủ là chạy).*

---

## Phần 2: Prompt bàn giao cho AI Agent trên máy Windows

Copy toàn bộ đoạn prompt dưới đây gửi cho AI Agent khi mở workspace `jx2tls1` trên máy Windows:

```markdown
# TIẾP TỤC TRIỂN KHAI JX2 EVOLUTION STUDIO TRÊN WINDOWS

Hãy đọc `AGENTS.md` trước và tuân thủ tuyệt đối:
- KHÔNG phát triển tool độc lập. Mục tiêu duy nhất: server chạy ổn định, client Windows kết nối vào game thành công.
- KHÔNG sửa trực tiếp bất kỳ file nào trong `repos/`. Mọi chỉnh sửa chỉ nằm trong `server-env/` hoặc `patches/`.
- Chỉ chạy offline/loopback (`127.0.0.1` trên máy host), tuyệt đối không mở port ra Internet.
- Không chạy SQL UPDATE tùy tiện lên cột BLOB `FullInfo` của bảng `role`.

## Hiện trạng đã hoàn thành (từ phiên làm việc trên macOS)
Các binary đã được vá sẵn trong `server-env/bin/`:
- `KG_GoddessD` + `libKG_Angel.so` (bypass decrypt password DB, nghe cổng `5001`, `6001`)
- `KG_BishopD` (đã patch check Paysys & `settimeofday`, nghe `5622` client, `5632` Relay, `5633` GameServer)
- `SO2RelayD` (32-bit i386; đã patch logging stdout, bypass `verify_up2date`, bypass `_RecvSecurityKey`)
- `SO2GameSvrD` (64-bit; đã xác minh nạp thành công 130/400 map từ `maps_s.pak` sau khi giải nén NRV2B_8 và chạy vòng lặp `[Jxonline2] FPS` kết nối đủ Goddess + Relay + Bishop)
- `server-env/scripts/paysys_server.py` (đã xử lý ping `0x82` của Bishop)

## 3 việc cần bạn làm ngay trên máy Windows

### Việc 1: Dựng container Docker trên Windows & Mở cổng `5622` cho Client
1. Kiểm tra Docker Desktop / WSL2 trên Windows (`docker --version`, `docker compose version`). Nếu chưa chạy được, hướng dẫn người dùng bật Docker Desktop.
2. Trong `server-env/docker-compose.yml`:
   - Thêm port forward `"127.0.0.1:5622:5622"` (cổng đăng nhập Client của `KG_BishopD`).
   - Đảm bảo các cổng đã forward ra `127.0.0.1` trên host gồm: `3306`, `8000`, `5001`, `5622`, `5632`, `5003`, `6660`, `6661`.
3. Kiểm tra `server-env/config/bishop.ini` và `server-env/config/servercfg.ini`:
   - Bên trong Docker container, port-forward từ Windows host đi qua Docker bridge chứ không đi qua `127.0.0.1` nội bộ container. Vì vậy phần lắng nghe Client của Bishop (`5622`) và GameServer (`6660`/`6661`) cần bind `0.0.0.0` (hoặc IP container), nhưng trong `docker-compose.yml` vẫn khóa chặt `127.0.0.1:<port>:<port>` để chỉ máy Windows local kết nối được.
   - Các kết nối nội bộ giữa daemons (`Database`, `Gateway`, `Transfer`, `Chat`, `Tong`) giữ nguyên `127.0.0.1`.

### Việc 2: Cập nhật `server-env/scripts/start-server.sh` để mọi bản vá tự động bền vững khi restart
Script `server-env/scripts/start-server.sh` hiện tại còn cũ (chưa chạy `paysys_server.py` và ghi đè symlink `GameServer`). Hãy cập nhật `start-server.sh` để mỗi lần `docker compose up -d` tự động thực hiện đúng trình tự đã kiểm chứng:
1. Khởi động MariaDB, cấu hình `character_set_server = utf8mb3` (`utf8`), grant quyền `root` (`123456`) và nạp `init.sql` (nếu chưa có DB).
2. Chạy `python3 /server/scripts/paysys_server.py` ở chế độ nền (cổng `8000`).
3. Tạo script stub `verify_up2date` (`#!/bin/sh\nexit 0`, `chmod +x`) trong cả 4 thư mục runtime: `Goddess`, `Bishop`, `Relay`, `GameServer`.
4. Khởi động `KG_GoddessD` với `LD_LIBRARY_PATH=/server/runtime/Goddess:/server/bin:$LD_LIBRARY_PATH` (đảm bảo `KG_Goddess.ini` có `Password=123456`, `EnableEncrypt=0`). Chờ cổng `5001`.
5. Khởi động `KG_BishopD`. Chờ cổng `5632`, `5633`, `5622`.
6. Khởi động `SO2RelayD` (copy `RelaySetting`, `RelayRunData` vào runtime và symlink `/RelaySetting`, `/RelayRunData`). Chờ cổng `5003`, `5004`, `5005`.
7. Chuẩn bị runtime cho `SO2GameSvrD`:
   - KHÔNG dùng symlink đè lên `settings`, `script`, `maps` trực tiếp vào `/server/gs` (vì `/server/gs` là read-only). Copy ra thư mục thật trong `/server/runtime/GameServer/`:
   - Tạo `settings/gs_version.ini` với section `[version]` và key `GameSvrVerion=174` (lưu ý đúng chính tả typo `GameSvrVerion` của Kingsoft). Tạo thêm `settings/script_init.txt` (`Enable\tScript\tFuncName`), `settings/skill/skill_theive_white_list.txt` (`SkillID`).
   - Giải nén `/server/gs/script.tar.gz` vào `script/` (xử lý tránh lồng thư mục `script/script/`) và phủ thêm `/server/gs/script/*`.
   - Copy `custom_award_group.txt`, `custom_award_list.txt`, `custom_consume_list.txt` từ `Jx2-2014-Mod-TQDC` (lưu ý sửa 2 byte đầu dòng 1 của `custom_award_group.txt` từ `u ` thành `desc\t` để không bị segfault), tạo file chỉ có dòng header cho `settings/item/custom_award/custom_award_list_activity.txt` và `script/ks2vng/item/custom_award/custom_award_list_activity_vng.txt`.
   - Tạo `script/ksgvn/event/tubaotrai/award.txt` (dòng header) và `tubaotrai_callback.lua` (hàm `tubaotrai_StartLottery()` rỗng) để tránh crash ở bước `[Init]`.
   - Giải nén toàn bộ file map từ `/server/gs/data/maps_s.pak` (nén NRV2B_8, dùng `maps_s.pak.txt` làm danh mục) vào `/server/runtime/GameServer/maps/` (vì binary `SO2GameSvrD` 2021 kiểm tra magic `0x4b50414b` `KAPK`, từ chối file `PACK` cũ nên phải bung ra đĩa). Dùng `worldset_1.ini.basic.ini` từ `Jx2-2014-Mod-TQDC` làm `maps/worldset_1.ini`.
   - Khởi động `./SO2GameSvrD 6660` và xác nhận log `[Jxonline2] FPS` + mở cổng `6661`.

### Việc 3: Chạy Client JX2 trên Windows & Test vào game
1. Kiểm tra client tại `repos/Jx2-2014-Mod-TQDC/client` (hoặc copy ra ngoài không sửa `repos/`).
2. Cấu hình `settings/server_list.ini` của client trỏ về `127.0.0.1` cổng `5622`.
3. Đăng nhập bằng tài khoản có sẵn trong `paysys.account` (ví dụ `luffy0x` / `a` / `b` / `c` hoặc tạo tài khoản test mới), tạo nhân vật, vào map, di chuyển, đánh quái/nói chuyện NPC, thoát ra đăng nhập lại kiểm tra lưu nhân vật.
```
