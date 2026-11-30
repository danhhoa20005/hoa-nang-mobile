# 03 — Role & Permission Matrix (mobile)

Nguồn: `backend/src/saas/routes/*.js` (roleCheck) + controller scope. ✅ = được phép · 🔒 = chặn ở router (403) · 🧭 = backend giới hạn phạm vi · ✔ = đã kiểm chứng runtime local.

| Chức năng | Endpoint | Parent | Teacher | Mobile triển khai |
|---|---|---|---|---|
| Đăng nhập / me / đổi MK / logout | `/auth/*` | ✅ ✔ | ✅ ✔ | Cả hai |
| Danh sách học sinh | `GET /students` | 🧭 con liên kết ✔ | 🧭 lớp được giao ✔ | Chọn con / danh sách lớp |
| Hồ sơ học sinh | `GET /students/:id` | 🧭 ✔ | 🧭 ✔ (khác tenant 404 ✔) | Hồ sơ, sức khỏe |
| Sửa hồ sơ học sinh | `PUT /students/:id` | ✅ (router) | ✅ | **Không** trên mobile; parent dùng yêu cầu thay đổi |
| Tăng trưởng/tiêm chủng ghi | `POST /students/:id/growth-records|vaccinations` | 🔒 | ✅ 🧭 | Chưa trong MVP (chỉ xem) |
| Nhật ký riêng trẻ | `GET/PUT /students/:id/daily-reports` | GET ✅ | GET/PUT ✅ 🧭 | Parent xem, teacher ghi |
| Lớp học | `GET /classrooms` | 🔒 ✔ | 🧭 ✔ | Teacher |
| Điểm danh theo trẻ | `GET /attendance/student/:id` | 🧭 | 🧭 | Parent lịch tháng, teacher hồ sơ |
| Điểm danh theo lớp | `GET /attendance/class/:id` | 🔒 | 🧭 (lớp khác 403) | Teacher |
| Tạo/sửa điểm danh | `POST /attendance/bulk`, `PUT /attendance/:id` | 🔒 ✔ | ✅ 🧭 ✔ | Teacher |
| Gửi đơn nghỉ học | `POST /attendance/leave-requests` | ✅ ✔ | 🔒 | Parent |
| Xem đơn nghỉ | `GET /attendance/leave-requests` | 🧭 requesterId | 🧭 lớp | Cả hai (teacher chỉ xem) |
| Duyệt đơn nghỉ | `PATCH …/:id/review` | 🔒 | 🔒 ✔ | **Không có** |
| Sổ chăm sóc lớp | `GET/PUT /class-communication/care-reports` | GET 🧭 (note lọc ✔) | GET/PUT 🧭 ✔ | Parent xem, teacher ghi |
| Thông báo lớp | `GET/POST /class-communication/announcements` | GET | GET/POST 🧭 ✔ | Cả hai; teacher đăng |
| Đón trả (phụ huynh) | `GET/POST /pickups`, `PATCH /pickups/:id/cancel` | ✅ 🧭 ✔ | GET | Parent đăng ký/hủy |
| Đón trả (giáo viên) | `GET /pickups/classrooms`, `class-roster`, `PATCH confirm`, `POST direct-handover`, `POST undo-handover` | 🔒 | ✅ 🧭 ✔ (lớp khác 403 ✔) | Teacher |
| OTP đón trẻ | `POST /guard/pickup-otp` | 🔒 | 🔒 | **Không có** |
| Thực đơn | `GET /nutrition/menus(/:id)` | ✅ 🧭 | ✅ | Cả hai |
| Cảnh báo dị ứng lớp | `GET /nutrition/classrooms/:id/dietary-alerts` | 🔒 | ✅ 🧭 | Teacher |
| Học phí | `GET /finance/tuition/student/:id`, payments, receipt, adjustments | ✅ 🧭 ✔ | 🔒 | Parent chỉ đọc |
| Ghi nhận thanh toán | `POST /finance/payment` | 🔒 ✔ | 🔒 | **Không có** |
| Chat | `/chat/*` | ✅ 🧭 contact | ✅ 🧭 contact | Cả hai |
| Thông báo cá nhân | `/notifications` | ✅ | ✅ | Cả hai |
| Góp ý | `GET/POST /parent-feedback` | ✅ | 🔒 | Parent |
| Yêu cầu sửa hồ sơ | `GET/POST /student-profile-change-requests` | ✅ | 🔒 | Parent |
| Dashboard | `GET /reports/dashboard`, `/reports/class/:id` | 🔒 ✔ | 🧭 ✔ | Teacher |
| Chấm công cá nhân | `GET /timekeeping/me` | 🔒 | ✅ | Teacher |
| Lịch làm việc | `GET /hr/my-staffing` | 🔒 | ✅ | Teacher |
| Phiếu lương cá nhân | `GET /hr/my-payroll` | 🔒 | ✅ (chỉ bản thân) | Teacher |
| Đơn nghỉ nhân sự | `POST /hr/leave-requests`, `GET /hr/my-leave-requests` | 🔒 | ✅ | Teacher |
| Thông báo nội bộ / bảng công | `/hr/internal/my-*`, `PATCH timesheets/:id/respond` | 🔒 | ✅ | Teacher |

## Nguyên tắc ở client

- Vai trò lấy từ server; router chặn đường dẫn trái vai trò (`/parent/*` vs `/teacher/*`) kể cả deep link. Đây chỉ là lớp UX — quyền thật do backend.
- Lỗi 403/404 hiển thị "không có quyền / không thuộc phạm vi", không bao giờ thành danh sách rỗng.
- Vai trò khác parent/teacher: màn "Vai trò chưa được hỗ trợ" + đăng xuất.
