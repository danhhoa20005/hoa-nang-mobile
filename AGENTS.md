# AGENTS.md — School Mobile (Flutter)

Quy tắc BẮT BUỘC cho mọi Developer/Agent làm việc trong `mobile/`. Đọc kèm `docs/02_API_CONTRACT.md`, `docs/BLOC_GUIDELINE.md`, `docs/CODING_STANDARD.md`.

## 1. Kiến trúc

- Feature-first Clean Architecture: `lib/features/<feature>/{domain,data,presentation}` + `<feature>_module.dart` (đăng ký DI) + `<feature>_routes.dart` (route toàn màn hình).
- Luồng: `UI → Event → BLoC → UseCase → Repository (interface, domain) → RepositoryImpl/DataSource (data) → ApiClient`.
- `domain/` là Dart thuần: KHÔNG import `package:flutter`, `dio`, `data/`, DTO. Dùng `core/result` (`Result`, `Cancellation`) và `core/errors/failure.dart`.
- `presentation/` KHÔNG import `data/` hay `ApiClient`. Lấy BLoC qua `sl<T>()` trong `BlocProvider(create:)`.
- Không tạo lớp hình thức rỗng. Feature nhỏ có thể gộp usecase vào một file `<feature>_usecases.dart`.
- Cross-feature: không import BLoC của feature khác vào BLoC. Trang lắng nghe `ChildSelectorBloc` / `ClassSelectorBloc` (ngữ cảnh phiên, cung cấp bởi `SessionScope`) rồi phát event cho BLoC của mình.
- Không import ngược `core → app`: design tokens và bảng màu đặt tại `lib/core/theme/` (`app_colors.dart`, `app_tokens.dart`).
- Route: khai báo tập trung tại `lib/app/router/app_paths.dart` để tránh chu trình `*_routes.dart ↔ *_page.dart`. Đường dẫn bắt đầu bằng `/parent/...`, `/teacher/...` hoặc `/account/...` (router chặn trái vai trò). Tab gốc do `app/shell/*` quản lý.

## 2. State management

- Chỉ `Bloc<Event, State>` (`bloc`, `flutter_bloc`, `bloc_concurrency`). **Cấm Cubit**, GetX, Provider/Riverpod thay BLoC, singleton chứa state, gọi API trong Widget.
- `setState`/`StatefulWidget` chỉ cho UI thuần (controller, focus, animation, mở rộng).
- Mỗi BLoC: `x_bloc.dart` + `part 'x_event.dart'` + `part 'x_state.dart'`; event `sealed`, state `final class ... extends Equatable`, immutable, `copyWith`.
- State đọc dùng `LoadStatus {initial, loading, success, empty, failure, refreshing}`; ghi dùng `SubmitStatus {idle, submitting, success, failure}` (`core/bloc/load_status.dart`). Luôn có `Failure? failure` và `DateTime? lastUpdated` khi phù hợp.
- Transformer: `restartable()` cho tải/đổi ngày/đổi lớp/đổi trẻ/tìm kiếm; `droppable()` cho submit; `sequential()` cho ghi cần thứ tự. Truyền `Cancellation` xuống repository và hủy khi scope đổi.
- Refresh lỗi khi đã có dữ liệu: giữ dữ liệu, `status = success`, đặt `failure` để trang hiện SnackBar qua `BlocListener` (không thay màn bằng lỗi).
- Không navigation/dialog/snackbar trong BLoC. Dùng `BlocListener`/`BlocConsumer` với `listenWhen`; `BlocSelector`/`buildWhen` để giảm rebuild.

## 3. Mạng & bảo mật

- Chỉ dùng `ApiClient` (`core/network`). Endpoint khai báo trong `core/network/api_endpoints.dart` (Lead sở hữu; worker thêm endpoint mới thì báo Lead hoặc thêm cuối nhóm phù hợp).
- Repository bọc bằng `guardResult` → `Result<T>`. Không quy lỗi thành list rỗng; không trả dữ liệu giả.
- Không retry POST/PUT/PATCH/DELETE. Timeout của mutation = "chưa rõ" → reload để xác minh.
- Không optimistic update cho đón trả trẻ, điểm danh, thanh toán. Chỉ đổi UI sau khi server xác nhận.
- Không log token, mật khẩu, dữ liệu trẻ, sức khỏe, tin nhắn, tài chính. Không `print`.
- Không lưu dữ liệu trẻ/sức khỏe/tài chính/hồ sơ cá nhân xuống đĩa. Token chỉ trong `TokenStorage` (secure storage).
- Che thông tin nhạy cảm mặc định (`PrivacyMask`: `***` cho lương, SĐT, email, CCCD, BHXH, MST, BHYT, STK ngân hàng) kèm nút mắt bật/tắt cục bộ (đồng bộ Khoa `0d45b0d`); che màn hình ứng dụng gần đây (`_PrivacyShieldOverlay`).
- Phiên & phân hệ (đồng bộ Khoa `74ca36e`): thu hồi phiên ngay trên cả `401` lẫn `403` (`TENANT_SUSPENDED`, `TENANT_AUTH_REVOKED`, `TENANT_MISMATCH`, `INVALID_TOKEN_PURPOSE`); xác thực lại `/auth/me` khi quay lại từ nền (throttle 30s) và tự đồng bộ lại `enabledModules` khi nhận `403 MODULE_DISABLED_BY_SUPERADMIN` (throttle 5s); hiển thị banner bảo trì khi nhận `503 MAINTENANCE_MODE`; tuân thủ chính xác `TenantModules` + `anyOf` (`daily_care`, `announcementsAnyOf`, `hrInternalAnyOf`, `profileRequestsAnyOf`).
- Hợp đồng đón trả trẻ (Khoa `011f72c`): hỗ trợ đầy đủ `GET /pickups/class-roster/:classroomId`, `POST /pickups/direct-handover`, `POST /pickups/:id/undo-handover`, `GET /pickups/students-search?search=`, `POST /pickups/pickup-otp`, `POST /pickups/pickup-otp/:id/verify` và `GET/PUT /auth/me/profile`. Tuyệt đối không tạo thanh toán online, push notification, refresh token hay upload ảnh học sinh khi backend chưa có hợp đồng.
- Teacher KHÔNG có duyệt đơn nghỉ học sinh; Teacher CÓ quyền xác nhận nhận suất ăn tại lớp (`PUT /nutrition/servings/operations/:classroomId/received`). Parent KHÔNG có nút thanh toán.

## 4. UI/UX

- Chuẩn thiết kế giao diện Sunny Garden / Vườn Hoa Nắng: tham chiếu [`design-system/HOA_NANG_UI_UX_MANIFESTO.md`](design-system/HOA_NANG_UI_UX_MANIFESTO.md) và nguồn token [`design-system/tokens.json`](design-system/tokens.json) (font Nunito bundle nội bộ tại `assets/fonts/`, bảo toàn Clean Architecture + Full BLoC, thứ tự ưu tiên: an toàn trẻ → tính đúng dữ liệu/quyền → trợ năng → hoàn thành tác vụ → nhất quán → thẩm mỹ).
- Dùng component trong `core/widgets/` (AppButton, AppTextField, AppCard, AppCardHeader, AppAvatar, AppStatusChip, AppFilterChip, AppNoticeBanner, AppSearchBar, AppDateSelector, AppSkeleton, AppEmptyState, AppFilterEmptyState, AppErrorState, AppConflictState, AppUnknownWriteState, AppSuccessState, AsyncContent, FormGuardScope, PrivacyRevealButton, StudentCard, NotificationTile, MessageBubble, InfoRow, StatTile, StatusPresentation, showAppConfirmDialog, showAppReasonDialog, showAppBottomSheet). Không sao chép widget tương tự giữa feature.
- Không hard-code màu/kích thước/chuỗi: dùng `Theme.of(context)`, `context.semantic`, `context.activityColors`, `AppSpacing`, `AppRadius`, `AppSizes`, `AppDurations`, `context.l10n`.
- Chuỗi: thêm vào `lib/l10n/arb/fragments/<feature>_vi.arb` và `<feature>_en.arb` (khóa có tiền tố feature, ví dụ `attendanceTitle`), rồi chạy `dart run tools/merge_arb.dart && flutter gen-l10n`.
- Mọi màn có loading (skeleton), empty, error (AppErrorState), success; pull-to-refresh; touch ≥ 48dp; Semantics; không chỉ dùng màu cho trạng thái; hỗ trợ text scale 200%, dark mode, màn 320dp.

## 5. Code style

- File viết tay mục tiêu ≤ 250 dòng, tối đa 350 (ghi lý do nếu vượt). Hàm ≤ 40 dòng.
- Tên tiếng Anh; DartDoc/comment tiếng Việt giải thích WHY, nhãn `NOTE:`, `SECURITY:`, `PERFORMANCE:`, `TODO(<ticket>):`, `FIXME:`.
- Không `dynamic` ngoài decode JSON (`core/network/api_response.dart` cung cấp `JsonMap` readers). Không `catch` rỗng.
- `dart format -l 120`, `flutter analyze` phải sạch (0 issue).

## 6. Kiểm thử

- Unit test mapper (dữ liệu giả, đủ dạng null/populate/sai kiểu), usecase, repository (mock `ApiClient` bằng mocktail), `bloc_test` cho mọi BLoC (loading/success/empty/failure, double submit, stale response), widget test cho trang chính.
- Test mirror `lib/` trong `test/`. Không dùng dữ liệu thật. Không xóa/skip test để pass.
- Lệnh: `dart format --output=none --set-exit-if-changed lib test integration_test tools`, `flutter analyze --fatal-infos --fatal-warnings`, `bash tools/check_file_length.sh` (bao gồm `dart run tools/check_architecture.dart`), `flutter test`, `flutter test integration_test` (cần thiết bị).

## 7. Git

- Commit tiếng Việt có dấu, bắt đầu bằng động từ, không emoji. Không push/force-push/rebase nhánh chung. Không sửa nhánh `Khoa`.
