# Phase 1 Interface, Platform & Quality Gate Contracts: Kindexa (`006-hoa-nang-9-10-upgrade`)

## 1. Native Platform Channel Contract — External HTTPS Link Launcher (`HN9-014`)

- **Channel Name**: `vn.kindexa.app/external_links`
- **Method**: `openExternalUrl`
  - **Arguments**: `{'url': String}` — caller (`ExternalLinkLauncher`) MUST pre-validate `uri.scheme == 'https'` and public FQDN host; native handlers (`MainActivity.kt` on Android, `AppDelegate.swift` on iOS) MUST re-validate `https://` scheme before invoking `Intent(Intent.ACTION_VIEW, Uri.parse(url))` / `UIApplication.shared.open(url)`.
  - **Return**: `bool` (`true` if OS dispatched browser activity/handler, `false` if unavailable or rejected). Never throws unhandled native exceptions to UI; UI provides clipboard copy fallback on `false`.

## 2. REST API Full-Stack Contracts (`mobile/` ⇄ `backend/src/`)

1. **Pickup Class Roster (`HN9-002`, `HN9-005`, `HN9-006`)**:
   - `GET /api/v1/pickups/class-roster/:classroomId?pickupDate=YYYY-MM-DD`
   - Response `data` contract: `{ classroom: { _id: String, ... }, pickupDate: "YYYY-MM-DD", roster: [ { studentId: String, scheduledPickup?: { _id: String, studentId: String, ... }, confirmedPickup?: { _id: String, studentId: String, ... } } ] }`.
   - Client enforcement: Reject missing/mismatched `classroom._id`, missing/mismatched `pickupDate`, missing/non-List `roster`, empty or duplicate `studentId`, non-Map `scheduledPickup`/`confirmedPickup`, or mismatched `scheduledPickup.studentId` / `confirmedPickup.studentId`.

2. **Student Reconciliation & Post-Mutation Identity (`HN9-003`, `HN9-007`)**:
   - `GET /api/v1/students/:id` → `StudentDetail` (require `detail.summary.id == expectedStudentId`).
   - `GET /api/v1/students?classroomId=:classroomId&search=:query&page=1&limit=100` → `Paged<StudentSummary>` (used by `TeacherStudentFormReconcileRequested` in create mode).
   - `PUT /api/v1/students/:id`, `POST /api/v1/students/:id/growth-records`, `DELETE /api/v1/students/:id/growth-records/:recordId`, `POST /api/v1/students/:id/vaccinations`, `DELETE /api/v1/students/:id/vaccinations/:vaccinationId` → require `detail.summary.id == targetStudentId`; treat `TimeoutFailure`, `NetworkFailure`, and post-write `MalformedResponseFailure` as unverified writes requiring `GET /api/v1/students/:id` reconciliation.

3. **Principal / Vice-Principal Module-Gated Approvals (`HN9-010`)**:
   - `finance` segment: `GET /finance/operating-expense-requests`, `/finance/refund-requests`, `/finance/accounting-periods/:month` (only when `finance` module enabled) + `GET /hr/payroll` (only when `hr` module enabled).
   - `hr` segment: `GET /hr/leave-requests` (when `hr` enabled) + `GET /timekeeping/corrections/pending` (when `timekeeping` enabled).
   - `kitchen` segment: `GET /nutrition/menus`, `/nutrition/requests` (when `nutrition` enabled) + `GET /procurement/requests` (when `procurement` enabled).
   - Vice-Principal `menus` (`nutrition`), `leaves` (`hr` / `attendance`), `parents` (`feedback` / `pickups`): each sub-call strictly gated by its active module.

4. **Student Creation Idempotency Contract (`HN9-003` / `FR-021`)**:
   - `POST /api/v1/students` with optional header `Idempotency-Key` (`16..128` ASCII printable chars).
   - Scoped strictly to `(tenantId, userId, "POST:/students", idempotencyKey)` with canonical request-body SHA-256 hash: identical replay returns `200`/`201` with the original serialized student (`idempotentReplay: true`) and `0` extra DB writes; mismatched body returns `409 IDEMPOTENCY_PAYLOAD_MISMATCH`.

5. **Push Device Binding & Transactional Outbox Contract (`HN9-012` / `FR-022`)**:
   - `PUT /api/v1/push/devices/current` (idempotent FID bind + atomic cross-account rebind scoped strictly to JWT `tenantId`/`userId`) & `DELETE /api/v1/push/devices/:bindingId` (idempotent revoke; `404 BINDING_NOT_FOUND` on cross-user ID).
   - `/api/v1/auth/login` & `/api/v1/auth/me` include `pushCapability: { enabled, transportConfigured, registrationKind: 'fid', contractVersion: '1', moderationEnabled: true }`.
   - `PushOutboxEvent` records zero-PII `v="1"` invalidation signals and skips blocked chat pairs, suspended tenants, disabled modules, and revoked/expired bindings.

6. **Chat UGC Report, 1:1 Block & Principal Moderation Contract (`HN9-013` / `FR-023`)**:
   - `POST /api/v1/chat/reports` (`parent`/`teacher` conversation member; closed `reason` enum; immutable `messageSnapshot`; idempotent per `(tenantId, reporterId, conversationId, messageId)`).
   - `GET /api/v1/chat/blocks`, `POST /api/v1/chat/blocks`, `DELETE /api/v1/chat/blocks/:blockedUserId` (blocks `POST /chat/conversations/:id/messages` with `403 CHAT_CONVERSATION_BLOCKED` and `chat.*` push, while preserving mandatory child-safety alerts and notifying Principal).
   - `GET /api/v1/principal/chat-reports` & `PATCH /api/v1/principal/chat-reports/:id/resolve` (`principal`/`admin` of matching `tenantId` only; records `AuditLog`).

## 3. CLI & CI Quality Gate Contracts (`HN9-001`, `HN9-015`, `HN9-017`, `HN9-018`, `HN9-020`)

- `python3 tools/verify_version_provenance.py`: Enforces `Flutter >= 3.47.8` & `Dart >= 3.13.7` (`GHSA-frr6-h895-5pxp`), version/build parity across `pubspec.yaml`, `AppBuildInfo`, Android, iOS (`IPHONEOS_DEPLOYMENT_TARGET = 15.0`), and public `https://` Store URLs (`--require-store-urls`).
- `python3 tools/verify_coverage_ratchet.py --lcov coverage/lcov.info --baseline tools/coverage_baseline.json`: Computes and prints `total`, `handwritten` (excluding `lib/l10n/gen/`), `domain_data_bloc`, `critical_paths`, and all 28 `lib/features/<feature>/` coverages; exits `1` on any regression below baseline thresholds.
- `python3 tools/verify_doc_inventory.py`: Verifies factual parity between live codebase (`pubspec.yaml`, `Podfile`, `project.pbxproj`, `lib/features`, `*_bloc.dart`, `*_page.dart`, `app_{vi,en}.arb`, `assets/`, `quality_baseline.json`) and `README.md` / `MOBILE_PERFORMANCE_BASELINE.md` / `docs/quality/hoa-nang-9-10/`, plus enforces asset bundle size budget.
