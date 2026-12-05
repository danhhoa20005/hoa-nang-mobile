# Screen Inventory — School Mobile

Toàn bộ route đã đăng ký trong `GoRouter` (được kiểm chứng tự động bởi `test/app/di_and_router_test.dart`).

> **Tài liệu bàn giao Phụ huynh & Giáo viên (Lộ trình 116 đầu việc `06/12/2026 – 20/02/2027`):**
> - Ma trận hoàn thiện & giới hạn nghiệp vụ: [docs/handoff/SCREEN_STATUS_MATRIX.md](handoff/SCREEN_STATUS_MATRIX.md)
> - Hướng dẫn sử dụng Phụ huynh & Giáo viên: [docs/handoff/USER_GUIDE_PARENT_TEACHER.md](handoff/USER_GUIDE_PARENT_TEACHER.md)
> - Hồ sơ bàn giao phát hành nội bộ: [docs/handoff/INTERNAL_RELEASE_HANDOFF.md](handoff/INTERNAL_RELEASE_HANDOFF.md)

## 1. Xác thực & Hệ thống (4 màn hình)

| ID | Màn hình | Route | File | Trạng thái |
|---|---|---|---|---|
| S01 | Splash / Khôi phục phiên | `/` | `features/auth/presentation/pages/splash_page.dart` | Đủ loading + offline retry |
| S02 | Đăng nhập (+ Mã trường) | `/login` | `features/auth/presentation/pages/login_page.dart` | Xử lý `SCHOOL_CODE_REQUIRED`, `ACCOUNT_LOCKED`, `TENANT_SUSPENDED`, hết phiên |
| S03 | Vai trò chưa hỗ trợ | `/unsupported` | `features/auth/presentation/pages/unsupported_role_page.dart` | Chặn admin/accountant/guard… kèm hướng dẫn web |
| S04 | Đổi mật khẩu | `/account/password` | `features/auth/presentation/pages/change_password_page.dart` | 8–72 ký tự, buộc đăng nhập lại sau khi đổi |

## 2. Shell Phụ huynh — `ParentShell` (5 tab + 17 màn chi tiết)

| ID | Màn hình | Route | API chính | Trạng thái kiểm chứng |
|---|---|---|---|---|
| P01 | Trang chủ phụ huynh (Tab 1) | `/parent/home` | 6 nguồn độc lập (`/notifications`, `/attendance/student`, `/care-reports`, `/nutrition/menus`, `/finance/tuition/student`, `/announcements`) | VERIFIED-LOCAL |
| P02 | Bộ chọn con (Bottom sheet) | *(modal)* | `ChildSelectorBloc` (`GET /students`) | VERIFIED-LOCAL |
| P03 | Sổ bé (Tab 2) | `/parent/care` | `GET /class-communication/care-reports`, `GET /students/:id/daily-reports` | VERIFIED-LOCAL |
| P04 | Đón trả trẻ (Tab 3) | `/parent/pickup` | `GET /students/:id`, `GET /pickups`, `PATCH /pickups/:id/cancel` | VERIFIED-LOCAL |
| P05 | Đăng ký người đón | `/parent/pickups/new` | `POST /pickups` | VERIFIED-LOCAL |
| P06 | Điểm danh tháng | `/parent/attendance` | `GET /attendance/student/:id` | VERIFIED-LOCAL |
| P07 | Danh sách đơn nghỉ (+ hủy đơn chờ) | `/parent/leave-requests` | `GET /attendance/leave-requests`, `PATCH /attendance/leave-requests/:id/cancel` | VERIFIED-LOCAL |
| P08 | Tạo đơn xin nghỉ | `/parent/leave-requests/new` | `POST /attendance/leave-requests` | VERIFIED-LOCAL |
| P09 | Danh sách học phí (lọc kỳ & trạng thái, chỉ đọc) | `/parent/tuition` | `GET /finance/tuition/student/:id` | VERIFIED-LOCAL |
| P10 | Chi tiết hóa đơn & Biên lai | `/parent/tuition/:invoiceId` | `GET /finance/payment/invoice/:id`, `/adjustments`, `/receipt/:id` | VERIFIED-LOCAL |
| P11 | Sức khỏe & Biểu đồ tăng trưởng | `/parent/health` | `GET /students/:id` (memory-only, `CustomPainter`) | VERIFIED-LOCAL |
| P12 | Hồ sơ học sinh & Chuyển lớp | `/parent/profile` | `GET /students/:id`, `GET /students/:id/transfer-history` | VERIFIED-LOCAL |
| P13 | Thực đơn tuần | `/parent/menu` | `GET /nutrition/menus` | VERIFIED-LOCAL |
| P14 | Góp ý phụ huynh | `/parent/feedback` | `GET /parent-feedback` | VERIFIED-LOCAL |
| P15 | Tạo góp ý mới | `/parent/feedback/new` | `POST /parent-feedback` | VERIFIED-LOCAL |
| P16 | Yêu cầu cập nhật hồ sơ | `/parent/profile-requests` | `GET /student-profile-change-requests` | VERIFIED-LOCAL |
| P17 | Tạo yêu cầu cập nhật hồ sơ | `/parent/profile-requests/new` | `POST /student-profile-change-requests` | VERIFIED-LOCAL |
| P18 | Thông báo nhà trường | `/parent/notifications` | `GET /notifications`, `PATCH read`, `PATCH read-all` | VERIFIED-LOCAL |
| P19 | Thông báo lớp | `/parent/announcements` | `GET /class-communication/announcements` | VERIFIED-LOCAL |
| P20 | Tin nhắn — Hội thoại (Tab 4) | `/parent/messages` | `GET /chat/conversations` | VERIFIED-LOCAL |
| P21 | Danh bạ giáo viên | `/parent/contacts` | `GET /chat/contacts`, `POST /chat/conversations` | VERIFIED-LOCAL |
| P22 | Chi tiết hội thoại | `/parent/messages/:conversationId` | `GET/POST/PATCH/DELETE /chat/.../messages`, `PATCH /read` | VERIFIED-LOCAL |
| P23 | Tài khoản & Cài đặt (Tab 5) | `/parent/account` | `AuthBloc`, `SettingsBloc` | VERIFIED-LOCAL |
| P24 | Quyền riêng tư | `/parent/privacy` | Màn tĩnh nội bộ trung thực | VERIFIED-LOCAL |

## 3. Shell Giáo viên — `TeacherShell` (5 tab + 19 màn chi tiết)

| ID | Màn hình | Route | API chính | Trạng thái kiểm chứng |
|---|---|---|---|---|
| T01 | Hôm nay / Dashboard (Tab 1) | `/teacher/home` | 6 nguồn độc lập (`/reports/class`, `/pickups/class-roster`, `/leave-requests`, `/dietary-alerts`, `/reports/dashboard`, `/notifications`) | VERIFIED-LOCAL |
| T02 | Lớp học — Danh sách & Thêm HS (Tab 2) | `/teacher/class` | `GET /classrooms`, `GET/POST /students`, `GET /attendance/class/:id`, `GET /nutrition/classrooms/:id/dietary-alerts` | VERIFIED-LOCAL |
| T03 | Hồ sơ trẻ, Cân đo & Tiêm chủng | `/teacher/students/:studentId` | `GET/PUT /students/:id`, `GET /students/:id/transfer-history`, `POST/DELETE .../growth-records`, `POST/DELETE .../vaccinations`, `GET /attendance/student/:id` | VERIFIED-LOCAL |
| T04 | Điểm danh lớp | `/teacher/attendance` | `GET /attendance/class/:id`, `POST /attendance/bulk`, `PUT /attendance/:id` | VERIFIED-LOCAL |
| T05 | Đơn nghỉ lớp (chỉ xem) | `/teacher/leave-requests` | `GET /attendance/leave-requests` (không có nút duyệt) | VERIFIED-LOCAL |
| T06 | Sổ chăm sóc lớp (Tab 3) | `/teacher/care` | `GET/PUT /class-communication/care-reports`, `PUT /students/:id/daily-reports` | VERIFIED-LOCAL (với bản sửa backend `c53182e`) |
| T07 | Lịch sử sổ chăm sóc | `/teacher/care/history` | `GET /class-communication/care-reports` | VERIFIED-LOCAL |
| T08 | Roster đón trả & Bàn giao | `/teacher/pickups` | `GET /pickups/class-roster/:id`, `PATCH /confirm`, `POST /direct-handover`, `POST /undo-handover` | VERIFIED-LOCAL |
| T09 | Thực đơn, Nhận suất & Cảnh báo dị ứng | `/teacher/menu` | `GET /nutrition/menus`, `GET /nutrition/classrooms/:id/dietary-alerts`, `GET/PATCH /nutrition/meal-servings*` | VERIFIED-LOCAL |
| T10 | Thông báo lớp | `/teacher/announcements` | `GET /class-communication/announcements` | VERIFIED-LOCAL |
| T11 | Đăng thông báo lớp | `/teacher/announcements/new` | `POST /class-communication/announcements` | VERIFIED-LOCAL |
| T12 | Tin nhắn — Hội thoại (Tab 4) | `/teacher/messages` | `GET /chat/conversations` | VERIFIED-LOCAL |
| T13 | Danh bạ phụ huynh | `/teacher/contacts` | `GET /chat/contacts`, `POST /chat/conversations` | VERIFIED-LOCAL |
| T14 | Chi tiết hội thoại | `/teacher/messages/:conversationId` | `/chat/conversations/:id/messages` | VERIFIED-LOCAL |
| T15 | Thông báo cá nhân | `/teacher/notifications` | `/notifications` | VERIFIED-LOCAL |
| T16 | Chấm công cá nhân & Đơn điều chỉnh công | `/teacher/timekeeping` | `GET /timekeeping/me`, `POST /timekeeping/corrections`, `GET/POST/PATCH /timekeeping/adjustments*` | VERIFIED-LOCAL |
| T17 | Lịch làm việc tuần & Thông báo trường | `/teacher/schedule` | `GET /hr/my-staffing`, `GET /hr/internal/my-announcements` | VERIFIED-LOCAL |
| T18 | Bảng công cần xác nhận | `/teacher/timesheets` | `GET /hr/internal/my-timesheets`, `PATCH .../respond` (kèm `__v`) | VERIFIED-LOCAL (GET) / SOURCE (PATCH) |
| T19 | Thông báo nội bộ | `/teacher/internal-notices` | `GET /hr/internal/my-announcements` | VERIFIED-LOCAL |
| T20 | Phiếu lương cá nhân | `/teacher/payroll` | `GET /hr/my-payroll` (memory-only) | VERIFIED-LOCAL |
| T21 | Đơn nghỉ cá nhân | `/teacher/staff-leave` | `GET /hr/my-leave-requests` | VERIFIED-LOCAL |
| T22 | Tạo đơn nghỉ cá nhân | `/teacher/staff-leave/new` | `POST /hr/leave-requests` (gửi `employeeId`) | VERIFIED-LOCAL |
| T23 | Cá nhân & Cài đặt (Tab 5) | `/teacher/account` | `AuthBloc`, `SettingsBloc` | VERIFIED-LOCAL |
| T24 | Quyền riêng tư | `/teacher/privacy` | Màn tĩnh nội bộ trung thực | VERIFIED-LOCAL |
