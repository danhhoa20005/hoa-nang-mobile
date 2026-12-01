# USER FLOWS — Hành Trình Người Dùng Theo Vai Trò (Manifesto §9, §10 & §19.1)

- **Figma Reference:** `https://www.figma.com/design/cj1rfyFMwpJ1auxl0vSZbf` (Visual kit `12:999`) — **`BLOCKED_EXTERNAL`**: chưa cấu hình Figma MCP connector trong phiên này; toàn bộ mapping màn hình và token được duy trì trực tiếp trong `design-system/tokens.json` và `docs/ui-ux/SCREEN_MATRIX.md`.

---

## 1. Luồng Phụ Huynh (Parent)

1. **Đăng nhập → Xác thực phiên (`A01 → A02 → P01`):**
   - `LoginPage` (`POST /auth/login`) → lưu JWT vào `TokenStorage` (Keychain/Keystore) → `SessionScope` tải danh sách con được liên kết → mở `ParentHomePage`.
   - Khi phiên hết hạn (`401` hoặc `403 TENANT_AUTH_REVOKED`): `ApiClient.cancelAll()` tăng `sessionGeneration`, hủy mọi request đang chạy, xóa sạch state phiên cũ và đưa về `/login` (HN-008).
2. **Xem tình trạng bé & Chuyển con (`P01 → P02`):**
   - Thẻ `ParentTodayRibbonSection` hiển thị giờ đến trường + 3 chỉ số chăm sóc (`care_meal`, `care_sleep`, `care_activity`). Khi chưa có dữ liệu điểm danh (`attData == null`), hiển thị đồng hồ trung tính + "Chưa có" (tuyệt đối không hiện dấu kiểm xanh lá — UX-05/06).
   - Khi chuyển bé qua `ChildSwitcher`, mọi BLoC phụ thuộc scope phát event mới với `restartable()` + `Cancellation` để hủy response của bé trước (UI-T09).
3. **Sổ chăm sóc, Điểm danh, Xin nghỉ & Đón trẻ (`P01 → P04..P12`):**
   - `ParentCareBookPage` tách rõ trạng thái chưa có bản ghi (`illustrationEmptyCare`) vs lỗi tải (`illustrationError`/`illustrationOffline`).
   - `LeaveRequestFormPage` bảo vệ bản nháp bằng `FormGuardScope` khi bấm Back và chống gửi đúp bằng `droppable()`.
   - `ParentPickupPage` / `CreatePickupPage` chỉ cho chọn người đón đã được nhà trường ủy quyền; chỉ hiển thị "Đã bàn giao" sau khi server xác nhận.
4. **Học phí & Biên lai (`P01 → P13 → P14 → P15`):**
   - Chỉ đọc theo hợp đồng backend `Khoa`; không có nút thanh toán hoặc QR giả; mọi trường số tiền đi qua `requireMoney()` / `optionalMoney()` (HN-014) để báo lỗi dữ liệu thay vì biến thành `0 ₫`.

## 2. Luồng Giáo Viên (Teacher)

1. **Trang chủ & Đổi lớp (`A02 → T01 → T02`):**
   - Sunny Garden Sage (`#32654A` / `#B2DCAC`) phân biệt rõ vai trò Giáo viên với Phụ huynh.
   - Đổi lớp qua `ClassSwitcher` hủy toàn bộ request của lớp trước và tải lại roster đúng phạm vi (UI-T10).
2. **Điểm danh lớp an toàn (`T01 → T06 → T07`):**
   - Học sinh chưa có bản ghi mang `draftStatus == null` (HN-003 — không mặc định có mặt).
   - Lưu hàng loạt dùng `POST /attendance/bulk` + cập nhật tuần tự `PUT /attendance/:id`; nếu có bản ghi lỗi/timeout, giữ nguyên draft đúng học sinh lỗi, đánh dấu `RowSaveStatus.unknown` và đối soát lại từ server (UI-T11, UI-T12).
3. **Xác minh bàn giao trẻ (`T01 → T12 → T13 → T14`):**
   - `HandoverVerificationSheet` yêu cầu giáo viên tự tích độc lập `_identityVerified` và `_photoCompared` (khi có ảnh), hỗ trợ `TeacherPickupOtpSheet`, chặn hoàn tác nếu thiếu lý do, không optimistic update (HN-002, UI-T13..T15).
4. **Sổ chăm sóc, Dị ứng, Thông báo lớp & Nhân sự (`T08..T18`):**
   - Cảnh báo dị ứng tách biệt lỗi mạng với "không có dị ứng" (UI-T16).
   - Phiếu lương và hồ sơ cá nhân che thông tin nhạy cảm mặc định (`***`) bằng `PrivacyMask` (UI-T24).

## 3. Luồng Bảo Vệ (Guard — `G01–G08`)

- **Trạng thái:** **`BLOCKED_EXTERNAL`**. Backend nhánh `Khoa` hiện chỉ cấp luồng và hợp đồng API cho `parent` và `teacher`. Tài khoản ngoài phạm vi vai trò bị chặn an toàn ở `UnsupportedRolePage` để tuyệt đối không tạo quyền bàn giao giả tại cổng trường.
