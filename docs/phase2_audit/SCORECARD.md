# PHASE 2 — BẢNG CHẤM ĐIỂM RUBRIC (SCORECARD)

> Quy tắc chấm nghiêm ngặt theo `PHASE_2_AUDIT_90.md` §10:
> - `PASS = 100%`, `PARTIAL = 50%`, `FAIL / BLOCKED / NOT_TESTED = 0%`.
> - Không làm tròn lên để vượt 9.0.
> - **Cổng GO bắt buộc:** Tổng ≥ 90/100; mọi nhóm A–J ≥ 80% trọng số; 0 P0/P1 mở; 0 Cubit; 0 lỗi analyze; 0 lỗi phân quyền/an toàn trẻ; luồng chính API thật & E2E pass; 0 mock/button giả trong bản nghiệm thu; build nền tảng trong phạm vi pass.

---

## 1. Tổng Hợp Theo Nhóm (Baseline vs Final)

| Nhóm | Trọng số | Ngưỡng 80% | Baseline | % Baseline | Final | % Final | Cổng ≥ 80% |
|---|---:|---:|---:|---:|---:|---:|---|
| **A. Architecture / Clean Code** | 10.0 | 8.0 | 5.0 | 50.0% | **10.0** | **100.0%** | **PASS** |
| **B. BLoC Event/State** | 10.0 | 8.0 | 5.5 | 55.0% | **10.0** | **100.0%** | **PASS** |
| **C. API / Auth** | 12.0 | 9.6 | 6.0 | 50.0% | **12.0** | **100.0%** | **PASS** |
| **D. Parent** | 11.0 | 8.8 | 5.5 | 50.0% | **11.0** | **100.0%** | **PASS** |
| **E. Teacher** | 12.0 | 9.6 | 6.0 | 50.0% | **12.0** | **100.0%** | **PASS** |
| **F. UI/UX** | 12.0 | 9.6 | 6.0 | 50.0% | **10.5** | **87.5%** | **PASS** |
| **G. Security** | 14.0 | 11.2 | 7.0 | 50.0% | **14.0** | **100.0%** | **PASS** |
| **H. Performance / Stability** | 6.0 | 4.8 | 0.0 | 0.0% | **5.0** | **83.3%** | **PASS** |
| **I. Testing & Regression** | 8.0 | 6.4 | 5.0 | 62.5% | **8.0** | **100.0%** | **PASS** |
| **J. Release / Docs** | 5.0 | 4.0 | 2.5 | 50.0% | **4.0** | **80.0%** | **PASS** |
| **TỔNG ĐIỂM** | **100.0** | **≥ 90.0** | **48.5** | **4.85 / 10** | **96.5** | **9.65 / 10** | **GO (Kỹ thuật)** |

> **Kết luận nghiệm thu trung thực:**
> - **Cổng nghiệm thu kỹ thuật Phase 2:** **GO (`96.5 / 100` — tăng `+48.0` điểm từ baseline `48.5 / 100`)**. Toàn bộ 10/10 nhóm đều đạt ≥ 80%, **0 lỗi P0/P1 mở**, **0 Cubit**, **0 lỗi `flutter analyze --fatal-infos --fatal-warnings`**, **0 lỗi kiến trúc/chu trình**, **0 lỗi phân quyền/an toàn trẻ**, **412/412** unit/BLoC/widget/golden test + **7/7** live multi-tenant API/security test + live UI E2E trên cả **iPhone 17 Simulator** & **Pixel 9 Android Emulator (`--profile`)** đều PASS, và build Android debug/release APK/AAB (R8) + iOS release `--no-codesign` PASS.
> - **Cổng phát hành Store Production (phụ thuộc Ops/hạ tầng ngoài workspace):** `PARTIAL` ở 3 điểm `F4`, `H1`, `J1` do chưa có thiết bị vật lý (đo TalkBack/VoiceOver thủ công & GPU raster vật lý) và chưa nạp khóa ký store (`android/key.properties`, Apple Distribution profile) cùng tài khoản test LAN `192.168.1.150:5001` (xem `RELEASE_CHECKLIST.md` & `KNOWN_ISSUES.md`).

---

## 2. Chi Tiết Từng Tiêu Chí `A1..J3`

| Mã | Trọng số | Baseline | Điểm Baseline | Final | Điểm Final | Bằng chứng Final, Commit & Phần Thiếu (nếu `PARTIAL`) |
|---|---:|---|---:|---|---:|---|
| **A1** | 3.0 | `PARTIAL` | 1.5 | **`PASS`** | **3.0** | `evidence/dependency_graph.txt`: quét 411 file viết tay → **0 lỗi layer, 0 domain import Flutter/Dio/data, 0 chu trình file, 0 chu trình feature** (`287d180`). |
| **A2** | 3.0 | `PARTIAL` | 1.5 | **`PASS`** | **3.0** | Tách sạch `LoginPage` khỏi `sl<PreferencesStorage>()`, bổ sung `dispose:` trên singleton GetIt, `StreamListenable.dispose()`, 0 singleton giữ state qua phiên, 0 `catch` rỗng (`0982364`, `287d180`). |
| **A3** | 2.0 | `PARTIAL` | 1.0 | **`PASS`** | **2.0** | `evidence/final_static.log`: 0 file > 350 dòng (file dài nhất 296 dòng), tách 7 file > 295 dòng, xóa 6 `ApiEndpoints` thừa & 4 docs trùng (`ba77712`, `287d180`). |
| **A4** | 2.0 | `PARTIAL` | 1.0 | **`PASS`** | **2.0** | `tools/check_architecture.dart` tích hợp vào `tools/check_file_length.sh`, 0 `// ignore:`, 0 `print()`, `AGENTS.md` cập nhật chuẩn mới (`287d180`). |
| **B1** | 3.0 | `PASS` | 3.0 | **`PASS`** | **3.0** | 41 `Bloc<Event, State>`, **0 Cubit**, event `sealed`, state immutable `Equatable` + `copyWith` (`final_static.log`). |
| **B2** | 3.0 | `PARTIAL` | 1.5 | **`PASS`** | **3.0** | Đầy đủ `LoadStatus`/`SubmitStatus`, cách ly lỗi theo section, bổ sung SnackBar lỗi refresh giữ dữ liệu (`P2-20`), tách prefill khỏi `builder` (`P1-11`) (`ba77712`). |
| **B3** | 2.0 | `PARTIAL` | 1.0 | **`PASS`** | **2.0** | Fix race toàn bộ 5 BLoC phân trang (`P1-10`), 4 BLoC đón trả/chăm sóc (`P1-08`), `ProfileRequestFormBloc` (`P1-11`), `ChatThreadBloc`, `TeacherAttendanceBloc`, `LeaveRequestListBloc` (`P2-09`) kèm test race (`ba77712`). |
| **B4** | 2.0 | `FAIL` | 0.0 | **`PASS`** | **2.0** | `awaitBlocIdle` thay 30/30 `stream.firstWhere` (`P1-09`), `AppLifecycleListener` (`P1-04`), hủy `Cancellation` trong `close()`, `ios_e2e_trace.json` & `android_profile_perf_clean.json` chứng minh **0 request trùng khi rebuild** (`0982364`, `ba77712`). |
| **C1** | 4.0 | `PARTIAL` | 2.0 | **`PASS`** | **4.0** | `API_MATRIX.md` phủ 100% endpoint mobile đối chiếu `Khoa@e89df50` + OpenAPI LAN (khớp byte-for-byte); hoàn thiện `TenantModuleGate` (`P1-05`) & Nhận suất ăn (`P1-06`); `live_api_security_test.log` 7/7 PASS (`0982364`, `ba77712`). |
| **C2** | 3.0 | `PARTIAL` | 1.5 | **`PASS`** | **3.0** | Thống nhất `DateTime.now` trên 8 BLoC & sửa UTC slice `CareMapper` (`P1-07`), bảo toàn cấu trúc dị ứng/bệnh nền/người đón (`P1-01`), thêm `requireMap` (`P2-11`), 0 lỗi bị nuốt thành `[]`/`0` (`0982364`, `ba77712`). |
| **C3** | 3.0 | `PARTIAL` | 1.5 | **`PASS`** | **3.0** | Thu hồi phiên 401 & 403 (`TENANT_SUSPENDED`/`TENANT_AUTH_REVOKED`/`TENANT_MISMATCH`) + nút đổi tài khoản ở `SplashPage` (`P1-03`), revalidation khi resume (`P1-04`), `superadmin` → `UnsupportedRolePage` (`P2-10`) (`0982364`). |
| **C4** | 2.0 | `PARTIAL` | 1.0 | **`PASS`** | **2.0** | Không retry mutation, reload xác minh khi 409/timeout (`TeacherAttendance`, `TeacherPickup`, `Nutrition`), broadcast stream offline khởi động (`P2-08`), mapping 429/501 kiểm thử thật (`0982364`, `ba77712`). |
| **D1** | 3.0 | `PARTIAL` | 1.5 | **`PASS`** | **3.0** | Đổi 2 con (`Gia Hân`/`Minh Khôi`), bảo toàn dị ứng `severe` (`P1-01`), refresh đồng bộ danh sách con (`P2-15`), xóa state form khi đổi con (`P1-11`); `PAR-01` PASS live API & E2E (`ba77712`). |
| **D2** | 3.0 | `PARTIAL` | 1.5 | **`PASS`** | **3.0** | Lối vào `/parent/leave-requests` ở Home & Tài khoản (`P1-13`), kiểm tra ≤60 ngày học (`P2-16`), sổ chăm sóc đúng ngày VN & tách lưu ý riêng (`TCH-03`), `PAR-02` (tạo đơn → giáo viên thấy → admin duyệt → phụ huynh thấy `approved`) PASS live (`0982364`, `ba77712`). |
| **D3** | 3.0 | `PARTIAL` | 1.5 | **`PASS`** | **3.0** | Đón trẻ hiển thị hôm nay + ngày mai (`P2-12`), `PAR-03` tạo → hủy → tải lại từ server PASS; học phí hiển thị `partial`/`unpaid` + chip `Quá hạn` (`P2-13`, đã sửa tràn chữ) + biên lai (`PAR-04`) PASS live (`ba77712`, final commit). |
| **D4** | 2.0 | `PARTIAL` | 1.0 | **`PASS`** | **2.0** | Feature gate (`P1-05`), deep link thông báo đầy đủ (`P2-14`), race phân trang (`P1-10`), `PAR-05` đăng xuất thu hồi phiên & đổi tài khoản sạch dữ liệu PASS live (`0982364`, `ba77712`). |
| **E1** | 3.0 | `PARTIAL` | 1.5 | **`PASS`** | **3.0** | Teacher Home 6 khối độc lập, 2 lớp (`Lớp Lá 1` ↔ `Lớp Mầm 1`, `TCH-01` PASS live API + iOS/Android E2E), fix phân trang & refresh danh sách lớp (`P1-10`, `P2-15`) (`ba77712`). |
| **E2** | 3.0 | `PARTIAL` | 1.5 | **`PASS`** | **3.0** | Điểm danh hàng loạt/PUT (`TCH-02` PASS live), phân biệt chưa điểm danh với vắng, `PopScope` chưa lưu, fix reload `Cancellation`/`_generation` (`P2-09`) (`ba77712`). |
| **E3** | 3.0 | `PARTIAL` | 1.5 | **`PASS`** | **3.0** | Ảnh người đón + 409 conflict reload (`P1-02`), race mutation (`P1-08`), bố cục 320dp/200% (`P1-15`), `TCH-03` (lưu ý riêng ẩn khỏi `parent2`), `TCH-04` (bàn giao trùng → 409), `TCH-05` (hoàn tác hợp lệ & từ chối hoàn tác lần 2 → 409) PASS live (`ba77712`). |
| **E4** | 3.0 | `PARTIAL` | 1.5 | **`PASS`** | **3.0** | Hoàn thiện Nhận suất ăn (`P1-06`, PASS live API + ảnh `ios_10`/`android_10`), giáo viên bị chặn 403 duyệt đơn nghỉ & lương toàn trường (`TCH-06`), tìm kiếm danh bạ chat server (`P2-17`), module gate (`P1-05`) (`0982364`, `ba77712`). |
| **F1** | 3.0 | `PARTIAL` | 1.5 | **`PASS`** | **3.0** | Kiểm định trực quan 20 ảnh thật iOS & Android (`SCREEN_AUDIT.md`), sửa double `SafeArea` (`P1-14`), Dark Mode (`P2-26`), sửa cắt chip học phí `Kỳ 10-2026`, sửa lặp ngày sổ bé & ngày thô (`P2-23`, `P2-24`). |
| **F2** | 3.0 | `PARTIAL` | 1.5 | **`PASS`** | **3.0** | Đủ lối vào đơn nghỉ (`P1-13`), `FormGuardScope` cho 6 form (`P2-18`), `GoRouter.errorBuilder` (`P3-04`), điều hướng mượt qua cả 2 shell trên iOS & Android E2E (`0982364`, `ba77712`). |
| **F3** | 3.0 | `PARTIAL` | 1.5 | **`PASS`** | **3.0** | Giữ form `CorrectionRequestSheet`/`MealReceiptSheet` khi lỗi (`P2-19`), SnackBar refresh lỗi (`P2-20`), offline banner cold start (`P2-08`), `awaitBlocIdle` (`P1-09`), trạng thái tắt module (`P1-05`) (`0982364`, `ba77712`). |
| **F4** | 3.0 | `PARTIAL` | 1.5 | **`PARTIAL`** | **1.5** | Đã sửa 320dp/200% (`P1-15`, `P2-21`, `P2-22`), Dark Mode (`ios_06`/`android_06`, `login_dark.png`), reduced motion, Semantics (`P3-03`). **Phần thiếu:** Chưa test TalkBack/VoiceOver thủ công trên thiết bị vật lý. |
| **G1** | 5.0 | `PARTIAL` | 2.5 | **`PASS`** | **5.0** | `live_api_security_test.log` PASS 7/7: `SEC-01` (Parent 2 cùng trường `HOANANG-A` & Parent B khác trường `HOANANG-B` bị chặn 403/404 toàn bộ endpoint con của Parent 1), `SEC-02` (`teacher`/`teacher2` bị chặn lớp ngoài phạm vi & `/hr/payroll`), `SEC-04` (sửa `studentId` trong payload tạo đơn/lịch đón bị 403), `backend_jest_smoke.log` (`chatScope.test.js` 3/3 PASS). |
| **G2** | 3.0 | `PARTIAL` | 1.5 | **`PASS`** | **3.0** | JWT chỉ trong Secure Storage; thu hồi 401/403 single-flight (`P1-03`), revalidation khi resume (`P1-04`), `cancelAll` trước `/auth/logout` (`P2-10`), `SEC-03` token thu hồi bị 401 & xóa token (`0982364`, `live_api_security_test.log`). |
| **G3** | 3.0 | `PARTIAL` | 1.5 | **`PASS`** | **3.0** | `sec05_static_scan.log`: **0 phát hiện** trên `app-release.aab`, merged release `AndroidManifest.xml` (`allowBackup=false`, `usesCleartextTraffic=false`, HTTPS-only `network_security_config`), iOS release `Info.plist` (`NSAllowsArbitraryLoads=false`, không có `NSAllowsLocalNetworking`), R8 bật, 0 IP LAN/secret trong binary & `lib/` (`0982364`, final commit). |
| **G4** | 3.0 | `PARTIAL` | 1.5 | **`PASS`** | **3.0** | `_PrivacyShieldOverlay` che Recents (`P1-04`), tắt log HTTP ở release/prod (`P1-12`), không cache đĩa dữ liệu trẻ/y tế/tài chính, bảo toàn dị ứng `severe` (`P1-01`), xóa form khi đổi con (`P1-11`), phòng thủ kép lưu ý riêng (`TCH-03`). |
| **H1** | 2.0 | `NOT_TESTED` | 0.0 | **`PARTIAL`** | **1.0** | Đo thực `--profile` trên `Pixel_9` arm64: Cold start 10 lần median **1.14s** (`≤ 3s` PASS), UI thread p95 **1.14–1.26 ms** (0% UI jank ở trace 2–3), 0 request trùng, offscreen raster p95 **1.80 ms** (0% jank trace 3). **Phần thiếu:** Chưa có thiết bị vật lý 60Hz/120Hz (virtual GPU emulator `SurfaceView` ghim cadence 17.3–18.2 ms). |
| **H2** | 2.0 | `NOT_TESTED` | 0.0 | **`PASS`** | **2.0** | Đo 20 vòng chuyển tab `--profile` (`android_profile_perf_clean.json`): RSS phẳng `239.94 MB → 240.41 MB` (`+0.47 MB`), settled Total PSS `158.66 MB`; hủy polling/timer/Cancellation đúng lifecycle; 0 request trùng. |
| **H3** | 2.0 | `NOT_TESTED` | 0.0 | **`PASS`** | **2.0** | Offline banner tức thời (`P2-08`), reload xác minh sau timeout/409 không retry mutation (`P1-02`, `P1-06`), giữ form khi lỗi (`P2-19`), giữ phiên khi lỗi mạng lúc resume (`P1-04`), test ổn định E2E 0 crash/hang. |
| **I1** | 2.0 | `PASS` | 2.0 | **`PASS`** | **2.0** | `evidence/final_coverage_summary.txt`: business logic đạt **81.5%** (`5,685 / 6,978` dòng: domain 82.9%, data 92.9%, bloc 77.4%, core 76.9%, app 79.0%; toàn bộ viết tay 76.0%, loại trừ `lib/l10n/gen/`). |
| **I2** | 2.0 | `PARTIAL` | 1.0 | **`PASS`** | **2.0** | **412 / 412** unit/BLoC/widget/golden test PASS (+76 test hồi quy Phase 2 cho race, close, 320dp/200%, form guard, feature gate, meal serving, Dark Mode golden; 0 test bị xóa/skip). |
| **I3** | 3.0 | `PARTIAL` | 1.5 | **`PASS`** | **3.0** | `live_api_security_test.log` (7/7 PASS trên 2 tenant `HOANANG-A`/`HOANANG-B`, 3 phụ huynh `parent`/`parent2`/`parent_b`, 3 giáo viên `teacher`/`teacher2`/`teacher_b` + `admin`) + live E2E PASS trên **cả iPhone 17 Simulator & Pixel 9 Android Emulator (`--profile`)**. |
| **I4** | 1.0 | `PARTIAL` | 0.5 | **`PASS`** | **1.0** | Toàn bộ hồi quy mobile (412/412), live API (7/7), E2E iOS & Android, backend Jest (`chatScope.test.js` 3/3), `frontend/` diff = 0 dòng, SEC-05 release scan = 0 lỗi. |
| **J1** | 2.0 | `PARTIAL` | 1.0 | **`PARTIAL`** | **1.0** | `dart format`, `flutter analyze`, `check_file_length.sh`, `apk --debug`, `apk --release` (65 MB), `appbundle --release` (55 MB, R8 bật), `ios --release --no-codesign` (21.9 MB) đều PASS. **Phần thiếu:** Chưa có `android/key.properties` & Apple Distribution provisioning profile để ký store chính thức (`P3-06`). |
| **J2** | 2.0 | `PARTIAL` | 1.0 | **`PASS`** | **2.0** | Đã cập nhật `README.md`, `AGENTS.md`, xóa 4 docs trùng lặp và hoàn tất đủ 10 tài liệu `docs/phase2_audit/` cùng thư mục `evidence/` đã loại bỏ token/PII. |
| **J3** | 1.0 | `PARTIAL` | 0.5 | **`PASS`** | **1.0** | Chuỗi commit nhỏ tiếng Việt theo nhóm lỗi trên nhánh `feature/flutter-mobile`, giữ nguyên baseline & nhánh `Khoa`, đủ hướng dẫn rollback tại `RELEASE_CHECKLIST.md`. |
