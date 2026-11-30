# PHASE 2 — BÁO CÁO KIỂM THỬ & HỒI QUY (TEST REPORT)

> Tổng hợp toàn bộ kết quả kiểm thử tự động và E2E thực thi trên snapshot cuối cùng của nhánh `feature/flutter-mobile`.
> **Cam kết trung thực:** Không xóa test, không skip test, không giảm assertion, không giả lập kết quả để làm xanh giả.

---

## 1. Bảng Tổng Hợp Kết Quả Kiểm Thử (Baseline vs Final)

| Hạng mục kiểm thử | Lệnh thực thi | Baseline (`4554101`) | Final | Trạng thái | Log bằng chứng |
|---|---|---:|---:|---|---|
| **Format check** | `dart format --output=none --set-exit-if-changed lib test integration_test test_driver tools` | 0 lỗi | **0 lỗi (511 file)** | **PASS** | `evidence/final_static.log` |
| **Static analysis** | `flutter analyze --fatal-infos --fatal-warnings` | 0 lỗi | **0 lỗi** | **PASS** | `evidence/final_static.log` |
| **File length & Architecture** | `bash tools/check_file_length.sh` (gồm `check_architecture.dart`) | 24 vi phạm kiến trúc | **0 lỗi >350d, 0 vi phạm, 0 cycle, 0 Cubit** | **PASS** | `evidence/final_static.log`, `evidence/dependency_graph.txt` |
| **Unit / BLoC / Widget / Golden** | `flutter test --coverage -r compact` | 336 / 336 | **412 / 412 (+76 test mới)** | **PASS** | `evidence/final_tests.log` |
| **Line Coverage (Business Logic)** | `coverage/lcov.info` (loại trừ `lib/l10n/gen/`) | 81.4% (4,994/6,134) | **81.5% (5,685/6,978)** | **PASS (≥ 80%)** | `evidence/final_coverage_summary.txt` |
| **Live Multi-Tenant API & Security** | `flutter test test/integration/ --dart-define=LIVE_API_URL=http://127.0.0.1:5055/api/v1` | 2 / 2 (chưa đủ SEC-01/PAR/TCH) | **7 / 7 PASS** (2 tenant, 3 parent, 3 teacher, admin) | **PASS** | `evidence/live_api_security_test.log` |
| **Live UI E2E — iOS Simulator** | `flutter drive` trên `iPhone 17` (`iOS 26.5`) kết nối backend thật | Chưa chạy Phase 2 | **2 / 2 PASS + 10 ảnh thật** | **PASS** | `evidence/ios_e2e.log`, `evidence/ios_e2e_trace.json` |
| **Live UI E2E & Perf — Android (`--profile`)** | `flutter drive --profile` trên `Pixel_9` (`Android 17` arm64) kết nối backend thật | Chưa chạy | **2 / 2 PASS + 10 ảnh thật + perf** | **PASS** | `evidence/android_profile_e2e.log`, `evidence/android_profile_clean.log` |
| **Release Artifact Security Scan (`SEC-05`)** | Quét `app-release.aab`, merged release Manifest, iOS `Runner.app`, `lib/` | Chưa chạy | **0 phát hiện** | **PASS** | `evidence/sec05_static_scan.log` |
| **Backend Jest Regression Smoke** | `cd backend && npx jest tests/chatScope.test.js --runInBand` | 3 / 3 | **3 / 3 PASS** | **PASS** | `evidence/backend_jest_smoke.log` |
| **Frontend React untouched** | `git diff Khoa -- frontend/` | 0 dòng | **0 dòng thay đổi** | **PASS** | Đã xác minh |

---

## 2. Phân Bổ Độ Phủ Dòng Mã Cuối Cùng (`coverage/lcov.info`)

> Phạm vi loại trừ minh bạch: chỉ loại trừ mã sinh tự động từ ARB trong `lib/l10n/gen/`. Toàn bộ mã Dart viết tay đều được tính.

| Tầng mã viết tay | Dòng được phủ | Tổng dòng | Tỷ lệ |
|---|---:|---:|---:|
| `domain/` (Entities, UseCases, Contracts) | 1,035 | 1,249 | **82.9%** |
| `data/` (DTO, Mappers, Repositories) | 1,302 | 1,402 | **92.9%** |
| `presentation/bloc/` (41 BLoCs) | 2,929 | 3,786 | **77.4%** |
| `core/` (không tính UI widgets/theme) | 310 | 403 | **76.9%** |
| `app/` (config, DI, router) | 109 | 138 | **79.0%** |
| **Tổng Business Logic (`I1`, mục tiêu ≥ 80%)** | **5,685** | **6,978** | **81.5%** |
| `UI pages & widgets` | 6,266 | 8,747 | **71.6%** |
| **Toàn bộ mã viết tay (`lib/` trừ `l10n/gen`)** | **11,951** | **15,725** | **76.0%** |

---

## 3. Đối Chiếu Kịch Bản Bắt Buộc (`PAR-01..05`, `TCH-01..06`, `SEC-01..05`)

| Mã | Kịch bản bắt buộc | Kết quả | Tệp test / Bằng chứng |
|---|---|---|---|
| **PAR-01** | Đổi giữa 2 con (`Gia Hân` ↔ `Minh Khôi`), không trộn dữ liệu, giữ dị ứng `severe` | **PASS** | `phase2_live_api_security_test.dart`, `profile_request_form_page_test.dart`, `ios_e2e.log` |
| **PAR-02** | Phụ huynh gửi đơn nghỉ → Giáo viên thấy (bị chặn duyệt 403) → Admin duyệt → Phụ huynh thấy `approved` | **PASS** | `phase2_live_api_security_test.dart` |
| **PAR-03** | Phụ huynh đăng ký lịch đón ngày mai → hủy hợp lệ → tải lại từ server xác nhận `cancelled` | **PASS** | `phase2_live_api_security_test.dart` |
| **PAR-04** | Hóa đơn thanh toán 1 phần (`partial` + `isOverdue`), hóa đơn chưa đóng quá hạn, biên lai thật (0 số giả) | **PASS** | `phase2_live_api_security_test.dart`, `ios_05`, `android_05` |
| **PAR-05** | Sổ chăm sóc, chat, thông báo, đăng xuất thu hồi phiên, đổi tài khoản sạch dữ liệu | **PASS** | `phase2_live_api_security_test.dart`, `ios_e2e.log`, `android_profile_clean.log` |
| **TCH-01** | Giáo viên 2 lớp (`Lớp Lá 1` + `Lớp Mầm 1`), đổi lớp sạch dữ liệu và mở danh sách đúng lớp | **PASS** | `phase2_live_api_security_test.dart`, `ios_e2e.log`, `android_profile_clean.log` |
| **TCH-02** | Điểm danh hàng loạt/cập nhật, tải lại xác minh bền vững, chống ghi trùng | **PASS** | `phase2_live_api_security_test.dart`, `teacher_attendance_bloc_test.dart` |
| **TCH-03** | Lưu sổ chung + lưu ý riêng (`PRIVATE-NOTE-GIA-HAN-PHASE2`): `parent` đọc được, `parent2` cùng lớp **không thấy** | **PASS** | `phase2_live_api_security_test.dart` |
| **TCH-04** | Bàn giao trực tiếp, bàn giao trùng lần 2 bị server trả `409 Conflict`, không optimistic update | **PASS** | `phase2_live_api_security_test.dart`, `teacher_pickup_bloc_test.dart` |
| **TCH-05** | Hoàn tác bàn giao hợp lệ OK; hoàn tác lần 2 trên trạng thái không hợp lệ bị server từ chối `409` | **PASS** | `phase2_live_api_security_test.dart` |
| **TCH-06** | Giáo viên bị chặn `403` khi thử duyệt đơn nghỉ, đọc lớp ngoài phân công (`Chồi 1`), đọc `/hr/payroll` | **PASS** | `phase2_live_api_security_test.dart` |
| **SEC-01..05** | Toàn bộ 5 bài kiểm thử bảo mật bắt buộc | **PASS** | `SECURITY.md`, `live_api_security_test.log`, `sec05_static_scan.log` |

---

## 4. Ghi Nhận Test Backend Có Sẵn Trước Baseline (Không Phải Hồi Quy)

- `backend/tests/parentStudentScope.test.js:546` có sẵn 1/42 ca lỗi trên nhánh `Khoa@e89df50` nguyên bản trước khi bắt đầu Phase 2 (đã ghi tại `BASELINE.md` và `KNOWN_ISSUES.md`).
- Không có bất kỳ test flaky nào trong 412 test Flutter hay 7 test Live API & Security.
