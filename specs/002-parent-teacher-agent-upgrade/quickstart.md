# Quickstart & Verification Guide (`002-parent-teacher-agent-upgrade`)

## 1. Sync Dependencies & Localization Catalogs
```bash
cd /Users/MAC/Developer/school-management-mobile/mobile
flutter pub get --enforce-lockfile
dart run tools/merge_arb.dart && flutter gen-l10n
```

## 2. Run Targeted Upgrade & Linked-Flow Suites
```bash
# Phase 1 & 2 Parent suites (P-01..P-12)
TZ=UTC flutter test test/features/parent_home test/features/daily_care test/features/nutrition test/features/tuition test/features/pickups test/features/leave_requests test/features/health test/features/profile_requests -r compact

# Phase 1 & 3 Teacher suites (T-01..T-12)
TZ=UTC flutter test test/features/teacher_home test/features/classrooms test/features/attendance test/features/announcements test/features/chat test/features/settings -r compact

# Phase 4 Cross-role E2E-01..E2E-12 & Accessibility/Contrast suites (PT-02..PT-06)
TZ=UTC flutter test test/features/daily_care/parent_teacher_linked_flows_test.dart test/core/theme/ui_micro_standard_verification_test.dart test/app/ -r compact
```

## 3. Run Full 5-Gate Quality Verification (`PT-08`)
```bash
TZ=UTC bash tools/run_quality_gates.sh --full
TZ=UTC flutter test --tags=golden test/app/ -r compact
```
Expected result: `exit 0` across formatting (`120` cols), synchronized `vi`/`en` ARB keys, `flutter analyze --fatal-infos --fatal-warnings`, `check_architecture.dart` (`0` Cubit, `0` cycles), `check_quality_metrics.dart`, all unit/widget/`E2E-01..E2E-12` tests, and `0.00%` golden baseline parity.
