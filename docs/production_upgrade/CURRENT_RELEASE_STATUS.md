# KINDEXA MOBILE — TRẠNG THÁI PHÁT HÀNH HIỆN HÀNH & BẢNG CHẤM ĐIỂM NGHIỆM THU (`G0–G6`)

- **Ngày cập nhật:** `2026-12-08`
- **Repository tham chiếu:** `https://github.com/danhhoa20005/kindexa` (monorepo cục bộ: `/Users/MAC/Developer/school-management-mobile/mobile`, nhánh `feat/green-sunshine-rebuild-v3`)
- **Mốc Commit & Phiên bản:**
  - Baseline đặc tả (standalone `main`): `c5e61418373bc21a0381be811acab8d1be9cdd5c`
  - Monorepo `HEAD` cục bộ: `ec1a1a7bb7572ce21ad659657ee3960f89750303` (`WORKTREE_DIRTY = true` — giữ nguyên thay đổi chưa commit theo quy tắc không tự commit/push)
  - Phiên bản ứng dụng: **`0.2.5+7`** (`APP_CHANNEL=store | internal | dev`)
- **Điểm Chất lượng Sản phẩm (20 Nhóm Trọng số Mục 16):**
  - Trước nâng cấp (Baseline tham chiếu): **`74.5 / 100`** (`74.54`)
  - Sau nâng cấp `G0–G6` (Chấm nghiêm ngặt theo bằng chứng thực chứng): **`85.4 / 100`** (**`85.44 / 100`**, tăng **`+10.90` điểm**)
  - *(Khối kỹ thuật thuộc phạm vi tự chủ của mã nguồn Mobile đã đạt trung bình `~89.5/100`; khoảng cách `4.56` điểm tới mốc `>= 90/100` nằm đúng ở các phần nghiệm thu ngoài Mobile `DEP-01..10` — tuyệt đối không tự cộng điểm khi chưa đóng nghiệm thu thực địa).*
- **Quyết định Phát hành (`RELEASE_DECISION`):**
  - **`NO_GO`** đối với **Nộp xét duyệt Công khai Apple App Store & Google Play (`APP_CHANNEL=store`)** — do `HG-2..HG-7` còn phụ thuộc bên ngoài `DEP-01..10`.
  - **`PILOT_ONLY` *(Có điều kiện: hoàn tất `DEP-01` xoay vòng mật khẩu test cũ & dùng tenant staging dữ liệu giả `DEP-02`)*** đối với **Phát hành Thử nghiệm Nội bộ có Kiểm soát (`APP_CHANNEL=internal`)** — toàn bộ lỗi P0 phía Mobile đã đóng (`0` P0 client mở) và cổng kỹ thuật `HG-1` đạt `100% PASS`.

---

## 1. Bảng Chấm Điểm 20 Nhóm Tiêu chí Sản phẩm (Đối chiếu Trọng số Mục 16)

| # | Nhóm Tiêu chí | Trọng số | Baseline (`/10`) | Điểm Quy đổi Cũ | Sau `G0–G6` (`/10`) | Điểm Quy đổi Mới | Bằng chứng Thực tế & Giới hạn Chưa Tự Cộng Điểm |
|---:|---|---:|---:|---:|---:|---:|---|
| 01 | Hoàn thiện chức năng | 8% | 7.5 | 6.00 | **8.6** | **6.88** | Kiểm định đủ `28` feature × `68` page × `7` role + subtype; đóng toàn bộ lỗi fail-closed dị ứng/đón trả/học phí/HR; trừ phần `GAP-BE-01` hủy đơn nghỉ & live staging (`DEP-02/10`). |
| 02 | UX | 8% | 8.0 | 6.40 | **8.8** | **7.04** | Menu IA 7 vai trò + tìm kiếm không dấu, vuốt back đa tầng Android 16, thử lại độc lập 8 khối Home PH, che SĐT cổng mặc định; chờ đo usability nhân sự thật (`HN-025`). |
| 03 | UI | 5% | 8.2 | 4.10 | **9.0** | **4.50** | Sửa dứt điểm `7/7` vi phạm `MIC-015` (`ui_micro_standard` PASS 100%), đồng bộ 45 icon Duotone 2D + `HnIconPod`, `14/14` Golden `0.00%` pixel diff. |
| 04 | Accessibility | 5% | 7.4 | 3.70 | **8.4** | **4.20** | Bảo toàn đường cong `TextScaler` phi tuyến OS, `0` `TextOverflow.ellipsis`, `320×568 @ 200%` PASS, cửa sổ double-back `5s` cho trợ năng; chờ TalkBack/VoiceOver máy thật (`DEP-09`). |
| 05 | Clean Architecture | 7% | 8.8 | 6.16 | **9.4** | **6.58** | `28` feature Clean Architecture, `100%` Full `Bloc<Event, State>`, `0` `Cubit`, `0` chu trình file/feature trên `969` tệp `lib/` (`check_architecture.dart --graph` PASS). |
| 06 | Code và bảo trì | 5% | 7.6 | 3.80 | **8.7** | **4.35** | Làm phẳng `PushNotificationBloc._onStarted` (`4 → 2`) & `ParentHomeBloc._executeSectionRetry`, `0` lỗi strict analyze, `0` `// ignore:`, cải thiện `13` chỉ số legacy ratchet. |
| 07 | Bảo mật | 7% | 7.0 | 4.90 | **8.3** | **5.81** | `SecureTokenStorage` fail-closed + rollback đĩa + chống race login/logout (`SEC-02`), SHA-256 FIPS 180-4, che BHYT/IP/PII log, `scan_secrets.py` `0` lộ lọt; chờ xác nhận rotate mật khẩu cũ (`DEP-01`). |
| 08 | Multi-tenant và phân quyền | 6% | 6.8 | 4.08 | **8.3** | **4.98** | Khóa `route_guard` toàn bộ subpath theo 7 role + chức danh (`SEC-03/04`), tự xóa phiên khi `/auth/me` lệch `tenantId`/`userId`; chờ pentest BOLA Tenant A/B trên staging (`DEP-02`). |
| 09 | API và toàn vẹn | 5% | 7.6 | 3.80 | **8.8** | **4.40** | Đối soát `248/248` cặp `(method, path)`, `requireStrictDataList` fail-closed, trần tiền nguyên VND, khóa kỳ `!(periodInfo?.isOpen ?? false)`, `IdempotencyKeySlot` xoay khóa theo body; chờ DB staging (`DEP-03`). |
| 10 | Mạng/offline | 5% | 7.7 | 3.85 | **8.8** | **4.40** | `Stopwatch` monotonic `totalDeadline`, không retry mutation, `426`/`503`, `PreferencesMigrator` v2 quét xóa khóa nhạy cảm biên `._-` (`NET-03`), giữ khóa `writeRecoveryFailure` khi offline. |
| 11 | QA | 6% | 7.4 | 4.44 | **8.3** | **4.98** | `1,389 / 1,389 PASS` (`0` FAIL, `0` SKIP); `DOMAIN_DATA_BLOC` tăng `69.90% → 77.65%`, `CRITICAL_PATHS` tăng `81.98% → 85.83%`; chưa chạm trần mục tiêu nội bộ `80/85/90%` & chưa chạy live UAT (`DEP-02/09`). |
| 12 | Hiệu năng | 4% | 7.0 | 2.80 | **7.9** | **3.16** | `100%` giải phóng tài nguyên lifecycle, dừng polling nền, trần `ImageCache` `120` ảnh/`64 MiB`, soak `60x`/`50x` PASS, giảm `-546,924 B` asset; chưa đo `--profile` máy thật (`DEP-09`). |
| 13 | Android/iOS native | 4% | 8.0 | 3.20 | **8.6** | **3.44** | Android API 36, `check_16kb_elf.py` `6/6` PASS, tách sạch manifest Store/Internal, CI baseline signed AAB `85.4 MB` PASS, iOS Simulator `Xcode 26.6` & `PrivacyInfo.xcprivacy` PASS; chờ ký IPA (`DEP-07`). |
| 14 | CI/CD và phát hành | 4% | 6.8 | 2.72 | **8.5** | **3.40** | Gắn cổng `--require-store-urls` (`7/7` fixture âm), `verify_supply_chain.py` & `verify_distribution_channel.py` vào `mobile-release.yml` trước bước ký; chờ push & chạy track Store (`DEP-07`). |
| 15 | Pháp lý/quyền riêng tư | 5% | 5.5 | 2.75 | **6.8** | **3.40** | Đồng bộ `03_DATA_INVENTORY.md` & `02_POLICY_MATRIX.md` lên `0.2.5+7`, trang Privacy/Terms pre-login; chờ URL HTTPS thật & phê duyệt Legal/DPO theo Luật `91/2025/QH15` (`DEP-08`). |
| 16 | Vận hành | 4% | 6.8 | 2.72 | **8.4** | **3.36** | Khôi phục lỗi khởi động `BootstrapRecoveryHost`, chẩn đoán xem trước sạch PII `SafeDiagnosticsSheet`, che BHYT/IP trong `RedactedLogger`, 9 runbook sự cố; chờ diễn tập vận hành (`DEP-08`). |
| 17 | Đa ngôn ngữ | 3% | 8.5 | 2.55 | **9.4** | **2.82** | `4,642` khóa VI/EN khớp `100%`, `808` khóa `PureL10n`, `0` rò ký tự Việt trong `lib/`, kiểm thử 3 múi giờ (`UTC`, `ICT`, `PST`) tích hợp trong `run_quality_gates.sh --full`. |
| 18 | Chat/Push | 3% | 5.7 | 1.71 | **7.0** | **2.10** | Làm phẳng `PushNotificationBloc`, `MTEST-01..27` PASS, ẩn PII màn khóa, `ChatSafetyDialog` trung thực; chờ Firebase/APNs `FTEST-01..12` (`DEP-04`), Backend Outbox (`DEP-05`) & UGC (`DEP-06`). |
| 19 | Asset/Design System | 3% | 8.6 | 2.58 | **9.4** | **2.82** | Cắt gọn `85` tệp thừa (`-546,924 B`), 45 icon Duotone 2D đồng bộ, `28/28` pytest + `validate --all` + `registry --strict-unused` PASS, đầy đủ provenance & license `OFL.txt`. |
| 20 | Tài liệu/bàn giao | 3% | 7.6 | 2.28 | **9.4** | **2.82** | Hoàn tất đủ 8 hồ sơ chuẩn tại `docs/production_upgrade/` liên kết chặt với `docs/release_readiness/` & `docs/operations/`, `STATUS_SUM_CHECK = 38/38`, rõ owner `DEP-01..10`. |
| **TỔNG** | **20 Nhóm** | **100%** | — | **`74.54`** *(74.5)* | — | **`85.44`** *(+10.90)* | **Tăng thực chất `+10.90 / 100` điểm; sẽ vượt `>= 91.0 / 100` ngay khi đóng `DEP-01..10`** |

---

## 2. Danh mục 8 Hồ sơ Đầu ra Bắt buộc (`docs/production_upgrade/`)

1. [CURRENT_RELEASE_STATUS.md](CURRENT_RELEASE_STATUS.md) — Trạng thái tổng hợp, bảng điểm 20 nhóm & quyết định phát hành
2. [ISSUE_REGISTRY.md](ISSUE_REGISTRY.md) — Sổ đăng ký `38/38` task `G0–G5` (`STATUS_SUM_CHECK = 38`)
3. [FEATURE_SCREEN_MATRIX.md](FEATURE_SCREEN_MATRIX.md) — Ma trận `28` phân hệ × `68` tệp màn hình × `7` vai trò + subtype
4. [BACKEND_BLOCKERS.md](BACKEND_BLOCKERS.md) — Gói bàn giao `DEP-01..DEP-10` kèm Owner & tiêu chí đóng
5. [TEST_EVIDENCE.md](TEST_EVIDENCE.md) — Bằng chứng thực thi toàn bộ cổng `G6` (`exit 0`) & bảng LCOV 4 tầng
6. [PERFORMANCE_UI_EVIDENCE.md](PERFORMANCE_UI_EVIDENCE.md) — Bằng chứng tinh gọn gói (`-546,924 B`), vòng đời tài nguyên, Golden & A11y
7. [IMPLEMENTATION_REPORT.md](IMPLEMENTATION_REPORT.md) — Báo cáo kỹ thuật nguyên nhân gốc, thiết kế sửa chữa & kiểm thử `RED → GREEN`
8. [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md) — Đối soát 7 Hard Gates (`HG-1..HG-7`) và bảng ký duyệt phát hành

---

## 3. Khối Tóm tắt Bàn giao Chuẩn Mục 16.1

```text
BASELINE_SHA / FINAL_SHA / WORKTREE_DIRTY: standalone c5e61418373bc21a0381be811acab8d1be9cdd5c (monorepo HEAD ec1a1a7bb7572ce21ad659657ee3960f89750303) / ec1a1a7bb7572ce21ad659657ee3960f89750303 (chua commit theo quy tac) / true
VERSION / BUILD / CHANNEL / PLATFORM_SCOPE: 0.2.5 / 7 (0.2.5+7) / store + internal + dev (tach cung) / Android (minSdk 24, targetSdk 36, 16KB ELF) & iOS (iOS 15.0+, Xcode 26.6)
TASKS_TOTAL / VERIFIED_FULL / FIXED_CLIENT_VERIFIED: 38 / 9 / 18
ALREADY_FIXED_VERIFIED / OPEN / BLOCKED_EXTERNAL / DEVICE_ONLY: 3 / 0 / 6 / 2
NOT_RUN / NOT_APPLICABLE_APPROVED / STATUS_SUM_CHECK: 0 / 0 / 38 (9+18+3+0+6+2+0+0 = 38 PASS)
FEATURES_REVIEWED / PAGES_REVIEWED / ROLES_REVIEWED: 28/28 features / 68/68 page files (69 screen classes) / 7 roles + subtypes (vice_principal, kitchen_helper, non-security support staff; admin/superadmin blocked)
TESTS_EXECUTED / PASS / FAIL / SKIP (khong cong trung): 1389 / 1389 / 0 / 0 (1375 non-golden TZ=UTC + 14 golden 0.00% diff; +5/5 ICT & +5/5 PST da chay rieng khong cong trung)
LCOV_TOTAL / HANDWRITTEN / DOMAIN_DATA_BLOC / CRITICAL: 67.24% (57183/85041) / 72.70% (53050/72970) / 77.65% (19828/25536) / 85.83% (2690/3134 logic; 82.23% 5073/6169 gom ca UI)
STAGING_LIVE / PHYSICAL_DEVICE / POLICY_SIGNOFF: BLOCKED_EXTERNAL (DEP-02,03,05,10) / DEVICE_ONLY (DEP-04,09) / BLOCKED_EXTERNAL (DEP-06,08)
QUALITY_GATES / NATIVE_ARTIFACTS / CI_URLS: LOCAL G6 ALL EXIT 0 (format, strict analyze, arch graph, metrics ratchet, secrets, provenance+store-urls, supply-chain, channel-gradle, asset-pipeline 28/28, l10n 4642 VI/EN) / Local debug APK 16KB ELF 6/6 PASS + iOS Simulator Runner.app & PrivacyInfo.xcprivacy PASS (Baseline signed AAB 85.4MB PASS) / Baseline runs 48012638270, 48012638256, 48012638474 (cho phep push de chay CI tren working tree)
P0_OPEN / EXTERNAL_OWNERS / EXIT_CRITERIA: 0 Mobile P0 open (6 external/store P0-linked tasks tracked in DEP-01..10) / Owner, Backend, Infra, DevOps, Legal-DPO, QA-Lab / Xem chi tiet mobile/docs/production_upgrade/BACKEND_BLOCKERS.md
PRODUCT_SCORE_BEFORE / AFTER / EVIDENCE: 74.5/100 (74.54) / 85.4/100 (85.44, +10.90 diem; khong tu nang >=90 khi chua dong DEP-01..10) / mobile/docs/production_upgrade/{CURRENT_RELEASE_STATUS,TEST_EVIDENCE,IMPLEMENTATION_REPORT}.md
RELEASE_DECISION: NO_GO (Public App Store & Google Play Store submission cho toi khi dong HG-2..HG-7 / DEP-01..10) | PILOT_ONLY (Internal controlled staging pilot APP_CHANNEL=internal ngay sau khi Owner xac nhan DEP-01 rotate mat khau test cu & dung tenant staging DEP-02)
```
