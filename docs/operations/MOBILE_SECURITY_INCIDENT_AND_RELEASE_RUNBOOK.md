# KINDEXA MOBILE — SỔ TAY ỨNG PHÓ SỰ CỐ AN NINH, QUẢN TRỊ CHUỖI CUNG ỨNG & PHỤC HỒI PHÁT HÀNH (`OPS-01`, `OPS-05`, `OPS-08`, `OPS-12`)

---

## 1. Hồ sơ Xử lý Lộ Thông tin Xác thực Kiểm thử & Phương án Làm sạch Lịch sử Git (`OPS-01` — P0)

### 1.1. Những gì đã hoàn tất ngay trong Source & CI hiện hành (`FIXED_VERIFIED`)
1. **Loại bỏ triệt để khỏi Working Tree:** Toàn bộ bảng tài khoản kiểm thử văn bản thuần tại `docs/handoff/INTERNAL_RELEASE_HANDOFF.md` đã được thay bằng hướng dẫn lưu trữ cục bộ ngoài Git (`.local/HOA_NANG_TEST_ACCOUNTS.local.md`) và mẫu `<PLACEHOLDER>` [TEST_ACCOUNTS_TEMPLATE.example.md](../handoff/TEST_ACCOUNTS_TEMPLATE.example.md).
2. **Không khai thác hay tái phát tán:** Tuyệt đối không đăng nhập thử bằng thông tin đã lộ và không in lại bất kỳ tài khoản/mật khẩu nào trong log, test hay báo cáo.
3. **Cổng chặn tự động 3 lớp:** Bộ quét ẩn danh `tools/scan_secrets.py` (che 100% giá trị khớp, chỉ xuất `file:line | rule | len | sha256_prefix`) đã được kích hoạt trong `.githooks/pre-commit` (`--staged`), `tools/run_quality_gates.sh` và `.github/workflows/{mobile-quality-gates.yml,mobile-release.yml}`.

### 1.2. Hành động Bắt buộc Chờ Owner & Quản trị viên Kho mã Phê duyệt (`BLOCKED_EXTERNAL`)
Do tệp `INTERNAL_RELEASE_HANDOFF.md` từng xuất hiện trong lịch sử Git (monorepo commit `b661a45` và standalone mirror `ec1f37c5afe4f0537c2947aa7c19bb6262bae9c3`), xóa ở `HEAD` mới chặn lộ diện hiện tại, **chưa xóa khỏi các commit cũ**:

1. **Bước 1 — Thu hồi & Đổi mật khẩu ngay (Owner môi trường `KINDEXA-A` / Backend Admin):**
   - Đổi mật khẩu toàn bộ các tài khoản kiểm thử từng ghi trong bản bàn giao cũ trên môi trường `chaosin3d.io.vn`.
   - Tăng `authVersion` (`authVersion++`) trên các bản ghi `User` tương ứng để vô hiệu hóa tức thì mọi JWT đang lưu hành.
   - Ghi nhận thời điểm hoàn tất và xác nhận bằng văn bản để đóng trạng thái `BLOCKED_EXTERNAL` của `OPS-01`.
2. **Bước 2 — Làm sạch lịch sử Git có kiểm soát (Chỉ thực hiện SAU KHI Quản trị viên Repository phê duyệt):**
   - Thông báo toàn bộ thành viên tạm dừng push và sao lưu nhánh làm việc.
   - Chạy `git filter-repo` trên bản clone mirror sạch để thay thế đoạn văn bản nhạy cảm trong lịch sử commit:
     ```bash
     git clone --mirror https://github.com/danhhoa20005/kindexa.git hoa-nang-mobile.git
     cd hoa-nang-mobile.git
     git filter-repo --replace-text /path/to/admin-approved-replacements.txt
     ```
   - Yêu cầu GitHub Support / Admin thu dọn cached views/PR refs nếu cần và hướng dẫn toàn bộ thành viên clone mới (không merge nhánh cũ chứa lịch sử chưa lọc vào nhánh đã lọc).
3. **Bước 3 — Bật bảo vệ cấp nền tảng GitHub (Repo Admin):**
   - Trong `Settings -> Code security`: bật **Secret scanning** và **Push protection** cho repository `kindexa`.

---

## 2. Quản trị Chuỗi Cung ứng, Provenance & Quy tắc Nhánh/Tag (`OPS-05` & `OPS-08`)

### 2.1. Kiểm kê Phụ thuộc, Giấy phép & Advisory Bảo mật
- **Dart / Flutter (`pubspec.lock`):** `138` gói khóa chặt phiên bản (`flutter pub get --enforce-lockfile`), `0` dependency `source: git` hoặc `source: path` ngoài SDK; `0` gói mới được thêm tùy tiện.
- **iOS (`ios/Podfile.lock`) & Asset Pipeline (`requirements.lock`, `package-lock.json`):** Đầy đủ lockfile được theo dõi và cập nhật tuần tự qua `.github/dependabot.yml` (4 hệ sinh thái: `github-actions`, `pub`, `pip`, `npm`).
- **Android Gradle Wrapper (`gradle-wrapper.properties`):** Tải qua HTTPS chính thức `services.gradle.org` kèm ghim cứng `distributionSha256Sum=b84e04fa845fecba48551f425957641074fcc00a88a84d2aae5808743b35fc85` (`gradle-9.1.0-all.zip`), kiểm định tự động bởi `tools/verify_supply_chain.py`.
- **Giấy phép & Ghi nhận bản quyền (License Attribution):**
  - Font chữ `Nunito`: **SIL Open Font License 1.1** (`assets/fonts/OFL.txt` đóng gói sẵn).
  - Flutter SDK, Material Icons, `dio`, `bloc`/`flutter_bloc`, `go_router`, `equatable`, `shared_preferences`, `flutter_secure_storage`, `firebase_core`/`firebase_messaging`: giấy phép thương mại tương thích (**BSD-3-Clause / MIT / Apache-2.0** — `0` gói GPL/AGPL copyleft lây nhiễm).
- **Theo dõi Advisory (`GHSA-frr6-h895-5pxp`):** Đã được khắc phục hoàn toàn bằng việc cố định toolchain **Flutter `3.47.9` / Dart `3.13.7`** (`>= 3.47.8 / 3.13.7`) và khóa sàn chống hạ cấp tự động qua `tools/verify_version_provenance.py`.

### 2.2. Nguồn gốc Bản dựng (`Provenance`), Attestation & Ruleset Khuyến nghị cho Tổ chức
- Mọi bản build AAB trên `.github/workflows/mobile-release.yml` chạy cổng `tools/verify_version_provenance.py`, kiểm tra khớp tuyệt đối `git tag vX.Y.Z` ↔ `pubspec.yaml` ↔ `AppBuildInfo` ↔ Android/iOS, kiểm tra `check_16kb_elf.py` & `verify_distribution_channel.py --aab`, và xuất kèm `app-release.aab.sha256` + `release-provenance.json` (không chứa bí mật).
- **Đề xuất cho Repo Admin trên GitHub (`Rulesets` & `Attestations`):**
  1. Tạo **Branch Ruleset** cho `main`: bắt buộc Pull Request (>= 1 reviewer), chặn force-push/xóa nhánh, bắt buộc vượt qua status checks `Standards, Static Analysis, Architecture & Ratchet`, `Unit, BLoC, Widget & Gate Tests (Linux UTC)`, `Golden Tests (Linux FreeType, 0.00% pixel diff)` và `Android Debug Build Smoke, 16 KB ELF Gate & Release Fail-Closed Check`.
  2. Tạo **Tag Ruleset** cho `v*.*.*`: chỉ nhóm Release Maintainers được tạo tag, cấm xóa hoặc ghi đè tag đã phát hành.
  3. Khi chuyển sang GitHub Team/Enterprise hoặc public repo đủ quyền: bổ sung `actions/attest-build-provenance` (`id-token: write`, `attestations: write` riêng ở job đóng gói cuối) và xuất SBOM CycloneDX từ `pubspec.lock` / Gradle dependency graph.

---

## 3. Chính sách Giám sát Sau Phát hành & Lộ trình Staged Rollout / Phục hồi (`OPS-12`)

### 3.1. Giám sát Tối thiểu Quyền riêng tư (Mặc định Tắt Analytics / Crashlytics)
- **Mặc định bắt buộc:** **KHÔNG** tích hợp hay bật tự động Google Analytics, Firebase Crashlytics, Sentry hay bất kỳ SDK thu thập hành vi nào ở bản production hiện hành để bảo vệ tuyệt đối dữ liệu trẻ em theo Luật BVDLCN `91/2025/QH15` và Nghị định `356/2025/NĐ-CP`.
- **Nguồn giám sát vận hành mặc định (Platform-Native):**
  1. **Google Play Console -> Android Vitals:** Tỷ lệ crash-free sessions, ANR rate, excessive wakeups, slow cold start.
  2. **App Store Connect -> Xcode Organizer & MetricKit:** Crash reports đã ký hiệu hóa (symbolicated bằng tệp `app.*.symbols` lưu trữ nội bộ), hang rate, memory peak, launch time.
  3. **Hỗ trợ chủ động do người dùng kiểm soát (`OPS-11`):** Bảng `SafeDiagnosticsSheet` cho phép người dùng xem trước & sao chép `version`, `channel`, `platform`, `category`, `code`, `routePattern` (không ID) và `requestId` để đối chiếu trực tiếp với log máy chủ.
- **Cổng 7 bước bắt buộc trước khi bật bất kỳ SDK Crash Reporting bên thứ ba nào trong tương lai:** (1) Liệt kê từng trường SDK tự thu thập; (2) Tắt thu thập IP/Device Identifier quảng cáo; (3) Xác minh vùng lưu trữ & thời hạn xóa tự động; (4) Chứng minh `0` PII trẻ em đi qua breadcrumb/exception; (5) Cập nhật `03_DATA_INVENTORY.md`, `PrivacyInfo.xcprivacy` & Play Data Safety; (6) Cập nhật `PrivacyPage` URL công khai; (7) Có chữ ký phê duyệt của DPO/Owner.

### 3.2. Quy trình Phát hành Theo Giai đoạn (`Staged Rollout`) & Nguyên tắc Forward-Fix
1. **Thứ tự mở rộng bắt buộc:**
   - **Giai đoạn 0:** Internal Testing / TestFlight Internal (`100%` đội QA + đại diện 1 trường thí điểm, theo dõi 48 giờ).
   - **Giai đoạn 1:** Closed Track / Trường đầu tiên.
   - **Giai đoạn 2 (Public Store Staged Rollout / Apple 7-day Phased Release):** `5%` (24h) → `20%` (48h) → `50%` (48h) → `100%`.
2. **Nguyên tắc Phục hồi (Không hứa Downgrade Store, Không tạo Kill Switch vượt quyền Server):**
   - Google Play và Apple App Store **không hỗ trợ tự động hạ cấp (downgrade)** thiết bị người dùng đã cài bản mới về bản cũ.
   - Khi phát hiện lỗi nghiêm trọng (`SEV-1` / `SEV-2`): **Halt Staged Rollout / Pause Phased Release ngay lập tức** trên Console → chuẩn bị bản **Forward-Fix** (tăng `buildNumber` lớn hơn bản hiện hành `+8`, giữ tương thích ngược với `storage.schemaVersion = 2`) → chạy đủ cổng `run_quality_gates.sh --full` → nộp bản sửa khẩn cấp (Expedited Review trên iOS nếu cần).

---

## 4. Chín (09) Runbook Ứng phó Sự cố Vận hành Bắt buộc (`OPS-12`)

| # | Kịch bản Sự cố | Severity | Owner Chính | Điều kiện Cảnh báo | Hành động Cô lập Tức thời (`<= 15 phút`) | Quy trình Khắc phục (`Forward-Fix`) & Xác minh Sau Sự cố |
|---:|---|---|---|---|---|---|
| **RB-01** | **Crash tăng đột biến sau phát hành** | **SEV-1** | Mobile Lead & Release Eng | Crash-free sessions `< 99.0%` trên Android Vitals / Xcode Organizer hoặc `>= 5` báo cáo cùng mã `BOOT_*` / `SafeDiagnosticSummary`. | **Dừng ngay (Halt/Pause) staged rollout** trên Play Console / App Store Connect. Thu thập stack trace đã symbolicate bằng tệp debug symbols của đúng `FINAL_SHA`. | Viết regression test tái hiện RED → sửa lỗi → tăng `versionCode`/`buildNumber` → chạy đủ 5 cổng + Golden → phát hành bản vá `5%` để xác nhận tỷ lệ crash về `0` trước khi mở rộng. |
| **RB-02** | **Backend ngừng hoạt động hoặc quá tải** | **SEV-1** | Backend/Infra Lead | Health-check HTTPS lỗi `502`/`503`/`504` > 3 phút; Mobile hiển thị `AppOfflineBanner` hoặc lỗi `server_unavailable`. | Bật phản hồi chuẩn `503 {"code": "MAINTENANCE_MODE", "message": "..."}` tại cổng reverse-proxy/API để toàn bộ Mobile hiển thị `_MaintenanceOverlayBanner` và **tự động dừng retry** (ngăn bão truy cập). | Khôi phục Backend/DB → tắt `MAINTENANCE_MODE` → người dùng bấm *Thử lại* trên banner bảo trì → `AuthSessionRevalidated` tự gỡ banner và làm mới dữ liệu an toàn. |
| **RB-03** | **API Contract thay đổi gây lỗi mapping** | **SEV-2** | Backend Lead & Mobile Lead | Tỷ lệ `MalformedResponseFailure` (`category: invalid_data`) tăng trên một `routePattern` cụ thể. | Tuyệt đối không sửa tay dữ liệu DB trẻ em; xác định thay đổi schema bằng cách đối chiếu `x-request-id` từ `SafeDiagnosticSummary`. | Nếu Backend vô tình phá vỡ hợp đồng đã chốt: rollback/bổ sung trường tương thích phía Backend ngay; nếu là nâng cấp bắt buộc không tương thích ngược: Backend trả `426 CLIENT_UPDATE_REQUIRED` để Mobile hiện hướng dẫn nâng cấp rõ ràng, đồng thời phát hành bản Mobile mới. |
| **RB-04** | **Không nhận được thông báo đẩy FCM** | **SEV-2** | Backend Push Owner & Mobile Lead | Người dùng đã bật thông báo nhưng không nhận push ngoài màn hình; chuông trong app vẫn cập nhật. | Kiểm tra chứng chỉ APNs `.p8` / khóa FCM Server trên Backend, trạng thái cờ `FCM_ENABLED` của bản dựng và quyền thông báo hệ thống trên máy (`PushNotificationBloc`). | Đối chiếu mã lỗi đăng ký thiết bị (không log raw `fcmToken`/`fid`); lưu ý tin nhắn & chuông thông báo trong ứng dụng vẫn hoạt động bình thường qua REST (`UnreadBadgesBloc`). Xác minh gửi thử trên thiết bị thật Android + iOS ở cả 3 trạng thái foreground/background/terminated. |
| **RB-05** | **Phiên đăng nhập lỗi hàng loạt (`401`/`403`)** | **SEV-1** | Backend Auth Owner | Nhiều người dùng bị văng về màn `/login` cùng lúc với mã `TOKEN_INVALID` / `TENANT_AUTH_REVOKED`. | Kiểm tra ngay xem `JWT_SECRET` có vừa bị xoay vòng đột ngột, đồng hồ NTP máy chủ có lệch, hay trường bị khóa nhầm `tenant.status = suspended`. | Mobile đã thiết kế single-flight `notifyExpired` + xóa sạch token cũ nên không bị kẹt vòng lặp 401; sau khi Backend ổn định khóa/trạng thái trường, người dùng đăng nhập lại bình thường mà không cần gỡ cài đặt app. |
| **RB-06** | **Phát hiện nghi vấn rò rỉ dữ liệu hoặc lộ Credential** | **SEV-0 (P0)** | Security Officer, DPO & Backend Admin | Cảnh báo từ `scan_secrets.py`, GitHub Secret Scanning, hoặc báo cáo người dùng thấy dữ liệu ngoài phạm vi lớp/con. | **Trong 15 phút:** Khóa endpoint hoặc thu hồi toàn bộ phiên của tenant/tài khoản liên quan (`authVersion++` / `TENANT_AUTH_REVOKED`). Bảo toàn log `x-request-id` làm bằng chứng điều tra. | Vá lỗ hổng kiểm quyền server (`BOLA`) và/hoặc Mobile guard → thực hiện đánh giá tác động và thông báo theo quy định Luật BVDLCN `91/2025/QH15` & Nghị định `356/2025/NĐ-CP` dưới sự chủ trì của DPO → kiểm thử xâm nhập lại trước khi mở khóa. |
| **RB-07** | **Gói APK cập nhật nội bộ (`internal`) không hợp lệ** | **SEV-2** | Release Engineer | Người dùng bản nội bộ báo lỗi `APK_DOWNLOAD_FAILED` / sai SHA-256 / sai chữ ký gói cài đặt. | Gỡ asset lỗi hoặc chuyển bản GitHub Release đó sang trạng thái `Draft`. Cơ chế `AUD-02` trên Mobile đã tự chặn cài đặt và xóa tệp APK tạm khi SHA-256, `applicationId`, `versionCode` hoặc chữ ký chứng chỉ không khớp. | Đóng gói lại từ đúng commit sạch, ký cùng keystore dòng nội bộ, tạo lại `SHA256SUMS` từ chính tệp APK cuối cùng, kiểm chứng bằng `verify_version_provenance.py` trước khi mở lại Release. |
| **RB-08** | **Bản phát hành mới gây lỗi nghiệp vụ nghiêm trọng** | **SEV-1** | Product, Mobile & Release Lead | Phát hiện lỗi sai lệch thao tác nghiệp vụ trọng yếu (điểm danh, đón trả, học phí) trên bản vừa rollout. | **Dừng mở rộng rollout ở mức `%` hiện tại ngay lập tức.** Thông báo hướng dẫn thao tác tạm qua web trường nếu cần. | Khắc phục bằng bản **Forward-Fix** có `buildNumber` cao hơn, kiểm tra kỹ tương thích dữ liệu `PreferencesMigrator` để người dùng nâng cấp lên bản vá không mất thiết lập. Lưu toàn bộ biên bản nghiệm thu trước/sau sự cố. |
| **RB-09** | **Phát hiện Dependency có lỗ hổng bảo mật (CVE/GHSA)** | **SEV-2 / SEV-1** | Security & Mobile Architect | Cảnh báo từ GitHub Dependabot / OSV / Flutter Security Advisory. | Đối chiếu phiên bản khóa thực tế trong `pubspec.lock`, `Podfile.lock`, `gradle-wrapper.properties`, `requirements.lock` xem mã bị lỗi có thực sự được biên dịch và chạm luồng dữ liệu không tin cậy hay không. | Chỉ nâng cấp **đúng gói bị ảnh hưởng** (không nâng hàng loạt gây bất ổn), chạy trọn bộ `TZ=UTC bash tools/run_quality_gates.sh --full` + `verify_supply_chain.py` + `check_16kb_elf.py`, phát hành bản cập nhật bảo mật theo quy trình staged rollout. |
