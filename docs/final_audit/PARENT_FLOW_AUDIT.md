# Báo Cáo Kiểm Toán Nghiệp Vụ Phụ Huynh (PARENT_FLOW_AUDIT)

- **Ngày cập nhật:** 30/11/2026
- **Nhánh:** `feature/khoa-mobile-complete` (đồng bộ backend `Khoa` `74ca36e`)
- **Chủ đề UI:** Emerald (`parentSeed = #2E7D6F`)
- **Shell chính:** `ParentShell` (`lib/app/shells/parent_shell.dart`) — 5 tab (`Trang chủ`, `Sổ bé`, `Đón trẻ`, `Tin nhắn`, `Tài khoản`) có lọc theo `TenantModules`

---

## 1. Bảng Đối Chiếu Toàn Bộ 24 Luồng Nghiệp Vụ Phụ Huynh

| # | Luồng nghiệp vụ | Màn hình / Route | BLoC | API Backend (`Khoa`) | Trạng thái & Bằng chứng kiểm thử |
|---|---|---|---|---|---|
| 1 | Đăng nhập phụ huynh (schoolCode optional, khóa 429, maintenance 503) | `LoginPage` (`/login`) | `AuthBloc` | `POST /auth/login` | **ĐẠT** — `auth_bloc_test.dart`, `phase2_live_api_security_test.dart` (`PAR-01`), ảnh `ios_khoa_01_login_light.png` |
| 2 | Tự động khôi phục phiên & xử lý `mustChangePassword` | `SplashPage`, `ChangePasswordPage` (`/account/change-password`) | `AuthBloc`, `ChangePasswordBloc` | `GET /auth/me`, `POST /auth/me/password` | **ĐẠT** — `auth_bloc_test.dart`, `change_password_test.dart`, `SEC-01` |
| 3 | Chọn và chuyển đổi giữa nhiều con (global reactive selector) | `ChildSwitcher`, `ParentHomePage`, các tab con | `ChildSelectorBloc` (`singleton`) | `GET /students` | **ĐẠT** — `child_selector_bloc_test.dart`, `PAR-02` (chuyển Bé Gia Hân ↔ Bé Minh Khôi cập nhật tức thì toàn shell) |
| 4 | Trang chủ Phụ huynh (tóm tắt điểm danh, sổ chăm sóc, thực đơn, học phí, thông báo) | `ParentHomePage` (`/parent`) | `ParentHomeBloc` | `GET /students`, `/notifications`, `/attendance/student/:id`, `/class-communication/care-reports`, `/nutrition/menus`, `/finance/tuition/student/:id`, `/class-communication/announcements` | **ĐẠT** — `parent_home_bloc_test.dart`, `ios_perf_data.json` (1 request/endpoint, 0 trùng lặp), `ios_khoa_02_parent_home_light.png`, `ios_khoa_06_parent_home_dark.png` |
| 5 | Điểm danh theo ngày / tuần / tháng của con | `ParentAttendancePage` (`/parent/attendance`) | `ParentAttendanceBloc` | `GET /attendance/student/:id` | **ĐẠT** — `attendance_test.dart`, `PAR-03` |
| 6 | Gửi & xem lịch sử đơn xin nghỉ học cho con | `LeaveRequestListPage`, `LeaveRequestFormPage` (`/parent/leave-requests`) | `LeaveRequestListBloc`, `LeaveRequestFormBloc` | `GET /attendance/leave-requests`, `POST /attendance/leave-requests` | **ĐẠT** — `leave_requests_test.dart`, `PAR-03` |
| 7 | Xem Sổ chăm sóc hằng ngày + lưu ý riêng của bé (`privateNote`) | `ParentCareBookPage` (`/parent/care`) | `ParentCareBloc` | `GET /class-communication/care-reports?studentId=` | **ĐẠT** — `daily_care_test.dart`, `TCH-03` + `SEC-02` (cô lập `privateNote`, chỉ thấy ghi chú riêng của đúng con mình), `ios_khoa_03_parent_care_light.png` |
| 8 | Xem Thực đơn tuần & cảnh báo dị ứng cá nhân hóa | `WeeklyMenuPage` (`/parent/menu`) | `WeeklyMenuBloc` | `GET /nutrition/menus`, `GET /nutrition/students/:id/allergies` | **ĐẠT** — `nutrition_test.dart`, `PAR-03` |
| 9 | Xem danh sách người được phép đón & lịch đón sắp tới | `ParentPickupPage` (`/parent/pickups`) | `ParentPickupBloc` | `GET /students/:id`, `GET /pickups?studentId=` | **ĐẠT** — `pickups_test.dart`, `ios_khoa_04_parent_pickup_light.png` |
| 10 | Đăng ký người đón hộ (cơ chế chặn trùng nút `droppable`) | `CreatePickupPage` (`/parent/pickups/new`) | `CreatePickupBloc` | `POST /pickups` | **ĐẠT** — `pickups_test.dart`, `PAR-04`, `FormGuardScope` cảnh báo khi rời form đang nhập |
| 11 | Hủy lịch đón chưa bàn giao | `ParentPickupPage` | `ParentPickupBloc` | `PATCH /pickups/:id/cancel` | **ĐẠT** — `pickups_test.dart`, `PAR-04` |
| 12 | Nhận thông báo OTP 6 số khi giáo viên kích hoạt xác nhận đón hộ tại cổng | `NotificationsPage` (`/notifications`) | `NotificationsBloc` | `GET /notifications` (nhận bản ghi từ `POST /pickups/pickup-otp`) | **ĐẠT** — `KHOA-02` kiểm chứng phụ huynh nhận đúng mã OTP 6 số trong hộp thông báo |
| 13 | Xem học phí, chi tiết hóa đơn & biên lai (**CHỈ ĐỌC — KHÔNG THANH TOÁN ONLINE**) | `TuitionListPage`, `TuitionDetailPage` (`/parent/tuition`) | `TuitionListBloc`, `TuitionDetailBloc`, `TuitionReceiptBloc` | `GET /finance/tuition/student/:id`, `GET /finance/tuition/:id`, `GET /finance/tuition/:id/receipt` | **ĐẠT** — `tuition_test.dart`, `PAR-05`, `ios_khoa_05_parent_tuition_light.png` (hiển thị banner chỉ theo dõi, không có nút thanh toán) |
| 14 | Xem hồ sơ chi tiết của con (bao gồm `healthInsuranceCode` ẩn mặc định, dân tộc, nơi sinh) | `StudentProfilePage` (`/parent/student/profile`) | `ChildSelectorBloc` / `StudentHealthBloc` | `GET /students/:id` | **ĐẠT** — `health_test.dart`, đồng bộ trường mới từ `Khoa` (`74ca36e`) |
| 15 | Theo dõi sức khỏe, tăng trưởng, tiêm chủng, dị ứng của con | `StudentHealthPage` (`/parent/student/health`) | `StudentHealthBloc` | `GET /students/:id`, `GET /nutrition/students/:id/allergies` | **ĐẠT** — `health_test.dart` |
| 16 | Gửi yêu cầu cập nhật hồ sơ bé (có trường `healthInsuranceCode` và `emergencyContact.relationship`, không xóa mất dữ liệu cũ) | `ProfileRequestsPage`, `ProfileRequestFormPage` (`/parent/profile-requests`) | `ProfileRequestsBloc`, `ProfileRequestFormBloc` | `GET /profile-requests/my`, `POST /profile-requests` | **ĐẠT** — `profile_change_diff_khoa_test.dart`, `profile_request_form_page_test.dart` (diff chính xác, bảo toàn toàn bộ sub-field) |
| 17 | Hủy yêu cầu cập nhật hồ sơ đang chờ duyệt | `ProfileRequestsPage` | `ProfileRequestsBloc` | `DELETE /profile-requests/:id` | **ĐẠT** — `profile_requests_test.dart` |
| 18 | Xem & đánh dấu đã đọc thông báo lớp học | `AnnouncementsPage` (`/parent/announcements`) | `AnnouncementsBloc` | `GET /class-communication/announcements` | **ĐẠT** — `announcements_test.dart`, gating chuẩn `TenantModules.announcementsAnyOf` |
| 19 | Nhắn tin trực tiếp với giáo viên lớp con (realtime socket + fallback REST) | `ConversationsPage`, `ChatThreadPage`, `ChatContactsPage` (`/parent/chat`) | `ConversationsBloc`, `ChatThreadBloc`, `ChatContactsBloc` | `GET /chat/conversations`, `GET /chat/contacts`, `GET/POST /chat/conversations/:id/messages` | **ĐẠT** — `chat_test.dart`, `SEC-03` (cách ly cross-tenant & cross-family) |
| 20 | Gửi góp ý / phản ánh tới nhà trường & theo dõi phản hồi | `FeedbackListPage`, `FeedbackFormPage` (`/parent/feedback`) | `FeedbackListBloc`, `FeedbackFormBloc` | `GET /feedback`, `POST /feedback` | **ĐẠT** — `feedback_test.dart` |
| 21 | Hộp thông báo chung & đánh dấu đọc toàn bộ / từng mục | `NotificationsPage` (`/notifications`) | `NotificationsBloc` | `GET /notifications`, `PATCH /notifications/:id/read`, `PATCH /notifications/read-all` | **ĐẠT** — `notifications_test.dart` |
| 22 | Xem & cập nhật hồ sơ cá nhân phụ huynh (`GET/PUT /auth/me/profile`) có che SĐT/Email mặc định | `PersonalProfilePage`, `PersonalProfileEditPage` (`/account/profile`) | `PersonalProfileBloc` | `GET /auth/me/profile`, `PUT /auth/me/profile` | **ĐẠT** — `personal_profile_test.dart`, `KHOA-01`, `ios_khoa_05b_parent_personal_profile_light.png` |
| 23 | Đổi mật khẩu, chuyển giao diện Sáng/Tối/Hệ thống, đổi ngôn ngữ VI/EN, xem chính sách quyền riêng tư | `AccountPage`, `ChangePasswordPage`, `PrivacyPage` (`/parent/account`) | `SettingsBloc`, `ChangePasswordBloc` | `POST /auth/me/password` | **ĐẠT** — `account_page_test.dart`, `settings_bloc_test.dart` |
| 24 | Đăng xuất thiết bị hiện tại & Đăng xuất tất cả thiết bị (`{ all: true }`) + xóa sạch state/cache | `AccountPage` | `AuthBloc` | `POST /auth/logout` | **ĐẠT** — `auth_bloc_test.dart`, `KHOA-03` (thu hồi token trên server ngay lập tức với `all: true`) |

---

## 2. Xác Minh Các Bất Biến Nghiệp Vụ Phụ Huynh

1. **Cô lập dữ liệu con cái & gia đình:**
   - Kiểm chứng live (`SEC-02`): Phụ huynh A gửi `GET /students/:otherChildId`, `GET /class-communication/care-reports?studentId=:otherChildId`, `GET /finance/tuition/student/:otherChildId` đều bị từ chối `403` và `privateNote` của bé khác không bao giờ rò rỉ.
   - Khi chuyển con qua `ChildSelectorBloc`, không dùng cache chéo giữa hai bé.
2. **Không thêm tính năng ngoài phạm vi:**
   - Không có nút thanh toán học phí online (tuân thủ nghiêm ngặt quy định chỉ đọc của backend `Khoa`).
   - Không có nút tự đăng ký tài khoản (Login hiển thị rõ thông báo tài khoản do nhà trường cấp).
3. **Đồng bộ Module Gate (`schoolAuthMiddleware.js`):**
   - Tab `Sổ bé` chỉ bật khi có `daily_care`; `Đón trẻ` bật khi có `pickups`; `Tin nhắn` bật khi có `chat`; `Yêu cầu đổi hồ sơ` bật khi có bất kỳ module nào trong `anyOf: [feedback, pickups]`; `Thông báo lớp` bật khi có `anyOf: [daily_care, chat, notifications]`.
4. **Che thông tin nhạy cảm mặc định (`PrivacyMask`):**
   - SĐT (`090****567`), Email (`ng***@hoanang.test`), Mã BHYT (`GD4***********23`) đều che mặc định trên `AccountPage`, `PersonalProfilePage`, `StudentProfilePage`; có nút con mắt hiện/ẩn tạm thời trong phiên xem.

**Kết luận kiểm toán luồng Phụ huynh:** **24 / 24 luồng ĐẠT — 100% tương thích backend `Khoa`.**
