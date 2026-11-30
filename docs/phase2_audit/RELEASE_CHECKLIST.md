# PHASE 2 — DANH MỤC PHÁT HÀNH & HƯỚNG DẪN ROLLBACK (RELEASE CHECKLIST)

> Trạng thái build xác minh trên nhánh `feature/flutter-mobile` (trước khi bàn giao cho Ops/DevOps ký phát hành Store).

---

## 1. Kết Quả Build Đã Kiểm Chứng

| Target | Lệnh thực thi | Kết quả | Kích thước | Log bằng chứng |
|---|---|---|---|---|
| **Android Debug APK** | `flutter build apk --debug --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=http://10.0.2.2:5001/api/v1` | **PASS** | `app-debug.apk` | `evidence/build_android_debug.log` |
| **Android Profile APK** | `flutter build apk --profile --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=http://127.0.0.1:5055/api/v1` | **PASS** | `91.6 MB` | Chạy cold start 10 lần + E2E `--profile` |
| **Android Release APK (R8)** | `flutter build apk --release --dart-define=APP_ENV=prod --dart-define=API_BASE_URL=https://chaosin3d.io.vn/api/v1` | **PASS** (exit 0) | `65.0 MB` (`app-release.apk`) | `evidence/build_android_release_apk.log` |
| **Android Release AAB (R8 + Obfuscate)** | `flutter build appbundle --release --obfuscate --split-debug-info=build/symbols --dart-define=APP_ENV=prod --dart-define=API_BASE_URL=https://chaosin3d.io.vn/api/v1` | **BUILT** (R8 PASS, 0 lỗi SEC-05; cảnh báo CLI debugsymbols của AGP 9 do `libdatastore_shared_counter.so.sym`, đã kiểm chứng `.sym` tách đúng trong `BUNDLE-METADATA/`) | `55.0 MB` (`app-release.aab`) | `evidence/build_android_release.log`, `evidence/sec05_static_scan.log` |
| **iOS Release (`--no-codesign`)** | `flutter build ios --release --no-codesign --dart-define=APP_ENV=prod --dart-define=API_BASE_URL=https://chaosin3d.io.vn/api/v1` | **PASS** (exit 0) | `21.9 MB` (`Runner.app`) | `evidence/build_ios_release.log`, `evidence/sec05_static_scan.log` |

---

## 2. Checklist Bắt Buộc Trước Khi Đưa Lên Google Play / App Store

### Đã hoàn tất trong mã nguồn
- [x] `applicationId` / Bundle ID: `vn.hoanang.school.school_mobile` / `vn.hoanang.school.schoolMobile` (`0.1.0+1`).
- [x] `AppConfig.fromEnvironment()` ép `production` + bắt buộc `https://` ở `kReleaseMode`.
- [x] `RedactedLogInterceptor` tắt hoàn toàn trong `kReleaseMode` & `production`.
- [x] Android `allowBackup="false"`, `data_extraction_rules.xml`, `backup_rules.xml`, `usesCleartextTraffic="false"`, `network_security_config.xml` chỉ cho HTTPS ở `src/main/`.
- [x] Bật R8 `isMinifyEnabled = true`, `isShrinkResources = true`, `proguard-rules.pro` giữ Flutter/Tink và tắt warning Play Core deferred components không dùng.
- [x] iOS `Info.plist`: `NSAllowsArbitraryLoads = false`, loại bỏ `NSAllowsLocalNetworking`.
- [x] Quét `SEC-05` trên `app-release.aab`, `Runner.app` và `lib/`: **0 phát hiện**.
- [x] Privacy Shield che nội dung khi ứng dụng xuống nền / Recents.

### Cần Ops / Tech Lead hoàn tất (ngoài quyền workspace hiện tại — `P3-06`)
- [ ] **Ký phát hành Android:** Tạo `mobile/android/key.properties` (không commit vào git) hoặc thiết lập 4 biến môi trường CI: `KEYSTORE_PATH`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD` trước khi chạy `flutter build appbundle --release --obfuscate --split-debug-info=build/symbols --dart-define=APP_ENV=prod --dart-define=API_BASE_URL=https://<prod-domain>/api/v1`.
- [ ] **Ký phát hành iOS:** Cấu hình Team ID, Distribution Certificate và Provisioning Profile trong Xcode / Fastlane rồi chạy `flutter build ipa --release --obfuscate --split-debug-info=build/symbols --dart-define=APP_ENV=prod --dart-define=API_BASE_URL=https://<prod-domain>/api/v1`.
- [ ] **Smoke test Staging/LAN & thiết bị vật lý:** Chạy kiểm thử nhanh trên tài khoản test Staging/LAN, kiểm tra TalkBack/VoiceOver và raster jank trên 1 máy Android 60Hz + 1 máy iPhone thật.
- [ ] **Phối hợp Backend:** Xác nhận máy chủ production chạy `TZ=Asia/Ho_Chi_Minh` (giảm thiểu `P2-28a`) và lên kế hoạch vá `P2-28b/c` ở nhánh backend.

---

## 3. Quy Trình Rollback & Khôi Phục An Toàn

- **Không động vào nhánh `Khoa`:** Toàn bộ thay đổi Phase 1 & Phase 2 nằm cô lập trên nhánh `feature/flutter-mobile` (nhánh `Khoa` giữ nguyên tại `e89df50c996319571bfa2a039e96d1d949ffc178`, `frontend/` có 0 dòng diff).
- **Lịch sử commit từng chặng Phase 2 trên `feature/flutter-mobile`:**
  1. `4554101` — Mốc kết thúc Phase 1 (baseline trước sửa lỗi Phase 2).
  2. `4fbfea3` — Ghi nhận baseline kiểm định Phase 2 (`BASELINE.md`, `ISSUE_REGISTRY.md`, `SCORECARD.md`).
  3. `0982364` — Sửa P1 xác thực 403, revalidation khi resume, feature gate, shell SafeArea và bảo mật release.
  4. `ba77712` — Sửa trọn bộ 15 P1 nghiệp vụ, an toàn trẻ em, race condition và bổ sung kiểm thử hồi quy.
  5. `287d180` — Chuẩn hóa kiến trúc không vòng phụ thuộc, tối ưu kích thước file và UI 320dp/200%.
  6. Commit cuối Phase 2 — Hoàn thiện live API/security tests, E2E iOS/Android, sửa R8 release, sửa UI theo ảnh thật và hồ sơ `docs/phase2_audit/`.
- **Lệnh quay lui về mốc trước Phase 2 (không phá lịch sử dùng chung):**
  ```bash
  git checkout feature/flutter-mobile
  git checkout -b rollback/pre-phase2 4554101
  ```
  Hoặc hoàn tác có kiểm soát từng commit bằng `git revert <commit-hash>` (tuyệt đối không `reset --hard` hay `push --force` lên nhánh đã chia sẻ).
