# Operational Hardening Contracts (`OPS-01..OPS-12`)

## 1. Secret Scanner Contract (`tools/scan_secrets.py`)
- **CLI**: `python3 tools/scan_secrets.py [--staged] [--self-test]`
- **Rules**:
  - `SEC-001`: JWT token (`eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}`) outside explicit synthetic test fixtures.
  - `SEC-002`: PEM / PKCS8 / RSA / EC / APNs private key header (`-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----`).
  - `SEC-003`: Cloud / VCS API tokens (`AIza[0-9A-Za-z_-]{35}`, `gh[pousr]_[A-Za-z0-9]{30,}`, `github_pat_[A-Za-z0-9_]{40,}`, `AKIA[0-9A-Z]{16}`).
  - `SEC-004`: Firebase Service Account private key JSON (`"type":\s*"service_account"` paired with `"private_key_id"`).
  - `SEC-005`: Markdown/config plaintext credential tables or assignments (e.g. QA account tables with concrete non-placeholder passwords).
- **Output Redaction Contract**: Never emit raw matched strings; emit only `<relpath>:<line> | <rule_id> | len=<n> | sha256=<8hex>`.

## 2. Strict API Envelope Contract (`lib/core/network/api_response.dart`)
- `requireDataList(raw)`:
  - `data == null` → `[]`
  - `data is! List` → throw `AppException(MalformedResponseFailure(...))`
  - Any element `e` in `data` where `e is! Map<String, Object?>` → throw `AppException(MalformedResponseFailure(...))` (**never** drop via `.whereType<Map>()`).
- `JsonReader.integer(map, key)`:
  - `int` → value
  - `double` → allowed **only** if `v.isFinite && v == v.truncateToDouble() && v.abs() <= 9007199254740991` (`2^53 - 1`); otherwise falls back to `fallback` (or throws in `requirePositiveInt` / strict money).
- `_parseStrictMoney`:
  - Finite bounds `|v| <= 1_000_000_000_000_000` (`10^15` VND); rejects fractional non-integer floats, `NaN`, `Infinity`, and out-of-range values with `MalformedResponseFailure`.
- `PageInfo.fromJson`:
  - Clamps `page >= 1`, `limit >= 1`, `total >= 0`, `totalPages >= 1`; forces `hasMore = false` whenever `total == 0` or `(page == 1 && fallbackCount == 0)`.

## 3. Version & Provenance Contract (`tools/verify_version_provenance.py`)
- Single authority: `mobile/pubspec.yaml` `version: <semver>+<build>`.
- Verifies:
  1. `AppBuildInfo.appVersion == <semver>`, `AppBuildInfo.buildNumber == int(<build>)`, `AppBuildInfo.fullVersion == '<semver>+<build>'`.
  2. `android/app/build.gradle.kts` consumes `flutter.versionCode` & `flutter.versionName` without hardcoded drift.
  3. `ios/Runner/Info.plist` uses `$(FLUTTER_BUILD_NAME)` & `$(FLUTTER_BUILD_NUMBER)`.
  4. Optional `--git-tag vX.Y.Z` (or `vX.Y.Z+N`) matches `<semver>` (and `<build>` if `+N` present).
  5. Optional `--emit-manifest <path>` writes non-secret JSON `{appVersion, buildNumber, fullVersion, gitSha, channel, artifacts: [{file, bytes, sha256}]}`.

## 4. Compatibility & Safe Diagnostic Contract (`OPS-06` & `OPS-11`)
- HTTP `426` or `code in {'CLIENT_UPDATE_REQUIRED', 'API_VERSION_UNSUPPORTED'}` → `VersionIncompatibleFailure` (`isRetryable == false`).
- `x-request-id` / `x-correlation-id` response header (or body `requestId`) → validated against `^[A-Za-z0-9._:-]{4,64}$` (excluding `eyJ` / `@`) and attached to `Failure.requestId`.
- `SafeDiagnosticSummary.sanitizeRoutePattern(rawPath)`: strips query/fragment and replaces 24-hex ObjectIds, UUIDs, and numeric path segments with `:id`.
