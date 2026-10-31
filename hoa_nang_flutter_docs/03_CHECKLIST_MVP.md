# DANH SÁCH CÔNG VIỆC MVP — HOA NẮNG MOBILE

> Dùng để tạo nhiệm vụ kỹ thuật và theo dõi bàn giao. Không đánh dấu đạt trước khi có minh chứng chạy thử và kiểm tra tuân thủ `02_RULE_CLEAN_ARCHITECTURE_FULL_BLOC.md`.

## Mốc 0 — Chuẩn bị backend và hợp đồng API (`feature/teacher-student-import`)

- [ ] M0-01: Chốt môi trường API thử nghiệm, tài khoản `parent`/`teacher` và dữ liệu lớp/con mẫu (triển khai trên máy chủ).
- [ ] M0-02: Rà soát quyền đọc từng học sinh, lớp, thông báo, học phí, lịch đón; chặn mọi truy cập ngoài quyền.
- [ ] M0-03: Rà soát phân quyền ở các phân hệ nội bộ, không cho gửi trạng thái duyệt từ máy khách.
- [ ] M0-04: Loại tài khoản mẫu có mật khẩu mặc định, cấu hình JWT bí mật và cổng an toàn.
- [x] M0-05: Xác nhận JSON request/response của mọi API P0 (`serializeStudent` mode `list` vs `detail`, mã lỗi `PARENT_STUDENT_NOT_LINKED`, `Idempotency-Key`).
- [ ] M0-06: Kiểm tra máy chủ hỗ trợ giao dịch MongoDB (Replica Set) và chỉ mục cần thiết.
- [ ] M0-07: Chuẩn bị sao lưu và bản phục hồi thử nghiệm.

## Mốc 1 — Khung Flutter chuẩn App Lớn và Đăng nhập

- [x] M1-01: `flutter create`, tạo đúng cấu trúc chuẩn `lib/app`, `lib/core`, `lib/shared`, `lib/features` theo `R02`.
- [x] M1-02: Chỉ cài gói tối thiểu: `flutter_bloc`, `equatable`, `dio`, `flutter_secure_storage`; thêm `bloc_test` trong `dev_dependencies`.
- [x] M1-03: Tạo `core/theme`, `shared/widgets` (`AppLoadingView`, `AppErrorView`, `AppEmptyView`, `ConfirmActionDialog`, `ChildSelectorBar`, `ClassroomSelectorBar`).
- [x] M1-04: Tạo `AppConfig` đọc `API_BASE_URL` theo môi trường.
- [x] M1-05: Tạo `ApiClient`, `AuthInterceptor`, `DioErrorMapper`, `TokenStorage` (mỗi file ≤ 200 dòng).
- [x] M1-06: Xây dựng phân hệ `features/auth`:
  - Tách riêng `LoginUseCase`, `GetCurrentUserUseCase`, `ChangePasswordUseCase`, `LogoutUseCase` (1 UseCase / 1 file ≤ 80 dòng).
  - Tách `login_bloc.dart`, `login_event.dart`, `login_state.dart` với đầy đủ chú thích `///` tiếng Việt.
  - Tách `login_page.dart` (`pages/`, ≤ 90 dòng) và `login_form.dart` (`forms/`, ≤ 200 dòng) cùng các `widgets/` nhập liệu con (≤ 130 dòng).
- [x] M1-07: Tạo `SessionBloc` khôi phục phiên bằng `GET /api/auth/me`, xử lý 401/403 và mã `PARENT_STUDENT_NOT_LINKED` đúng chuẩn.
- [x] M1-08: Điều hướng `Navigator` + `onGenerateRoute` tại `AppRouter` theo vai trò `parent` / `teacher` / `UnsupportedRolePage`.
- [x] M1-09: Đăng xuất xóa trạng thái nhạy cảm và stack điều hướng; đổi mật khẩu thành công buộc đăng nhập lại.
- [x] M1-10: Kiểm thử đơn vị & widget cho `auth` (`user_model_test.dart`, `login_bloc_test.dart`, `session_bloc_test.dart`, `login_page_test.dart`).

## Mốc 2 — MVP Phụ huynh (`parent`)

- [x] M2-01: Trang chủ phụ huynh (`RoleLandingPage` + `RoleShellForm` + `ParentDashboardForm`), đổi con qua `ChildSelectorBar`, áp dụng `requestGeneration` chống rò rỉ dữ liệu giữa các con.
- [x] M2-02: Hồ sơ con (`StudentDetailPage` + `StudentDetailForm` + `widgets/`), gọi `GET /api/students/:id` và `GET /api/students/:id/transfer-history`.
- [x] M2-03: Lịch sử điểm danh (`StudentAttendancePage` + `StudentAttendanceForm`), lọc theo `startDate`/`endDate` chuẩn múi giờ `Asia/Ho_Chi_Minh`.
- [x] M2-04: Đơn xin nghỉ (`LeaveRequestListPage` + `LeaveRequestListForm`, `CreateLeaveRequestPage` + `CreateLeaveRequestForm`), kiểm tra lý do 5–1000 ký tự và ngày học T2–T6.
- [x] M2-05: Học phí chỉ đọc (`StudentTuitionPage` + `StudentTuitionForm`, `InvoiceDetailPage` + `InvoiceDetailForm`), hiển thị rõ Phải thu / Đã thu / Còn nợ và lịch sử thanh toán.
- [x] M2-06: Lịch đón trẻ (`PickupListPage` + `PickupListForm`, `CreatePickupPage` + `CreatePickupForm`), chọn `pickerId` từ `authorizedPickers`, xác nhận trước khi gửi/hủy.
- [x] M2-07: Sổ chăm sóc & Thông báo lớp (`DailyCarePage` + `DailyCareForm`, `ClassAnnouncementsPage` + `ClassAnnouncementsForm`).
- [x] M2-08: Thông báo cá nhân (`NotificationListPage` + `NotificationListForm`) và Trang tài khoản (`ProfilePage` + `ProfileForm`, `ChangePasswordPage` + `ChangePasswordForm`).
- [x] M2-09: Kiểm thử phân quyền: parent A không xem dữ liệu con parent B; parent gọi `PUT /api/students/:id` nhận 403 đúng quy định (`student_detail_bloc_test.dart`).
- [x] M2-10: Kiểm thử đổi con liên tục, mất mạng, token hết hạn, biểu mẫu lỗi (`student_list_bloc_test.dart`, `session_bloc_test.dart`).

## Mốc 3 — MVP Giáo viên (`teacher`)

- [x] M3-01: Trang chủ giáo viên (`TeacherClassroomsPage` + `TeacherClassroomsForm`), hỗ trợ giáo viên phụ trách nhiều lớp.
- [x] M3-02: Danh sách học sinh theo lớp (`StudentListPage` + `StudentListForm`), tìm kiếm tên/mã `HS-YYYY-XXXXXX`, phân trang và cập nhật ghi chú học sinh (`notes`).
- [x] M3-03: Điểm danh hằng ngày (`ClassAttendancePage` + `ClassAttendanceForm` + `StudentAttendanceRow`), gửi hàng loạt (`POST /api/attendance/bulk`) và cập nhật lẻ (`PUT /api/attendance/:id`), chống gửi lặp.
- [x] M3-04: Báo cáo chăm sóc (`SaveCareReportPage` + `SaveCareReportForm`), hỗ trợ sổ chăm sóc cá nhân và sổ chăm sóc lớp kèm lưu ý riêng từng trẻ.
- [x] M3-05: Thông báo lớp (`CreateAnnouncementPage` + `CreateAnnouncementForm`) và xác nhận bàn giao đón trẻ (`PATCH /api/pickups/:id/confirm`).
- [x] M3-06: Kiểm thử giáo viên không xem và không ghi được dữ liệu của lớp không được phân công (`student_detail_bloc_test.dart`).
- [x] M3-07: Kiểm thử điểm danh cùng ngày, gửi lặp (409), mất mạng giữa lần gửi (`attendance_and_leave_bloc_test.dart`).

## Mốc 4 — Kiểm tra Quy chuẩn Mã nguồn, Chất lượng và Phát hành Nội bộ

- [x] M4-01: Rà soát toàn bộ file trong `lib/`: **không có bất kỳ `Cubit` nào**, 100% dùng `Bloc<Event, State>`.
- [x] M4-02: Rà soát toàn bộ `*_event.dart`, `*_state.dart`, `*_bloc.dart`: 100% có chú thích `///` tiếng Việt rõ ràng.
- [x] M4-03: Rà soát toàn bộ màn hình: 100% tách riêng `pages/*_page.dart` và `forms/*_form.dart` + `widgets/`.
- [x] M4-04: Kiểm tra số dòng từng file trong `lib/`: không file nào vượt trần tối đa quy định tại `R04` (`Page` ≤ 90, `Form` ≤ 200, `Widget` ≤ 130, `Bloc` ≤ 220, `UseCase` ≤ 80).
- [x] M4-05: Không còn dữ liệu giả trong bản dựng nội bộ.
- [x] M4-06: `dart format --set-exit-if-changed .`, `flutter analyze`, `flutter test` đạt 100% (46/46 kiểm thử đạt trên toàn bộ 15 phân hệ P0 + P1 + P2 + P3).
- [ ] M4-07: Thử thiết bị Android và iOS thực với máy chủ staging; không tràn bố cục trên màn nhỏ hoặc khi bật bàn phím.
- [x] M4-08: Xem xét bảo mật token (`flutter_secure_storage`), log (`AppBlocObserver` không in token/mật khẩu), dữ liệu sức khỏe, ảnh trẻ, lưu trữ.

## Mốc 5 — Mở rộng Giai đoạn P1 (Tăng giá trị sau P0)

- [x] P1-01: Phân hệ Nhắn tin Phụ huynh – Giáo viên (`lib/features/chat/`): Danh bạ liên hệ (`GET /api/chat/contacts`), danh sách hội thoại (`GET /api/chat/conversations`), mở hội thoại (`POST /api/chat/conversations`), xem/gửi tin nhắn (`GET/POST /api/chat/conversations/:id/messages`) và đánh dấu đã đọc (`PATCH /api/chat/conversations/:id/read`).
- [x] P1-02: Phân hệ Yêu cầu chỉnh sửa hồ sơ học sinh (`lib/features/profile_change/`): Xem danh sách yêu cầu và gửi yêu cầu cập nhật địa chỉ, dị ứng, bệnh lý, liên hệ khẩn cấp (`GET/POST /api/student-profile-change-requests`), xử lý mã `409 Conflict` khi đã có yêu cầu chờ duyệt.
- [x] P1-03: Phân hệ Phản hồi Phụ huynh & Đánh giá Giáo viên chủ nhiệm (`lib/features/feedback/`): Gửi & theo dõi phản hồi tới Ban giám hiệu (`GET/POST /api/parent-feedback`), tải ngữ cảnh kỳ đánh giá (`GET /api/parent-teacher-evaluations/context`) và gửi phiếu khảo sát 5 sao (`POST /api/parent-teacher-evaluations`).

## Mốc 6 — Mở rộng Giai đoạn P2 (Bảo vệ Trực cổng & Chấm công Nhân sự Nội bộ)

- [x] P2-01: Phân hệ Giao diện Bảo vệ Trực cổng (`lib/features/guard/`): Mở khóa vai trò `guard` trong `UserRole.isSupportedInMvp`, `RoleLandingPage` và `RoleShellForm`; bảng điều khiển trực cổng (`GET /api/guard/dashboard`), danh sách & ghi nhận khách vào trường (`GET/POST /api/guard/visitors`), xác nhận khách rời trường (`PATCH /api/guard/visitors/:id/check-out`), danh sách & báo cáo sự cố an ninh (`GET/POST /api/guard/incidents`).
- [x] P2-02: Phân hệ Chấm công & Đơn Chấm công bù cho Giáo viên và Bảo vệ (`lib/features/timekeeping/`): Tra cứu lịch sử ngày công cá nhân (`GET /api/timekeeping/me`), chấm công thủ công vào ca (`POST /api/timekeeping/check-in`), và gửi đơn xin chấm công bù / điều chỉnh giờ công (`POST /api/timekeeping/corrections`).

## Mốc 7 — Mở rộng Giai đoạn P3 (Thực đơn Dinh dưỡng & Hồ sơ Nghỉ phép / Phiếu lương Nhân sự)

- [x] P3-01: Phân hệ Thực đơn Tuần & Cảnh báo Dị ứng Lớp học (`lib/features/nutrition/`): Phụ huynh và Giáo viên tra cứu thực đơn tuần theo lớp (`GET /api/nutrition/menus`, `GET /api/nutrition/menus/:id`); Giáo viên xem danh sách cảnh báo dị ứng & bệnh lý dinh dưỡng của trẻ trong lớp (`GET /api/nutrition/classrooms/:id/dietary-alerts`).
- [x] P3-02: Phân hệ Nhân sự Cá nhân: Đơn nghỉ phép & Phiếu lương (`lib/features/staff_hr/`): Giáo viên và Bảo vệ xem lịch sử đơn xin nghỉ phép (`GET /api/hr/my-leave-requests`), gửi đơn xin nghỉ phép mới (`POST /api/hr/leave-requests`) và tra cứu phiếu lương cá nhân chỉ đọc theo kỳ (`GET /api/hr/my-payroll`).
