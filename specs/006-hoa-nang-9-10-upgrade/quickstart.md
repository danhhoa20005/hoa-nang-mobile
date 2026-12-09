# Phase 1 Quickstart & End-to-End Verification Guide: Kindexa (`006-hoa-nang-9-10-upgrade`)

## Prerequisites

- Patched Flutter SDK **`3.47.9`** (`>= 3.47.8` / `Dart >= 3.13.7` for `GHSA-frr6-h895-5pxp`), Python `3.11+`, Java `17`, Xcode `26+` (macOS).
- Run all commands from `/Users/MAC/Developer/school-management-mobile/mobile` (or repository root in standalone `kindexa`).

## 1. Sync Dependencies & Localization

```bash
flutter --version
flutter pub get --enforce-lockfile
dart run tools/merge_arb.dart && flutter gen-l10n
```

## 2. Run Targeted Safety, Accessibility & Operational Regression Suites

```bash
# W1-W2: SDK provenance, token storage fail-closed, unknown-write locks, cross-midnight & allergy/scope parsers
TZ=UTC flutter test \
  test/core/storage/token_storage_test.dart \
  test/features/pickups/ \
  test/features/classrooms/ \
  test/features/students/ \
  test/features/principal_ops/ -r compact

# W3-W4: Screen-reader SemanticsAction.tap, true 200% OS text scaling, external HTTPS links, chat safety & diagnostics
TZ=UTC flutter test \
  test/core/widgets/lucian_suite_test.dart \
  test/core/widgets/app_readable_text_and_scale_test.dart \
  test/core/widgets/app_readable_text_scaling_test.dart \
  test/app/config/app_config_test.dart \
  test/features/settings/ \
  test/features/chat/ \
  test/features/notifications/ -r compact
```

## 3. Run the Full Unified Quality Gate (Including Coverage Ratchet & Doc Inventory)

```bash
TZ=UTC bash tools/run_quality_gates.sh --full
python3 tools/verify_doc_inventory.py --self-test
python3 tools/verify_doc_inventory.py
```

## 4. Native Android (`16 KB` ELF) & iOS (`iOS 15.0` Release No-Codesign) Smoke Verification

```bash
# Android ARM64 APK + 16 KB page alignment check
flutter build apk --debug --target-platform android-arm64 \
  --dart-define=APP_ENV=dev \
  --dart-define=API_BASE_URL=https://staging.kindexa.vn/api/v1
python3 tools/check_16kb_elf.py build/app/outputs/flutter-apk/app-debug.apk

# iOS Simulator & Release No-Codesign bundle validation
flutter build ios --release --no-codesign \
  --dart-define=APP_ENV=prod \
  --dart-define=APP_CHANNEL=store \
  --dart-define=API_BASE_URL=https://api.kindexa.vn/api/v1 \
  --dart-define=PRIVACY_POLICY_URL=https://kindexa.vn/privacy \
  --dart-define=TERMS_URL=https://kindexa.vn/terms \
  --dart-define=SUPPORT_URL=https://kindexa.vn/support \
  --dart-define=ACCOUNT_DELETION_URL=https://kindexa.vn/account-deletion
plutil -lint ios/Runner/Info.plist ios/Runner/PrivacyInfo.xcprivacy
```

## Expected Outcomes

- All static, security, provenance, supply-chain, architecture (`0` Cubit, `0` cycles), quality-metrics ratchet, unit/BLoC/widget/golden (`0.00%` diff), multi-timezone (`UTC`, `Asia/Ho_Chi_Minh`, `America/Los_Angeles`), coverage ratchet, and doc-inventory gates exit `0`.
- Traceability pack under `docs/quality/hoa-nang-9-10/` (`status.md`, `traceability.csv`, `scorecard.md`, `verification.md`, `blockers.md`, `handoff.md`) matches the verified commit SHA with `0` factual discrepancies.
