# System Architecture

```mermaid
flowchart TD
  subgraph UI["presentation (Flutter)"]
    P[Pages / Widgets] -->|Event| B[BLoC]
    B -->|State| P
  end
  subgraph D["domain (Dart thuần)"]
    U[UseCases] --> RI[Repository interfaces]
    E[Entities]
  end
  subgraph DATA["data"]
    RP[RepositoryImpl] --> M[Mappers JsonMap→Entity]
    RP --> AC[ApiClient]
  end
  subgraph CORE["core"]
    AC --> DIO[Dio + AuthInterceptor + RetryPolicy + RedactedLog]
    TS[TokenStorage - Keychain/Keystore]
    SE[SessionEvents - expiry single-flight, cache clear]
  end
  B --> U
  RI -.implements.-> RP
  DIO -->|HTTPS JWT| API[(Express SaaS /api/v1)]
  AC -->|401 session invalid| SE
  SE --> AB[AuthBloc]
  AB --> R[GoRouter redirect guard]
```

## Lớp & trách nhiệm

| Lớp | Thư mục | Trách nhiệm |
|---|---|---|
| App | `lib/app` | Composition root (`di/injector.dart`, `feature_modules.dart`), router + guard, shell, theme, `SessionScope` |
| Core | `lib/core` | Network, errors/Result, storage, session events, formatting, localization helper, component library |
| Feature | `lib/features/<f>` | `domain` (entities, repo interface, usecases) · `data` (repo impl, mapper) · `presentation` (bloc, pages, widgets) · `<f>_module.dart` · `<f>_routes.dart` |

## Phiên đăng nhập

1. Cold start → `AuthStarted` → `RestoreSessionUseCase` đọc token (secure storage) → `GET /auth/me`.
2. 401 ⇒ xóa token, về login (`sessionExpired`). Lỗi mạng ⇒ giữ token, splash có nút thử lại.
3. Login thành công ⇒ token vào Keychain/Keystore, `AuthState.authenticated(session)` ⇒ router tới shell theo `user.role` (server).
4. Request protected nhận 401 (TOKEN_INVALID/SESSION_REVOKED/AUTH_VERSION_MISMATCH…) ⇒ `ApiClient.onUnauthorized` ⇒ `SessionEvents.notifyExpired` (single-flight) ⇒ `AuthBloc` xóa phiên ⇒ router về login.
5. Logout ⇒ `POST /auth/logout` best-effort ⇒ `cancelAll()` + xóa cache + xóa token ⇒ `SessionScope` hủy BLoC ngữ cảnh (key theo user).

## Ngữ cảnh vai trò

`SessionScope` (trong `MaterialApp.builder`, trên Navigator) cung cấp `ChildSelectorBloc` (parent) hoặc `ClassSelectorBloc` (teacher). Trang feature lắng nghe `selectedId` và phát event `...ChildChanged/ClassChanged` cho BLoC của mình (restartable + Cancellation).

## Điều hướng

- `/` splash · `/login` · `/unsupported` · `/account/password`.
- `StatefulShellRoute.indexedStack` cho 5 tab mỗi vai trò (giữ state & vị trí cuộn).
- Route chi tiết ở root navigator, luôn có tiền tố `/parent` hoặc `/teacher`; `resolveRedirect` chặn trái vai trò.

## Mạng

- Base URL qua `--dart-define=API_BASE_URL`; prod/staging bắt buộc HTTPS (`AppConfig.parse`).
- Timeout 10s connect / 20s receive; retry GET ≤2 (5xx≠501, 429, lỗi mạng) có jitter/Retry-After; không retry mutation.
- `followRedirects: false`; token chỉ gửi đúng origin API.
- Android release `usesCleartextTraffic=false`, `allowBackup=false`; debug manifest cho phép HTTP LAN. iOS ATS `NSAllowsLocalNetworking` (chỉ địa chỉ local).
