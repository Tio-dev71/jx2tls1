# LEGAL & REGULATORY RELEASE GATES — ONLINE PUBLISHING
**Dự án**: JX2 Evolution Studio  
**Mục tiêu**: Bộ Quy chuẩn & Điều kiện Pháp lý Bắt buộc Trước khi Phát hành Game Online  
**Căn cứ**: Sheet `GoLive_Gates` từ `specs/JX2_Server_Online_Roadmap.xlsx` & Quy định Pháp luật Việt Nam  
**Phiên bản**: 1.0  

---

## 1. Nguyên tắc Pháp lý Tối thượng

Dự án JX2 Evolution Studio tuân thủ nguyên tắc:
> **Chỉ phát hành trực tuyến (Public Release) và kích hoạt tính năng thanh toán thương mại khi và chỉ khi toàn bộ các điều kiện pháp lý, giấy phép cung cấp dịch vụ trò chơi điện tử G1 và bản quyền sở hữu trí tuệ đã được chủ thể có thẩm quyền xác minh và phê duyệt đầy đủ.**

Trong giai đoạn nghiên cứu kỹ thuật, dự án vận hành **hoàn toàn phi thương mại, khép kín trong môi trường máy chủ thử nghiệm nội bộ**.

---

## 2. Bảng Danh mục Cổng Kiểm soát Pháp lý (Go-Live Gates Checklist)

| Cổng kiểm soát | Nội dung kiểm tra | Tiêu chuẩn Nghiệm thu | Mức độ | Trạng thái hiện tại |
| :--- | :--- | :--- | :--- | :--- |
| **GATE-01: Quyền Sở hữu Trí tuệ (IP Rights)** | Quyền sử dụng nội dung, hình ảnh, âm thanh, mã nguồn và nhãn hiệu JX2 / Võ Lâm Truyền Kỳ II tại Việt Nam. | Có thỏa thuận cấp phép hợp pháp hoặc văn bản chuyển giao quyền khai thác từ chủ sở hữu bản quyền gốc (Kingsoft / VNG). | **Bắt buộc (Blocker)** | 🔴 **Chưa xác minh (Chỉ nghiên cứu offline)** |
| **GATE-02: Giấy phép Phát hành Trò chơi G1** | Giấy phép cung cấp dịch vụ trò chơi điện tử G1 trên mạng và Quyết định phê duyệt nội dung kịch bản trò chơi G1. | Được Cục Phát thanh, Truyền hình và Thông tin điện tử (Bộ TT&TT) cấp phép chính thức cho pháp nhân doanh nghiệp tại VN. | **Bắt buộc (Blocker)** | 🔴 **Chưa đáp ứng** |
| **GATE-03: Xác thực Người chơi theo Luật** | Cơ chế xác thực thông tin tài khoản người chơi (Số điện thoại, CCCD, tuổi người chơi). | Tuân thủ Nghị định 147/2024/NĐ-CP và Luật An ninh mạng: Xác thực người chơi qua số điện thoại chính chủ hoặc định danh điện tử, quản lý thời gian chơi dưới 18 tuổi. | **Bắt buộc** | 🟡 **Đang thiết kế kiến trúc Portal** |
| **GATE-04: Lưu trữ Dữ liệu tại Việt Nam** | Máy chủ cơ sở dữ liệu và hệ thống lưu trữ nhật ký truy cập đặt tại Việt Nam. | Tuân thủ Luật An ninh mạng về lưu trữ dữ liệu người dùng Việt Nam trong lãnh thổ nước CHXHCN Việt Nam. | **Bắt buộc** | 🟡 **Máy chủ hiện tại chạy cục bộ** |
| **GATE-05: Cổng Thanh toán & Hóa đơn** | Tích hợp cổng thanh toán trực tuyến có giấy phép trung gian thanh toán của Ngân hàng Nhà nước. | Hợp đồng thương nhân (Merchant Agreement) với đơn vị trung gian thanh toán hợp pháp; xuất hóa đơn điện tử cho các giao dịch nạp tiền. | **Bắt buộc** | 🔴 **Chỉ thử nghiệm Sandbox nội bộ** |
| **GATE-06: Bảo vệ Quyền riêng tư & Dữ liệu cá nhân** | Xây dựng Điều khoản dịch vụ (ToS) và Chính sách quyền riêng tư (Privacy Policy). | Tuân thủ Nghị định 13/2023/NĐ-CP về bảo vệ dữ liệu cá nhân; có cơ chế cho phép người dùng xóa tài khoản và khiếu nại. | **Bắt buộc** | 🟡 **Đang soạn thảo khung văn bản** |

---

## 3. Quy chế Phát triển theo Từng Giai đoạn

- **Giai đoạn M0 - M3 (Nghiên cứu & Khởi động Offline)**:
  - Cho phép nghiên cứu mã nguồn, phân tích nhị phân, kiểm thử khép kín không kết nối mạng ngoài.
  - Tuyệt đối không bán tài khoản, không thu tiền dưới bất kỳ hình thức nào.
- **Giai đoạn M4 - M7 (Thử nghiệm Nâng cấp Đồ họa & Multiplayer Nội bộ)**:
  - Chỉ mời tối đa 5-10 người thử nghiệm nội bộ (Alpha Testers) có ký cam kết bảo mật phi thương mại.
- **Giai đoạn M8 - M9 (Closed Beta & Public Release)**:
  - Chỉ được kích hoạt khi Cổng GATE-01 và GATE-02 đã được giải quyết hợp pháp.
