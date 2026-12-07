# 03 — Role & Permission Matrix (`v0.2.0+2` — 7 Roles + Subtypes)

> [!IMPORTANT]
> **Ma trận đầy đủ 68 tệp Page (`69` Page class) + 109 tệp Sheet cho đủ 7 vai trò** (`parent`, `teacher`, `principal` / `vice_principal`, `accountant`, `chef` / `kitchen_helper`, `hr`, `guard` / `support`) được duy trì tại [04_ROLE_SCREEN_MATRIX.md](./release_readiness/04_ROLE_SCREEN_MATRIX.md).  
> Nguồn kiểm quyền: `backend/src/saas/routes/*.js` (`roleCheck`) + controller scope + `lib/app/navigation/role_nav_registry.dart` + `lib/app/router/route_guard.dart`.

## 1. Tóm tắt 7 Vai trò & Phân hệ Điều hành trên Mobile (`v0.2.0+2`)

| Vai trò (`UserRole`) | Prefix Route | Phạm vi nghiệp vụ chính trên Mobile | Giới hạn phân quyền cốt lõi |
|---|---|---|---|
| **Parent (`parent`)** | `/parent/*` | Home trạng thái bé hôm nay, Sổ chăm sóc, Điểm danh tháng, Đơn xin nghỉ, Đón trả, Hồ sơ & Sức khỏe, Thực đơn, Học phí (**chỉ đọc**), Góp ý, Yêu cầu sửa hồ sơ, Chat 1:1, Thông báo | Chỉ thấy con liên kết (`linkedStudentIds`); cấm gọi `/classrooms`, `/finance/payment`, `/reports/*`; ẩn CCCD người đón; lọc thông báo/chat xuyên trẻ |
| **Teacher (`teacher`)** | `/teacher/*` | Home cảnh báo dị ứng ưu tiên, Lớp học, Điểm danh hàng loạt, Ghi sổ chăm sóc & nhật ký trẻ, Ghi cân đo/tiêm chủng, Đón trả & OTP đón hộ, Thực đơn & nhận suất ăn, Chat 1:1, Lịch/Chấm công/Lương/Nhiệm vụ cá nhân | Chỉ truy cập lớp được phân công; không duyệt đơn nghỉ học sinh; không thu/chi tài chính |
| **Principal (`principal`)** | `/principal/*` | Tổng quan điều hành, Phê duyệt tập trung (đơn nghỉ, chi vận hành, hoàn phí, thực đơn, bảng lương), Điều hành học sinh/lớp/chuyển lớp, Báo cáo đa phân hệ, Giao việc | Biến thể `vice_principal` bị chặn toàn bộ phân hệ tài chính/bảng lương/chi vận hành; Hiệu trưởng không tự tạo đơn nghỉ cá nhân (`canSubmitStaffLeave=false`) |
| **Accountant (`accountant`)** | `/accountant/*` | Tổng quan tài chính, Hóa đơn học phí & thu tiền, Hoàn phí, Đề xuất chi vận hành & bảng lương, Sổ quỹ, Công nợ | Mọi thao tác thu tiền/hoàn phí/đề xuất chi ghim cố định `Idempotency-Key` theo phiên modal (`HN-012`) |
| **Chef (`chef`)** | `/chef/*` | Khẩu phần & dị ứng hôm nay, Thực đơn tuần, Kiểm thực 3 bước & lưu mẫu ATTP, Kho nguyên liệu, Đối soát suất ăn cuối ngày, Nhiệm vụ | Biến thể `kitchen_helper` giới hạn theo dõi suất ăn & dị ứng trong ngày |
| **HR (`hr`)** | `/hr/*` | Tổng quan nhân sự, Hồ sơ & phân công lớp/lịch 7 ngày/chuyển lớp, Chấm công & duyệt giải trình/thiết bị sinh trắc cổng, Bảng lương & kiểm toán nội bộ | Tab/route lương & nội bộ khóa chặt theo module `hr`; phiếu lương cá nhân tách riêng tại `/hr/my-payroll` |
| **Guard (`guard`)** | `/guard/*` | Trực cổng, Xác nhận đón trả & OTP, Nhật ký khách & giao hàng NCC, Sự cố an ninh & bàn giao ca | Nhân viên hỗ trợ (`nurse`, `cleaner`, `maintenance`, `driver`) chỉ hiển thị 2 tab (`Không gian`, `Menu`) và bị chặn hoàn toàn route an ninh cổng; `canSubmitTimekeepingCorrection=false` |

---

## 2. Bảng Đối chiếu Nhanh Phân hệ Phụ huynh ↔ Giáo viên (`Parent` vs `Teacher`)

✅ = được phép · 🔒 = chặn ở router (`403`) · 🧭 = backend giới hạn phạm vi · ✔ = đã kiểm chứng runtime local.

| Chức năng | Endpoint | Parent | Teacher | Mobile triển khai (`v0.2.0+2`) |
|---|---|---|---|---|
| Đăng nhập / me / đổi MK / logout | `/auth/*` | ✅ ✔ | ✅ ✔ | Cả 7 vai trò |
| Danh sách học sinh | `GET /students` | 🧭 con liên kết ✔ | 🧭 lớp được giao ✔ | Chọn con / danh sách lớp |
| Hồ sơ học sinh | `GET /students/:id` | 🧭 ✔ | 🧭 ✔ (khác tenant 404 ✔) | Hồ sơ, sức khỏe (có che & bấm hiện mã BHYT) |
| Sửa hồ sơ học sinh trực tiếp | `PUT /students/:id` | ✅ (router) | ✅ | **Không** sửa thẳng; Parent gửi yêu cầu duyệt thay đổi |
| Ghi cân đo / tiêm chủng | `POST /students/:id/growth-records\|vaccinations` | 🔒 | ✅ 🧭 | Teacher (`StudentGrowthSheet`, `StudentVaccinationSheet`) |
| Nhật ký riêng trẻ | `GET/PUT /students/:id/daily-reports` | GET ✅ | GET/PUT ✅ 🧭 | Parent xem, Teacher ghi |
| Lớp học | `GET /classrooms` | 🔒 ✔ | 🧭 ✔ | Teacher, Principal, HR |
| Điểm danh theo trẻ | `GET /attendance/student/:id` | 🧭 | 🧭 | Parent lịch tháng, Teacher hồ sơ |
| Điểm danh theo lớp | `GET /attendance/class/:id` | 🔒 | 🧭 (lớp khác 403) | Teacher, Principal |
| Tạo/sửa điểm danh | `POST /attendance/bulk`, `PUT /attendance/:id` | 🔒 ✔ | ✅ 🧭 ✔ | Teacher |
| Gửi đơn nghỉ học | `POST /attendance/leave-requests` | ✅ ✔ | 🔒 | Parent |
| Xem đơn nghỉ | `GET /attendance/leave-requests` | 🧭 requesterId | 🧭 lớp | Parent, Teacher (chỉ xem), Principal (duyệt) |
| Duyệt đơn nghỉ | `PATCH …/:id/review` | 🔒 | 🔒 ✔ | Chỉ Principal (`principal_ops`) |
| Sổ chăm sóc lớp | `GET/PUT /class-communication/care-reports` | GET 🧭 (note lọc ✔) | GET/PUT 🧭 ✔ | Parent xem, Teacher ghi |
| Thông báo lớp | `GET/POST /class-communication/announcements` | GET | GET/POST 🧭 ✔ | Parent xem; Teacher & Principal đăng |
| Đón trả (phụ huynh) | `GET/POST /pickups`, `PATCH /pickups/:id/cancel` | ✅ 🧭 ✔ | GET | Parent đăng ký/hủy |
| Đón trả & OTP đón hộ (GV/Bảo vệ) | `GET /pickups/classrooms`, `class-roster`, `PATCH confirm`, `POST direct-handover`, `POST undo-handover`, `POST pickup-otp(/:id/verify)` | 🔒 | ✅ 🧭 ✔ | Teacher & Guard |
| Thực đơn & nhận suất ăn | `GET /nutrition/menus(/:id)`, `POST .../servings` | GET ✅ 🧭 | ✅ | Parent xem; Teacher xác nhận nhận suất ăn; Chef/Principal điều phối |
| Cảnh báo dị ứng lớp | `GET /nutrition/classrooms/:id/dietary-alerts` | 🔒 | ✅ 🧭 | Teacher, Chef |
| Học phí (phụ huynh) | `GET /finance/tuition/student/:id`, payments, receipt, adjustments | ✅ 🧭 ✔ | 🔒 | Parent **chỉ đọc**; Accountant quản lý |
| Ghi nhận thanh toán | `POST /finance/payment` | 🔒 ✔ | 🔒 | Chỉ Accountant (ghim `Idempotency-Key`) |
| Chat 1:1 | `/chat/*` (gửi, sửa, xóa, đã đọc, lưu trữ) | ✅ 🧭 contact | ✅ 🧭 contact | Parent & Teacher |
| Thông báo cá nhân | `/notifications*` | ✅ | ✅ | Cả 7 vai trò + thông báo hệ điều hành cục bộ có che OTP/PII |
| Góp ý | `GET/POST /parent-feedback` | ✅ | 🔒 | Parent gửi/xem; Principal phản hồi |
| Yêu cầu sửa hồ sơ | `GET/POST /student-profile-change-requests` | ✅ | 🔒 | Parent gửi/xem; HR/Principal xử lý |
| Chấm công / Lịch / Lương / Đơn nghỉ / Nhiệm vụ cá nhân | `/timekeeping/me`, `/hr/my-*`, `/hr/internal/my-*`, `/principal/tasks` | 🔒 | ✅ | 6 vai trò nhân sự |

## 3. Nguyên tắc Bảo vệ ở Client

- Vai trò & `enabledModules` lấy từ server; `RoleNavRegistry` + `RouteGuard` chặn mọi đường dẫn/deep link trái vai trò hoặc phân hệ đã tắt. Đây là lớp bảo vệ UX & cách ly bộ nhớ — quyền thật luôn do backend kiểm tra.
- Khi đổi tài khoản/tenant hoặc đăng xuất, `SessionScope` hủy toàn bộ BLoC theo phiên, xóa `pendingRoute` cũ, xóa `ChatDraftMemory`, hủy thông báo hệ điều hành trên khay và dọn sạch `imageCache`.
- Lỗi `403`/`404` luôn hiển thị đúng trạng thái không có quyền / không thuộc phạm vi (`AppErrorState`), tuyệt đối không biến thành danh sách rỗng giả.
- Vai trò nằm ngoài 7 vai trò hỗ trợ (ví dụ `superadmin`): điều hướng về `UnsupportedRolePage` (`/unsupported`) kèm nút đăng xuất an toàn.
