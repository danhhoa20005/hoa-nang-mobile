# Quickstart & End-to-End Validation Guide

## 1. Prerequisites & Setup
```bash
flutter pub get
dart run tools/merge_arb.dart && flutter gen-l10n
```

## 2. Automated 5-Gate & Golden Verification
```bash
TZ=UTC bash tools/run_quality_gates.sh --full
TZ=UTC flutter test --tags=golden test/app/ -r compact
```
Expected result: `0` format diffs, `4,424` synchronized `vi/en` keys, `0` analyzer issues, `0` architecture/Cubit/security violations, `0` metric regressions, `1,098/1,098` tests passing, and `14/14` goldens passing at `0.00%` pixel diff.

## 3. Release Build & Staging Smoke Test (`HOANANG-A`)
```bash
ORG_GRADLE_PROJECT_allowDebugReleaseSigning=true flutter build apk --release \
  --dart-define=APP_ENV=staging \
  --dart-define=API_BASE_URL=https://chaosin3d.io.vn/api/v1
```
- **Parent Multi-Child (`0912000001` / `123456`)**: Switch between `Nguyễn Minh Anh` (crustacean allergy) and `Nguyễn Gia Bảo`; verify dish allergy alerts on Weekly Menu, period filter on Tuition, private note isolation on Care Book, and confirmation before scheduling pickup or cancelling pending leave.
- **Homeroom Teacher (`gv.hoanang` / `HoaNang@123`)**: Open `MGB3C`; verify pinned dietary alerts, previewed attendance & care book, growth/vaccination sheets, OTP/identity-checked child handover, meal-serving confirmation, timekeeping adjustment lifecycle, weekly schedule shifts, and class-filtered parent chat.
- **Unsupported Admin Guard (`dovankhoa091` / `123456`)**: Confirm immediate redirect to `/unsupported`.
