# PHASE 2 — MA TRẬN HỢP ĐỒNG API (API MATRIX)

> Đối chiếu 100% endpoint đang sử dụng trong `mobile/lib/core/network/api_endpoints.dart` với:
> 1. **Mã nguồn backend:** `school-management-api` nhánh `Khoa@e89df50c996319571bfa2a039e96d1d949ffc178` (+ bản vá `PUT /class-communication/care-reports` đã có ở `c53182e` trên nhánh `feature/flutter-mobile`).
> 2. **Swagger/OpenAPI LAN (`http://192.168.1.150:5001/api-docs.json`):** Đã kiểm chứng SHA-256 khớp 100% với đặc tả OpenAPI của `Khoa@e89df50`. Không ghi vào máy chủ LAN (chỉ đọc).
> 3. **Kiểm chứng Runtime thật:** Toàn bộ luồng đọc/ghi/phân quyền đã chạy trên máy chủ Express + MongoDB cục bộ cô lập (`http://127.0.0.1:5055/api/v1`, `SAAS_MODE=phase1e`, dữ liệu giả 2 tenant `HOANANG-A` / `HOANANG-B`). Bằng chứng: `evidence/live_api_security_test.log` (7/7 PASS), `evidence/ios_e2e.log`, `evidence/android_profile_clean.log`.

---

## 1. Bảng Đối Chiếu Toàn Bộ 47 Endpoint Mobile

| # | Nhóm | Method & Path (`/api/v1/...`) | Module Gate (`TenantModules`) | Role Mobile | Nguồn Backend Router/Controller | Trạng thái Runtime | Ghi chú Hợp đồng & Bảo mật |
|---|---|---|---|---|---|---|---|
| 1 | Auth | `POST /auth/login` | — | Public | `schoolAuthRoutes` → `schoolAuthController.login` | `LIVE PASS` | `schoolCode` tùy chọn; `SCHOOL_CODE_REQUIRED` giữ tại form. |
| 2 | Auth | `GET /auth/me` | — | Parent, Teacher | `schoolAuthRoutes` → `schoolAuthController.me` | `LIVE PASS` | Dùng cho startup restore & resume revalidation 30s (`P1-04`); 401/403 thu hồi phiên (`P1-03`). |
| 3 | Auth | `POST /auth/me/password` | — | Parent, Teacher | `schoolAuthRoutes` → `schoolAuthController.changePassword` | `UNIT+DTO PASS` | Bắt buộc `requireMap(body)` (`P2-11`), buộc đăng nhập lại sau khi đổi. |
| 4 | Auth | `POST /auth/logout` | — | Parent, Teacher | `schoolAuthRoutes` → `schoolAuthController.logout` | `LIVE PASS` | Client hủy request đang chạy trước khi gọi; token thu hồi trả 401 (`SEC-03`). |
| 5 | Students | `GET /students` | `students` | Parent, Teacher | `schoolStudentRoutes` → `studentController.getStudents` | `LIVE PASS` | Parent chỉ nhận con liên kết; Teacher chỉ nhận học sinh thuộc lớp được giao. |
| 6 | Students | `GET /students/:id` | `students` | Parent, Teacher | `schoolStudentRoutes` → `studentController.getStudentById` | `LIVE PASS` | Bảo toàn `allergies` (`severe`), `diseases`, `authorizedPickers._id` (`P1-01`). `SEC-01/02`: 403/404 trái quyền. |
| 7 | Students | `GET /students/:id/daily-reports` | `students` | Parent, Teacher | `schoolStudentRoutes` → `studentController.getStudentDailyReports` | `LIVE PASS` | `SEC-01`: Parent 2 đọc con Parent 1 → 403. |
| 8 | Students | `POST /students/:id/daily-reports` | `students` | Teacher | `schoolStudentRoutes` → `studentController.addStudentDailyReport` | `UNIT+DTO PASS` | Lưu nhật ký riêng từng bé; xem `KNOWN_ISSUES.md` (`P2-28a`). |
| 9 | Classrooms | `GET /classrooms` | `classrooms` | Teacher | `schoolClassroomRoutes` → `classroomController.getClassrooms` | `LIVE PASS` | Parent gọi bị 403; Teacher chỉ nhận lớp được phân công (`TCH-01`: 2 lớp). |
| 10 | Attendance | `GET /attendance/student/:id` | `attendance` | Parent, Teacher | `schoolAttendanceRoutes` → `attendanceController.getStudentAttendance` | `LIVE PASS` | `SEC-01`: Parent 2 đọc con Parent 1 → 403. |
| 11 | Attendance | `GET /attendance/class/:id` | `attendance` | Teacher | `schoolAttendanceRoutes` → `attendanceController.getClassAttendance` | `LIVE PASS` | `SEC-02`: Teacher đọc lớp chưa phân công → 403; Tenant B → 404. |
| 12 | Attendance | `POST /attendance/bulk` | `attendance` | Teacher | `schoolAttendanceRoutes` → `attendanceController.bulkCreateAttendance` | `LIVE PASS` | Không retry mutation; xử lý từng bản ghi & `alreadyExists` (`TCH-02`). |
| 13 | Attendance | `PUT /attendance/:id` | `attendance` | Teacher | `schoolAttendanceRoutes` → `attendanceController.updateAttendance` | `LIVE PASS` | Cập nhật trạng thái/ghi chú đã tồn tại (`TCH-02`). |
| 14 | Leave | `GET /attendance/leave-requests` | `attendance` | Parent, Teacher | `schoolAttendanceRoutes` → `attendanceController.getLeaveRequests` | `LIVE PASS` | `PAR-02`: Teacher chỉ xem, không duyệt (`PATCH .../review` → 403 `TCH-06`). |
| 15 | Leave | `POST /attendance/leave-requests` | `attendance` | Parent | `schoolAttendanceRoutes` → `attendanceController.createLeaveRequest` | `LIVE PASS` | Kiểm tra ≤ 60 ngày học (`P2-16`); `SEC-04` sửa `studentId` → 403. |
| 16 | Daily Care | `GET /class-communication/care-reports` | `chat` | Parent, Teacher | `schoolClassroomCommunicationRoutes` | `LIVE PASS` | `TCH-03`: Parent 1 đọc được lưu ý riêng con mình; Parent 2 cùng lớp **không thấy** lưu ý đó. |
| 17 | Daily Care | `PUT /class-communication/care-reports` | `chat` | Teacher | `schoolClassroomCommunicationRoutes` | `LIVE PASS` | Upsert sổ lớp + lưu ý riêng theo `dateKey` VN (`P1-07`, `TCH-03`). |
| 18 | Announcements | `GET /class-communication/announcements` | `chat` | Parent, Teacher | `schoolClassroomCommunicationRoutes` | `LIVE PASS` | Danh sách thông báo lớp theo phạm vi học sinh/lớp. |
| 19 | Announcements | `POST /class-communication/announcements` | `chat` | Teacher | `schoolClassroomCommunicationRoutes` | `UNIT+DTO PASS` | Tạo thông báo mới cho lớp phân công (`droppable`, `FormGuardScope`). |
| 20 | Pickups | `GET /pickups` | `pickups` | Parent, Teacher | `schoolPickupRoutes` → `pickupController.getPickups` | `LIVE PASS` | Mặc định phụ huynh xem lịch hôm nay + ngày mai (`P2-12`). |
| 21 | Pickups | `POST /pickups` | `pickups` | Parent | `schoolPickupRoutes` → `pickupController.createPickup` | `LIVE PASS` | `PAR-03` tạo lịch ngày mai; `SEC-04` giả `studentId` → 403; 0 QR/OTP. |
| 22 | Pickups | `PATCH /pickups/:id/cancel` | `pickups` | Parent | `schoolPickupRoutes` → `pickupController.cancelPickup` | `LIVE PASS` | `PAR-03` hủy lịch `scheduled` và xác minh lại từ server. |
| 23 | Pickups | `GET /pickups/class-roster/:classroomId` | `pickups` | Teacher | `schoolPickupRoutes` → `pickupController.getClassRoster` | `LIVE PASS` | `SEC-02`: lớp không phân công → 403; hiển thị `photoUrl` (`P1-02`). |
| 24 | Pickups | `POST /pickups/direct-handover` | `pickups` | Teacher | `schoolPickupRoutes` → `pickupController.directHandover` | `LIVE PASS` | `TCH-04`: lần 2 đồng thời bị server trả 409 Conflict; không optimistic update. |
| 25 | Pickups | `PATCH /pickups/:id/confirm` | `pickups` | Teacher | `schoolPickupRoutes` → `pickupController.confirmPickup` | `UNIT+BLOC PASS` | Xác nhận lịch đặt trước kèm đối chiếu ảnh/biển số (`P1-02`). |
| 26 | Pickups | `PATCH /pickups/:id/undo-handover` | `pickups` | Teacher | `schoolPickupRoutes` → `pickupController.undoHandover` | `LIVE PASS` | `TCH-05`: hoàn tác hợp lệ OK; hoàn tác lần 2 trên bản ghi không ở `confirmed` → 409. |
| 27 | Nutrition | `GET /nutrition/menus` | `nutrition` | Parent, Teacher | `schoolNutritionRoutes` → `nutritionController.getMenus` | `LIVE PASS` | Đọc thực đơn tuần công bố. |
| 28 | Nutrition | `GET /nutrition/classrooms/:id/dietary-alerts` | `nutrition` | Teacher | `schoolNutritionRoutes` → `nutritionController.getClassroomDietaryAlerts` | `LIVE PASS` | Hiển thị dị nguyên cần tránh & cảnh báo `severe` (`android_10`/`ios_10`). |
| 29 | Nutrition | `GET /nutrition/servings/operations` | `nutrition` | Teacher | `schoolNutritionRoutes` → `mealServingController.getOperations` | `LIVE PASS` | `P1-06`: đọc trạng thái kế hoạch/nấu/giao/nhận suất ăn theo ngày VN. |
| 30 | Nutrition | `PUT /nutrition/servings/operations/:classroomId/received` | `nutrition` | Teacher | `schoolNutritionRoutes` → `mealServingController.confirmReceived` | `LIVE PASS` | `P1-06`: giáo viên xác nhận nhận suất ăn, `droppable`, reload từ server. |
| 31 | Finance | `GET /finance/tuition/student/:studentId` | `finance` | Parent (chỉ đọc) | `schoolFinanceRoutes` → `financeController.getStudentTuition` | `LIVE PASS` | `PAR-04`: `paid`/`partial`/`unpaid` + `isOverdue`; `SEC-01`: con khác → 403. |
| 32 | Finance | `GET /finance/tuition/:invoiceId/adjustments` | `finance` | Parent (chỉ đọc) | `schoolFinanceRoutes` → `financeController.getInvoiceAdjustments` | `LIVE PASS` | Danh sách miễn giảm/phụ thu/hoàn tiền. |
| 33 | Finance | `GET /finance/payment/invoice/:invoiceId` | `finance` | Parent (chỉ đọc) | `schoolFinanceRoutes` → `financeController.getPaymentsByInvoice` | `LIVE PASS` | Lịch sử các đợt đóng học phí. |
| 34 | Finance | `GET /finance/receipt/:paymentId` | `finance` | Parent (chỉ đọc) | `schoolFinanceRoutes` → `financeController.getPaymentReceipt` | `LIVE PASS` | Biên lai thu phí chi tiết (`PAR-04`). |
| 35 | Chat | `GET /chat/contacts` | `chat` | Parent, Teacher | `schoolChatRoutes` → `chatController.getContacts` | `LIVE PASS` | Hỗ trợ query tìm kiếm phía server (`P2-17`). |
| 36 | Chat | `GET/POST /chat/conversations` | `chat` | Parent, Teacher | `schoolChatRoutes` → `chatController` | `LIVE PASS` | Phân trang có khử trùng ID & chống race `refreshing`/`loadMore` (`P1-10`). |
| 37 | Chat | `GET /chat/conversations/:id` | `chat` | Parent, Teacher | `schoolChatRoutes` → `chatController` | `LIVE PASS` | Kiểm tra quyền tham gia hội thoại (`chatScope.test.js` 3/3 PASS). |
| 38 | Chat | `GET/POST /chat/conversations/:id/messages` | `chat` | Parent, Teacher | `schoolChatRoutes` → `chatController` | `LIVE PASS` | Tách `_pollCancellation` & `_olderCancellation` (`P2-09`). |
| 39 | Chat | `DELETE /chat/conversations/:id/messages/:msgId` | `chat` | Parent, Teacher | `schoolChatRoutes` → `chatController` | `UNIT+BLOC PASS` | Thu hồi tin nhắn bản thân. |
| 40 | Chat | `POST /chat/conversations/:id/read` | `chat` | Parent, Teacher | `schoolChatRoutes` → `chatController` | `UNIT+BLOC PASS` | Đánh dấu đã đọc hội thoại. |
| 41 | Notifications | `GET /notifications` | `notifications` | Parent, Teacher | `schoolNotificationRoutes` | `LIVE PASS` | Phân trang + lọc chưa đọc + khử trùng ID (`P1-10`). |
| 42 | Notifications | `POST /notifications/read-all` | `notifications` | Parent, Teacher | `schoolNotificationRoutes` | `UNIT+DTO PASS` | Bắt buộc `requireMap(body)` (`P2-11`). |
| 43 | Notifications | `PATCH /notifications/:id/read` | `notifications` | Parent, Teacher | `schoolNotificationRoutes` | `UNIT+BLOC PASS` | Kiểm tra `_generation` chống race (`P2-09`). |
| 44 | Feedback | `GET/POST /parent-feedback` | `feedback` | Parent | `schoolParentFeedbackRoutes` | `LIVE PASS` | Gửi và theo dõi phản hồi phụ huynh. |
| 45 | Profile Req | `GET/POST /student-profile-change-requests` | `feedback` | Parent | `schoolStudentProfileChangeRequestRoutes` | `LIVE PASS` | Bảo toàn `_id` người đón & `severe` dị ứng (`P1-01`, `P1-11`). |
| 46 | Reports | `GET /reports/dashboard`, `GET /reports/class/:id` | `reports` | Teacher | `schoolReportRoutes` | `LIVE PASS` | Tổng quan chuyên cần lớp & cảnh báo vận hành. |
| 47 | Teacher HR/TK | `GET /timekeeping/me`, `POST /timekeeping/corrections`, `GET /hr/my-staffing`, `GET /hr/my-payroll`, `GET/POST /hr/my-leave-requests`, `/hr/leave-requests`, `GET /hr/internal/my-announcements`, `GET /hr/internal/my-timesheets`, `POST /hr/internal/my-timesheets/:id/respond` | `timekeeping`, `hr` | Teacher | `schoolTimekeepingRoutes`, `schoolHrRoutes` | `LIVE PASS` | Chỉ truy cập dữ liệu bản thân; gọi `/hr/payroll` toàn trường bị 403 (`SEC-02`/`TCH-06`). |

---

## 2. Giới Hạn Môi Trường Đã Ghi Nhận Minh Bạch

- Máy chủ LAN nội bộ `http://192.168.1.150:5001` hiện **không cung cấp tài khoản test được cấp quyền ghi** (`P3-06`). Đặc tả OpenAPI (`/api-docs.json`) của máy chủ LAN đã được so sánh byte-for-byte khớp 100% với nhánh `Khoa@e89df50`. Toàn bộ kiểm chứng runtime ở bảng trên chạy trên backend Express + MongoDB cục bộ cô lập dựng từ đúng commit đó với dữ liệu giả.
