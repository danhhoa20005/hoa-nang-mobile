# AGENTS.md — School Mobile (Flutter)

Quy tắc BẮT BUỘC cho mọi Developer/Agent làm việc trong `mobile/`. Đọc kèm `docs/02_API_CONTRACT.md`, `docs/BLOC_GUIDELINE.md`, `docs/CODING_STANDARD.md`.

## 1. Kiến trúc

- Feature-first Clean Architecture: `lib/features/<feature>/{domain,data,presentation}` + `<feature>_module.dart` (đăng ký DI) + `<feature>_routes.dart` (route toàn màn hình).
- Luồng: `UI → Event → BLoC → UseCase → Repository (interface, domain) → RepositoryImpl/DataSource (data) → ApiClient`.
- `domain/` là Dart thuần: KHÔNG import `package:flutter`, `dio`, `data/`, DTO. Dùng `core/result` (`Result`, `Cancellation`) và `core/errors/failure.dart`.
- `presentation/` KHÔNG import `data/` hay `ApiClient`. Lấy BLoC qua `sl<T>()` trong `BlocProvider(create:)`.
- Không tạo lớp hình thức rỗng. Feature nhỏ có thể gộp usecase vào một file `<feature>_usecases.dart`.
- Cross-feature: không import BLoC của feature khác vào BLoC. Trang lắng nghe `ChildSelectorBloc` / `ClassSelectorBloc` (ngữ cảnh phiên, cung cấp bởi `SessionScope`) rồi phát event cho BLoC của mình.
- Route: đường dẫn tuyệt đối, bắt đầu bằng `/parent/...` hoặc `/teacher/...` (router chặn trái vai trò). Tab gốc do `app/shell/*` quản lý.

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
- Không lưu dữ liệu trẻ/sức khỏe/tài chính xuống đĩa. Token chỉ trong `TokenStorage` (secure storage).
- Không tạo QR/OTP đón trẻ, thanh toán online, push, refresh token, upload ảnh khi backend chưa có hợp đồng.
- Teacher KHÔNG có duyệt đơn nghỉ học sinh. Parent KHÔNG có nút thanh toán.

## 4. UI/UX

- Dùng component trong `core/widgets/` (AppButton, AppTextField, AppCard, AppAvatar, AppStatusChip, AppFilterChip, AppSearchBar, AppDateSelector, AppSkeleton, AppEmptyState, AppErrorState, AsyncContent, StudentCard, NotificationTile, MessageBubble, InfoRow, StatTile, StatusPresentation, showAppConfirmDialog, showAppReasonDialog, showAppBottomSheet). Không sao chép widget tương tự giữa feature.
- Không hard-code màu/kích thước/chuỗi: dùng `Theme.of(context)`, `context.semantic`, `AppSpacing`, `AppRadius`, `AppSizes`, `AppDurations`, `context.l10n`.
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
