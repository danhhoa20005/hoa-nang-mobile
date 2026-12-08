# Quickstart & Verification Guide (`004-final-mobile-deep-audit`)

## Prerequisites
- Working directory: `/Users/MAC/Developer/school-management-mobile/mobile`
- Toolchain: Flutter `3.44.4`, Dart `3.12.2`, Java `17`, Android SDK Build-Tools (`aapt2`), Xcode `26+`

## 1. Run Targeted Audit & Regression Test Suites
```bash
cd /Users/MAC/Developer/school-management-mobile/mobile
TZ=UTC flutter test -r expanded test/qa/mobile_system_hardening_audit_test.dart
TZ=UTC flutter test -r expanded test/qa/final_mobile_deep_audit_test.dart
TZ=UTC flutter test -r expanded test/features/app_update/app_update_bloc_and_dialog_test.dart
```

## 2. Run Full 5-Gate Engineering Verification
```bash
cd /Users/MAC/Developer/school-management-mobile/mobile
TZ=UTC bash tools/run_quality_gates.sh --full
```

## 3. Verify Distribution Channel Isolation & Compiled Android Manifests (`AUD-01`)
```bash
cd /Users/MAC/Developer/school-management-mobile/mobile
python3 tools/verify_distribution_channel.py --run-gradle-checks
```

## 4. Verify Repository Boundaries
```bash
cd /Users/MAC/Developer/school-management-mobile
git status --short backend/   # Must output 0 lines
git diff --check              # Must exit 0
```
