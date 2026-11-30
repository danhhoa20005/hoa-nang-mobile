# Hoa Nắng School — Mobile App (Flutter)

Ứng dụng di động dành cho **Phụ huynh (`parent`)** và **Giáo viên (`teacher`)**, tích hợp trực tiếp với backend SaaS Multi-Tenant của `school-management-api` (`/api/v1`).

## Kiến trúc & Công nghệ

- **Flutter Stable `3.44+` / Dart `3.12+`**, Material Design 3, Light/Dark Mode, Tiếng Việt (mặc định) & Tiếng Anh.
- **Feature-first Clean Architecture**: `domain` (Dart thuần) · `data` (DTO/mapper/repository) · `presentation` (BLoC Event/State, pages, widgets).
- **State Management**: `bloc`, `flutter_bloc`, `bloc_concurrency` (**cấm Cubit**).
- **DI & Routing**: `get_it`, `go_router` (`StatefulShellRoute.indexedStack` + route guard theo vai trò).
- **Mạng & Bảo mật**: `dio`, `flutter_secure_storage` (JWT lưu Keychain/Keystore), `connectivity_plus`, HTTPS bắt buộc ở staging/production, không lưu offline hồ sơ trẻ em/sức khỏe/tài chính.

## Cấu trúc thư mục

```text
mobile/
├── lib/
│   ├── main.dart / bootstrap.dart
│   ├── app/        # config, di, router, shell (ParentShell/TeacherShell), theme
│   ├── core/       # bloc, errors, formatting, localization, network, result, session, storage, widgets
│   ├── features/   # 20 feature độc lập (auth, parent_home, teacher_home, students, classrooms,
│   │               # attendance, daily_care, leave_requests, pickups, nutrition, tuition, health,
│   │               # chat, notifications, announcements, feedback, profile_requests,
│   │               # staff_timekeeping, staff_payroll, settings)
│   └── l10n/       # ARB fragments theo feature + code gen
├── test/           # Unit, Mapper, Repository, BLoC, Widget, Golden, DI/Router, Live API Contract
├── integration_test/ # E2E hành trình Phụ huynh & Giáo viên
├── docs/           # Bộ tài liệu phân tích, kiến trúc, API contract, kiểm thử, bảo mật, phát hành
├── tools/          # merge_arb.dart, check_file_length.sh
└── AGENTS.md       # Quy chuẩn bắt buộc cho Developer & Agent
```

## Cài đặt & Chạy ứng dụng

```bash
cd mobile
flutter pub get
dart run tools/merge_arb.dart && flutter gen-l10n
```

Chạy phát triển (truyền base URL qua `--dart-define`, không hard-code IP):

```bash
# Máy thật cùng mạng Wi-Fi LAN:
flutter run --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=http://192.168.1.150:5001/api/v1

# Android Emulator trỏ về backend chạy trên máy host:
flutter run --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=http://10.0.2.2:5001/api/v1

# iOS Simulator trỏ về backend cục bộ:
flutter run --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=http://127.0.0.1:5001/api/v1
```

> **Lưu ý**: `APP_ENV=staging` hoặc `prod` bắt buộc `API_BASE_URL` dùng `https://`.

## Kiểm thử & Chất lượng mã

```bash
dart format --output=none --set-exit-if-changed lib test integration_test tools
flutter analyze
./tools/check_file_length.sh
flutter test --coverage
# E2E trên iOS Simulator / Android Emulator:
flutter test integration_test/app_test.dart -d <device_id>
# Kiểm thử hợp đồng API thật trên backend local dữ liệu giả (KHÔNG chạy lên production):
flutter test test/integration/live_api_contract_test.dart --dart-define=LIVE_API_URL=http://127.0.0.1:5055/api/v1
```

## Build

```bash
# Debug APK:
flutter build apk --debug --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=http://10.0.2.2:5001/api/v1
# Release APK (HTTPS bắt buộc):
flutter build apk --release --dart-define=APP_ENV=prod --dart-define=API_BASE_URL=https://chaosin3d.io.vn/api/v1
# iOS Simulator:
flutter build ios --simulator --debug --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=http://127.0.0.1:5001/api/v1
```

## Tự động kiểm tra & cập nhật bản mới (GitHub Releases)

- Ứng dụng tích hợp feature `lib/features/app_update/` (Clean Architecture + `AppUpdateBloc`, không gắn JWT trường học ra ngoài) đọc `https://api.github.com/repos/<owner>/<repo>/releases/latest`.
- Mặc định trỏ tới `danhhoa20005/hoa-nang-mobile` (có thể ghi đè lúc build bằng `--dart-define=UPDATE_GITHUB_REPO=owner/repo`, hoặc truyền rỗng để tắt).
- **Android:** tự động kiểm tra nền tối đa 6 giờ/lần (tôn trọng "Bỏ qua bản này"), người dùng có thể bấm **Tài khoản → Kiểm tra cập nhật** bất cứ lúc nào để tải APK trực tiếp, kiểm tra toàn vẹn **SHA-256** (nếu bản phát hành có `SHA-256: <hex>`) và mở trình cài đặt hệ thống qua `FileProvider`.
- **iOS:** thông báo bản mới và mở liên kết HTTPS GitHub Releases tin cậy.
- **CI/CD phát hành tự động:** sao chép [`docs/ci/release-mobile.yml`](docs/ci/release-mobile.yml) vào `.github/workflows/release-mobile.yml`; mỗi khi đẩy tag `v*.*.*` (ví dụ `git tag v0.2.0 && git push origin v0.2.0`), GitHub Actions tự chạy test, build APK release, tính `SHA-256` và tạo GitHub Release mới.

## Tài liệu chi tiết

Xem đầy đủ trong thư mục [`docs/`](docs/):
- Phân tích & hợp đồng: `01_PROJECT_ANALYSIS.md`, `02_API_CONTRACT.md`, `03_ROLE_PERMISSION_MATRIX.md`, `04_IMPLEMENTATION_PLAN.md`, `05_TASK_CHECKLIST.md`, `SYSTEM_ARCHITECTURE.md`
- Thiết kế & quy chuẩn: `DESIGN_SYSTEM.md`, `UI_UX_GUIDELINE.md`, `SCREEN_INVENTORY.md`, `BLOC_GUIDELINE.md`, `CODING_STANDARD.md`
- Kiểm thử, bảo mật, hiệu năng & phát hành: `SECURITY_REPORT.md`, `TEST_PLAN.md`, `TEST_REPORT.md`, `PERFORMANCE_REPORT.md`, `KNOWN_ISSUES.md`, `RELEASE_GUIDE.md`, `RESEARCH_REFERENCES.md`
- Hồ sơ kiểm định Phase 2: `docs/phase2_audit/` (`BASELINE.md`, `ISSUE_REGISTRY.md`, `API_MATRIX.md`, `SCREEN_AUDIT.md`, `SECURITY.md`, `PERFORMANCE.md`, `TEST_REPORT.md`, `SCORECARD.md`, `RELEASE_CHECKLIST.md`, `KNOWN_ISSUES.md`)
