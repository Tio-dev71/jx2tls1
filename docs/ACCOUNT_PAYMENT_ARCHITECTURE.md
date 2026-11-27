# ACCOUNT & PAYMENT ARCHITECTURE — WEB PORTAL & BILLING
**Dự án**: JX2 Evolution Studio  
**Mục tiêu**: Kiến trúc Cổng Thông tin Tài khoản (Web Portal) & Hệ thống Giao dịch Nạp thẻ An toàn  
**Phiên bản**: 1.0 (Phase 4 & Phase 7 Target)  

---

## 1. Nguyên tắc Bất biến về Tài khoản & Thanh toán

1. **Phân lập Tuyệt đối (Strict Decoupling)**:
   - Web Portal và Hệ thống Thanh toán **KHÔNG BAO GIỜ** được phép ghi trực tiếp dữ liệu vào bảng `role` (FullInfo BLOB) của game.
   - Mọi hoạt động nạp thẻ chỉ được ghi nhận vào bảng số dư tài khoản (`paysys.account` hoặc bảng `web_wallet`) và chuyển đổi thành vật phẩm/tiền tệ ingame thông qua API Goddess hoặc hàm trao quà của GameServer.
2. **Xác minh Phía Máy chủ (Zero Client Trust)**:
   - Trạng thái thanh toán chỉ được coi là thành công khi nhận được webhook hợp lệ có chữ ký điện tử (HMAC-SHA256) từ Cổng thanh toán và backend kiểm tra đối soát trực tiếp qua REST API của nhà cung cấp.
3. **Chống Trùng lặp Giao dịch (Strict Idempotency)**:
   - Mỗi lệnh nạp tiền có một mã giao dịch duy nhất `order_id` (UUIDv4).
   - Webhook lặp lại sẽ chỉ trả về HTTP 200 mà không bao giờ cộng tiền lần hai.

---

## 2. Kiến trúc Web Portal (Next.js & TypeScript)

```mermaid
flowchart TD
    subgraph Frontend ["Web Portal Frontend (Next.js 14+ / React)"]
        UI_Home["Trang chủ / Tin tức / Hướng dẫn tải game"]
        UI_Auth["Đăng ký / Đăng nhập / Đổi mật khẩu"]
        UI_Billing["Cổng Nạp thẻ / Lịch sử giao dịch"]
        UI_Admin["Trang Quản trị Admin (RBAC)"]
    end

    subgraph Backend ["Web Backend (Next.js Server Actions / API Route)"]
        AuthService["Auth Service (Xác thực người dùng & MFA)"]
        OrderService["Order Service (Tạo lệnh & Kiểm soát Idempotency)"]
        LedgerService["Payment Ledger (Sổ cái giao dịch bất biến)"]
    end

    subgraph StorageGateways ["Hạ tầng Lưu trữ & Đối tác"]
        WebDB[("PostgreSQL / Web DB\nLưu User, Order, Transaction Audit Log")]
        GameAuthDB[("MySQL: paysys.account\nĐồng bộ tài khoản game")]
        PaymentGateway["Cổng Thanh toán Đối tác (VNPay / MoMo / ZaloPay API Sandbox)"]
    end

    UI_Auth --> AuthService
    UI_Billing --> OrderService
    AuthService --> GameAuthDB
    AuthService --> WebDB
    OrderService --> PaymentGateway
    PaymentGateway -->|Webhook ký số| LedgerService
    LedgerService --> WebDB
    LedgerService -->|Cộng số dư an toàn| GameAuthDB
```

---

## 3. Quy trình Xử lý Giao dịch Thanh toán Chuẩn (Transaction Ledger Flow)

```mermaid
sequenceDiagram
    autonumber
    participant User as Người chơi
    participant Web as Web Portal
    participant PG as Cổng Thanh toán
    participant DB as Web DB & Paysys

    User->>Web: Chọn gói nạp (VD: 100,000 VND)
    Web->>Web: Tạo Transaction (Status: PENDING, OrderId: ORD_12345)
    Web->>PG: Khởi tạo đơn hàng thanh toán
    PG-->>Web: Trả về URL thanh toán / Mã QR
    Web-->>User: Hiển thị giao diện thanh toán QR

    User->>PG: Thanh toán qua app ngân hàng / ví điện tử
    PG->>Web: Gửi Webhook kết quả (Kèm Chữ ký HMAC)
    
    Note over Web: Xác thực chữ ký HMAC từ Payment Gateway
    Note over Web: Kiểm tra OrderId trong Ledger (Đảm bảo PENDING)
    
    alt Chữ ký hợp lệ & Chưa xử lý
        Web->>DB: Cập nhật Transaction: SUCCESS
        Web->>DB: Cộng Tiền tệ / Xu vào tài khoản trong paysys
        Web-->>PG: Trả về HTTP 200 OK
        Web-->>User: Thông báo nạp tiền thành công!
    else Webhook lặp lại (Đã SUCCESS)
        Web-->>PG: Trả về HTTP 200 OK (Không cộng tiền thêm)
    else Chữ ký sai hoặc số tiền không khớp
        Web->>DB: Cập nhật Transaction: FAILED
        Web-->>PG: Trả về HTTP 400 Bad Request
    end
```

---

## 4. Điều kiện Tiên quyết: Chỉ Thử nghiệm Sandbox
- **Tuyệt đối không kích hoạt cổng thanh toán thật (Live Merchant Gateway)** trong giai đoạn hiện tại.
- Toàn bộ tính năng nạp tiền chỉ được xây dựng và kiểm thử trong môi trường **Sandbox / Giả lập (Mock Payment Adapter)** cho đến khi đáp ứng toàn bộ các cổng pháp lý được nêu trong tài liệu `LEGAL_RELEASE_GATES.md`.
