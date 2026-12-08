# Data Model & Operational State Schemas (`005-production-reliability-ops-hardening`)

## 1. `BootstrapFault` & `BootstrapRunner` (`lib/bootstrap.dart`)
- `BootstrapFaultKind`:
  - `configuration` (`AppConfigException` / security policy error — **fail-closed**, retry disabled, zero server fallback)
  - `storage` (`SharedPreferences` / local storage initialization error — recoverable via single-flight retry)
  - `dependency` (`configureDependencies` registration error — recoverable after `resetDependencies()`)
- `BootstrapFault`: `{ kind: BootstrapFaultKind, code: String }` (never holds raw stack trace, URL, or user data).

## 2. `PreferencesStorage` Schema v2 (`lib/core/storage/preferences_storage.dart`)
- `storage.schemaVersion` (`int`, current `= 2`): written **only after** migration normalizes and verifies every known preference key.
- Scope Classification:
  - **Device-scoped**: `theme.mode` (`system`|`light`|`dark`), `locale.code` (`vi`|`en`), `textScale.preset` (`compact`|`normal`|`large`), `feedback.hapticEnabled` (`bool`), `onboarding.completed` (`bool`), `update.skipVersion` (`String`), `update.lastAutoCheckMs` (`int`).
  - **Tenant-hint (non-auth UX hint)**: `auth.lastSchoolCode` (`String`, normalized uppercase/trimmed, max 32 chars).
  - **Account/Prompt UX**: `push.promptDismissed` (`bool`, plus optional account-scoped reset on explicit session clear so a newly signed-in account is not permanently silenced by a prior user's dismissal if reset is requested).
  - **Forbidden in `SharedPreferences` (enforced by migration purge)**: any legacy `jwt`, `token`, `access_token`, `refresh_token`, `password`, or `student` keys if ever encountered on disk.

## 3. `AppBuildInfo` Provenance (`lib/core/config/app_build_info.dart`)
- `appVersion`: `'0.2.4'` (must equal SemVer base of `pubspec.yaml` `version`)
- `buildNumber`: `6` / `'6'` (must equal `+N` integer of `pubspec.yaml` `version`)
- `fullVersion`: `'0.2.4+6'`
- `gitSha`: sanitized 7–40 lowercase hex string from `--dart-define=APP_GIT_SHA` (returns `''` if unset or invalid/non-hex so arbitrary strings or secrets can never be injected via `APP_GIT_SHA`).

## 4. `Failure` Correlation & Compatibility (`lib/core/errors/failure.dart`)
- Optional `requestId`: sanitized ASCII token (`^[A-Za-z0-9._:-]{4,64}$`, rejecting JWT-like `eyJ...` or email/phone substrings) extracted from `x-request-id`, `x-correlation-id`, or JSON error body `requestId`.
- `VersionIncompatibleFailure extends Failure`: mapped from HTTP `426` or backend error codes `CLIENT_UPDATE_REQUIRED` / `API_VERSION_UNSUPPORTED` (non-retryable).

## 5. `SafeDiagnosticSummary` (`lib/core/diagnostics/safe_diagnostics.dart`)
- Fields:
  - `appVersion`: `AppBuildInfo.fullVersion` (`0.2.4+6`)
  - `gitShaShort`: 7–12 char hex prefix or `'local'`
  - `channel`: `'store'` | `'internal'`
  - `platform`: `'android'` | `'ios'` | `'macos'` | `'linux'` | `'windows'` | `'unknown'`
  - `errorCategory`: `'network'` | `'server'` | `'session'` | `'permission'` | `'validation'` | `'unsupported'` | `'unknown_write'` | `'version_incompatible'` | `'general'`
  - `errorCode`: sanitized uppercase/underscore code (`<= 48` chars)
  - `routePattern`: route path with all Mongo 24-hex ObjectIds, UUIDs, numeric segments, and query strings scrubbed to `:id` (`e.g. /parent/tuition/:id`)
  - `requestId`: sanitized correlation ID or `'none'`
- Invariant: `formatForClipboard()` contains **zero** JWTs, FIDs, OTPs, emails, phone numbers, child names, or raw IDs.
