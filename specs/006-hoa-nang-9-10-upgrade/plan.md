# Implementation Plan: Kindexa (Hoa Nắng Mobile) — Chương trình Nâng cấp & Nghiệm thu Toàn diện 9–10/10 (`C01–C20` / `HN9-001..020` / `T01–T48`)

**Branch**: `developer` | **Date**: 2026-12-09 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/006-hoa-nang-9-10-upgrade/spec.md`

## Summary

Nâng cấp toàn diện hệ sinh thái Kindexa (Hoa Nắng Mobile + SaaS Multi-Tenant Backend trong cùng monorepo) từ mốc đánh giá `7,0/10` (`c5e6141` / `HEAD` `b94da6b`) theo đúng chu trình 9 lệnh GitHub Spec Kit (`v1.4.8`), giữ nguyên kiến trúc Feature-first Clean Architecture + 100% Full BLoC (`0` Cubit) trên `mobile/` và kiến trúc phân tầng SaaS Multi-Tenant (`routes -> middlewares -> controllers -> services -> models`) trên `backend/`:
1. **W1 — Nền tảng & Bảo mật (`HN9-001`, `HN9-008`, `HN9-018`)**: Nâng và ghim toolchain lên **`Flutter 3.47.9` (`Dart >= 3.13.7`)** để vá lỗ hổng TLS `GHSA-frr6-h895-5pxp`, bổ sung cổng chặn hạ cấp SDK trong `verify_version_provenance.py`, duy trì kiểm thử `TypeError` fail-closed cho `SecureTokenStorage`, và bổ sung job kiểm chứng bản phát hành iOS (`iOS 15.0`, `--release --no-codesign`, chặn Personal Team `8PH76Z79P7` cho Store IPA) trên CI.
2. **W2 — An toàn Giao dịch Ghi, Qua ngày & Dữ liệu Trẻ em (`HN9-002`..`HN9-007`, `HN9-010`)**: Khóa cứng `canMutate` khi `needsVerificationReload` hoặc roster qua nửa đêm `UTC+7` ở `TeacherPickupBloc`/UI; thay nút xóa lỗi giả ở `TeacherStudentFormBloc` bằng đối soát `GET` thật (`GetStudentDetail` khi sửa; `GetClassStudents` + đối chiếu `studentCode`/hồ sơ nghi vấn khi tạo mới mà không coi `fullName + birthDate` là khóa duy nhất); chuẩn hóa `AllergySafetyParser` fail-closed trên mọi đường đọc dị ứng/bệnh lý; kiểm chứng chặt `classroomId`/`pickupDate`/`studentId`/liên kết `scheduledPickup` của roster đón trẻ; kiểm chứng `studentId` sau cả 5 mutation sức khỏe/hồ sơ; và lọc phân mục/API `PrincipalApprovalsBloc` theo cặp `(isVicePrincipal × TenantModules)` với thanh phân mục nằm ngoài vùng lỗi.
3. **W3 — Trợ năng Semantics, Phóng chữ `200%` Thật & Cổng Coverage (`HN9-009`, `HN9-011`, `HN9-015`)**: Gắn `onTap` (`SemanticsAction.tap`) lên mọi control tương tác dùng `excludeSemantics: true`; bỏ phép chia ngược `TextScaler` trong `AppTextScale`/`AppReadableText` và chuẩn hóa cỡ chữ thông thường `>= 12sp`; xây dựng cổng `tools/verify_coverage_ratchet.py` + `tools/coverage_baseline.json` tích hợp vào `run_quality_gates.sh --full` và CI kèm bổ sung kiểm thử hành vi cho các BLoC/sheet vận hành (`hr_ops`, `kitchen_ops`, `principal_ops`, `accounting_ops`, `guard_ops`, `personal_profile`).
4. **W4–W6 — Tích hợp Full-Stack Push/Chat/Idempotency, Chẩn đoán Release, E2E 2 Trường trên Runtime `16 KB` Android & iOS Simulator, Xóa sạch 100% Nợ Baseline (`29 -> 0`) & Coverage `28/28` Phân hệ `>= 80%` (`HN9-012`..`HN9-020`, `T21`..`T48`)**: Triển khai trên `backend/` khóa `Idempotency-Key` cho `POST /api/v1/students`, API `PUT /api/v1/push/devices/current` + `DELETE /api/v1/push/devices/:bindingId` + `PushOutboxEvent` (`BTEST-01..11`) và API kiểm duyệt UGC `POST /api/v1/chat/reports` + `GET/POST/DELETE /api/v1/chat/blocks*` + `GET/PATCH /api/v1/principal/chat-reports*`, nối đầu-cuối với `mobile/`; bổ sung kênh native `vn.kindexa.app/external_links`, `RedactedErrorReporter` RAM-only; xóa sạch toàn bộ `29 -> 0` khoản nợ trong `tools/quality_baseline.json`; nâng toàn bộ `28/28` phân hệ lên `>= 80.0%` LCOV kèm seeded fuzz, fault-injection và `tools/verify_guard_mutations.py`; chạy E2E 7 vai trò trên máy chủ Express + MongoDB Replica Set 2 trường thật kết nối từ cả Android ARM64 `PAGE_SIZE=16384` (`16 KB` emulator) lẫn iOS `26.5` Simulator; kiểm định `AndroidManifest.xml` hợp nhất và xuất trọn bộ 6 tệp truy vết tại `docs/quality/hoa-nang-9-10/`.

## Technical Context

**Language/Version**: Flutter `3.47.9` (stable, `>= 3.47.8` remediating `GHSA-frr6-h895-5pxp`) / Dart `3.13.7+`, Kotlin (Android `MainActivity.kt`), Swift `5.9+` (iOS `AppDelegate.swift` / `SceneDelegate.swift`), Python `3.11` (quality/provenance/coverage/doc gates).

**Primary Dependencies**: `flutter_bloc ^9.1.2`, `bloc ^9.2.2`, `bloc_concurrency ^0.3.1`, `equatable ^3.0.0`, `dio ^5.11.1`, `get_it ^9.3.0`, `go_router ^18.1.4`, `flutter_secure_storage ^11.2.0`, `shared_preferences ^2.5.6`, `intl ^0.20.2`, `firebase_core ^5.2.0`, `firebase_messaging ^17.1.0` (`0` new third-party runtime packages added).

**Storage**: Zero local disk persistence for child/health/pickup/financial/payroll records (RAM-only, wiped on `SessionScope` disposal); `FlutterSecureStorage` exclusively for auth tokens & durable revocation marker; `SharedPreferences` exclusively for non-PII UI preferences (`storage.schemaVersion = 2`).

**Testing**: `flutter_test`, `bloc_test`, `mocktail`, `integration_test`, Golden UI tests (`0.00%` pixel diff tolerance), multi-timezone tests (`TZ=UTC`, `Asia/Ho_Chi_Minh`, `America/Los_Angeles`), Python gate self-tests (`scan_secrets.py`, `verify_version_provenance.py`, `verify_supply_chain.py`, `verify_distribution_channel.py`, `verify_coverage_ratchet.py`, `verify_doc_inventory.py`).

**Target Platform**: Android (`minSdk=24`, `targetSdk=36`, `compileSdk=36`, NDK `28.2.13676358`, `16 KB` ELF page alignment) & iOS (`IPHONEOS_DEPLOYMENT_TARGET = 15.0`, Xcode `26.6` / iOS `26.5` SDK).

**Project Type**: Multi-tenant mobile application (`mobile/` within monorepo, mirrored 1:1 to standalone GitHub repository `danhhoa20005/kindexa` on branches `main` & `developer`).

**Performance Goals**: `60 Hz` (`<= 16.67 ms`) & `120 Hz` (`<= 8.33 ms`) frame-budget profiling support, `ImageCache` capped at `120` entries / `64 MiB`, `>= 50x` scope-switch soak with `0` leaked subscriptions/timers, asset source bundle budget enforced automatically (`<= 7.0 MiB`).

**Constraints**: Zero `Cubit`; `domain/` pure Dart; `presentation/` never imports `data/` or `ApiClient`; `backend/` strictly preserves existing REST contracts and multi-tenant `tenantId` compound-index isolation; no blind HTTP mutation retries; no `// ignore:`, `skip: true`, or upward baseline reseeding; honest `PASS / FAIL / NOT_RUN / BLOCKED_EXTERNAL / DEVICE_ONLY` classification (never labeling Simulator/Emulator as physical USB phones or local keys as Organization Store certificates).

**Scale/Scope**: `28` features, `68` page files, `83` BLoCs (`0` Cubit), `7` mobile roles + position subtypes (`vice-principal`, support staff), bilingual VI/EN (`4,642+` ARB keys), `20` findings (`HN9-001..020`), `48` report backlog tasks (`T01–T48`), `20` rubric categories (`C01–C20`).

## Constitution Check

*GATE: Evaluated against `.specify/memory/constitution.md` (`v1.3.0`) before Phase 0 research and re-verified after Phase 1 design.*

| Constitution Principle | Pre-Design Status | Post-Design Status | Verification Mechanism |
|---|---|---|---|
| **I. Child Safety, Multi-Tenant Isolation & Zero-Trust Privacy** | PASS | PASS | Fail-closed `AllergySafetyParser`, strict pickup/student ID validation, RAM-only PII & fault buffer, `scan_secrets.py` |
| **II. Feature-First Clean Architecture & 100% Full BLoC (`0` Cubit)** | PASS | PASS | `check_architecture.dart --graph` (`0` violations, `0` cycles, `0` Cubits), pure-Dart domain contracts |
| **III. Mutation Safety, Concurrency Discipline & Honest Failure States** | PASS | PASS | `TeacherPickupState.canMutate`, cross-midnight `SchoolTime.todayKey` lock, real `GET` student reconciliation, post-mutation `studentId` guard, module-gated `PrincipalApprovalsBloc` |
| **IV. Micro-Token Design System, Bilingual L10n & Universal Accessibility** | PASS | PASS | `SemanticsAction.tap` on all `excludeSemantics` controls, non-shrinking `200%` `AppTextScale`/`AppReadableText`, `>= 12sp` routine typography, VI/EN ARB parity |
| **V. Falsifiable Testing, Coverage Ratchet & Honest Verification Gates** | PASS | PASS | Failing-first regression tests, `verify_coverage_ratchet.py`, `run_quality_gates.sh --full`, strict `BLOCKED_EXTERNAL` / `DEVICE_ONLY` labeling |
| **VI. Simplicity, Deep Modules (APoSD) & Surgical Changes** | PASS | PASS | Zero wrapper bloat, linear readable handlers, downward-only `quality_baseline.json` tightening |

## Project Structure

### Documentation (this feature & program tracking)

```text
mobile/specs/006-hoa-nang-9-10-upgrade/
├── spec.md                                           # Business & safety requirements (FR-001..020, SC-001..006)
├── plan.md                                           # Technical architecture & wave execution plan
├── research.md                                       # Phase 0 engineering decisions across HN9-001..020
├── data-model.md                                     # Phase 1 constrained state & entity definitions
├── quickstart.md                                     # Runnable verification & native smoke commands
├── contracts/
│   └── mobile_safety_and_platform_contracts.md       # MethodChannel, REST validation & CLI gate contracts
├── checklists/
│   ├── requirements.md                               # Spec quality checklist (specify/clarify)
│   ├── security-rbac.md                              # Reviewer checklist: TLS, storage, tenant/RBAC
│   ├── mutation-data-safety.md                       # Reviewer checklist: unknown-write, midnight, allergy/IDs
│   ├── ux-accessibility.md                           # Reviewer checklist: semantics, 200% scaling, L10n
│   └── integration-ops.md                            # Reviewer checklist: push/chat/URLs, CI, coverage, docs
└── tasks.md                                          # Dependency-ordered Spec Kit tasks (T001..) mapped to T01..T48

mobile/docs/quality/hoa-nang-9-10/
├── status.md                                         # Live snapshot, wave progress & input accounting
├── traceability.csv                                  # Finding -> Cxx -> T01..T48 -> FR -> SpecKit Task -> Test -> Evidence
├── scorecard.md                                      # C01..C20 before/after scores, evidence & external gaps
├── verification.md                                   # Executed commands, timestamps, exit codes & SHA hashes
├── blockers.md                                       # Actionable external/device blockers & minimal unblock steps
└── handoff.md                                        # Final Vietnamese engineering & operations handoff
```

### Source Code (repository root: `/Users/MAC/Developer/school-management-mobile/mobile`)

```text
mobile/
├── android/app/src/main/kotlin/vn/kindexa/app/MainActivity.kt   # Add vn.kindexa.app/external_links https:// Intent handler
├── ios/Runner/AppDelegate.swift                                 # Add vn.kindexa.app/external_links https:// open handler
├── lib/
│   ├── app/
│   │   ├── config/app_config.dart                               # Store URL fail-closed + reserved-host check + enableChat flag
│   │   ├── navigation/role_nav_registry.dart                    # Role-specific Principal vs VP module gating & enableChat gate
│   │   ├── router/route_guard.dart                              # Enforce enableChat on /parent/chat* & /teacher/chat*
│   │   └── shell/{parent_shell,teacher_shell,principal_shell}.dart
│   ├── core/
│   │   ├── diagnostics/{safe_diagnostics.dart,redacted_error_reporter.dart}
│   │   ├── logging/redacted_logger.dart                         # Feed bounded RAM RedactedErrorReporter in kReleaseMode
│   │   ├── network/{api_client.dart,api_response.dart,allergy_safety_parser.dart}
│   │   ├── platform/external_link_launcher.dart                 # MethodChannel('vn.kindexa.app/external_links') wrapper
│   │   ├── storage/token_storage.dart                           # Verified fail-closed TypeError session marker handling
│   │   ├── theme/app_text_scale.dart                            # True OS TextScaler preservation (no 1/textScaler division)
│   │   └── widgets/{app_readable_text.dart,lucian_notched_nav_bar.dart,lucian_send_button.dart,status_presentation.dart,safe_diagnostics_sheet.dart,...}
│   ├── features/
│   │   ├── pickups/                                             # HN9-002, HN9-005, HN9-006 strict roster & unknown-write lock
│   │   ├── classrooms/ & students/                              # HN9-003, HN9-004, HN9-007 real GET reconcile, allergy & ID checks
│   │   ├── teacher_home/, nutrition/, kitchen_ops/              # HN9-004 unified fail-closed allergy/dietary parsers & sheet tests
│   │   ├── principal_ops/                                       # HN9-010 role×module segments, error-safe tabs & BLoC/sheet tests
│   │   ├── accounting_ops/, hr_ops/, guard_ops/, personal_profile/ # HN9-015/020 behavioral tests & positional-param debt reduction
│   │   ├── attendance/                                          # HN9-009 calendar/row SemanticsAction.tap
│   │   ├── notifications/                                       # HN9-012 HttpPushDeviceBindingGateway + contract tests
│   │   ├── chat/                                                # HN9-013 message safety/report action + external support launch
│   │   └── settings/ & auth/                                    # HN9-014 direct HTTPS launch + Lock vs Deletion guidance
│   └── l10n/arb/fragments/*_{vi,en}.arb
├── test/                                                        # Regression, contract, widget, semantics, scaling & golden suites
├── integration_test/                                            # 7-role + subtype + negative/fault E2E journeys
└── tools/
    ├── run_quality_gates.sh                                     # Integrate coverage ratchet & doc inventory check in --full
    ├── verify_version_provenance.py                             # Enforce Flutter >= 3.47.8 / Dart >= 3.13.7 SDK floor
    ├── verify_coverage_ratchet.py & coverage_baseline.json      # 4-tier + 28-feature LCOV coverage ratchet gate
    ├── verify_doc_inventory.py                                  # Automated README/baseline/asset-budget parity check
    └── quality_baseline.json                                    # Tightened structural debt baseline (downward only)
```

**Structure Decision**: Retain the existing Clean Architecture tree in `mobile/` and SaaS Multi-Tenant layered tree in `backend/` (`src/models/zone1_system/`, `src/services/`, `src/controllers/`, `src/saas/routes/`), keeping `.github/workflows/mobile-*.yml` dual-layout CI workflows compatible with both monorepo and standalone layouts.

## Complexity Tracking

No Constitution violations exist (`0` exceptions required).

## Developer remediation execution context — 2026-12-09

Execute in the standalone mobile root at base `9c9cc7f0deb7463d459aaf276952f933e1131767`. Preserve all prior tasks and append convergence work after T063. Source owners run disjoint guard, authorization/updater/push, UI, finance/chat and quality-gate work. Keep the approved Light-only runtime and full OS text scaling. Earlier backend implementation requirements are historical context, superseded for this execution by the owner's mobile-only scope below; no backend checkout is required.

### Owner scope amendment

Execute mobile-only changes. API integration tests exercise real mobile mappers/repositories and controlled ApiClient responses; they do not certify a deployed server. Do not require a backend checkout or deploy any server changes. Focus on all mobile role routes and existing functions, responsive UI, OS text scaling, accessibility, trustworthy pending/error states, coverage and canonical Linux visuals.
