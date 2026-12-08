# Interface & Boundary Contracts (`004-final-mobile-deep-audit`)

## 1. Compile-Time & Gradle Distribution Channel Contract (`AUD-01`)

| Channel | Dart `--dart-define` | Gradle Property | `REQUEST_INSTALL_PACKAGES` & `FileProvider` | Runtime `enableGitHubSelfUpdate` | Conflicting Self-Update Flag Behavior |
|---|---|---|---|---|---|
| `store` (Release/AAB Default) | `APP_CHANNEL=store` (or omitted in release) | `-PappDistributionChannel=store` (or omitted in `bundle*` / `*Release`) | **ABSENT** (`0` entries in merged & AAB `base/manifest/AndroidManifest.xml`) | **`false`** (hard-locked) | **Fail-closed** (`GradleException` / `AppConfigException`) |
| `internal` (Pilot APK) | `APP_CHANNEL=internal` + `ENABLE_GITHUB_SELF_UPDATE=true` | `-PappDistributionChannel=internal` (or derived from `dart-defines`) | Included via `src/selfupdate/AndroidManifest.xml` (non-bundle APK tasks only) | `true` only when `ENABLE_GITHUB_SELF_UPDATE=true` | Fails closed if invoked with `bundle*` AAB task |
| `dev` (Local Debug) | `APP_CHANNEL=dev` (default in debug) | `-PappDistributionChannel=dev` (debug tasks) | Excluded from release store bundle; allowed for local debug harness | Configurable (`false` in prod) | Promoted to `store` fail-closed if `kReleaseMode` is true |

## 2. Native Android Installer `MethodChannel` Contract (`vn.hoanang.school/app_installer` — `AUD-01`, `AUD-02`, `AUD-12`)

- **`getUpdateCacheDir()`** -> returns canonical `cacheDir/app_updates` path (or `CHANNEL_DISABLED` `PlatformException` when `BuildConfig.SELF_UPDATE_INSTALLER_ENABLED == false`).
- **`installApk({ filePath, expectedSha256, operationId })`**:
  1. Fails closed (`CHANNEL_DISABLED`) if `!BuildConfig.SELF_UPDATE_INSTALLER_ENABLED`.
  2. Verifies `filePath` is canonical `.apk` inside `cacheDir/app_updates` (`UNTRUSTED_APK_PATH`).
  3. Computes streaming SHA-256 of `apkFile` and compares case-insensitively with `expectedSha256` (`APK_DIGEST_MISMATCH`).
  4. Reads `PackageInfo` via `PackageManager.getPackageArchiveInfo` with signing certificates:
     - `archive.packageName == context.packageName` (`APK_PACKAGE_MISMATCH`)
     - `archiveVersionCode > currentInstalledVersionCode` (`APK_VERSION_DOWNGRADE`)
     - `archive.applicationInfo.minSdkVersion <= Build.VERSION.SDK_INT` (`APK_SDK_INCOMPATIBLE`)
     - Archive signing certificate matches installed app signing certificate / lineage (`APK_SIGNATURE_MISMATCH`)
  5. If `Build.VERSION.SDK_INT >= 26 && !packageManager.canRequestPackageInstalls()`:
     - Stores bounded `PendingInstallRequest(filePath, expectedSha256, operationId, expiresAtElapsedRealtime)` and launches `Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES` (if `startActivity` fails, clears pending state and returns `SETTINGS_LAUNCH_FAILED` error — never fake success).
     - On `onResume()`, re-verifies non-expired `PendingInstallRequest`, `canRequestPackageInstalls()`, file existence, SHA-256, and package/signer identity before launching `FileProvider` intent.
- **`cancelPendingInstall({ operationId? })`** -> clears `pendingInstallRequest` immediately so returning from Settings never auto-launches a cancelled or superseded update.

## 3. External & Backend Contracts Preserved (`0` Fake Endpoints)

- **Existing 239 Backend REST Endpoints**: Unchanged (`0` edits to `backend/` or `ApiEndpoints`).
- **Proposed Backend Enhancements (Documented as `PROPOSED` / `BLOCKED_EXTERNAL`, NOT faked in Mobile)**:
  - `EXT-03` (`HN-028` M3): `PUT /api/v1/push/devices/current` & `DELETE /api/v1/push/devices/:bindingId` (reconciled across all QA/handoff docs; `UnavailablePushDeviceBindingGateway` stays active until Backend confirms M3).
  - `EXT-05` (`DEP-BE-03`): Include `invoiceId` in Parent projection of `GET /api/v1/finance/tuition/:id/adjustments` (`financeController.js:1042`).
  - `EXT-07` (`DEP-BE-01`): Atomic bulk upsert endpoint `PUT /api/v1/attendance/class/:classroomId/bulk` with `Idempotency-Key` and row version checks.
