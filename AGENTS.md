# AGENTS.md — Kindexa Mobile (Flutter `3.47.9` / Dart `3.13.7`)

Quy tắc vận hành **BẮT BUỘC** cho mọi Developer và AI Coding Agent làm việc trong `mobile/`. Kế thừa thứ tự ưu tiên từ [AGENTS.md](../AGENTS.md) ở gốc repo và giữ ngữ cảnh gọn nhẹ — chỉ đọc sổ tay chuyên sâu hoặc kích hoạt skill trong `.agents/skills/` khi tác vụ thực sự cần.

---

## 1. Kiến trúc Feature-first Clean Architecture

- Cấu trúc chuẩn: `lib/features/<feature>/{domain,data,presentation}` + `<feature>_module.dart` (DI `get_it`) + `<feature>_routes.dart` (route toàn màn hình).
- Chiều phụ thuộc **hướng vào trong tuyệt đối**: `UI → Event → BLoC → [UseCase nếu có giá trị thật] → Repository (interface, domain) ← RepositoryImpl/Mapper (data) → ApiClient`.
- **`domain/` là Dart thuần**: Cấm import `package:flutter/*`, `package:dio/*`, `package:flutter_bloc/*`, `data/`, `presentation/`, `app/`. Dùng `core/result` (`Result`, `Cancellation`) và `core/errors/failure.dart`.
- **`presentation/`**: Cấm import `data/` hoặc `ApiClient`. Lấy BLoC bằng `sl<T>()` qua `BlocProvider(create:)`. Không import BLoC của feature khác vào BLoC; lắng nghe `ChildSelectorBloc` / `ClassSelectorBloc` (từ `SessionScope`) ở tầng trang rồi phát event.
- **`core/`**: Cấm import ngược lên `app/` hoặc `features/`. Design tokens đặt tại `lib/core/theme/` (`app_colors.dart`, `app_tokens.dart`).
- **Router (`go_router`)**: Khai báo đường dẫn tập trung tại `lib/app/router/app_paths.dart` (tránh chu trình `*_routes.dart ↔ *_page.dart`). Tiền tố theo vai trò (`/parent/...`, `/teacher/...`, `/principal/...`, `/accountant/...`, `/chef/...`, `/hr/...`, `/guard/...`, `/account/...`), luôn có `errorBuilder` và guard chặn trái vai trò. Tab gốc do `app/shell/*` quản lý (`StatefulShellRoute.indexedStack`).
- **Chống trừu tượng hóa thừa (APoSD / YAGNI)**: Không tạo UseCase pass-through 1-1 rỗng hoặc nhiều tầng wrapper phản hồi (dùng duy nhất `Result<T>`). Chỉ tạo UseCase khi điều phối nhiều repository, đóng gói quy tắc nghiệp vụ phức tạp hoặc dùng chung nhiều BLoC. Feature nhỏ có thể gom usecase vào `<feature>_usecases.dart`.

---

## 2. Quản lý trạng thái: Full BLoC (CẤM Cubit)

- Chỉ dùng `Bloc<Event, State>` (`bloc`, `flutter_bloc`, `bloc_concurrency`, `equatable`). **CẤM tuyệt đối `Cubit`**, GetX, Riverpod/Provider thay BLoC, singleton giữ state, gọi API trực tiếp trong Widget.
- **Tách file chuẩn**: `x_bloc.dart` + `part 'x_event.dart'` + `part 'x_state.dart'`. Event dùng `sealed class XEvent extends Equatable` (thì quá khứ/yêu cầu: `XStarted`, `XSubmitted`); State dùng `final class XState extends Equatable` bất biến có `copyWith` hỗ trợ xóa trường nullable (hoặc `sealed` subclass cho trạng thái loại trừ). Tập hợp trong state phải bất biến/sao chép mới (`List.unmodifiable` / `[...items]`).
- **BLoC thuần sạch (`bloc_lint` + `check_architecture.dart`)**:
  - Không đặt `BuildContext`, `TextEditingController`, `FocusNode`, `ScrollController`, `AnimationController`, navigation, dialog, snackbar trong BLoC (UI controller sống trong `StatefulWidget` với `initState`/`dispose`).
  - Không tạo public method ngoài API của `Bloc`, không tạo public field ngoài `state`; tên file khớp `snake_case` của class (`<feature>_bloc.dart`).
- **Trạng thái & Concurrency**:
  - Đọc: `LoadStatus {initial, loading, success, empty, failure, refreshing}`; Ghi: `SubmitStatus {idle, submitting, success, failure}` (`core/bloc/load_status.dart`). Refresh lỗi khi đã có dữ liệu → giữ dữ liệu, giữ `status = success`, gán `failure` để hiện SnackBar qua `BlocListener`.
  - Transformer: `restartable()` cho tải/đổi scope (lưu ý: `restartable()` hủy tác vụ trước, **không phải** debounce — cần debounce thực phải tách timer/transformer); `droppable()` cho submit/thanh toán/bàn giao; `sequential()` cho ghi cần thứ tự. Truyền `Cancellation` xuống repository và hủy khi scope đổi hoặc `close()`.
- **UI**: `setState` chỉ cho trạng thái giao diện thuần. Dùng `BlocSelector`/`buildWhen` giảm rebuild, `BlocListener`/`BlocConsumer` với `listenWhen` cho side-effect 1 lần. Tách widget con lớn thành `const StatelessWidget` thay vì hàm `_buildX()`.

---

## 3. Bảo mật, Mạng & Ràng buộc Nghiệp vụ (Bất biến)

- Mọi lời gọi HTTP đi qua `ApiClient` (`core/network`) và khai báo endpoint tại `core/network/api_endpoints.dart`. Repository bọc `guardResult` → `Result<T>`; không quy lỗi thành danh sách rỗng, không trả dữ liệu giả.
- **Không tự động retry** `POST`/`PUT`/`PATCH`/`DELETE`. Timeout mutation = trạng thái chưa rõ (`AppUnknownWriteState`) → tải lại đúng phạm vi để xác minh. Chỉ cho người dùng gửi lại khi API hiện có hỗ trợ an toàn và giữ nguyên intent/`Idempotency-Key`; GET danh sách đơn thuần không tự chứng minh lần ghi đã hoàn tất.
- **Không optimistic update** cho đón trả trẻ, điểm danh, xác nhận suất ăn, tài chính — chỉ đổi UI sau khi server xác nhận.
- **Bảo vệ dữ liệu trẻ em & PII**: Không lưu dữ liệu trẻ/sức khỏe/tài chính/lương/hồ sơ cá nhân xuống đĩa. Token chỉ lưu trong `TokenStorage` (`FlutterSecureStorage`). Che mặc định bằng `PrivacyMask` (`***`) + `_PrivacyShieldOverlay`. Cấm `print()`, `debugPrint()`, `badCertificateCallback`, hardcoded IP/secret.
- **Phiên & phân quyền**: Thu hồi phiên ngay trên `401` & `403` (`TENANT_SUSPENDED`, `TENANT_AUTH_REVOKED`, `TENANT_MISMATCH`, `INVALID_TOKEN_PURPOSE`); đồng bộ `enabledModules` trên `403 MODULE_DISABLED_BY_SUPERADMIN`; banner bảo trì `503 MAINTENANCE_MODE`; giữ nguyên ranh giới 7 vai trò non-admin (`admin`/`superadmin` → `UserRole.unsupported`). Teacher không duyệt đơn nghỉ học sinh; Parent không có nút thanh toán; không tạo hợp đồng chưa tồn tại ở backend.

---

## 4. Dart `3.13.7`, UI/UX & Giới hạn Mã nguồn

- **Dart `3.13.7` an toàn**: Giữ phong cách constructor tường minh đồng nhất với codebase; dùng `l10n.yaml` hiện đại (không `synthetic-package: true` / `package:flutter_gen`); cẩn trọng map pattern JSON (`{'k': String? v}` kiểm tra `containsKey`, chỉ destructure key bắt buộc).
- **UI/UX**: Tuân thủ [design-system/HOA_NANG_UI_UX_MASTER_SPEC.md](design-system/HOA_NANG_UI_UX_MASTER_SPEC.md), [design-system/HOA_NANG_UI_UX_MICRO_DESIGN_STANDARD.md](design-system/HOA_NANG_UI_UX_MICRO_DESIGN_STANDARD.md), [design-system/tokens.json](design-system/tokens.json), component dùng chung tại `lib/core/widgets/`. Không hard-code màu/spacing/chuỗi; l10n qua `lib/l10n/arb/fragments/<feature>_{vi,en}.arb` → `dart run tools/merge_arb.dart && flutter gen-l10n`. Đủ 4 trạng thái (loading/empty/error/success), vùng chạm ≥ `48dp`, `Semantics`, hỗ trợ `320dp + 200%` phóng chữ và giao diện Sáng đang được phát hành (Dark chỉ kiểm tra tương thích component).
- **Tổ chức mã nguồn theo trách nhiệm & khả năng đọc tuyến tính (CODE-01)**:
  - **Không áp giới hạn cứng 350 dòng/file hoặc chặn build chỉ vì độ dài hàm.** Các mốc `> 250` / `> 350` dòng file và `> 40` dòng hàm logic chỉ là tín hiệu **advisory** khi review; một file dài có trách nhiệm gắn kết, đọc tuyến tính từ trên xuống dưới tốt hơn nhiều file vụn phải nhảy qua lại.
  - Tổ chức file theo thứ tự tự nhiên: imports → tài liệu/invariant → class/constructor/dependencies → public entry/handlers theo trình tự nghiệp vụ → helper riêng theo thứ tự sử dụng → `close()`/`dispose()`. Trong handler: guard clause/input → trạng thái loading/submitting → `await` nghiệp vụ → kiểm tra stale/cancel → xử lý `Result` → `emit`.
  - Chỉ tách file/hàm/widget khi có lý do thực (trách nhiệm khác nhau, tái sử dụng thật, seam kiểm thử, giảm rebuild/coupling). Cấm tạo wrapper 1 dòng vô nghĩa, chuỗi gọi chồng chéo, vòng phụ thuộc hoặc trừu tượng hóa dư thừa.
  - Các cổng cấu trúc vẫn bắt buộc kiểm soát chặt bằng baseline ratchet: độ lồng khối logic `≤ 4`, tham số vị trí `≤ 3`, BLoC `≤ 12` handler, non-widget class `≤ 18` method, import tương đối `≤ 4` cấp, `0` Cubit, `0` cycle, `0` vi phạm Clean Architecture/Bảo mật.
  - Định danh tiếng Anh, DartDoc `///` tiếng Việt cho public API/contract/invariant (không dùng `@param`/`@return`, không comment lặp code).
- **Cấm che lỗi**: Cấm thêm `// ignore:` / `// ignore_for_file:` không lý do, cấm `catch (_) {}` rỗng, cấm skip/xóa test để làm xanh build.

---

## 5. Cổng chất lượng tự động (Bắt buộc exit `0` trước bàn giao)

```bash
# 1. Định dạng (120 ký tự, chỉ trên file liên quan khi sửa nhỏ hoặc kiểm tra toàn bộ)
dart format -l 120 --output=none --set-exit-if-changed lib test integration_test tools

# 2. Phân tích tĩnh nghiêm ngặt (VGA 10.3.0 chọn lọc + flutter_lints)
flutter analyze --fatal-infos --fatal-warnings

# 3. Cổng kiến trúc, Zero-Cubit, BLoC, Bảo mật & Metrics Ratchet
bash tools/check_file_length.sh
dart run tools/check_quality_metrics.dart

# 4. Kiểm thử đầy đủ (Unit + BLoC + Widget + Golden)
flutter test -r compact

# Hoặc chạy trọn gói 1 lệnh:
TZ=UTC bash tools/run_quality_gates.sh --full
```

- **Quy tắc Hoàn thành 9 Lệnh Spec Kit (`v1.4.8`):** Với các tính năng/lộ trình SDD trong `.specify/` & `specs/<feature>/`, thực thi khép kín 9 lệnh:
  `1. /speckit-constitution → 2. /speckit-specify → 3. /speckit-clarify → 4. /speckit-plan → 5. /speckit-checklist → 6. /speckit-tasks → 7. /speckit-analyze → 8. /speckit-implement → 9. /speckit-converge`.
  Chỉ báo **HOÀN THÀNH (`CONVERGED & VERIFIED`)** khi `/speckit-converge` báo **`Converged`** (`0` lỗ hổng `missing`/`partial`/`contradicts`/`unrequested` so với `.specify/memory/constitution.md`, `spec.md`, `plan.md`, `tasks.md`) **VÀ** `run_quality_gates.sh --full` trả `exit 0`.

---

## 6. Tài liệu & Skills nạp theo nhu cầu (KHÔNG đọc trước khi cần)

| Khi làm việc với... | Đọc / Kích hoạt |
|---|---|
| Quy trình Đặc tả 9 Lệnh (GitHub Spec Kit `v1.4.8`) | Skill tổng `spec-kit` + 9 skill `speckit-{constitution,specify,clarify,plan,checklist,tasks,analyze,implement,converge}` + [.specify/memory/constitution.md](.specify/memory/constitution.md) |
| Tạo/sửa tính năng mới trong `mobile/` | Skill `flutter-bloc-feature` + rule `02-flutter-bloc-architecture.md` |
| Review PR / tự kiểm tra diff trước commit | Skill `flutter-code-review` + [docs/engineering/CODE_REVIEW_CHECKLIST.md](docs/engineering/CODE_REVIEW_CHECKLIST.md) |
| Tái cấu trúc mã nguồn / giảm nợ kỹ thuật | Skill `flutter-safe-refactoring` + [docs/engineering/REFACTORING_GUIDELINES.md](docs/engineering/REFACTORING_GUIDELINES.md) |
| Viết test / sửa test / đánh giá coverage | Skill `flutter-testing-verification` + [docs/engineering/TESTING_GUIDELINES.md](docs/engineering/TESTING_GUIDELINES.md) |
| Xác thực, mạng, PII, đón trả trẻ, phát hành | Skill `flutter-security-audit` + [docs/engineering/SECURITY_GUIDELINES.md](docs/engineering/SECURITY_GUIDELINES.md) |
| Chạy cổng chất lượng / quản lý baseline ratchet | Skill `flutter-quality-gates` |
| Tra cứu nguồn upstream & lý do chọn/bỏ quy tắc | [docs/engineering/UPSTREAM_RESEARCH_AND_CONFLICTS.md](docs/engineering/UPSTREAM_RESEARCH_AND_CONFLICTS.md) |
| Tra cứu tài khoản kiểm thử & kịch bản QA cục bộ (git-ignored, không commit) | [.local/HOA_NANG_TEST_ACCOUNTS.local.md](.local/HOA_NANG_TEST_ACCOUNTS.local.md) |
