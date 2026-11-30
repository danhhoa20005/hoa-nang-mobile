# PHASE 2 — BẢNG CHẤM ĐIỂM RUBRIC (SCORECARD)

> Quy tắc chấm nghiêm ngặt theo `PHASE_2_AUDIT_90.md` §10:
> - `PASS = 100%`, `PARTIAL = 50%`, `FAIL / BLOCKED / NOT_TESTED = 0%`.
> - Không làm tròn lên để vượt 9.0.
> - **Cổng GO bắt buộc:** Tổng ≥ 90/100; mọi nhóm A–J ≥ 80% trọng số; 0 P0/P1 mở; 0 Cubit; 0 lỗi analyze; 0 lỗi phân quyền/an toàn trẻ; luồng chính API thật & E2E pass; 0 mock/button giả trong bản nghiệm thu; build nền tảng trong phạm vi pass.

---

## 1. Tổng Hợp Theo Nhóm (Baseline vs Final)

| Nhóm | Trọng số | Ngưỡng 80% | Baseline | % Baseline | Final | % Final | Cổng ≥ 80% |
|---|---:|---:|---:|---:|---:|---:|---|
| **A. Architecture / Clean Code** | 10.0 | 8.0 | 5.0 | 50.0% | `PENDING` | — | `PENDING` |
| **B. BLoC Event/State** | 10.0 | 8.0 | 5.5 | 55.0% | `PENDING` | — | `PENDING` |
| **C. API / Auth** | 12.0 | 9.6 | 6.0 | 50.0% | `PENDING` | — | `PENDING` |
| **D. Parent** | 11.0 | 8.8 | 5.5 | 50.0% | `PENDING` | — | `PENDING` |
| **E. Teacher** | 12.0 | 9.6 | 6.0 | 50.0% | `PENDING` | — | `PENDING` |
| **F. UI/UX** | 12.0 | 9.6 | 6.0 | 50.0% | `PENDING` | — | `PENDING` |
| **G. Security** | 14.0 | 11.2 | 7.0 | 50.0% | `PENDING` | — | `PENDING` |
| **H. Performance / Stability** | 6.0 | 4.8 | 0.0 | 0.0% | `PENDING` | — | `PENDING` |
| **I. Testing & Regression** | 8.0 | 6.4 | 5.0 | 62.5% | `PENDING` | — | `PENDING` |
| **J. Release / Docs** | 5.0 | 4.0 | 2.5 | 50.0% | `PENDING` | — | `PENDING` |
| **TỔNG ĐIỂM** | **100.0** | **≥ 90.0** | **48.5** | **4.85 / 10** | `PENDING` | `PENDING` | **Baseline: NO-GO** |

---

## 2. Chi Tiết Từng Tiêu Chí `A1..J3`

| Mã | Trọng số | Baseline Trạng thái | Baseline Điểm | Lý do Baseline (Commit `4554101`) | Final Trạng thái | Final Điểm | Bằng chứng Final / Commit |
|---|---:|---|---:|---|---|---:|---|
| **A1** | 3.0 | `PARTIAL` | 1.5 | 13 import ngược `core → app/theme`, 9 chu trình `routes ↔ page`, chu trình `classrooms ↔ attendance`, `selection_scope` sai tầng (`P2-01..04`). | `PENDING` | — | — |
| **A2** | 3.0 | `PARTIAL` | 1.5 | `LoginPage` đọc trực tiếp `sl<PreferencesStorage>()`, 4 singleton thiếu `dispose:` (`P2-05`). | `PENDING` | — | — |
| **A3** | 2.0 | `PARTIAL` | 1.0 | 15 file >250 dòng (12 file >280), 15 l10n key thừa, 6 endpoint thừa, >30 magic route string (`P2-03`, `P3-01`, `P3-02`). | `PENDING` | — | — |
| **A4** | 2.0 | `PARTIAL` | 1.0 | Đạt `flutter analyze` nhưng thiếu script CI kiểm tra import layer, circular dependency, empty catch (`P2-06`). | `PENDING` | — | — |
| **B1** | 3.0 | `PASS` | 3.0 | 41 `Bloc<Event, State>`, 0 `Cubit`, 0 GetX, immutable state + `Equatable` đúng chuẩn. | `PENDING` | — | — |
| **B2** | 3.0 | `PARTIAL` | 1.5 | Thiếu refresh-error SnackBar ở 3 trang (`P2-20`), `HomeBloc` cập nhật `lastUpdated` khi mọi module lỗi (`P2-09`). | `PENDING` | — | — |
| **B3** | 2.0 | `PARTIAL` | 1.0 | Race condition ở `TeacherPickupBloc`, `ParentPickupBloc`, `TeacherCareBloc`, 5 BLoC phân trang và `ProfileRequestFormBloc` (`P1-08`, `P1-10`, `P1-11`, `P2-09`). | `PENDING` | — | — |
| **B4** | 2.0 | `FAIL` | 0.0 | 26 trang lỗi `StateError` trên `stream.firstWhere` khi thoát giữa refresh (`P1-09`), gọi `add()` sau `close()` (`P1-08`), thiếu `AppLifecycleListener` (`P1-04`), leak `_StreamListenable` (`P2-05`). | `PENDING` | — | — |
| **C1** | 4.0 | `PARTIAL` | 2.0 | `Tenant.isModuleEnabled` chưa áp dụng ở đâu (`P1-05`), thiếu endpoint nhận suất ăn giáo viên (`P1-06`). | `PENDING` | — | — |
| **C2** | 3.0 | `PARTIAL` | 1.5 | Lệch kép `+14h` trên 8 BLoC và UTC slice trong `CareMapper` (`P1-07`), 2 endpoint bỏ qua `requireMap` (`P2-11`). | `PENDING` | — | — |
| **C3** | 3.0 | `PARTIAL` | 1.5 | Thiếu thu hồi phiên HTTP 403 (`TENANT_SUSPENDED`, `TENANT_AUTH_REVOKED`) và khóa cứng tại `SplashPage` (`P1-03`), `superadmin` chưa route gọn (`P2-10`). | `PENDING` | — | — |
| **C4** | 2.0 | `PARTIAL` | 1.0 | Thiếu kiểm tra 409 conflict auto-refresh và serialize logout/cancel inflight (`P1-02`, `P2-10`). | `PENDING` | — | — |
| **D1** | 3.0 | `PARTIAL` | 1.5 | Lệch giờ `lastUpdated` (`P1-07`), pull-to-refresh Home chưa refresh danh sách con (`P2-15`), rò form khi đổi con (`P1-11`). | `PENDING` | — | — |
| **D2** | 3.0 | `PARTIAL` | 1.5 | `/parent/leave-requests` bị mồ côi khỏi UI (`P1-13`), thiếu kiểm tra ≤60 ngày học (`P2-16`), UTC slice sổ chăm sóc (`P1-07`). | `PENDING` | — | — |
| **D3** | 3.0 | `PARTIAL` | 1.5 | Mất dữ liệu người đón/hạ cấp dị ứng `severe` trong yêu cầu cập nhật (`P1-01`), thiếu hiển thị lịch đón ngày mai (`P2-12`), thiếu nhãn quá hạn học phí (`P2-13`). | `PENDING` | — | — |
| **D4** | 2.0 | `PARTIAL` | 1.0 | Thiếu feature gate (`P1-05`), thiếu một số deep link thông báo (`P2-14`), race phân trang chat/thông báo (`P1-10`). | `PENDING` | — | — |
| **E1** | 3.0 | `PARTIAL` | 1.5 | Lệch giờ `lastUpdated` (`P1-07`), race phân trang danh sách học sinh (`P1-10`), pull-to-refresh Home chưa làm mới phân công lớp (`P2-15`). | `PENDING` | — | — |
| **E2** | 3.0 | `PARTIAL` | 1.5 | Lệch giờ `lastUpdated` (`P1-07`), reload sau submit điểm danh thiếu `Cancellation`/`_generation` (`P2-09`). | `PENDING` | — | — |
| **E3** | 3.0 | `PARTIAL` | 1.5 | Không hiển thị ảnh người đón khi xác minh bàn giao, hiểu nhầm 409 trùng bàn giao thành vắng mặt (`P1-02`), race mutation (`P1-08`), tên trẻ bị ép ở 320dp (`P1-15`). | `PENDING` | — | — |
| **E4** | 3.0 | `PARTIAL` | 1.5 | Thiếu luồng nhận suất ăn giáo viên (`P1-06`), thiếu feature gate (`P1-05`), danh bạ chat giới hạn cứng 50 (`P2-17`). | `PENDING` | — | — |
| **F1** | 3.0 | `PARTIAL` | 1.5 | Ngày thô `YYYY-MM-DD` (`P2-23`), chuỗi cứng trong `StudentMapper` (`P2-24`), tương phản Dark Mode chưa đạt (`P2-26`). | `PENDING` | — | — |
| **F2** | 3.0 | `PARTIAL` | 1.5 | Màn hình mồ côi `/parent/leave-requests` (`P1-13`), 6 form thiếu `FormGuardScope` (`P2-18`), double `SafeArea` (`P1-14`), thiếu `GoRouter.errorBuilder` (`P3-04`). | `PENDING` | — | — |
| **F3** | 3.0 | `PARTIAL` | 1.5 | `CorrectionRequestSheet` mất dữ liệu khi lỗi (`P2-19`), offline cold start không hiện banner (`P2-08`), thiếu SnackBar lỗi refresh (`P2-20`), thiếu disabled-module state (`P1-05`). | `PENDING` | — | — |
| **F4** | 3.0 | `PARTIAL` | 1.5 | Tràn ngang ở 320dp + 200% font tại danh sách bàn giao (`P1-15`), 17 header thẻ (`P2-21`), bottom bar/sheet/filter (`P2-22`), thiếu một số Semantics (`P3-03`). | `PENDING` | — | — |
| **G1** | 5.0 | `PARTIAL` | 2.5 | Chưa kiểm thử end-to-end Parent A vs Parent B **cùng tenant** (`SEC-01`) và sửa ID/deep link trên API thật. | `PENDING` | — | — |
| **G2** | 3.0 | `PARTIAL` | 1.5 | Thiếu thu hồi phiên 403 (`P1-03`), thiếu revalidation khi resume (`P1-04`), chưa serialize logout vs sessionExpired (`P2-10`). | `PENDING` | — | — |
| **G3** | 3.0 | `PARTIAL` | 1.5 | `APP_ENV` mặc định `dev` cả trong `kReleaseMode`, thiếu XML backup/network security, chưa R8 minify/signing config (`P1-12`), ATS iOS (`P2-27`). | `PENDING` | — | — |
| **G4** | 3.0 | `PARTIAL` | 1.5 | Thiếu privacy shield che Recents (`P1-04`), rò dữ liệu con khi đổi con ở form hồ sơ (`P1-11`), hạ cấp dị ứng `severe` (`P1-01`). | `PENDING` | — | — |
| **H1** | 2.0 | `NOT_TESTED` | 0.0 | Chưa chạy đo cold start, frame timing/jank `--profile` và network trace trên thiết bị/emulator. | `PENDING` | — | — |
| **H2** | 2.0 | `NOT_TESTED` | 0.0 | Chưa chạy benchmark RAM 20 vòng điều hướng / đổi con / đổi lớp / đăng xuất-đăng nhập lại. | `PENDING` | — | — |
| **H3** | 2.0 | `NOT_TESTED` | 0.0 | Chưa kiểm chứng đầy đủ hồi phục offline/timeout/clock-skew/kill-app trong bộ test ổn định. | `PENDING` | — | — |
| **I1** | 2.0 | `PASS` | 2.0 | Unit test domain/data/BLoC/core logic đạt 81.4% line coverage (`4,994/6,134`). | `PENDING` | — | — |
| **I2** | 2.0 | `PARTIAL` | 1.0 | Thiếu test các race condition P1, `firstWhere` close, 320dp/200% overflow và form guard. | `PENDING` | — | — |
| **I3** | 3.0 | `PARTIAL` | 1.5 | Mới kiểm thử 1 phụ huynh/tenant và chưa đủ toàn bộ `PAR-01..05`, `TCH-01..06`, `SEC-01..05` trên cả Android & iOS. | `PENDING` | — | — |
| **I4** | 1.0 | `PARTIAL` | 0.5 | Chưa chạy hồi quy tổng thể sau sửa lỗi Phase 2 và chưa kiểm tra lại backend Jest smoke trên bản cuối. | `PENDING` | — | — |
| **J1** | 2.0 | `PARTIAL` | 1.0 | Chưa chạy `flutter build appbundle --release` và `flutter build ios --release --no-codesign`. | `PENDING` | — | — |
| **J2** | 2.0 | `PARTIAL` | 1.0 | Tài liệu `mobile/docs/` còn 4 bản trùng lặp và số đếm màn hình lệch thực tế (`P3-05`); chưa có đủ 10 tài liệu `phase2_audit/`. | `PENDING` | — | — |
| **J3** | 1.0 | `PARTIAL` | 0.5 | Chưa hoàn tất chuỗi commit nhỏ theo nhóm lỗi Phase 2 và tài liệu hướng dẫn rollback/phục hồi. | `PENDING` | — | — |
