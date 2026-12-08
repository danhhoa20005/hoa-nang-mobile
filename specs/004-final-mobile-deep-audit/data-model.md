# Data Model & State Invariants (`004-final-mobile-deep-audit`)

## 1. `AppDistributionChannel` & `AppConfig` (`lib/app/config/app_config.dart`)
- **`AppDistributionChannel`**: `enum { store, internal, dev }`
  - `store`: Mandatory default when `isReleaseMode == true` or `environment == AppEnvironment.production` unless `APP_CHANNEL=internal` is explicitly provided. Forces `enableGitHubSelfUpdate == false`; if `ENABLE_GITHUB_SELF_UPDATE` is truthy (`true`/`1`/`yes`) while channel is `store`, `AppConfig.parse` throws `AppConfigException` (fail-closed).
  - `internal`: Allowed for non-Store Android pilot distribution (`APP_CHANNEL=internal`); permits `enableGitHubSelfUpdate` only when explicitly enabled.
  - `dev`: Allowed only when `!isReleaseMode && environment == AppEnvironment.development`.
- **`AppConfig.channel`**: Non-nullable `AppDistributionChannel` field exposed to DI (`registerAppUpdateModule`) and runtime checks.

## 2. `AppReleaseInfo` & `AppUpdateState` (`lib/features/app_update/`)
- **`AppReleaseInfo`**:
  - `tagName`: Non-empty trimmed release tag (e.g. `'v0.2.4'`).
  - `version`: Valid SemVer 2.0.0 version string normalized from `tagName`; numeric identifiers MUST NOT contain leading zeroes (`01` rejected); prerelease identifiers compared per SemVer 2.0.0 §11 (`rc.2 < rc.10 < stable`).
  - `apkDownloadUrl`: Nullable HTTPS URL matching `https://github.com/danhhoa20005/hoa-nang-mobile/releases/download/<tagName>/<file>.apk`.
  - `apkSizeBytes`: Nullable positive integer (`1 <= size <= 188743680` / `180 MiB` cap) required for direct install.
  - `apkSha256`: Nullable lowercase 64-hex SHA-256 digest parsed from GitHub asset `digest` (`sha256:<64hex>`) or verified release `SHA256SUMS.txt`.
  - `hasVerifiedDirectApk`: `bool` — `true` iff `apkDownloadUrl != null && apkSizeBytes != null && apkSizeBytes! > 0 && apkSha256 != null && apkSha256!.length == 64`. Direct in-app install is ONLY permitted when `hasVerifiedDirectApk == true`.
- **`AppUpdateInstallStatus`**:
  - `{ idle, downloading, verifying, permissionRequired, installerLaunched, cancelled, failed }`
  - `installerLaunched` NEVER claims installation succeeded; actual update completion is only reflected after app restart with higher `currentVersion`.

## 3. `SecureTokenStorage` Durable Marker (`lib/core/storage/token_storage.dart`)
- **`_tokenKey` (`'auth.jwt'`)**: Raw JWT stored only in `FlutterSecureStorage`.
- **`_sessionStateKey` (`'auth.session_state'`)**: Non-PII lifecycle marker (`'active'` | `'revoked'`).
  - Written as `'revoked'` BEFORE `_storage.delete(key: _tokenKey)` during `clear()`.
  - Checked in `readToken()`: if `_sessionStateKey == 'revoked'`, `readToken()` refuses to return any residual `_tokenKey`, attempts best-effort cleanup, and returns `null`. If reading `_sessionStateKey` throws `PlatformException`, throws `AppException(StorageFailure)`.

## 4. `TuitionAdjustment` & Finance Scope (`lib/features/tuition/`)
- **`TuitionInvoice`**: `id` (required non-empty), `studentId` (required non-empty, must equal requested `targetStudentId`).
- **`TuitionPayment`**: `id` (required non-empty), `invoiceId` (required non-empty, must equal requested `targetInvoiceId`).
- **`TuitionReceipt`**: `receiptNumber` (required non-empty), `invoiceId` (required non-empty, must equal `expectedInvoiceId`).
- **`TuitionAdjustment`**: `id` (required non-empty), `invoiceId` (empty ONLY when key `'invoiceId'` is omitted by Parent projection; if present and empty/malformed -> `MalformedResponseFailure`; if present and `!= targetInvoiceId` -> `ForbiddenFailure`), `type` (required non-empty), `amount` (required non-negative finite integer).

## 5. `RowSaveStatus` & `AttendanceSaveOutcome` (`lib/features/attendance/`)
- **`RowSaveStatus`**: `enum { saved, alreadyExists, failed, unknown, notAttempted }`
  - `saved`: Confirmed by server with matching `studentId`, `classroomId`, and `dateKey`.
  - `alreadyExists`: Confirmed existing record on server in bulk creation contract.
  - `failed`: Deterministic error response (`4xx`/`5xx` before commit or contract mismatch) or aborted prior to dispatch when no session revocation occurred.
  - `unknown`: Request was dispatched over transport and interrupted by `TimeoutFailure`, `NetworkFailure`, or mid-flight cancellation where server commit is uncertain; requires reload reconciliation.
  - `notAttempted`: Operation aborted before this row's HTTP request was ever dispatched (e.g. session logout, scope invalidation, or earlier transport abort); draft remains in current scope without false `unknown` warning, or clears cleanly on logout.

## 6. `PushPayloadEnvelope` & `PushSessionContext` (`lib/features/notifications/`)
- **`PushPayloadParseStatus`**: `enum { valid, unsupportedVersion, unknownType, malformedEventId, malformedScope, missingRequiredScope, expired, unsafeTarget }`
- **`PushPayloadEnvelope`**:
  - `version`: `'1'`
  - `type`: Member of `PushPayloadParser.supportedTypes`
  - `eventId`: Matches `^[A-Za-z0-9_.:-]{4,128}$`
  - `tenantId`: Required non-empty valid ID for all business event types (optional only for generic `notification.refresh` / `chat.refresh` when absent, never malformed)
  - `recipientUserId`: Optional valid ID; if non-empty, MUST match `session.userId`
  - `studentId`: Optional valid ID; if key present with malformed value -> rejected `malformedScope`
  - `expiresAt`: Optional UTC timestamp; if `<= now` -> rejected `expired`
- **`PushSessionContext.childScopeVerified`**: `bool` — for `UserRole.parent`, child-scoped events (`studentId != null` or child-specific types `attendance.updated`, `care.updated`, `pickup.updated`, `leave.reviewed`, `tuition.updated`) require `childScopeVerified == true && allowedStudentIds != null && allowedStudentIds!.isNotEmpty` (and `allowedStudentIds!.contains(studentId)` when `studentId != null`).

## 7. `AppTextScale` Nonlinear Scaler (`lib/core/theme/app_text_scale.dart`)
- **`FloorPreservingTextScaler` (`TextScaler`)**:
  - `baseScaler`: Platform `TextScaler` (linear or nonlinear iOS/Android accessibility table).
  - `extraFactor`: In-app preset factor (`0.88`, `1.0`, `1.18`).
  - `minFactor`: `0.88` (`AppTextScale.minAllowedFactor`).
  - For any `fontSize > 0`: `scale(fontSize) = max(fontSize * minFactor, baseScaler.scale(fontSize) * extraFactor)`, preserving nonlinear ratios across heading/body sizes and implementing value equality (`==` / `hashCode`) for zero redundant widget rebuilds.

## 8. Cross-Module Network, Connectivity & 28-Feature Audit Invariants (`R01`..`R28`)
- **`RequestDeadlineBudget` (`ApiClient` / `RetryPolicyInterceptor`)**:
  - `elapsedClock`: Monotonic `Duration Function()` (`Stopwatch`-backed in production, injectable in tests).
  - `maxTotalDuration`: Hard end-to-end ceiling (`25s` default for `GET`) enforced across connect + send + receive + retry backoff via active `CancelToken` timer emitting `TimeoutFailure`.
- **`ConnectivityEpochState` (`ConnectivityNetworkInfo`)**:
  - `eventEpoch`: Monotonic integer incremented on every `onConnectivityChanged` stream emission so stale initial `checkConnectivity()` snapshots cannot overwrite newer states.
- **`OperationalWriteLock` (28-Module Shared State Contract across `R01`..`R28`)**:
  - `isUnknownWrite` / `writeRecoveryFailure`: Must remain non-null (keeping primary submit CTAs locked) until a server read (`LoadStatus.success`) confirms actual persisted state; failed offline reconciliation MUST preserve form drafts and keep `writeRecoveryFailure` active.
  - `isPeriodClosed` (`AccountantTuitionState`, `AccountantExpensesState`, `AccountantCashbookState`): Fail-closed `true` whenever `periodInfo == null` or `periodInfo.status != 'open'`.
  - `scopeGuard` (`classroomId`, `studentId`, `conversationId`, `employeeId`, `period`): Blank/null scope identifiers MUST NOT fall through to unscoped multi-child/multi-class Backend queries, and returned records MUST match requested scope identifiers.
  - `threadScopeGen` vs `refreshGen` (`ChatThreadBloc`, `StudentDetailBloc`): Read-refresh generation counters MUST NOT orphan or deadlock in-flight mutation handlers (`DeliveryState.sending`, `SubmitStatus.submitting`, `archiving`).
