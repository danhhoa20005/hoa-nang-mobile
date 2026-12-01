# Báo Cáo Kiểm Thử Toàn Diện (TEST_REPORT)

- **Ngày thực thi:** 30/11/2026
- **Nhánh:** `feature/khoa-mobile-complete`
- **Trạng thái tổng thể:** **PASS 100% toàn bộ bộ kiểm thử tự động (Mobile + Backend + Web + Live Security + iOS E2E)**

---

## 1. Bảng Tổng Hợp Bằng Chứng Thực Thi

| Lớp kiểm thử | Lệnh thực thi | Kết quả thực tế | Exit Code |
|---|---|---|---:|
| Định dạng mã nguồn | `dart format --output=none --set-exit-if-changed lib test integration_test test_driver tools` | `539` file, `0` thay đổi | `0` |
| Phân tích tĩnh nghiêm ngặt | `flutter analyze --fatal-infos --fatal-warnings` | `No issues found!` (`2,6s`) | `0` |
| Kiểm tra kiến trúc & kích thước file | `bash tools/check_file_length.sh` (+ `tools/check_architecture.dart`) | `435` file viết tay, `0` vi phạm kiến trúc, `0` file cycle, `0` feature cycle, `0` file > 350 dòng, `0` Cubit | `0` |
| Unit + BLoC + Widget + Responsive Tests | `flutter test --coverage -r compact` | **`431 / 431` PASS** (`3m15s`) | `0` |
| Độ phủ mã nguồn (trừ `l10n/` sinh tự động) | Trích từ `coverage/lcov.info` | **Tổng thể: `74,5%`** (`12.710 / 17.068` dòng); **Logic nghiệp vụ (`bloc/data/domain/core/router`): `80,4%`** (`5.931 / 7.380` dòng) | `0` |
| Live Multi-Tenant Khoa API + Security + OTP | `flutter test test/integration/phase2_live_api_security_test.dart --dart-define=LIVE_API_URL=http://127.0.0.1:5056/api/v1 -r expanded` | **`6 / 6` PASS** (`1s`) trên backend `Khoa 74ca36e` cô lập (MongoDB 8.2.6 Replica Set) | `0` |
| Live iOS Simulator E2E + Chụp ảnh + Đo hiệu năng | `flutter drive --driver=test_driver/integration_test.dart --target=integration_test/phase2_e2e_capture_test.dart -d 8B9922BA-F0EF-436D-820F-E031CAF30D87 --dart-define=LIVE_API_URL=http://127.0.0.1:5056/api/v1 --dart-define=SCREENSHOT_PREFIX=ios_khoa --dart-define=RUN_PERF_BENCH=true` | **`All tests passed!`** (`1m14s`), `14` ảnh PNG thật + `ios_perf_data.json` | `0` |
| Hồi quy Backend (`Khoa` + bản vá P0 `care-reports`) | `npx jest tests/saas/qaReportFixes.test.js --runInBand --forceExit` | **`23 / 23` PASS** (`12,9s`) | `0` |
| Hồi quy Frontend Web React (`Khoa`) | `npm run build` | **`✓ built in 1.02s`** (`0` lỗi) | `0` |
| Build Mobile Production & Debug | `flutter build apk --debug`, `apk --release`, `apk --release --split-per-abi`, `ios --release --no-codesign` | **4 / 4 mục tiêu PASS** (`163 MB` / `65,3 MB` / `21–24,7 MB` / `22,0 MB`) | `0` |

---

## 2. Các Kịch Bản Mới Bổ Sung Đồng Bộ Nhánh `Khoa`

1. **`test/core/privacy_mask_and_khoa_sync_test.dart`:**
   - Kiểm chứng `PrivacyMask.money / phone / email / code` khớp 100% quy tắc `frontend/src/utils/privacyMask.js`.
   - Kiểm chứng `TenantModules` (`daily_care`, `announcementsAnyOf`, `hrInternalAnyOf`, `profileRequestsAnyOf`), `FailureMapper` (`410 Gone`, `503 MAINTENANCE_MODE`) và `SessionEvents.onModuleGateDesync` throttle 5 giây.
2. **`test/features/personal_profile/personal_profile_test.dart`:**
   - Kiểm chứng mapper + repository + `PersonalProfileBloc` (`GET/PUT /auth/me/profile`, đồng bộ `AuthUserProfileSynced`), che SĐT/Email/Lương mặc định và nút mở mắt, cảnh báo `FormGuardScope` khi sửa chưa lưu.
3. **`test/features/pickups/pickup_otp_test.dart`:**
   - Kiểm chứng mapper + repository + `TeacherPickupOtpBloc` (`GET /pickups/students-search?search=&page=`, `POST /pickups/pickup-otp`, `POST /pickups/pickup-otp/:id/verify`), `restartable()` tìm kiếm và `droppable()` chống gửi trùng OTP.
4. **`test/features/profile_requests/profile_change_diff_khoa_test.dart`:**
   - Xác minh `ProfileChangeDiff` bảo toàn `emergencyContact.relationship` khi chỉ sửa trường khác và diff chính xác `healthInsuranceCode`, `ethnicity`, `birthPlace`.
5. **Nhóm `KHOA-01..03` trong `test/integration/phase2_live_api_security_test.dart`:**
   - `KHOA-01`: Phụ huynh và Giáo viên đọc/cập nhật `/auth/me/profile` thật, xác minh không thể sửa trường bị khóa (lương, chức danh, mã nhân sự).
   - `KHOA-02`: Vòng đời 6 bước OTP đón hộ thật (`students-search` → `pickup-otp` → Phụ huynh đọc mã OTP 6 số trong `/notifications` → `pickup-otp/:id/verify` → `PATCH /pickups/:id/confirm` → `POST /pickups/:id/undo-handover`).
   - `KHOA-03`: `POST /auth/logout { all: true }` vô hiệu hóa lập tức token trên phiên khác (`401`).

---

## 3. Phạm Vi Chưa Chạy / Điều Kiện Môi Trường

- Không có bài test nào bị `skip` trái phép hay xóa bớt (số lượng tăng từ `336` lên `431` unit/widget test + `6` live multi-tenant test + `1` E2E full-journey driver test).
- Kiểm thử Android `--profile` trên máy thật / emulator chưa thực hiện trên máy host do giới hạn đĩa đầu phiên và không có thiết bị vật lý cắm kèm; đã ghi nhận trung thực trong `PERFORMANCE_REPORT.md` và `KNOWN_ISSUES.md`.
