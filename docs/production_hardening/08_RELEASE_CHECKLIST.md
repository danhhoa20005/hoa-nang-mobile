# 08 — Danh mục kiểm tra phát hành (Release Checklist)

## 1. Hạng mục Mobile Engineering (Đã hoàn thành trên `fix/production-hardening-v1`)

- [x] `requirements.lock` không chứa đường dẫn local và cài sạch trên venv mới (`HN-R01`).
- [x] `flutter analyze --fatal-infos --fatal-warnings`: `0` issues.
- [x] `dart format -l 120 --output=none --set-exit-if-changed`: `0` sai khác.
- [x] `tools/check_file_length.sh`: `0` tệp vượt `350` dòng; `tools/check_architecture.dart`: `0` vi phạm, `0` vòng phụ thuộc.
- [x] `0` `Cubit`, `0` `print()`, `0` `TODO`/`FIXME`, `0` cleartext HTTP endpoint mặc định.
- [x] `481/481` Flutter test PASS + `28/28` Python Asset Pipeline test PASS + `24/24` asset compile `.vec` PASS.
- [x] Độ phủ dòng thực đo `75.44%` (`>= 75%`), nhóm lõi bảo mật `83%–100%`.
- [x] Gradle Android release signing fail-closed xác minh cục bộ (`T-R12-02`) + Kotlin compile & Swift parse PASS.
- [x] Workflow CI (`.github/workflows/mobile-asset-pipeline-ci.yml`) và Release ký AAB (`.github/workflows/mobile-release.yml`) đã cấu hình tối thiểu quyền (`permissions: read`), pin phiên bản, không `continue-on-error`.

## 2. Cổng chặn bên ngoài trước khi phát hành Pilot / Production (`BLOCKED_EXTERNAL`)

- [ ] **[HN-KI03 — Release Manager / IT]** Nạp Android Release Keystore (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`) vào GitHub Environment `production-mobile-release` và cung cấp Apple Distribution certificate + provisioning profile cho iOS.
- [ ] **[HN-KI01 — Backend / DevOps]** Xác nhận môi trường Staging/Production (`https://chaosin3d.io.vn/api/v1`) đang chạy commit nhánh `Khoa` có đủ `/auth/me/profile`, `/pickups/pickup-otp`, `/auth/logout {all: true}` và chạy smoke test staging với tài khoản giả lập.
- [ ] **[HN-R12 — Maintainer]** Phê duyệt push nhánh `fix/production-hardening-v1` / mở PR và xác nhận toàn bộ 5 job GitHub Actions xanh trên runner thật (Ubuntu + macOS).
- [ ] **[HN-R11 & Performance — QA thiết bị thật]** Chạy `integration_test/` trên 1 thiết bị Android vật lý + 1 thiết bị iOS vật lý:
  - Xác nhận Android Recents ẩn màn hình bằng `FLAG_SECURE` và iOS App Switcher hiện lớp blur cover native.
  - Đo cold start, frame p50/p95/p99 (Profile mode) và Peak RSS memory.
  - Rà soát TalkBack/VoiceOver thủ công trên màn Hồ sơ cá nhân, Phiếu lương, Bàn giao trẻ.
- [ ] **[HN-KI02 — Backend]** Bổ sung hỗ trợ header `Idempotency-Key` ở backend cho `POST /conversations/:id/messages` và `POST /pickups/direct-handover` (phía mobile đã có `clientMessageId`, `DeliveryState.unknown` và chống double-submit).
- [ ] **[HN-KI05 — Infra/Security]** Nếu bật Crashlytics/Sentry hoặc Push (FCM/APNs), gắn qua `RedactedLogger` và phê duyệt chính sách dữ liệu học sinh trước khi phát hành rộng rãi.
