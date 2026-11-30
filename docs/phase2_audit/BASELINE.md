# PHASE 2 — BÁO CÁO BASELINE (TRƯỚC KHI SỬA)

- **Thời điểm ghi nhận:** 2026-11-30 13:57–14:15 (+07:00)
- **Mục tiêu nghiệm thu:** ≥ 90/100 điểm theo `PHASE_2_AUDIT_90.md`, mọi nhóm A–J ≥ 80%, 0 lỗi P0/P1 mở, 0 Cubit, 0 lỗi analyze, 0 lỗi phân quyền/an toàn trẻ em.
- **Trạng thái nguồn khi lập baseline:** Sạch (`git status --short` rỗng, không thay đổi file mã nguồn trước khi hoàn tất ghi nhận baseline).

---

## 1. Thông tin Git, SDK & Môi trường

| Hạng mục | Giá trị thực tế |
|---|---|
| Repository | `https://github.com/Loc5783/school-management-api.git` |
| Nhánh phát triển mobile | `feature/flutter-mobile` (HEAD `45541013cb9b6d79fd57c9ea0a3a06c321c2fed4`) |
| Nhánh gốc nghiên cứu (chỉ đọc) | `Khoa` (`e89df50c996319571bfa2a039e96d1d949ffc178`) |
| Nhánh sửa backend đã merge vào `feature/flutter-mobile` | `fix/class-care-report-upsert` (`c53182e`) |
| Flutter SDK | `3.44.4` (channel `stable`, rev `ad70ec4617`) |
| Dart SDK | `3.12.2` (stable, `macos_arm64`) |
| SHA-256 `mobile/pubspec.lock` | `6d089391fda3ca85c2a0632d4021acde2d951b5b18828b47a29d2216da4fedbc` |
| Flavor / Runtime Config | `--dart-define=APP_ENV=dev|staging|prod`, `--dart-define=API_BASE_URL=...` |
| Android Emulators sẵn có | `Pixel_9`, `Pixel_9_Pro` (Android SDK 37.0.0) |
| iOS Simulators sẵn có | `iPhone 17` (`8B9922BA-F0EF-436D-820F-E031CAF30D87`), `iPhone 17 Pro`, Xcode 26.6 |

---

## 2. Đối chiếu Backend LAN vs Backend Test Cục Bộ

| Nguồn | URL | Kết quả đối chiếu |
|---|---|---|
| Server LAN (CHỈ ĐỌC — không có tài khoản test, không ghi dữ liệu) | `http://192.168.1.150:5001` | `/api/v1/health` & `/api/health` trả `200 OK`; `/api-docs.json` gồm 64 path khớp **100% byte-for-byte** với OpenAPI sinh từ nhánh `Khoa@e89df50`. Lưu ý: server LAN chạy nhánh chưa có patch `c53182e` (upsert sổ chăm sóc lớp) và không có tài khoản test công khai. |
| Backend Test Cục Bộ Cô Lập (AN TOÀN — dữ liệu giả `seedDemoFull.js`) | `http://127.0.0.1:5055/api/v1` | Chạy Express từ repo hiện tại (`SAAS_MODE=phase1e`), MongoDB cô lập trên `127.0.0.1:27091`, dữ liệu seed giả cho 2 tenant (`HOANANG-A`, `HOANANG-B`), 2 giáo viên/tenant. Cần bổ sung thêm phụ huynh thứ 2 cùng tenant `HOANANG-A` trong DB test cục bộ để kiểm thử đầy đủ `SEC-01`. |

---

## 3. Kiểm kê Mã Nguồn Baseline (`mobile/`)

| Hạng mục | Số lượng tại Baseline `4554101` | Ghi chú kiểm định |
|---|---|---|
| Feature module dưới `lib/features/` | 20 | auth, parent_home, teacher_home, students, classrooms, attendance, daily_care, leave_requests, pickups, nutrition, tuition, health, chat, notifications, feedback, profile_requests, staff_timekeeping, staff_payroll, announcements, settings |
| File Dart viết tay dưới `lib/` (trừ `l10n`, `*.g.dart`, `*.freezed.dart`) | 391 | 15 file > 250 dòng (tối đa 349 dòng), 0 file > 350 dòng |
| Tổng số `Bloc<Event, State>` | 41 | 0 `Cubit`, 0 GetX, 0 Provider/Riverpod thay thế BLoC |
| GoRouter routes | 51 | 1 route bị mồ côi khỏi UI phụ huynh (`/parent/leave-requests`) |
| Key đa ngôn ngữ (`vi` / `en`) | 802 | 15 key chưa sử dụng (`AUD-A-06`) |
| File test (`test/` + `integration_test/`) | 87 | 336 test cases pass tại baseline |
| `print()` / `Cubit` trong `lib/` | 0 / 0 | Đạt kiểm tra sơ bộ; chưa có script CI kiểm tra import layer & vòng phụ thuộc |

---

## 4. Kết Quả Kiểm Tra Tĩnh & Test Tại Baseline

Bằng chứng lưu tại:
- `docs/phase2_audit/evidence/baseline_static.log`
- `docs/phase2_audit/evidence/baseline_tests.log`

| Lệnh kiểm tra | Exit Code | Kết quả |
|---|---|---|
| `dart format --output=none --set-exit-if-changed lib test integration_test tools` | `0` | 482 files, 0 changed |
| `flutter analyze --fatal-infos --fatal-warnings` | `0` | 0 issues |
| `bash tools/check_file_length.sh` | `0` | 15 cảnh báo >250 dòng, 0 lỗi >350 dòng, 0 Cubit, 0 `print()` |
| `flutter test --coverage -r compact` | `0` | `336/336` test passed |
| Coverage tổng `lib/` (trừ `l10n`/gen) | — | `10,307 / 14,209` (**72.5%**) |
| Coverage nghiệp vụ (`domain` + `data` + `bloc` + `core` logic) | — | `4,994 / 6,134` (**81.4%**) |
| Coverage giao diện (`pages` + `widgets`) | — | `4,879 / 7,557` (**64.6%**) |
| Profiling `--profile` (H1–H3) | `NOT_TESTED` | Chưa đo cold start, jank, RAM loop 20 vòng tại baseline |
| Release build AAB / iOS `--no-codesign` | `NOT_TESTED` | Phase 1 mới build `apk --debug` và `apk --release`; chưa build `appbundle --release` & `ios --release --no-codesign` |

---

## 5. Tóm Tắt Phát Hiện Baseline (3 Luồng Kiểm Định Độc Lập)

Ba luồng kiểm định đọc độc lập (Kiến trúc/BLoC, API/Nghiệp vụ/Bảo mật, UI/UX/Accessibility) ghi nhận:
- **0 lỗi P0 vận hành chết hoàn toàn, nhưng có 15 lỗi P1 chặn nghiệm thu**, bao gồm các rủi ro **an toàn trẻ em / mất dữ liệu**:
  - `P1-01`: Gửi yêu cầu cập nhật hồ sơ học sinh làm hạ cấp dị ứng `severe` xuống `moderate` và làm mất `_id`/`photoURL`/xe của người đón ủy quyền (gây hỏng lịch đón 409).
  - `P1-02`: Màn hình xác minh bàn giao trẻ không hiển thị ảnh người đón dù bắt giáo viên tích "Đã đối chiếu ảnh", và phân loại nhầm lỗi `409` trùng bàn giao thành ngoại lệ đón trẻ vắng mặt.
  - `P1-03`, `P1-04`, `P1-05`: Thiếu xử lý thu hồi phiên HTTP `403` (`TENANT_SUSPENDED`, `TENANT_AUTH_REVOKED`...), thiếu revalidation khi app resume & màn che quyền riêng tư, và `Tenant.isModuleEnabled` chưa áp dụng ở bất kỳ màn hình nào.
  - `P1-06`: Thiếu luồng **Nhận suất ăn** cho giáo viên (`GET /nutrition/servings/operations`, `PUT /nutrition/servings/operations/:classroomId/received`).
  - `P1-07`: Lệch múi giờ kép `+14h` ở `lastUpdated` trên 8 BLoC và cắt chuỗi UTC trong `CareMapper`.
  - `P1-08`..`P1-11`: Race condition trong mutation BLoC (`add()` sau `close()`), 26 màn hình lỗi `StateError` khi thoát giữa pull-to-refresh, race `loadMore` vs `refreshing` trên 5 BLoC, rò dữ liệu con cũ khi đổi con trong `ProfileRequestFormPage`.
  - `P1-12`: Hardening release (`APP_ENV` mặc định `dev` kể cả `kReleaseMode`, thiếu `network_security_config.xml`, `data_extraction_rules.xml`, `backup_rules.xml`, R8 minify).
  - `P1-13`, `P1-14`, `P1-15`: Màn hình `/parent/leave-requests` bị mồ côi khỏi UI, khoảng trống kép `SafeArea` trên toàn shell, tên học sinh bị ép nát tại 320dp/200% font ở danh sách bàn giao đón trẻ.
- **Điểm Baseline theo Rubric §10:** **48.5 / 100 (4.85/10) — NO-GO** (chi tiết tại `SCORECARD.md`).
