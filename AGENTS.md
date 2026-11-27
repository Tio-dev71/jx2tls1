<!-- BEGIN:nextjs-agent-rules -->
# This is NOT the Next.js you know

This version has breaking changes — APIs, conventions, and file structure may all differ from your training data. Read the relevant guide in `node_modules/next/dist/docs/` before writing any code. Heed deprecation notices.
<!-- END:nextjs-agent-rules -->

# JX2 EVOLUTION STUDIO — AGENT OPERATING INSTRUCTIONS (CẬP NHẬT TRỌNG TÂM)

## 1. ĐỊNH HƯỚNG QUAN TRỌNG: SERVER & GAMEPLAY FIRST
> **DỪNG PHÁT TRIỂN CÁC TOOL ĐỘC LẬP Ở THỜI ĐIỂM HIỆN TẠI.**
> Tuyệt đối KHÔNG dành thời gian xây dựng:
> - Thương Hội Assistant độc lập
> - Lua Editor độc lập
> - Standalone PAK/SPR Editor
> - Auto Gameplay
> - Dashboard quản trị chung chung chưa gắn liền với việc vận hành server.

**MỤC TIÊU DUY NHẤT LÀ: ĐƯA MÁY CHỦ JX2 HOẠT ĐỘNG THỰC TẾ, CLIENT KẾT NỐI THẬT, NHÂN VẬT ĐĂNG NHẬP VÀO GAME THÀNH CÔNG, CẢI TIẾN GAMEPLAY THEO EXCEL VÀ CHUẨN BỊ ĐỒ HỌA HD.**

---

## 2. Workspace & Cấu trúc Thư mục Chuẩn
Workspace được tổ chức thành các vùng nghiêm ngặt:

```
jx2tls1/
├── repos/                  # [READ-ONLY BASELINES] Không chỉnh sửa trực tiếp!
│   ├── Jx2Server/          # Server core, gateway daemons (Bishop, Goddess, Relay), VNG scripts
│   ├── Jx2-CS7/            # Chuyển Sinh 7 gameplay reference, Thương Hội mod, Lua API docs
│   └── Jx2-2014-Mod-TQDC/  # Client assets, PAK manifests (.pak.txt), PHP web portal
├── references/             # [Symlink trỏ sang repos/ để tương thích đường dẫn prompt]
├── specs/                  # [Đặc tả Gameplay] Chứa lotrinhsv12.xlsx, JX2_Server_Online_Roadmap.xlsx
├── server-env/             # Môi trường chạy máy chủ cô lập (Docker linux/386, DB init, scripts)
├── docs/                   # 10 tài liệu kỹ thuật bắt buộc của dự án
└── patches/                # Bản vá kịch bản và cấu hình có thể rollback
```

---

## 3. Quy tắc Kỹ thuật & An toàn Bắt buộc

1. **Bảo toàn Baseline (Read-Only)**:
   - Các file trong `repos/` không bao giờ được chỉnh sửa hay xóa bỏ trực tiếp.
   - Mọi cấu hình triển khai phải nằm trong `server-env/` hoặc tạo patch trong `patches/`.

2. **Ranh giới Thực thi Nhị phân (Binary Boundaries)**:
   - Toàn bộ daemon máy chủ (`KG_BishopD`, `KG_GoddessD`, `SO2RelayD`, `SO2GameSvrD`) là **Linux ELF 32-bit (i386)**.
   - **KHÔNG CHẠY TRỰC TIẾP TRÊN MACOS HOST**.
   - Chỉ chạy bên trong container Docker x86 (`--platform linux/386`) với Rosetta 2 emulation hoặc máy ảo Linux x86.

3. **Cô lập Mạng Tuyệt đối (Network Isolation)**:
   - Server phải chạy ở chế độ **offline / loopback** (`127.0.0.1` hoặc mạng nội bộ Docker).
   - Tuyệt đối không mở cổng Internet, không cấu hình IP public, không gọi tên miền Dynamic DNS bên ngoài.

4. **Tương thích File APFS**:
   - macOS APFS từ chối tên file non-UTF-8. Luôn dùng `git update-index --skip-worktree` nếu gặp lỗi byte sequence.

5. **Toàn vẹn Dữ liệu Nhân vật (`FullInfo` BLOB)**:
   - Cột `FullInfo` trong `jx2ib_database.role` là binary BLOB nhị phân độc quyền của Kingsoft engine.
   - Tuyệt đối không thực hiện câu lệnh SQL UPDATE tùy tiện lên `FullInfo`. Mọi thay đổi nhân vật phải qua lệnh GM hoặc Lua API in-game.

---

## 4. Hiện trạng Kỹ thuật & Blocker Thực tế

- **Hệ điều hành Host**: macOS Apple Silicon (M1 Pro ARM64).
- **Hạ tầng Docker**: Docker Desktop 29.4.0 với Rosetta 2 translation đã kiểm chứng chạy tốt Linux `i686` 32-bit.
- **Dependencies**: 100% thư viện runtime của `KG_BishopD`, `KG_GoddessD`, `SO2RelayD` đã được giải quyết bằng Debian 10 32-bit.
- **Critical Blocker**: File binary `SO2GameSvrD` đã bị xóa khỏi Git LFS trong `Jx2Server`. Cần bổ sung file binary Linux 32-bit tương thích vào `repos/Jx2Server/GameServer/SO2GameSvrD` để GameServer có thể nạp map và in log FPS.
