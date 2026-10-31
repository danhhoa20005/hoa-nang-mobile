# QUY TẮC LẬP TRÌNH BẮT BUỘC — CLEAN ARCHITECTURE + FULL BLOC (CHUẨN APP LỚN)

> **Phạm vi áp dụng**: Toàn bộ mã nguồn Dart/Flutter của dự án **Hoa Nắng Mobile**.  
> **Máy chủ tham chiếu**: `Loc5783/school-management-api` — nhánh `feature/teacher-student-import` (`d8ad4b4`).  
> **Nguyên tắc cốt lõi**:
> 1. **Clean Architecture (`presentation → domain ← data`)** tách theo từng tính năng (`feature-first`).
> 2. **Full `Bloc<Event, State>` 100%** — **TUYỆT ĐỐI CẤM `Cubit`**.
> 3. **Ghi chú (`///`) tiếng Việt rõ ràng** cho mọi `Event`, `State`, `Bloc handler`, `UseCase` và `Repository`.
> 4. **Không để 1 file đảm nhiệm quá nhiều dòng** — tuân thủ nghiêm ngặt trần số dòng (LOC) của từng loại file.
> 5. **Bắt buộc tách cả `Page` lẫn `Form` (và `Widgets` con)** trong tầng `presentation` để mã dễ đọc, dễ bảo trì và dễ kiểm thử.
> 6. **Không có "ghost package"** — chỉ dùng các gói đã khai báo và được phép trong MVP.

---

## R01. Kiến trúc 3 tầng chuẩn App Lớn (`presentation → domain ← data`)

Dự án bắt buộc chia theo từng tính năng độc lập (`feature-first`), mỗi tính năng đều tuân theo luồng phụ thuộc một chiều hướng vào `domain`:

```text
presentation  ─────────────────>  domain  <─────────────────  data
  ├─ bloc/                          ├─ entities/                ├─ datasources/
  │   ├─ *_bloc.dart                ├─ repositories/            ├─ models/
  │   ├─ *_event.dart               └─ usecases/                └─ repositories/
  │   └─ *_state.dart
  ├─ pages/
  │   └─ *_page.dart       (Chỉ tạo BlocProvider + Route args + khung Scaffold)
  ├─ forms/
  │   └─ *_form.dart       (Lắng nghe Bloc, quản lý biểu mẫu/bố cục chính, phát Event)
  └─ widgets/
      └─ *_widget.dart     (Các thành phần giao diện nhỏ, tách biệt, tái sử dụng)

composition root (lib/app/app_dependencies.dart) khởi tạo và tiêm phụ thuộc từ ngoài vào.
```

### Quy tắc phụ thuộc giữa các tầng
1. **Tầng `domain` (Dart thuần 100%)**:
   - Chỉ chứa `entities/` (bất biến, kế thừa `Equatable`), `repositories/` (abstract interface), `usecases/` (mỗi tác vụ nghiệp vụ 1 file riêng).
   - **CẤM** import `package:flutter/...`, `dio`, `flutter_secure_storage`, JSON map hoặc bất kỳ file nào từ `data` hay `presentation`.
2. **Tầng `data`**:
   - Chứa `models/` (`fromJson`, `toJson`, `toEntity`), `datasources/` (`RemoteDataSource` gọi `ApiClient`, `LocalDataSource` gọi bộ nhớ an toàn), và `repositories/` (`*RepositoryImpl` triển khai interface của `domain`).
   - Được phép import `domain` và `core`; **CẤM** import `presentation`.
3. **Tầng `presentation`**:
   - Chứa `bloc/`, `pages/`, `forms/`, `widgets/`.
   - Chỉ giao tiếp với `domain` (qua `UseCase` hoặc `Repository` trừu tượng được tiêm vào `Bloc`).
   - **CẤM** import trực tiếp `dio`, `flutter_secure_storage`, `Model` của tầng `data` hoặc `RemoteDataSource`.
4. **Tầng `core` & `shared`**:
   - `core/` chỉ chứa hạ tầng kỹ thuật dùng chung toàn app (`config`, `network`, `error`, `storage`, `theme`, `constants`, `utils`).
   - `shared/` chỉ chứa các widget giao diện chung (`AppLoadingView`, `AppErrorView`, `AppEmptyView`, `ConfirmDialog`, `ChildSelectorBar`, `ClassroomSelectorBar`).
   - **CẤM** tạo `BaseBloc`, `BaseRepository`, `BaseUseCase` khổng lồ bắt mọi tính năng kế thừa.

---

## R02. Cấu trúc thư mục chuẩn Flutter (Standard Large-App Directory Structure)

Toàn bộ mã nguồn trong `lib/` và `test/` phải tổ chức đúng theo cây thư mục chuẩn dưới đây (đối chiếu từ hợp đồng API nhánh `feature/teacher-student-import`):

```text
lib/
├── main.dart                                      # Điểm vào ứng dụng, gọi bootstrap()
├── bootstrap.dart                                 # Khởi tạo AppBlocObserver, ErrorWidget, AppDependencies
├── app/
│   ├── app.dart                                   # HoaNangApp (MaterialApp + MultiRepositoryProvider + MultiBlocProvider)
│   ├── app_dependencies.dart                      # Khởi tạo thủ công ApiClient, DataSources, Repositories, UseCases
│   ├── router/
│   │   ├── app_router.dart                        # onGenerateRoute điều hướng theo RouteSettings & vai trò
│   │   ├── app_routes.dart                        # Hằng số đường dẫn (Route names)
│   │   └── role_landing_page.dart                 # Điều hướng Parent / Teacher / UnsupportedRolePage
│   └── session/
│       ├── session_bloc.dart                      # Bloc quản lý phiên toàn cục (/api/auth/me, 401, logout)
│       ├── session_event.dart                     # Sự kiện phiên (có ghi chú /// đầy đủ)
│       └── session_state.dart                     # Trạng thái phiên (unauthenticated, authenticating, authenticated)
├── core/
│   ├── config/
│   │   └── app_config.dart                        # Đọc biến môi trường API_BASE_URL (--dart-define)
│   ├── constants/
│   │   ├── api_endpoints.dart                     # Đường dẫn API chuẩn từ backend Node.js
│   │   └── app_strings.dart                       # Chuỗi thông báo tiếng Việt dùng chung
│   ├── error/
│   │   ├── app_exception.dart                     # AppException (code, userMessage, statusCode, technicalCause)
│   │   └── dio_error_mapper.dart                  # Ánh xạ DioException & HTTP 400/401/403/404/409/422/429/5xx
│   ├── network/
│   │   ├── api_client.dart                        # Quản lý Dio duy nhất, timeout, header chuẩn
│   │   ├── auth_interceptor.dart                  # Tự động gắn Bearer token & phát sự kiện khi gặp 401
│   │   └── idempotency_key_generator.dart         # Sinh khóa chống trùng (16-128 ký tự) cho các API yêu cầu
│   ├── storage/
│   │   └── token_storage.dart                     # Lưu/đọc/xóa JWT bằng flutter_secure_storage
│   ├── theme/
│   │   ├── app_colors.dart                        # Bảng màu chuẩn trường mầm non Hoa Nắng
│   │   ├── app_spacing.dart                       # Khoảng cách, bo góc, kích thước vùng chạm
│   │   ├── app_text_styles.dart                   # Kiểu chữ co giãn hỗ trợ tiếng Việt
│   │   └── app_theme.dart                         # ThemeData sáng/tối
│   └── utils/
│       ├── school_date_utils.dart                 # Xử lý ngày chuẩn múi giờ nhà trường (Asia/Ho_Chi_Minh, YYYY-MM-DD)
│       └── validators.dart                        # Kiểm tra định dạng đầu vào cơ bản (SĐT, mật khẩu 8-72 ký tự...)
├── shared/
│   ├── models/
│   │   └── paginated_result.dart                  # Thực thể phân trang chung (page, limit, total, totalPages, items)
│   └── widgets/
│       ├── app_empty_view.dart                    # Trạng thái danh sách rỗng
│       ├── app_error_view.dart                    # Trạng thái lỗi kèm nút "Thử lại"
│       ├── app_loading_view.dart                  # Trạng thái đang tải
│       ├── child_selector_bar.dart                # Thanh chọn con cho Phụ huynh có nhiều trẻ liên kết
│       ├── classroom_selector_bar.dart            # Thanh chọn lớp cho Giáo viên phụ trách nhiều lớp
│       └── confirm_action_dialog.dart             # Hộp thoại xác nhận trước thao tác quan trọng (hủy đón, điểm danh...)
└── features/
    ├── auth/                                      # [CORE] Đăng nhập, khôi phục phiên, đổi mật khẩu, tài khoản
    │   ├── data/
    │   │   ├── datasources/
    │   │   │   └── auth_remote_data_source.dart   # POST /api/auth/login, GET /api/auth/me, POST /api/auth/me/password
    │   │   ├── models/
    │   │   │   ├── login_request_model.dart
    │   │   │   ├── login_response_model.dart
    │   │   │   └── user_model.dart
    │   │   └── repositories/
    │   │       └── auth_repository_impl.dart
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   └── user.dart
    │   │   ├── repositories/
    │   │   │   └── auth_repository.dart
    │   │   └── usecases/
    │   │       ├── login_usecase.dart
    │   │       ├── get_current_user_usecase.dart
    │   │       ├── change_password_usecase.dart
    │   │       └── logout_usecase.dart
    │   └── presentation/
    │       ├── bloc/
    │       │   ├── login/
    │       │   │   ├── login_bloc.dart
    │       │   │   ├── login_event.dart
    │       │   │   └── login_state.dart
    │       │   └── change_password/
    │       │       ├── change_password_bloc.dart
    │       │       ├── change_password_event.dart
    │       │       └── change_password_state.dart
    │       ├── pages/
    │       │   ├── login_page.dart                # Cung cấp LoginBloc -> gọi LoginForm
    │       │   ├── change_password_page.dart      # Cung cấp ChangePasswordBloc -> gọi ChangePasswordForm
    │       │   ├── profile_page.dart              # Trang tài khoản cá nhân
    │       │   └── unsupported_role_page.dart     # Màn hình chặn các vai trò ngoài MVP (guard, hr, chef...)
    │       ├── forms/
    │       │   ├── login_form.dart                # Biểu mẫu đăng nhập + BlocConsumer<LoginBloc, LoginState>
    │       │   ├── change_password_form.dart      # Biểu mẫu đổi mật khẩu
    │       │   └── profile_form.dart              # Nội dung thông tin tài khoản & nút đăng xuất
    │       └── widgets/
    │           ├── login_header_logo.dart
    │           ├── username_input_field.dart
    │           ├── password_input_field.dart
    │           └── login_submit_button.dart
    │
    ├── students/                                  # [PAR/TEA] Danh sách học sinh, hồ sơ chi tiết, lịch sử chuyển lớp
    │   ├── data/
    │   │   ├── datasources/
    │   │   │   └── student_remote_data_source.dart # GET /api/students, GET /api/students/:id, GET /:id/transfer-history
    │   │   ├── models/
    │   │   │   ├── student_summary_model.dart     # Ánh xạ mode 'list' của serializeStudent
    │   │   │   ├── student_detail_model.dart      # Ánh xạ mode 'detail' theo role parent/teacher
    │   │   │   ├── authorized_picker_model.dart
    │   │   │   ├── health_info_model.dart         # Dị ứng (allergies), bệnh lý (disease), liên hệ khẩn cấp
    │   │   │   └── transfer_history_model.dart
    │   │   └── repositories/
    │   │       └── student_repository_impl.dart
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   ├── student_summary.dart
    │   │   │   ├── student_detail.dart
    │   │   │   ├── authorized_picker.dart
    │   │   │   ├── student_health_info.dart
    │   │   │   └── student_transfer_record.dart
    │   │   ├── repositories/
    │   │   │   └── student_repository.dart
    │   │   └── usecases/
    │   │       ├── get_students_usecase.dart
    │   │       ├── get_student_detail_usecase.dart
    │   │       ├── update_student_teacher_note_usecase.dart
    │   │       └── get_student_transfer_history_usecase.dart
    │   └── presentation/
    │       ├── bloc/
    │       │   ├── student_list/
    │       │   │   ├── student_list_bloc.dart
    │       │   │   ├── student_list_event.dart
    │       │   │   └── student_list_state.dart
    │       │   └── student_detail/
    │       │       ├── student_detail_bloc.dart
    │       │       ├── student_detail_event.dart
    │       │       └── student_detail_state.dart
    │       ├── pages/
    │       │   ├── student_list_page.dart
    │       │   └── student_detail_page.dart
    │       ├── forms/
    │       │   ├── student_list_form.dart         # Bộ lọc tìm kiếm, phân trang và danh sách học sinh
    │       │   └── student_detail_form.dart       # Hiển thị hồ sơ con & ghi chú của giáo viên
    │       └── widgets/
    │           ├── student_card.dart
    │           ├── student_basic_info_section.dart
    │           ├── student_health_alert_section.dart
    │           ├── authorized_pickers_section.dart
    │           └── transfer_history_section.dart
    │
    ├── classrooms/                                # [TEA] Danh sách lớp được phân công & thống kê lớp
    │   ├── data/
    │   │   ├── datasources/
    │   │   │   └── classroom_remote_data_source.dart # GET /api/classrooms, GET /api/classrooms/:id
    │   │   ├── models/
    │   │   │   └── classroom_model.dart
    │   │   └── repositories/
    │   │       └── classroom_repository_impl.dart
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   └── classroom.dart
    │   │   ├── repositories/
    │   │   │   └── classroom_repository.dart
    │   │   └── usecases/
    │   │       ├── get_assigned_classrooms_usecase.dart
    │   │       └── get_classroom_detail_usecase.dart
    │   └── presentation/
    │       ├── bloc/
    │       │   ├── classroom_bloc.dart
    │       │   ├── classroom_event.dart
    │       │   └── classroom_state.dart
    │       ├── pages/
    │       │   └── teacher_classrooms_page.dart
    │       ├── forms/
    │       │   └── teacher_classrooms_form.dart
    │       └── widgets/
    │           └── classroom_summary_card.dart
    │
    ├── attendance/                                # [PAR/TEA] Lịch sử điểm danh, điểm danh lớp hằng ngày, đơn xin nghỉ
    │   ├── data/
    │   │   ├── datasources/
    │   │   │   └── attendance_remote_data_source.dart # /api/attendance/* & /api/attendance/leave-requests
    │   │   ├── models/
    │   │   │   ├── attendance_record_model.dart
    │   │   │   ├── bulk_attendance_request_model.dart
    │   │   │   ├── leave_request_model.dart
    │   │   │   └── create_leave_request_model.dart
    │   │   └── repositories/
    │   │       └── attendance_repository_impl.dart
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   ├── attendance_record.dart
    │   │   │   ├── attendance_draft_item.dart
    │   │   │   └── student_leave_request.dart
    │   │   ├── repositories/
    │   │   │   └── attendance_repository.dart
    │   │   └── usecases/
    │   │       ├── get_student_attendance_usecase.dart
    │   │       ├── get_class_attendance_usecase.dart
    │   │       ├── submit_bulk_attendance_usecase.dart
    │   │       ├── update_attendance_record_usecase.dart
    │   │       ├── get_leave_requests_usecase.dart
    │   │       └── create_leave_request_usecase.dart
    │   └── presentation/
    │       ├── bloc/
    │       │   ├── student_attendance/            # Bloc xem lịch sử điểm danh của 1 trẻ (Phụ huynh)
    │       │   │   ├── student_attendance_bloc.dart
    │       │   │   ├── student_attendance_event.dart
    │       │   │   └── student_attendance_state.dart
    │       │   ├── class_attendance/              # Bloc điểm danh theo lớp (Giáo viên)
    │       │   │   ├── class_attendance_bloc.dart
    │       │   │   ├── class_attendance_event.dart
    │       │   │   └── class_attendance_state.dart
    │       │   └── leave_request/                 # Bloc tạo & xem danh sách đơn xin nghỉ
    │       │       ├── leave_request_bloc.dart
    │       │       ├── leave_request_event.dart
    │       │       └── leave_request_state.dart
    │       ├── pages/
    │       │   ├── student_attendance_page.dart
    │       │   ├── class_attendance_page.dart
    │       │   ├── leave_request_list_page.dart
    │       │   └── create_leave_request_page.dart
    │       ├── forms/
    │       │   ├── student_attendance_form.dart
    │       │   ├── class_attendance_form.dart
    │       │   ├── leave_request_list_form.dart
    │       │   └── create_leave_request_form.dart
    │       └── widgets/
    │           ├── attendance_date_filter_bar.dart
    │           ├── attendance_status_badge.dart
    │           ├── student_attendance_row.dart
    │           └── leave_request_card.dart
    │
    ├── daily_care/                                # [PAR/TEA] Sổ chăm sóc hằng ngày & Thông báo lớp
    │   ├── data/
    │   │   ├── datasources/
    │   │   │   └── daily_care_remote_data_source.dart # /api/students/:id/daily-reports & /api/class-communication/*
    │   │   ├── models/
    │   │   │   ├── student_daily_report_model.dart
    │   │   │   ├── class_care_report_model.dart
    │   │   │   └── classroom_announcement_model.dart
    │   │   └── repositories/
    │   │       └── daily_care_repository_impl.dart
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   ├── student_daily_report.dart
    │   │   │   ├── class_care_report.dart
    │   │   │   └── classroom_announcement.dart
    │   │   ├── repositories/
    │   │   │   └── daily_care_repository.dart
    │   │   └── usecases/
    │   │       ├── get_student_daily_reports_usecase.dart
    │   │       ├── save_student_daily_report_usecase.dart
    │   │       ├── get_class_care_reports_usecase.dart
    │   │       ├── save_class_care_report_usecase.dart
    │   │       ├── get_class_announcements_usecase.dart
    │   │       └── create_class_announcement_usecase.dart
    │   └── presentation/
    │       ├── bloc/
    │       │   ├── care_report/
    │       │   │   ├── care_report_bloc.dart
    │       │   │   ├── care_report_event.dart
    │       │   │   └── care_report_state.dart
    │       │   └── class_announcement/
    │       │       ├── class_announcement_bloc.dart
    │       │       ├── class_announcement_event.dart
    │       │       └── class_announcement_state.dart
    │       ├── pages/
    │       │   ├── daily_care_page.dart
    │       │   ├── save_care_report_page.dart
    │       │   ├── class_announcements_page.dart
    │       │   └── create_announcement_page.dart
    │       ├── forms/
    │       │   ├── daily_care_form.dart
    │       │   ├── save_care_report_form.dart
    │       │   ├── class_announcements_form.dart
    │       │   └── create_announcement_form.dart
    │       └── widgets/
    │           ├── care_metric_card.dart          # Hiển thị Ăn / Ngủ / Sức khỏe / Hoạt động
    │           ├── student_private_note_field.dart
    │           └── announcement_item_card.dart
    │
    ├── pickup/                                    # [PAR/TEA] Đăng ký, hủy và xác nhận lịch đón trẻ
    │   ├── data/
    │   │   ├── datasources/
    │   │   │   └── pickup_remote_data_source.dart # GET/POST /api/pickups, PATCH /:id/cancel, PATCH /:id/confirm
    │   │   ├── models/
    │   │   │   ├── pickup_record_model.dart
    │   │   │   └── create_pickup_request_model.dart
    │   │   └── repositories/
    │   │       └── pickup_repository_impl.dart
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   └── pickup_record.dart
    │   │   ├── repositories/
    │   │   │   └── pickup_repository.dart
    │   │   └── usecases/
    │   │       ├── get_pickup_records_usecase.dart
    │   │       ├── create_pickup_record_usecase.dart
    │   │       ├── cancel_pickup_record_usecase.dart
    │   │       └── confirm_pickup_record_usecase.dart
    │   └── presentation/
    │       ├── bloc/
    │       │   ├── pickup_bloc.dart
    │       │   ├── pickup_event.dart
    │       │   └── pickup_state.dart
    │       ├── pages/
    │       │   ├── pickup_list_page.dart
    │       │   └── create_pickup_page.dart
    │       ├── forms/
    │       │   ├── pickup_list_form.dart
    │       │   └── create_pickup_form.dart
    │       └── widgets/
    │           ├── authorized_picker_selector.dart
    │           ├── pickup_record_card.dart
    │           └── pickup_confirm_sheet.dart
    │
    ├── tuition/                                   # [PAR] Tra cứu học phí, lịch sử thanh toán & điều chỉnh (Chỉ đọc)
    │   ├── data/
    │   │   ├── datasources/
    │   │   │   └── tuition_remote_data_source.dart # GET /api/finance/tuition/student/:id, /payment/invoice/:id...
    │   │   ├── models/
    │   │   │   ├── tuition_invoice_model.dart
    │   │   │   ├── payment_record_model.dart
    │   │   │   └── invoice_adjustment_model.dart
    │   │   └── repositories/
    │   │       └── tuition_repository_impl.dart
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   ├── tuition_invoice.dart
    │   │   │   ├── payment_record.dart
    │   │   │   └── invoice_adjustment.dart
    │   │   ├── repositories/
    │   │   │   └── tuition_repository.dart
    │   │   └── usecases/
    │   │       ├── get_student_tuition_usecase.dart
    │   │       ├── get_invoice_payments_usecase.dart
    │   │       └── get_invoice_adjustments_usecase.dart
    │   └── presentation/
    │       ├── bloc/
    │       │   ├── tuition_bloc.dart
    │       │   ├── tuition_event.dart
    │       │   └── tuition_state.dart
    │       ├── pages/
    │       │   ├── student_tuition_page.dart
    │       │   └── invoice_detail_page.dart
    │       ├── forms/
    │       │   ├── student_tuition_form.dart
    │       │   └── invoice_detail_form.dart
    │       └── widgets/
    │           ├── tuition_summary_banner.dart    # Phân biệt rõ Phải thu / Đã thu / Còn nợ
    │           ├── invoice_card.dart
    │           └── payment_history_list.dart
    │
    └── notifications/                             # [PAR/TEA] Danh sách thông báo cá nhân & đánh dấu đã đọc
        ├── data/
        │   ├── datasources/
        │   │   └── notification_remote_data_source.dart # GET /api/notifications, PATCH /:id/read, PATCH /read-all
        │   ├── models/
        │   │   └── app_notification_model.dart
        │   └── repositories/
        │       └── notification_repository_impl.dart
        ├── domain/
        │   ├── entities/
        │   │   └── app_notification.dart
        │   ├── repositories/
        │   │   └── notification_repository.dart
        │   └── usecases/
        │       ├── get_notifications_usecase.dart
        │       ├── mark_notification_read_usecase.dart
        │       └── mark_all_notifications_read_usecase.dart
        └── presentation/
            ├── bloc/
            │   ├── notification_bloc.dart
            │   ├── notification_event.dart
            │   └── notification_state.dart
            ├── pages/
            │   └── notification_list_page.dart
            ├── forms/
            │   └── notification_list_form.dart
            └── widgets/
                └── notification_tile.dart
```

---

## R03. Quy tắc Bắt buộc dùng cả `Page` lẫn `Form` (`Page` + `Form` + `Widgets` Pattern)

Để tránh lỗi `ProviderNotFoundException` và chấm dứt tình trạng một file màn hình gánh hàng trăm dòng vừa tạo Bloc vừa dựng giao diện, **mọi màn hình bắt buộc tách thành 3 cấp độ file rõ ràng**:

### 1. `Page` (`presentation/pages/*_page.dart`) — Điểm vào & Khởi tạo Bloc
- **Trách nhiệm duy nhất**:
  1. Nhận tham số từ `RouteSettings` (ví dụ: `studentId`, `classroomId`, `initialDate`).
  2. Khởi tạo `BlocProvider` (hoặc `MultiBlocProvider`), lấy các `UseCase` từ `AppDependencies` / `RepositoryProvider` truyền vào `Bloc` và phát sự kiện khởi tạo đầu tiên (nếu có).
  3. Trả về khung `Scaffold` cơ bản (hoặc chuyển trực tiếp) chứa `*Form`.
- **Điều cấm trong `Page`**:
  - **CẤM** đặt `BlocBuilder`, `BlocListener`, `BlocConsumer` dài dòng trong `Page`.
  - **CẤM** khai báo `TextEditingController`, `FocusNode`, `ScrollController` hay các hàm dựng giao diện phức tạp trong `Page`.

### 2. `Form` (`presentation/forms/*_form.dart`) — Điều phối Trạng thái & Biểu mẫu
- **Trách nhiệm duy nhất**:
  1. Đặt `BlocListener` (xử lý điều hướng, hiển thị `SnackBar` lỗi/thành công, mở hộp thoại) và `BlocBuilder` / `BlocSelector` (dựng giao diện theo trạng thái).
  2. Quản lý bố cục chính của màn hình, các trường nhập liệu (biểu mẫu đăng nhập, đổi mật khẩu, tạo đơn nghỉ, đăng ký đón trẻ, điểm danh lớp, bộ lọc tra cứu) và gửi `Event` vào `Bloc` qua `context.read<FeatureBloc>().add(...)`.
  3. Lắp ghép các widget con từ thư mục `presentation/widgets/`.
- **Lưu ý**: Ngay cả màn hình danh sách có bộ lọc/tương tác (như chọn con, chọn ngày điểm danh, lọc trạng thái đơn nghỉ), phần thân tương tác với `Bloc` vẫn đặt trong `forms/*_form.dart` để đồng nhất cấu trúc `Page → Form → Widgets` trên toàn dự án.

### 3. `Widgets` (`presentation/widgets/*.dart`) — Thành phần Giao diện Nhỏ
- Mỗi khu vực giao diện có tên gọi riêng (ví dụ: thẻ học sinh, hàng điểm danh, khung chọn người đón, bảng tóm tắt học phí) phải tách thành một widget độc lập trong `widgets/`.
- Ưu tiên dùng `BlocSelector<FeatureBloc, FeatureState, SubState>` cho từng trường nhập hoặc nút bấm để chỉ dựng lại đúng widget con khi trường dữ liệu liên quan thay đổi.

---

## R04. Giới hạn Số dòng Mỗi File — Không để 1 File đảm nhiệm quá nhiều dòng

Nghiêm cấm tạo "God file" (file làm quá nhiều việc hoặc dài hàng trăm/nghìn dòng). Mọi file Dart trong dự án phải tuân thủ **bảng giới hạn số dòng (LOC - tính cả dòng trống và chú thích)**:

| Loại file | Đường dẫn chuẩn | Ngưỡng khuyến nghị | Trần tối đa (Hard Limit) | Cách tách bắt buộc khi vượt ngưỡng |
|---|---|---|---|---|
| **Page** | `presentation/pages/*_page.dart` | 35 – 65 dòng | **90 dòng** | Chuyển toàn bộ `BlocConsumer` và giao diện sang `forms/*_form.dart`. |
| **Form** | `presentation/forms/*_form.dart` | 80 – 150 dòng | **200 dòng** | Tách từng cụm trường nhập, bộ lọc hoặc khu vực hiển thị thành các file trong `widgets/`. |
| **Widget con** | `presentation/widgets/*.dart` | 40 – 90 dòng | **130 dòng** | Mỗi file chỉ chứa 1 widget public; tách phần tử con thành widget riêng nếu phức tạp. |
| **Bloc** | `presentation/bloc/*_bloc.dart` | 80 – 160 dòng | **220 dòng** | Không gộp nhiều nghiệp vụ khác nhau vào 1 Bloc; tách thành các Bloc theo trách nhiệm (VD: `StudentListBloc` ≠ `StudentDetailBloc`). |
| **Event** | `presentation/bloc/*_event.dart` | 50 – 120 dòng | **160 dòng** | Chỉ chứa các sự kiện của đúng 1 Bloc kèm chú thích `///` chuẩn. |
| **State** | `presentation/bloc/*_state.dart` | 50 – 110 dòng | **150 dòng** | Nếu state có đối tượng con phức tạp, tách value object sang `domain/entities/`. |
| **UseCase** | `domain/usecases/*_usecase.dart` | 25 – 55 dòng | **80 dòng** | **Mỗi file CHỈ chứa đúng 1 UseCase** và lớp `*Params` đi kèm của nó. |
| **Entity** | `domain/entities/*.dart` | 30 – 80 dòng | **120 dòng** | **Mỗi file 1 Entity**; tách các thực thể con (`AuthorizedPicker`, `AllergyItem`...) ra file riêng. |
| **Model** | `data/models/*_model.dart` | 50 – 110 dòng | **160 dòng** | **Mỗi file 1 Model**; tách Request Model và Response Model thành các file riêng. |
| **DataSource / RepoImpl** | `data/datasources/*`, `data/repositories/*` | 80 – 150 dòng | **200 dòng** | Tách theo đúng phân hệ nghiệp vụ; dùng hàm ánh xạ lỗi chung từ `core/error/`. |

### Quy tắc "1 File = 1 Trách nhiệm duy nhất"
1. **CẤM** đặt 2 `UseCase`, 2 `Page`, 2 `Form`, hoặc nhiều `Model` lớn trong cùng một file `.dart`.
2. **CẤM** gộp `*_bloc.dart`, `*_event.dart`, `*_state.dart` vào chung 1 file. Bắt buộc tách thành 3 file riêng biệt.
3. **CẤM** tạo các file túi rác như `utils.dart`, `helpers.dart`, `common_widgets.dart` chứa hàng chục hàm/widget không liên quan.

---

## R05. Full BLoC, CẤM Cubit, và Chuẩn Ghi chú (`///`) Rõ ràng cho Event / State / Bloc

### 1. Chỉ dùng `Bloc<Event, State>`, tuyệt đối không dùng `Cubit`
- **Bắt buộc**: Mọi thay đổi trạng thái (đăng nhập, chọn con, chọn lớp, gõ biểu mẫu, đổi tab/bộ lọc, tải dữ liệu, phân trang, gửi dữ liệu) đều phải phát `Event` vào `Bloc<Event, State>` và xử lý qua `on<EventName>(_onEventName)`.
- **CẤM tuyệt đối**: `Cubit`, `Provider`, `Riverpod`, `GetX`, `MobX`, `ChangeNotifier`, `ValueNotifier` cho trạng thái nghiệp vụ, hoặc dùng `setState()` để lưu dữ liệu nghiệp vụ/trạng thái biểu mẫu.
- Chỉ được dùng `StatefulWidget` khi bắt buộc quản lý vòng đời `TextEditingController`, `FocusNode`, `ScrollController`, `AnimationController` và phải `dispose()` đầy đủ; giá trị nghiệp vụ vẫn phải đồng bộ qua `Event` vào `Bloc`.

### 2. Quy chuẩn Ghi chú (`///`) Tiếng Việt Bắt buộc cho mọi `Event`, `State`, `Bloc`
Mọi `Event`, `State` và hàm xử lý trong `Bloc` **bắt buộc có doc comment `///` bằng tiếng Việt rõ ràng** theo đúng cấu trúc sau:

- **Đối với mỗi `Event` trong `*_event.dart`**, chú thích `///` phải nêu rõ đủ 3 thông tin:
  1. **[Nguồn kích hoạt]**: Được gửi từ `Form` / `Widget` nào và khi người dùng/hệ thống thao tác gì.
  2. **[Dữ liệu truyền vào]**: Ý nghĩa và ràng buộc của các tham số (nếu có).
  3. **[Kết quả mong đợi]**: `Bloc` sẽ gọi `UseCase` nào và chuyển `State` sang trạng thái gì.
- **Đối với `State` trong `*_state.dart`**, chú thích `///` phải giải thích ý nghĩa từng trường, đặc biệt là khóa phạm vi (`studentId`, `classroomId`, `requestGeneration`) và phân biệt trạng thái tải (`loadStatus`) với trạng thái gửi (`submissionStatus`).
- **Đối với mỗi hàm `_on<EventName>` trong `*_bloc.dart`**, chú thích `///` phải nêu rõ các bước kiểm tra đầu vào, cơ chế chống gửi trùng (`isSubmitting`), chống ghi đè kết quả cũ (`requestGeneration` / `emit.isDone`) và cách xử lý lỗi `AppException`.

### 3. Mẫu chuẩn mực 5 file (`Event` + `State` + `Bloc` + `Page` + `Form`)

#### File 1: `lib/features/auth/presentation/bloc/login/login_event.dart`
```dart
import 'package:equatable/equatable.dart';

/// Tập hợp toàn bộ sự kiện của luồng Đăng nhập ([LoginBloc]).
///
/// Mọi thao tác trên [LoginForm] phải phát sự kiện kế thừa từ lớp này,
/// tuyệt đối không xử lý nghiệp vụ trực tiếp trên giao diện.
sealed class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => [];
}

/// Sự kiện phát ra khi người dùng thay đổi nội dung ô Tên đăng nhập trên [LoginForm].
///
/// - **Dữ liệu**: [username] là chuỗi người dùng vừa nhập.
/// - **Kết quả**: Cập nhật [LoginState.username] và xóa thông báo lỗi cũ (nếu có).
final class LoginUsernameChanged extends LoginEvent {
  const LoginUsernameChanged(this.username);

  /// Tên đăng nhập người dùng vừa gõ vào ô nhập liệu.
  final String username;

  @override
  List<Object?> get props => [username];
}

/// Sự kiện phát ra khi người dùng thay đổi nội dung ô Mật khẩu trên [LoginForm].
///
/// - **Dữ liệu**: [password] là mật khẩu hiện tại trong ô nhập.
/// - **Kết quả**: Cập nhật [LoginState.password] và xóa thông báo lỗi cũ (nếu có).
final class LoginPasswordChanged extends LoginEvent {
  const LoginPasswordChanged(this.password);

  /// Mật khẩu người dùng vừa gõ vào ô nhập liệu.
  final String password;

  @override
  List<Object?> get props => [password];
}

/// Sự kiện phát ra khi người dùng nhấn biểu tượng Ẩn/Hiện mật khẩu trên [LoginForm].
///
/// - **Kết quả**: Đảo trạng thái [LoginState.isPasswordObscured].
final class LoginPasswordVisibilityToggled extends LoginEvent {
  const LoginPasswordVisibilityToggled();
}

/// Sự kiện phát ra khi người dùng nhấn nút "Đăng nhập" trên [LoginForm].
///
/// - **Điều kiện chặn**: Bỏ qua nếu [LoginState.status] đang là [LoginSubmissionStatus.submitting].
/// - **Kết quả**: Gọi [LoginUseCase] tới `POST /api/auth/login`. Nếu thành công thì phát
///   [LoginSubmissionStatus.success] kèm thực thể [User]; nếu thất bại (401/403/mất mạng)
///   thì phát [LoginSubmissionStatus.failure] kèm thông báo tiếng Việt.
final class LoginSubmitted extends LoginEvent {
  const LoginSubmitted();
}
```

#### File 2: `lib/features/auth/presentation/bloc/login/login_state.dart`
```dart
import 'package:equatable/equatable.dart';
import '../../../domain/entities/user.dart';

/// Trạng thái tiến trình gửi biểu mẫu đăng nhập.
enum LoginSubmissionStatus {
  /// Trạng thái ban đầu khi mới mở màn hình hoặc đang nhập liệu.
  initial,

  /// Đang gửi yêu cầu `POST /api/auth/login` lên máy chủ (vô hiệu hóa nút bấm).
  submitting,

  /// Đăng nhập thành công, đã lưu token an toàn và nhận thông tin [User].
  success,

  /// Đăng nhập thất bại do lỗi đầu vào, sai thông tin (401), tài khoản bị khóa/chưa liên kết con (403) hoặc lỗi mạng.
  failure,
}

/// Trạng thái bất biến của [LoginBloc] phục vụ kết xuất trên [LoginForm].
final class LoginState extends Equatable {
  const LoginState({
    this.username = '',
    this.password = '',
    this.isPasswordObscured = true,
    this.status = LoginSubmissionStatus.initial,
    this.authenticatedUser,
    this.errorMessage,
  });

  /// Giá trị tên đăng nhập hiện tại (3-50 ký tự chữ, số, dấu chấm, gạch dưới/ngang).
  final String username;

  /// Giá trị mật khẩu hiện tại (tối thiểu 8 ký tự, tối đa 72 ký tự theo chuẩn backend).
  final String password;

  /// Cờ ẩn/hiện mật khẩu trên ô nhập liệu.
  final bool isPasswordObscured;

  /// Trạng thái gửi yêu cầu đăng nhập hiện tại.
  final LoginSubmissionStatus status;

  /// Thông tin người dùng đã xác thực thành công để chuyển cho [SessionBloc].
  final User? authenticatedUser;

  /// Thông báo lỗi tiếng Việt hiển thị cho người dùng khi [status] là [LoginSubmissionStatus.failure].
  final String? errorMessage;

  /// Kiểm tra nhanh biểu mẫu đã đủ điều kiện cơ bản để cho phép nhấn nút "Đăng nhập".
  bool get canSubmit =>
      username.trim().isNotEmpty &&
      password.isNotEmpty &&
      status != LoginSubmissionStatus.submitting;

  /// Tạo bản sao trạng thái mới với các trường được cập nhật.
  LoginState copyWith({
    String? username,
    String? password,
    bool? isPasswordObscured,
    LoginSubmissionStatus? status,
    User? authenticatedUser,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LoginState(
      username: username ?? this.username,
      password: password ?? this.password,
      isPasswordObscured: isPasswordObscured ?? this.isPasswordObscured,
      status: status ?? this.status,
      authenticatedUser: authenticatedUser ?? this.authenticatedUser,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        username,
        password,
        isPasswordObscured,
        status,
        authenticatedUser,
        errorMessage,
      ];
}
```

#### File 3: `lib/features/auth/presentation/bloc/login/login_bloc.dart`
```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/error/app_exception.dart';
import '../../../domain/usecases/login_usecase.dart';
import 'login_event.dart';
import 'login_state.dart';

/// Bloc quản lý toàn bộ trạng thái và nghiệp vụ của màn hình Đăng nhập.
///
/// Nhận các sự kiện từ [LoginForm] và ủy quyền gọi API xác thực thông qua [LoginUseCase].
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({required LoginUseCase loginUseCase})
      : _loginUseCase = loginUseCase,
        super(const LoginState()) {
    on<LoginUsernameChanged>(_onUsernameChanged);
    on<LoginPasswordChanged>(_onPasswordChanged);
    on<LoginPasswordVisibilityToggled>(_onPasswordVisibilityToggled);
    on<LoginSubmitted>(_onSubmitted);
  }

  final LoginUseCase _loginUseCase;

  /// Cập nhật tên đăng nhập và xóa thông báo lỗi cũ khi người dùng gõ phím.
  void _onUsernameChanged(
    LoginUsernameChanged event,
    Emitter<LoginState> emit,
  ) {
    emit(state.copyWith(
      username: event.username,
      status: LoginSubmissionStatus.initial,
      clearError: true,
    ));
  }

  /// Cập nhật mật khẩu và xóa thông báo lỗi cũ khi người dùng gõ phím.
  void _onPasswordChanged(
    LoginPasswordChanged event,
    Emitter<LoginState> emit,
  ) {
    emit(state.copyWith(
      password: event.password,
      status: LoginSubmissionStatus.initial,
      clearError: true,
    ));
  }

  /// Đảo trạng thái ẩn/hiện mật khẩu trên ô nhập.
  void _onPasswordVisibilityToggled(
    LoginPasswordVisibilityToggled event,
    Emitter<LoginState> emit,
  ) {
    emit(state.copyWith(isPasswordObscured: !state.isPasswordObscured));
  }

  /// Xử lý gửi yêu cầu đăng nhập:
  /// 1. Chặn gửi lặp nếu đang ở trạng thái [LoginSubmissionStatus.submitting].
  /// 2. Kiểm tra điều kiện đầu vào cơ bản.
  /// 3. Gọi [_loginUseCase] và phát trạng thái thành công hoặc lỗi tương ứng.
  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    if (state.status == LoginSubmissionStatus.submitting) return;

    final trimmedUsername = state.username.trim();
    if (trimmedUsername.isEmpty || state.password.isEmpty) {
      emit(state.copyWith(
        status: LoginSubmissionStatus.failure,
        errorMessage: 'Vui lòng nhập đầy đủ tên đăng nhập và mật khẩu.',
      ));
      return;
    }

    emit(state.copyWith(
      status: LoginSubmissionStatus.submitting,
      clearError: true,
    ));

    try {
      final user = await _loginUseCase(
        LoginParams(username: trimmedUsername, password: state.password),
      );
      if (emit.isDone) return;
      emit(state.copyWith(
        status: LoginSubmissionStatus.success,
        authenticatedUser: user,
      ));
    } on AppException catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(
        status: LoginSubmissionStatus.failure,
        errorMessage: error.userMessage,
      ));
    }
  }
}
```

#### File 4: `lib/features/auth/presentation/pages/login_page.dart` (`Page` ngắn gọn ≤ 60 dòng)
```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/login_usecase.dart';
import '../bloc/login/login_bloc.dart';
import '../forms/login_form.dart';

/// Trang Đăng nhập (Route Entry Point).
///
/// Chỉ chịu trách nhiệm cung cấp [LoginBloc] cho cây widget con và khởi tạo
/// khung [Scaffold] chứa [LoginForm]. Không đặt logic giao diện chi tiết tại đây.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LoginBloc>(
      create: (context) => LoginBloc(
        loginUseCase: context.read<LoginUseCase>(),
      ),
      child: const Scaffold(
        body: SafeArea(
          child: LoginForm(),
        ),
      ),
    );
  }
}
```

#### File 5: `lib/features/auth/presentation/forms/login_form.dart` (`Form` tách biệt, rõ ràng)
```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/session/session_bloc.dart';
import '../../../../app/session/session_event.dart';
import '../../../../core/theme/app_spacing.dart';
import '../bloc/login/login_bloc.dart';
import '../bloc/login/login_event.dart';
import '../bloc/login/login_state.dart';
import '../widgets/login_header_logo.dart';
import '../widgets/login_submit_button.dart';
import '../widgets/password_input_field.dart';
import '../widgets/username_input_field.dart';

/// Biểu mẫu Đăng nhập chính của ứng dụng.
///
/// Lắng nghe trạng thái từ [LoginBloc] để hiển thị lỗi hoặc báo cho [SessionBloc]
/// khi xác thực thành công, đồng thời bố cục các widget nhập liệu con.
class LoginForm extends StatelessWidget {
  const LoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginBloc, LoginState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == LoginSubmissionStatus.success &&
            state.authenticatedUser != null) {
          context.read<SessionBloc>().add(
                SessionUserAuthenticated(state.authenticatedUser!),
              );
        } else if (state.status == LoginSubmissionStatus.failure &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
        }
      },
      child: const Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LoginHeaderLogo(),
              SizedBox(height: AppSpacing.xl),
              UsernameInputField(),
              SizedBox(height: AppSpacing.md),
              PasswordInputField(),
              SizedBox(height: AppSpacing.lg),
              LoginSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }
}
```

---

## R06. Quy tắc Chống Rò rỉ Dữ liệu khi Đổi Con / Đổi Lớp (Request Generation Pattern)

Vì phụ huynh có thể liên kết nhiều con và giáo viên có thể phụ trách nhiều lớp:
1. `State` của các Bloc phụ thuộc đối tượng đang chọn **bắt buộc** lưu định danh phạm vi (`activeStudentId` hoặc `activeClassroomId`) và bộ đếm `requestGeneration` (số nguyên tăng dần mỗi lần phát yêu cầu tải mới).
2. Khi người dùng đổi con (`StudentSelected`) hoặc đổi lớp (`ClassroomSelected`):
   - **Xóa ngay danh sách dữ liệu của con/lớp cũ** trong `State` và chuyển `status` sang `loading` để không bao giờ hiển thị nhầm dữ liệu của trẻ trước dưới tên của trẻ mới.
   - Tăng `final currentGen = ++_requestGeneration;` trước lệnh `await`.
   - Sau khi `await` trả về, kiểm tra `if (emit.isDone || currentGen != _requestGeneration) return;` để loại bỏ hoàn toàn kết quả của request cũ trả về muộn.

---

## R07. Quy tắc Hợp đồng API thực tế từ nhánh `feature/teacher-student-import`

Mọi `Model`, `RemoteDataSource` và `Bloc` phải tuân thủ chính xác hợp đồng thực tế của máy chủ Node.js (`Loc5783/school-management-api`, nhánh `feature/teacher-student-import`), tuyệt đối không tự suy diễn trường JSON:

1. **Xác thực (`/api/auth`)**:
   - `POST /api/auth/login`: gửi `{ username, password }`, nhận `{ message, user, token }`.
   - Nếu phụ huynh chưa được nhà trường gắn học sinh (`parentInfo.studentIds` rỗng), máy chủ trả `403` với `code: "PARENT_STUDENT_NOT_LINKED"` — cần hiển thị đúng thông báo hướng dẫn liên hệ nhà trường.
   - `GET /api/auth/me`: trả trực tiếp đối tượng người dùng kèm mảng chuỗi `permissions`.
   - `POST /api/auth/me/password`: gửi `{ currentPassword, newPassword }` (8–72 ký tự). Khi thành công máy chủ tăng `authVersion` làm vô hiệu hóa JWT cũ → ứng dụng bắt buộc xóa phiên hiện tại và chuyển về `LoginPage`.
2. **Sự khác biệt giữa Danh sách và Chi tiết Học sinh (`/api/students`)**:
   - `GET /api/students` sử dụng `serializeStudent(student, role, 'list')`: **CHỈ** trả các trường tóm tắt (`_id`, `studentCode`, `fullName`, `birthDate`, `gender`, `classroomId`, `className`, `currentClassroomId`, `currentClassName`, `admissionDate`, `exitDate`, `status`, `avatar`).
   - Muốn đọc `allergies`, `disease`, `emergencyContact`, `authorizedPickers`, `notes` **bắt buộc** gọi `GET /api/students/:id` (`mode = 'detail'`).
   - Do đó, tầng `data/models/` và `domain/entities/` **bắt buộc tách thành 2 thực thể riêng**: `StudentSummary` (cho danh sách) và `StudentDetail` (cho hồ sơ chi tiết).
   - Trong `GET /api/students/:id`:
     - Với `parent`: mỗi phần tử trong `authorizedPickers` có `_id` (dùng làm `pickerId` khi gọi `POST /api/pickups`), nhưng không trả `identityCard`.
     - Với `teacher`: `authorizedPickers` chỉ trả các người đón đang `isActive != false` để đối chiếu.
   - Phụ huynh **không được** gọi `PUT /api/students/:id` (backend trả `403`, yêu cầu gửi qua `/api/student-profile-change-requests` ở giai đoạn P1). Giáo viên gọi `PUT /api/students/:id` chỉ được cập nhật `avatar` và `notes`.
3. **Điểm danh và Đơn xin nghỉ (`/api/attendance`)**:
   - `GET /api/attendance/student/:studentId?startDate=YYYY-MM-DD&endDate=YYYY-MM-DD`: trả tối đa 100 bản ghi gần nhất.
   - `GET /api/attendance/class/:classroomId?date=YYYY-MM-DD`: chỉ dành cho `teacher`/`admin`/`principal` (phụ huynh gọi sẽ bị `403`).
   - `POST /api/attendance/bulk`: gửi `{ classroomId, attendDate, records: [{ studentId, status, checkInTime, note }] }`. Lưu ý: endpoint này chỉ chèn mới cho học sinh chưa có điểm danh trong ngày; nếu sửa trạng thái học sinh đã điểm danh phải gọi `PUT /api/attendance/:id`.
   - `POST /api/attendance/leave-requests`: chỉ `parent` được gửi `{ studentId, startDate, endDate, reason }` (`reason` từ 5–1000 ký tự, từ hôm nay trở đi, có ít nhất 1 ngày học Thứ Hai – Thứ Sáu). Nếu trùng khoảng ngày với đơn `pending`/`approved` sẽ nhận `409`.
4. **Sổ chăm sóc và Thông báo lớp (`/api/students/:id/daily-reports` & `/api/class-communication`)**:
   - Có 2 cấp sổ chăm sóc:
     - Cá nhân từng trẻ: `GET / PUT /api/students/:id/daily-reports` (`reportDate`, `activities`, `meals`, `sleep`, `health`).
     - Cả lớp kèm ghi chú riêng từng trẻ: `GET / PUT /api/class-communication/care-reports` (`classroomId`, `reportDate`, `activities`, `meals`, `sleep`, `health`, `studentNotes: [{ studentId, note }]`). Khi phụ huynh đọc, máy chủ đã tự lọc `studentNotes` chỉ giữ ghi chú của con mình.
   - Thông báo lớp: `GET / POST /api/class-communication/announcements` (`classroomId`, `title` ≤ 160 ký tự, `content` ≤ 2000 ký tự).
5. **Lịch đón trẻ (`/api/pickups`)**:
   - `GET /api/pickups?pickupDate=YYYY-MM-DD&studentId=...&classroomId=...`: với `parent`, mỗi bản ghi có `pickupQrPayload` dạng `"PICKUP:..."`.
   - `POST /api/pickups`: `parent` gửi `{ studentId, pickerId, pickupDate, expectedPickupTime, note }` (`pickerId` lấy từ `studentDetail.authorizedPickers[i].id`, `expectedPickupTime` định dạng `HH:mm`). Nếu trong ngày đã có lịch `scheduled`, máy chủ trả `409`.
   - `PATCH /api/pickups/:id/cancel`: `parent` hủy lịch đang ở trạng thái `scheduled` kèm `{ reason }`.
6. **Học phí chỉ đọc (`/api/finance`)**:
   - `GET /api/finance/tuition/student/:studentId`: trả danh sách hóa đơn (`period` dạng `MM-YYYY`, `tuitionBase`, `mealFee`, `busFee`, `extraFee`, `discount`, `additionalItems`, `totalAmount`, `paidAmount`, `status` [`unpaid`, `partial`, `paid`, `cancelled`], `dueDate`).
   - Số tiền còn nợ hiển thị trên UI phải tính nhất quán: `max(0, totalAmount - paidAmount)`.
   - Chi tiết thanh toán & điều chỉnh: `GET /api/finance/payment/invoice/:invoiceId`, `GET /api/finance/tuition/:id/adjustments`, `GET /api/finance/receipt/:paymentId`.
7. **Thông báo cá nhân (`/api/notifications`)**:
   - `GET /api/notifications?page=1&limit=15&unread=true|false`: trả `{ success, data, unread, pagination }`.
   - Đánh dấu đã đọc: `PATCH /api/notifications/:id/read` và `PATCH /api/notifications/read-all`.

---

## R08. Quy định Đặt tên và Ngôn ngữ

- **Tên tệp, thư mục, lớp, hàm, biến, enum**: Dùng **tiếng Anh mô tả đầy đủ**, đúng chuẩn Dart (`snake_case` cho file/thư mục, `UpperCamelCase` cho class/enum, `lowerCamelCase` cho biến/hàm).
- **Cấm viết tắt tối nghĩa**: Không dùng `std`, `cls`, `att`, `req`, `res`, `mgr`, `hlp`, `tmp`, `val`. Phải viết rõ `student`, `classroom`, `attendanceRecord`, `leaveRequest`.
- **Chú thích tài liệu (`///`) và bình luận nội bộ (`//`)**: Dùng **tiếng Việt** chuẩn xác, giải thích rõ mục đích, luồng sự kiện và điều kiện nghiệp vụ.
- **Chuỗi hiển thị trên giao diện và thông báo lỗi cho người dùng**: Dùng **tiếng Việt** tự nhiên, lịch sự, dễ hiểu cho phụ huynh và giáo viên.

---

## R09. Quản lý Phụ thuộc — Cấm Ghost Package

### 1. Danh sách gói duy nhất được phép trong MVP
| Gói | Mục đích sử dụng | Phạm vi |
|---|---|---|
| `flutter` / `dart` SDK | Giao diện Material, `Navigator` + `onGenerateRoute`, tiện ích chuẩn | Toàn dự án |
| `flutter_bloc` | `Bloc`, `BlocProvider`, `BlocBuilder`, `BlocListener`, `BlocConsumer`, `BlocSelector`, `RepositoryProvider` | `app`, `presentation` |
| `equatable` | So sánh bất biến cho `Event`, `State`, `Entity` | `domain`, `presentation` |
| `dio` | Giao tiếp HTTP/HTTPS, interceptor, timeout | Chỉ trong `core/network` & `data/datasources` |
| `flutter_secure_storage` | Lưu trữ bảo mật JWT token trên Keychain/Keystore | Chỉ trong `core/storage` |
| `flutter_test` / `bloc_test` | Kiểm thử đơn vị, kiểm thử chuỗi trạng thái `Bloc` và kiểm thử Widget | `dev_dependencies` |

### 2. Danh sách gói bị CẤM trong MVP
- **Cấm quản lý trạng thái khác / Cubit**: `Cubit` (trong `bloc`), `provider` (dùng trực tiếp ngoài `flutter_bloc`), `riverpod`, `get`, `mobx`.
- **Cấm định tuyến, DI và sinh mã ngoài**: `go_router`, `auto_route`, `get_it`, `injectable`, `freezed`, `build_runner`, `json_serializable`, `retrofit`.
- Mọi package muốn thêm mới ngoài bảng trên phải lập đề xuất nêu rõ lý do SDK không đáp ứng và được duyệt trước khi chạy `flutter pub add`.

---

## R10. Điều hướng, Kiểm soát Phiên và Bảo mật Dữ liệu Trẻ em

1. **Điều hướng chuẩn Flutter**: Sử dụng `MaterialApp` kết hợp `Navigator` và `onGenerateRoute` tại `lib/app/router/app_router.dart`.
2. **Nguồn sự thật duy nhất về phiên**: `SessionBloc` cấp ứng dụng quyết định trạng thái đăng nhập. Lúc mở app: đọc token từ `TokenStorage` → gọi `GET /api/auth/me` → nếu hợp lệ mới điều hướng vào giao diện `parent` hoặc `teacher`; nếu vai trò khác (`guard`, `hr`, `principal`, `accountant`, `chef`, `admin`) thì điều hướng vào `UnsupportedRolePage`.
3. **Phân biệt `401` và `403`**:
   - `401 Unauthorized`: Token hết hạn hoặc bị thu hồi (`authVersion` thay đổi) → xóa token trong `TokenStorage`, xóa toàn bộ state dữ liệu cá nhân và đưa về `LoginPage`.
   - `403 Forbidden`: Tài khoản không có quyền thực hiện thao tác hoặc xem bản ghi → **giữ nguyên phiên đăng nhập**, hiển thị thông báo tiếng Việt từ máy chủ.
4. **Bảo vệ dữ liệu trẻ em**:
   - Không ghi log chứa JWT, mật khẩu, ảnh trẻ, thông tin dị ứng/bệnh lý (`allergies`, `disease`) hoặc số giấy tờ tùy thân của người đón.
   - Khi đăng xuất (`SessionLogoutRequested`), toàn bộ các `Bloc` cấp tính năng phải được hủy theo vòng đời cây điều hướng để không còn lưu dữ liệu của tài khoản trước trong RAM.

---

## R11. Chuẩn 6 Trạng thái Màn hình và Trải nghiệm Giao diện

Mọi màn hình tải dữ liệu thông qua `Bloc` + `Page` + `Form` bắt buộc xử lý đủ **6 trạng thái**:
1. **`initial`**: Trạng thái khởi tạo trước khi nạp.
2. **`loading`**: Đang tải lần đầu (hiển thị `AppLoadingView`).
3. **`success` (có dữ liệu)**: Kết xuất dữ liệu qua `Form` và các `widgets/` con.
4. **`empty` (dữ liệu rỗng)**: Hiển thị `AppEmptyView` với lời giải thích rõ ràng (không nhầm với trạng thái lỗi).
5. **`failure` (lỗi)**: Hiển thị `AppErrorView` với thông báo tiếng Việt thân thiện và nút **"Thử lại"** phát lại `Event` tương ứng.
6. **`submitting / submitted` (với màn hình có thao tác ghi)**: Khóa nút bấm và hiển thị tiến trình khi đang gửi, chỉ báo thành công sau khi máy chủ trả kết quả xác nhận.

---

## R12. Quy trình Phát triển, Kiểm thử và Nghiệm thu Tính năng

### 1. Thứ tự triển khai bắt buộc cho mỗi tính năng (9 bước)
1. Đối chiếu hợp đồng API thực tế từ controller/route backend nhánh `feature/teacher-student-import`.
2. Viết `Entity` (`domain/entities/`) và hợp đồng `Repository` (`domain/repositories/`).
3. Viết các `UseCase` (`domain/usecases/` — mỗi file 1 UseCase kèm chú thích `///`).
4. Viết `Model` (`data/models/`), `RemoteDataSource` (`data/datasources/`) và `RepositoryImpl` (`data/repositories/`).
5. Viết `*_event.dart` và `*_state.dart` kèm đầy đủ chú thích `///` tiếng Việt.
6. Viết `*_bloc.dart` xử lý từng `on<Event>()` với kiểm tra chống trùng và `emit.isDone`.
7. Viết `*_page.dart` (`pages/`), `*_form.dart` (`forms/`) và tách nhỏ các widget con (`widgets/`), đảm bảo không file nào vượt trần số dòng ở **R04**.
8. Đăng ký phụ thuộc tại `AppDependencies` và route tại `AppRouter`.
9. Viết kiểm thử đơn vị cho `Model`, `RepositoryImpl`, `Bloc` và kiểm thử Widget cho `Page` + `Form`.

### 2. Lệnh kiểm tra bắt buộc trước khi bàn giao
```bash
flutter pub get
flutter format --set-exit-if-changed .
flutter analyze
flutter test
```

### 3. Mẫu báo cáo 7 mục bắt buộc sau mỗi nhiệm vụ
1. **Mục tiêu & Mã công việc MVP** đã thực hiện.
2. **Danh sách file đã tạo/sửa/xóa** kèm số dòng và trách nhiệm từng file (chứng minh tuân thủ tách `Page` + `Form` + `Widgets` và giới hạn dòng R04).
3. **Luồng dữ liệu Clean Architecture**: `Page → Form → Event → Bloc → UseCase → Repository → DataSource → API`.
4. **Danh sách `Event` và `State`** đã định nghĩa kèm tóm tắt chú thích `///`.
5. **Các trường hợp phân quyền, đổi con/lớp và mã lỗi (`400/401/403/404/409/422/5xx`)** đã xử lý.
6. **Kết quả thực thi lệnh kiểm tra** (`flutter analyze`, `flutter test`).
7. **Phụ thuộc hoặc điểm nghẽn phía máy chủ** (nếu có).
