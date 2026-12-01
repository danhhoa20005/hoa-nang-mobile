# Báo Cáo Kiểm Toán Nghiệp Vụ Giáo Viên (TEACHER_FLOW_AUDIT)

- **Ngày cập nhật:** 30/11/2026
- **Nhánh:** `feature/khoa-mobile-complete` (đồng bộ backend `Khoa` `74ca36e` + bản sửa `classroomCommunicationController.js`)
- **Chủ đề UI:** Indigo (`teacherSeed = #3949AB`)
- **Shell chính:** `TeacherShell` (`lib/app/shells/teacher_shell.dart`) — 5 tab (`Hôm nay`, `Lớp học`, `Chăm sóc`, `Tin nhắn`, `Cá nhân`) có lọc theo `TenantModules`

---

## 1. Bảng Đối Chiếu Toàn Bộ 26 Luồng Nghiệp Vụ Giáo Viên

| # | Luồng nghiệp vụ | Màn hình / Route | BLoC | API Backend (`Khoa`) | Trạng thái & Bằng chứng kiểm thử |
|---|---|---|---|---|---|
| 1 | Đăng nhập giáo viên & kiểm tra `mustChangePassword` | `LoginPage`, `ChangePasswordPage` | `AuthBloc`, `ChangePasswordBloc` | `POST /auth/login`, `POST /auth/me/password` | **ĐẠT** — `auth_bloc_test.dart`, `TCH-01` |
| 2 | Chọn & chuyển lớp được phân công (multi-classroom) | `ClassSwitcher`, `TeacherHomePage` | `ClassSelectorBloc` (`singleton`) | `GET /classrooms` | **ĐẠT** — `class_selector_bloc_test.dart`, `TCH-01` (chuyển Lớp Lá 1 ↔ Lớp Mầm 1 cập nhật đồng bộ toàn shell) |
| 3 | Trang chủ Giáo viên (`Hôm nay`: sĩ số, trạng thái điểm danh, cảnh báo dị ứng, đón trả, đơn xin nghỉ) | `TeacherHomePage` (`/teacher`) | `TeacherHomeBloc` | `GET /reports/class/:id`, `GET /reports/dashboard`, `GET /pickups/class-roster/:id`, `GET /attendance/leave-requests`, `GET /nutrition/classrooms/:id/dietary-alerts`, `GET /notifications` | **ĐẠT** — `teacher_home_bloc_test.dart`, `ios_khoa_07_teacher_home_light.png` |
| 4 | Danh sách học sinh của lớp, tìm kiếm tên/mã, lọc trạng thái điểm danh | `ClassStudentsPage` (`/teacher/class`) | `ClassStudentsBloc` | `GET /classrooms/:id/students`, `GET /attendance?classroomId=&date=` | **ĐẠT** — `classrooms_test.dart`, `ios_khoa_08_teacher_class_light.png` |
| 5 | Xem hồ sơ chi tiết học sinh (phụ huynh, liên hệ khẩn cấp, dị ứng, BHYT che mặc định) | `StudentDetailPage` (`/teacher/class/student/:id`) | `StudentDetailBloc` | `GET /students/:id`, `GET /nutrition/students/:id/allergies` | **ĐẠT** — `classrooms_test.dart`, `health_test.dart` |
| 6 | Điểm danh hàng loạt theo lớp & ngày (`Có mặt tất cả`, ghi chú từng bé, đổi ngày) | `TeacherAttendancePage` (`/teacher/attendance`) | `TeacherAttendanceBloc` | `GET /attendance`, `POST /attendance/bulk` | **ĐẠT** — `attendance_test.dart`, `TCH-02`, `ios_khoa_09_teacher_attendance_light.png` |
| 7 | Chỉnh sửa / đánh dấu riêng từng bé có cảnh báo thay đổi chưa lưu (`FormGuardScope`) | `TeacherAttendancePage` | `TeacherAttendanceBloc` | `POST /attendance/bulk` | **ĐẠT** — `attendance_test.dart` |
| 8 | Xem danh sách đơn xin nghỉ học của lớp (**CHỈ ĐỌC — KHÔNG DUYỆT/TỪ CHỐI**) | `LeaveRequestListPage` (`/teacher/leave-requests`) | `LeaveRequestListBloc` | `GET /attendance/leave-requests` | **ĐẠT** — `leave_requests_test.dart`, `SEC-04` xác nhận backend trả `403` nếu giáo viên gọi `/review` và UI tuyệt đối không hiện nút Duyệt/Từ chối |
| 9 | Lập & lưu Sổ chăm sóc chung của lớp (`care-reports` upsert) | `TeacherCarePage` (`/teacher/care`) | `TeacherCareBloc` | `GET/PUT /class-communication/care-reports` | **ĐẠT** — Sau bản vá P0 `classroomCommunicationController.js:132`, `TCH-03` trả HTTP 200 sạch trên SaaS MongoDB 8.2.6 + `qaReportFixes.test.js` 23/23 PASS |
| 10 | Ghi lưu ý riêng từng bé (`studentNotes`) trong sổ chăm sóc | `TeacherCarePage` | `TeacherCareBloc` | `PUT /class-communication/care-reports` | **ĐẠT** — `TCH-03` + `SEC-02` xác nhận đúng `privateNote` tới đúng phụ huynh |
| 11 | Xem lịch sử sổ chăm sóc theo ngày của lớp | `TeacherCareHistoryPage` (`/teacher/care/history`) | `TeacherCareBloc` | `GET /class-communication/care-reports` | **ĐẠT** — `daily_care_test.dart` |
| 12 | Ghi nhật ký chăm sóc cá nhân theo từng trẻ | `StudentDetailPage` / sheet nhật ký | `StudentDailyReportBloc` | `GET/POST /daily-reports` | **ĐẠT** — `daily_care_test.dart` |
| 13 | Xem danh sách bàn giao trả trẻ trong ngày của lớp (`class-roster`) | `TeacherPickupPage` (`/teacher/pickups`) | `TeacherPickupBloc` | `GET /pickups/class-roster/:classroomId` | **ĐẠT** — `pickups_test.dart`, `TCH-04` |
| 14 | Bàn giao trực tiếp tại cổng (`direct-handover`) cho người thân hợp lệ | `TeacherPickupPage` | `TeacherPickupBloc` | `POST /pickups/direct-handover` | **ĐẠT** — `pickups_test.dart`, `TCH-04` |
| 15 | Xác nhận bàn giao đơn đón hộ đã đăng ký trước | `TeacherPickupPage` | `TeacherPickupBloc` | `PATCH /pickups/:id/confirm` | **ĐẠT** — `pickups_test.dart`, `KHOA-02` |
| 16 | Hoàn tác bàn giao nhầm (`undo-handover`) | `TeacherPickupPage` | `TeacherPickupBloc` | `POST /pickups/:id/undo-handover` | **ĐẠT** — `pickups_test.dart`, `TCH-04`, `KHOA-02` |
| 17 | **[Mới từ Khoa]** Tìm học sinh toàn cơ sở để xác thực OTP đón hộ tại cổng (`students-search`) | `TeacherPickupOtpSheet` (nút `Icons.pin_outlined` trên `TeacherPickupPage`) | `TeacherPickupOtpBloc` | `GET /pickups/students-search?search=&page=` | **ĐẠT** — `pickup_otp_test.dart`, `KHOA-02` |
| 18 | **[Mới từ Khoa]** Khởi tạo OTP 6 số gửi về phụ huynh & xác thực OTP tại cổng (`pickup-otp`, `verify`) | `TeacherPickupOtpSheet` | `TeacherPickupOtpBloc` | `POST /pickups/pickup-otp`, `POST /pickups/pickup-otp/:id/verify` | **ĐẠT** — `pickup_otp_test.dart`, `KHOA-02` (luồng 5 bước: tìm bé → phát OTP → phụ huynh nhận OTP → xác thực OTP → bàn giao & hoàn tác) |
| 19 | Xem thực đơn tuần & cảnh báo dị ứng của cả lớp | `WeeklyMenuPage` (`/teacher/menu`) | `WeeklyMenuBloc` | `GET /nutrition/menus`, `GET /nutrition/classrooms/:id/dietary-alerts` | **ĐẠT** — `nutrition_test.dart`, `ios_khoa_10_teacher_menu_serving_light.png` |
| 20 | Xác nhận nhận suất ăn từ bếp cho lớp (`meal-serving/receive`) | `WeeklyMenuPage` (thẻ `Nhận suất ăn của lớp`) | `WeeklyMenuBloc` | `GET /nutrition/meal-serving/daily`, `POST /nutrition/meal-serving/:id/receive` | **ĐẠT** — `nutrition_test.dart`, `TCH-05`, `ios_khoa_10_teacher_menu_serving_light.png` |
| 21 | Tạo, chỉnh sửa, xóa thông báo lớp học | `AnnouncementsPage`, `AnnouncementFormPage` (`/teacher/announcements`) | `AnnouncementsBloc`, `AnnouncementFormBloc` | `GET/POST/PUT/DELETE /class-communication/announcements` | **ĐẠT** — `announcements_test.dart`, `TCH-06` |
| 22 | Nhắn tin với phụ huynh trong lớp được phân công | `ConversationsPage`, `ChatThreadPage`, `ChatContactsPage` (`/teacher/chat`) | `ConversationsBloc`, `ChatThreadBloc`, `ChatContactsBloc` | `GET /chat/conversations`, `GET /chat/contacts`, `GET/POST /chat/conversations/:id/messages` | **ĐẠT** — `chat_test.dart`, `SEC-03` |
| 23 | Chấm công cá nhân (Check-in / Check-out) & xem bảng công tháng | `TimekeepingPage`, `TimesheetsPage` (`/teacher/timekeeping`, `/teacher/timesheets`) | `MyTimekeepingBloc`, `MyTimesheetsBloc` | `GET/POST /hr/my-timekeeping`, `GET /hr/my-timesheets` | **ĐẠT** — `staff_timekeeping_test.dart`, `TCH-06` |
| 24 | Xem lịch trực/phân công & thông báo nội bộ trường | `SchedulePage`, `InternalNoticesPage` (`/teacher/schedule`, `/teacher/internal-notices`) | `MyStaffingBloc`, `InternalNoticesBloc` | `GET /hr/my-staffing`, `GET /hr/internal-notices` | **ĐẠT** — `staff_timekeeping_test.dart`, gating `TenantModules.hrInternalAnyOf` |
| 25 | Xin nghỉ phép nhân sự & xem phiếu lương cá nhân (số tiền ẩn mặc định) | `StaffLeaveListPage`, `StaffLeaveFormPage`, `PayrollPage` (`/teacher/staff-leave`, `/teacher/payroll`) | `StaffLeaveListBloc`, `StaffLeaveFormBloc`, `MyPayrollBloc` | `GET/POST /hr/my-leaves`, `GET /hr/my-payroll` | **ĐẠT** — `staff_payroll_test.dart`, `PrivacyMask.money` ẩn toàn bộ thu nhập mặc định |
| 26 | **[Mới từ Khoa]** Xem & cập nhật hồ sơ cá nhân giáo viên (`GET/PUT /auth/me/profile`, thông tin hợp đồng/phòng ban/ngân hàng/lương che mặc định) + Đăng xuất tất cả thiết bị | `PersonalProfilePage`, `PersonalProfileEditPage`, `AccountPage` (`/account/profile`) | `PersonalProfileBloc`, `AuthBloc` | `GET/PUT /auth/me/profile`, `POST /auth/logout { all: true }` | **ĐẠT** — `personal_profile_test.dart`, `KHOA-01`, `KHOA-03`, `ios_khoa_12_teacher_personal_profile_light.png` |

---

## 2. Xác Minh Các Bất Biến Nghiệp Vụ & Bảo Mật Giáo Viên

1. **Giới hạn phạm vi lớp học (Classroom Scope):**
   - Giáo viên chỉ thấy lớp được phân công (`GET /classrooms`); không truy cập được danh sách học sinh, sổ chăm sóc hay điểm danh của lớp không phụ trách (`SEC-04`).
2. **Đơn xin nghỉ học của học sinh là CHỈ ĐỌC:**
   - Giáo viên xem danh sách để chủ động điểm danh nhưng không có hành động Duyệt/Từ chối (quyền thuộc Quản trị / Hiệu trưởng; backend trả `403`).
3. **Bảo vệ dữ liệu lương & hồ sơ HR:**
   - `PayrollPage` và khối `Tài khoản ngân hàng & lương` trên `PersonalProfilePage` che toàn bộ tiền lương, số tài khoản, CCCD/SĐT/Email mặc định; người dùng phải chủ động nhấn biểu tượng con mắt để xem tạm thời.
4. **Sửa triệt để lỗi P0 Backend `care-reports`:**
   - Đã loại bỏ xung đột `$set.tenantId` vs `$setOnInsert.tenantId` tại `backend/src/controllers/classroomCommunicationController.js:132`, được kiểm chứng qua cả Jest (`tests/saas/qaReportFixes.test.js`: 23/23 PASS) và Flutter live integration test (`TCH-03`).

**Kết luận kiểm toán luồng Giáo viên:** **26 / 26 luồng ĐẠT — 100% tương thích backend `Khoa`.**
