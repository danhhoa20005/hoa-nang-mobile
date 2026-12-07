# HOA NẮNG MOBILE — BÁO CÁO KẾT QUẢ KIỂM THỬ HỒI QUY, UAT VÀ NGHIỆM THU (`v1.0`)

**Tài liệu tham chiếu gốc:** `HOA_NANG_MOBILE_TEST_PLAN_AND_UAT.md` (`v1.0` — `07/12/2026`), `HOA_NANG_PARENT_TEACHER_AGENT_UPGRADE_SPEC.md` (`32` hạng mục), `AGENTS.md`, `mobile/AGENTS.md`, `.specify/memory/constitution.md` (`v2.0.0`).  
**Repository:** [danhhoa20005/hoa-nang-mobile](https://github.com/danhhoa20005/hoa-nang-mobile)  
**Phiên bản ứng dụng kiểm định:** `0.2.0+2` (`AppBuildInfo.appVersion = 0.2.0`)

---

## 1. Thông tin lượt chạy thực thi (Mục 9.1)

| Thuộc tính | Giá trị thực tế đã xác minh |
|---|---|
| **Run ID / Ngày giờ (có múi giờ)** | `UAT-20261207-01` · `2026-12-07T09:35:35+07:00` → `2026-12-07T10:35:00+07:00` (`Asia/Ho_Chi_Minh`) |
| **Mốc kiểm tra đầu vào (Baseline Audit)** | `main` `8ee15c364c7998dfe290bddfc532382febf05908` / `9f98950def3ecbead03a6a87ac11044051a7b398` (so với mốc trước nâng cấp `77a1b7df1bc901b58fe5212bef73570ffedfeccf`) |
| **Commit bản vá P0/P1 & đồng bộ Golden Linux** | Monorepo `feat/green-sunshine-rebuild-v3`: `a46c8a1` → bản chốt cuối; Standalone `main`: `5c90033` → bản chốt cuối (working tree sạch `0` file bẩn) |
| **Build version / Build number** | `0.2.0+2` (`app-release.apk` `89,8 MB`, SHA-256: `d6577070a7f7e0c765584f55e98864843bf6f3d3b289a8fccc79db1b9771e79d`) |
| **Flutter / Dart / OS / Kiến trúc** | Local: `Flutter 3.44.4` (stable `ad70ec4617`) · `Dart 3.12.2` · `macOS 26.5.1` (`25F80`, `darwin-arm64`, RAM `16 GB`).<br>CI: GitHub Actions `ubuntu-24.04` (`x86_64` Linux FreeType, `TZ=UTC`) + `macos-26` (`Xcode 26` iOS Simulator). |
| **Môi trường đã thực chạy** | Local macOS (`U/R/B/W/G/I/C/A`), CI Ubuntu 24.04 (`C/G/U/R/B/W` + Android 16 KB ELF smoke), CI macOS 26 (`iOS Simulator smoke`). |
| **Tenant QA / Fixture ID / Cấu hình module** | Bộ fixture giả lập định danh `F01–F12` (`100%` dữ liệu tổng hợp, `0` PII thật, clock tất định `TZ=UTC` + `SchoolTime` `UTC+07:00`, ma trận `TenantModules` 4 tổ hợp `attendance`/`reports` + tắt từng phân hệ độc lập). |
| **Người thực thi / Kiểm tra** | Antigravity Agent (`Adaptive Core V7` · chế độ `FULL AUDIT`) dưới sự giám sát và phê duyệt trực tiếp của Chủ dự án. |
| **Số bài test Flutter thực chạy (tập rời nhau)** | **`1.200` bài non-golden (`PASS 100%`, `0 FAIL`, `0 SKIP`)** $\cap$ **`14` bài golden (`PASS 100%`, `0,00%` pixel diff trên cả macOS & Linux)** = **`1.214` bài kiểm thử tự động** trên **`215` file `*_test.dart`** (trong đó gồm `12` kịch bản `E2E-01..12` mô phỏng và `9` bài hồi quy mới trong `test/qa/uat_p0_regression_audit_test.dart`). |
| **Độ bao phủ mã nguồn (LCOV thực đo)** | Tổng LCOV: `51.405 / 80.391` (`63,94%`) · **Mã viết tay (loại `lib/l10n/gen/` & `*.g.dart`):** **`47.561 / 68.553` (`69,38%`, tăng `+3,63%` so với baseline `65,75%`)** · **Nghiệp vụ (`domain+data+bloc`):** **`15.631 / 22.740` (`68,74%`, tăng `+2,97%`)** · **Lõi nhạy cảm (`auth+network+storage+pickups`):** **`3.455 / 4.444` (`77,75%`)**. |
| **Phạm vi chưa thể chạy & Lý do trung thực** | 1. **Tầng `S` (Staging trực tiếp):** `BLOCKED_EXTERNAL` (`HN-013`) — chưa có tenant QA dữ liệu giả tách biệt được cấp phép; tuyệt đối không ghi điểm danh/OTP/bàn giao/đơn nghỉ thử nghiệm vào môi trường trường học chung.<br>2. **Tầng `D` (Thiết bị vật lý Android/iPhone):** `DEVICE_ONLY` (`HN-016`, `HN-033`) — `flutter devices` / `adb devices` xác nhận `0` máy vật lý kết nối cáp/Developer Mode trong phiên này; không dùng simulator hoặc debug build thay cho phép đo `--profile` hay TalkBack/VoiceOver thật.<br>3. **Hermes Cloud LLM (`AG-03`):** `BLOCKED_EXTERNAL` (`HERMES_BLOCKED`) — chờ người dùng đăng nhập provider 1 lần cho profile `agy-assist`; cầu nối CLI/DLP/fallback đã `PASS` và không ảnh hưởng ứng dụng Flutter. |

---

## 2. Bảng tổng hợp tiến độ 111 nhóm Test Case (Mục 11)

> [!IMPORTANT]
> **Quy tắc cộng gộp nghiêm ngặt theo Mục 3, 9.2 và 11:**
> - Một nhóm test case đa tầng (ví dụ `B/W/S` hoặc `W/D` hoặc `I/S`) **chỉ được tính vào cột `PASS` tổng hợp khi TẤT CẢ các tầng bắt buộc của nhóm đó đã thực chạy đạt `PASS`**.
> - Nếu tầng Mobile/CI/Mô phỏng (`U/R/B/W/G/I/C`) đã đạt `100% PASS` nhưng nhóm còn yêu cầu tầng Staging (`S`) hoặc Thiết bị thật (`D`) chưa có môi trường, nhóm đó được xếp trung thực vào cột **`BLOCKED_EXTERNAL / DEVICE_ONLY`** ở bảng tổng hợp, đồng thời ghi nhận rõ kết quả `PASS` của tầng Mobile ở cột đối chứng ngay bên cạnh và trong bảng chi tiết Mục 4.
> - `6` nhóm `AG-01..06` là kiểm thử môi trường Agent trên máy Mac, được báo cáo tách biệt với `105` nhóm kiểm thử sản phẩm.

| Nhóm | Số nhóm dự kiến | Kết quả tầng Mobile / CI / Mock (`U/R/B/W/G/I/C/A`) | `PASS` (đủ mọi tầng bắt buộc) | `FAIL` / `FLAKY` còn mở | `BLOCKED_EXTERNAL` (chờ Staging `S` / API ngoài) | `DEVICE_ONLY` (chờ máy thật `D`) | `NOT_RUN` | `N/A` đã duyệt |
|---|---:|---|---:|---:|---:|---:|---:|---:|
| **QG** | 9 | `9/9 PASS` | **9** | 0 | 0 | 0 | 0 | 0 |
| **GL** | 7 | `7/7 PASS` *(sau cập nhật & duyệt baseline Linux)* | **7** | 0 | 0 | 0 | 0 | 0 |
| **PH** | 12 | `12/12 PASS` ở tầng `U/R/B/W` | **9** | 0 | 0 | **3** *(`PH-06, 08, 11`)* | 0 | 0 |
| **PHX** | 14 | `14/14 PASS` ở tầng `U/R/B/W` | **2** *(`PHX-07, 09`)* | 0 | **9** *(`PHX-01..04, 06, 10..13`)* | **3** *(`PHX-05, 08, 14`)* | 0 | 0 |
| **GV** | 12 | `12/12 PASS` ở tầng `U/R/B/W` | **5** *(`GV-01..04, 11`)* | 0 | **4** *(`GV-07, 08, 10, 12`)* | **3** *(`GV-05, 06, 09`)* | 0 | 0 |
| **GVX** | 12 | `12/12 PASS` ở tầng `U/R/B/W` | **1** *(`GVX-08`)* | 0 | **8** *(`GVX-02, 03, 05..07, 09..11`)* | **3** *(`GVX-01, 04, 12`)* | 0 | 0 |
| **E2E** | 12 | `12/12 PASS` ở tầng `I` (mô phỏng liên vai trò) | **0** *(tầng `S` chưa chạy)* | 0 | **12** *(tầng `S` chờ `HN-013`)* | 0 | 0 | 0 |
| **SEC** | 11 | `11/11 PASS` ở tầng `U/R/B/W/C` | **1** *(`SEC-06`)* | 0 | **8** *(`SEC-01..05, 07, 10, 11`)* | **2** *(`SEC-08, 09`)* | 0 | 0 |
| **UX** | 9 | `3/3 PASS` cho nhóm có tầng `W/G` (`UX-01..03`) | **0** *(tầng `D` chưa chạy)* | 0 | 0 | **9** *(`UX-01..09`)* | 0 | 0 |
| **EXT** | 7 | Khóa an toàn 100% trên Client (`0` nút giả) | **0** | 0 | **7** *(`EXT-01..07`)* | 0 | 0 | 0 |
| *Cộng App (`QG..EXT`)* | *105* | *`92/92` nhóm có tầng Client/CI đạt `PASS` (`0 FAIL`)* | *34* | *0* | *48* | *23* | *0* | *0* |
| **AG** *(Môi trường)* | 6 | `5/6 PASS` + `1` cầu nối `PASS` / Cloud `BLOCKED` | **5** *(`AG-01, 02, 04..06`)* | 0 | **1** *(`AG-03` cloud login)* | 0 | 0 | 0 |
| **Tổng cộng** | **111** | **`0` lỗi Client/CI còn mở** | **39** | **0** | **49** | **23** | **0** | **0** |

**Các chỉ số theo công thức Mục 11:**
- **Phạm vi áp dụng:** `111 / 111` nhóm (`0` nhóm bị loại trừ `N/A`).
- **Tỷ lệ hoàn thành xác minh toàn phần (kể cả Staging & Thiết bị vật lý):** `39 / 111` (`35,14%`) tổng thể (`34 / 105 = 32,38%` cho khối App; `5 / 6 = 83,33%` cho khối Agent).
- **Tỷ lệ hoàn thành xác minh tầng Mobile Client & CI (`U/R/B/W/G/I/C`):** **`92 / 92` nhóm có tầng Client/CI đạt `PASS` (`100,0%`, `0 FAIL`, `0 FLAKY` còn mở)**.
- **Số lỗi phát hiện trong đợt UAT này:** **`6` lỗi (`4 P0`, `2 P1`) — đã sửa triệt để và đóng `6 / 6` (`0` lỗi Client mở)**.

---

## 3. Hồ sơ chi tiết các lỗi phát hiện, sửa gốc và kiểm thử lại (Mục 9.3 & 10)

### `ISS-UAT-001` — Chấp nhận bản ghi chăm sóc/điểm danh/đón trả thiếu ID bắt buộc hoặc lẫn phạm vi (`PH-04`, `P-01`, `PT-04`)
```text
Issue ID: ISS-UAT-001
Test case / requirement ID: PH-04 / P-01, PT-04
Mức độ / ưu tiên: P0
SHA / build / environment / fixture: 9f98950 (0.2.0+2) / Local macOS UTC / Fixture F05, F06
Tiền điều kiện: API trả danh sách báo cáo lớp thiếu classroomId, báo cáo lớp lẫn vào endpoint cá nhân, hoặc bản ghi đón trả thiếu studentId.
Bước tái hiện (đánh số):
  1. Gọi ParentHomeMapper.todayClassCare với classroomId='cls-1' trên JSON thiếu trường classroomId.
  2. Gọi ParentHomeMapper.todayPersonalCare với JSON mang classroomId + studentNotes (dấu hiệu báo cáo lớp).
  3. Gọi ParentHomeMapper.todayPickup với JSON thiếu studentId; gọi DailyCareRepositoryImpl.getClassCareReports('cls-1') với mảng lẫn cls-2 và bản ghi rỗng ngày.
Expected: Từ chối mọi bản ghi ngoài scope hoặc thiếu ID bắt buộc theo hợp đồng MongoDB backend; chọn bản ghi điểm danh mới nhất theo timestamp đúng studentId.
Actual (trước khi sửa): todayClassCare trả TodayClassCare hợp lệ dù thiếu classroomId; todayPersonalCare nhận nhầm payload lớp; todayPickup nhận bản ghi thiếu studentId; DailyCareRepositoryImpl giữ cả ['c-wrong', 'c-missing-id', 'c-no-date', 'c-ok'].
Tần suất: 1/1 (100% tất định — đã tái hiện FAIL trong task-11950).
Nguyên nhân gốc đã xác minh: Đối chiếu studentController.js & classroomCommunicationController.js xác nhận chỉ subdocument Student.dailyReports không mang studentId, còn ClassroomDailyCareReport và PickupRequest luôn bắt buộc có classroomId / studentId; điều kiện lọc cũ cho phép null/rỗng quá rộng.
Commit sửa / test hồi quy: a46c8a1 (main 5c90033) — parent_home_mapper.dart, parent_home_repository_impl.dart, daily_care_repository_impl.dart + test/qa/uat_p0_regression_audit_test.dart.
Kết quả retest: PASS (100% trên cả macOS & Linux UTC).
Người review / trạng thái: Antigravity V7 Audit — CLOSED.
```

### `ISS-UAT-002` — Tự gán `hasExactHeadcount = true` cho dữ liệu sĩ số mâu thuẫn / fallback và thiếu dự phòng khi `/reports` lỗi (`GV-03`, `GV-04`, `T-01`, `T-02`)
```text
Issue ID: ISS-UAT-002
Test case / requirement ID: GV-03, GV-04 / T-01, T-02, PT-04
Mức độ / ưu tiên: P0
SHA / build / environment / fixture: 9f98950 (0.2.0+2) / Local macOS UTC / Fixture F06, F10, F11
Tiền điều kiện: (a) /reports/class/:id thiếu totalStudents hoặc trả recorded > totalStudents; (b) /students tắt/lỗi nên chỉ có fallbackStudentCount từ bộ nhớ lớp; (c) reports=ON gặp lỗi 500 trong khi attendance=ON.
Bước tái hiện (đánh số):
  1. Gọi TeacherHomeMapper.classOverview({'className': 'Mầm 1', 'present': 15}) hoặc recorded=24 > totalStudents=22.
  2. Gọi TeacherHomeMapper.attendanceClassOverview với exactStudentTotal=null, fallbackStudentCount=20, 20 bản ghi present.
  3. Khởi chạy TeacherHomeBloc với reports=ON (trả ServerFailure 500) và attendance=ON.
Expected: (1, 2) hasExactHeadcount phải bằng false để Checklist Điểm danh hiện "Chưa xác minh" thay vì báo "Hoàn tất" giả; (3) tự động dự phòng sang getAttendanceClassOverview khi /reports lỗi.
Actual (trước khi sửa): hasExactHeadcount trả true (biến notRecordedCount thành 0 -> báo Hoàn tất sai); TeacherHomeBloc đẩy classOverview sang LoadStatus.failure dù attendance=ON.
Tần suất: 1/1 (100% tất định — đã tái hiện FAIL trong task-11950).
Nguyên nhân gốc đã xác minh: classOverview dùng intOr('totalStudents') mặc định 0 kèm hasExactHeadcount=true; attendanceClassOverview bật hasExactHeadcount=true trên cả fallbackStudentCount chưa xác minh; _fetchClassOverview chỉ rẽ nhánh theo cờ module tĩnh mà không fallback khi request /reports lỗi.
Commit sửa / test hồi quy: a46c8a1 (main 5c90033) — teacher_home_mapper.dart, teacher_home_bloc.dart + test/qa/uat_p0_regression_audit_test.dart.
Kết quả retest: PASS (100% trên cả macOS & Linux UTC).
Người review / trạng thái: Antigravity V7 Audit — CLOSED.
```

### `ISS-UAT-003` — Lộ thông báo OTP có `studentId` ngoài danh sách con của Phụ huynh và chưa che OTP văn bản tự nhiên trong log (`PHX-04`, `SEC-08`)
```text
Issue ID: ISS-UAT-003
Test case / requirement ID: PHX-04, SEC-08 / P-07, PT-04
Mức độ / ưu tiên: P0
SHA / build / environment / fixture: 9f98950 (0.2.0+2) / Local macOS UTC / Fixture F02, F12
Tiền điều kiện: Phụ huynh PH-A có con [A01, A02], nhận bản ghi thông báo lỗi định tuyến mang metadata studentId='stu-a03-stranger' và otpChallengeId; hoặc thông điệp lỗi chứa câu "Mã xác nhận đón bé: 482910".
Bước tái hiện (đánh số):
  1. Dựng NotificationsView với ChildSelectorBloc (children=[A01, A02]) và thông báo OTP của A03.
  2. Gọi RedactedLogger.redact('Mã xác nhận đón bé của phụ huynh là: 482910').
Expected: NotificationsView lọc ẩn và chặn mở sheet chi tiết đối với mọi thông báo gắn studentId không thuộc con của PH; RedactedLogger che chuỗi 6 số OTP trong văn bản.
Actual (trước khi sửa): Thông báo và sheet chi tiết OTP của A03 vẫn hiển thị trên màn hình; RedactedLogger giữ nguyên số 482910.
Tần suất: 1/1 (100% tất định — đã tái hiện FAIL trong task-11950).
Nguyên nhân gốc đã xác minh: _syncSelectedChildIfLinked chỉ kiểm tra quyền sở hữu để quyết định đổi bé chứ không chặn hiển thị/mở sheet khi studentId ngoại lai; biểu thức chính quy RedactedLogger chỉ bắt dạng key=value.
Commit sửa / test hồi quy: a46c8a1 (main 5c90033) — notifications_page.dart, redacted_logger.dart + test/qa/uat_p0_regression_audit_test.dart.
Kết quả retest: PASS (kèm vượt cổng localization_purity_test.dart).
Người review / trạng thái: Antigravity V7 Audit — CLOSED.
```

### `ISS-UAT-004` — Lọt hóa đơn khác `studentId` vào chi tiết học phí và tăng `lastUpdated` khi tải lỗi một phần (`PHX-10`, `SEC-06`)
```text
Issue ID: ISS-UAT-004
Test case / requirement ID: PHX-10, SEC-06 / P-09, PT-04
Mức độ / ưu tiên: P0
SHA / build / environment / fixture: 9f98950 (0.2.0+2) / Local macOS UTC / Fixture F02, F09, F10
Tiền điều kiện: Mở TuitionDetailPage kèm initialInvoice của học sinh không thuộc ChildSelectorBloc, hoặc tải chi tiết hóa đơn khi nguồn payments/adjustments gặp NetworkFailure.
Bước tái hiện (đánh số):
  1. Gọi TuitionRepositoryImpl.getStudentInvoices('stu-a01') với mảng chứa hóa đơn của 'stu-a02' và hóa đơn thiếu studentId.
  2. Mở TuitionDetailPage / gửi TuitionDetailStarted với initialInvoice của 'stu-stranger' khi đang chọn 'stu-a01'.
  3. Tải TuitionDetailBloc khi getInvoicePayments trả NetworkFailure.
Expected: Loại bỏ hóa đơn sai/thiếu studentId; từ chối initialInvoice ngoại lai; giữ nguyên lastUpdated cũ (null) khi có nguồn con tải lỗi.
Actual (trước khi sửa): Hóa đơn khác studentId vẫn được nhận; initialInvoice ngoại lai hiển thị thẳng lên màn chi tiết; lastUpdated vẫn nhảy sang giờ mới dù payments/adjustments lỗi.
Tần suất: 1/1 (100% tất định — đã tái hiện FAIL trong task-11950).
Nguyên nhân gốc đã xác minh: TuitionRepositoryImpl chưa lọc inv.studentId == targetStudentId; TuitionDetailPage/TuitionDetailBloc tin tưởng mù initialInvoice từ router extra; emit cuối của TuitionDetailBloc luôn gán lastUpdated: _clock().
Commit sửa / test hồi quy: a46c8a1 (main 5c90033) — tuition_repository_impl.dart, tuition_detail_bloc.dart, tuition_detail_page.dart + test/qa/uat_p0_regression_audit_test.dart.
Kết quả retest: PASS.
Người review / trạng thái: Antigravity V7 Audit — CLOSED.
```

### `ISS-UAT-005` — Liên kết Markdown tương đối kiểu monorepo trong `.agents/` bị đứt ở repo độc lập & `FLAKY` timer test dưới `--coverage` (`QG-02`, `QG-05`)
```text
Issue ID: ISS-UAT-005
Test case / requirement ID: QG-02, QG-05 / PT-02, PT-08
Mức độ / ưu tiên: P1
SHA / build / environment / fixture: 9f98950 / Standalone repo & Local --coverage
Bước tái hiện (đánh số):
  1. Kiểm tra toàn bộ đường dẫn tương đối `../../mobile/` và `../../../mobile/` trong `.agents/rules/*.md` và `.agents/skills/*/SKILL.md` trên cây thư mục standalone `hoa-nang-mobile`.
  2. Chạy `TZ=UTC flutter test --exclude-tags=golden --coverage` khi VM bật thu thập coverage làm chậm timer thực.
Expected: 0 liên kết đứt ở cả bố cục monorepo lẫn standalone; 0 bài test phụ thuộc độ trễ đồng hồ thực (`Future.delayed(55ms)`).
Actual (trước khi sửa): 2 file rules và 5 file SKILL.md chứa liên kết `../mobile/...` trỏ ra ngoài gốc repo độc lập; `chat_thread_bloc_test.dart:260` chờ cứng `55ms` cho timer `30ms` nên báo `Actual: <1> Expected: >=2` khi chạy kèm `--coverage`.
Commit sửa / test hồi quy: a46c8a1 (main 5c90033) — chuẩn hóa đường dẫn song song trong 8 file `.agents/` và thay `Future.delayed(55ms)` bằng `Completer` tất định trong `chat_thread_bloc_test.dart`.
Kết quả retest: PASS (`4` rules + `16` skills `0` dead links; `1.200/1.200` `--coverage` PASS ổn định).
Người review / trạng thái: Antigravity V7 Audit — CLOSED.
```

### `ISS-UAT-006` — 7 ảnh Golden Linux (`GL-01..GL-07`) chưa cập nhật theo bản nâng cấp UI Phụ huynh & Giáo viên (`PT-08`)
```text
Issue ID: ISS-UAT-006
Test case / requirement ID: GL-01..GL-07, QG-07 / P-02, P-03, T-01, T-03, T-12, PT-02, PT-03, PT-08
Mức độ / ưu tiên: P0 (chặn CI xanh)
SHA / build / environment / fixture: 8ee15c3 & 9f98950 / GitHub Actions ubuntu-24.04 (Flutter 3.44.4 FreeType)
Bước tái hiện (đánh số):
  1. Chạy job `Golden Tests (Linux FreeType, 0.00% pixel diff)` trên CI (`run 47732182677` / `47736178267`).
Expected: 14/14 ảnh golden dưới `test/app/goldens/linux/` khớp 0,00% pixel diff với giao diện đã duyệt.
Actual (trước khi sửa): 7/14 ảnh (`parent_home_{light,dark}`, `teacher_home_{light,dark}`, `menu_teacher_{light,dark}`, `notched_bar_positions`) lệch `0,35%..43,99%` do thư mục `goldens/linux/` vẫn giữ ảnh ngày `04/12` (`77a1b7d` trước nâng cấp 32 hạng mục), trong khi `goldens/*.png` macOS đã cập nhật ngày `06/12`.
Cách xử lý & kiểm duyệt: Chạy `workflow_dispatch` `export_linux_goldens=true` trên runner `ubuntu-24.04` (`run 47741993523`), tải artifact `linux-golden-baselines`, kiểm duyệt trực quan từng ảnh đối chiếu 1:1 với bản macOS (đúng thẻ chọn bé/lớp, cảnh báo dị ứng đỏ đầu trang, gộp thẻ sĩ số, checklist 1/3, thứ tự Menu mới, không tràn chữ), cập nhật vào `test/app/goldens/linux/` mà KHÔNG nới tolerance `0,00%`.
Kết quả retest: PASS (`14/14` Golden Linux & `14/14` Golden macOS khớp `0,00%` pixel diff).
Người review / trạng thái: Antigravity V7 Audit & Chủ dự án cấp quyền — CLOSED.
```

---

## 4. Ma trận kết quả thực thi chi tiết 111 nhóm Test Case (Mục 7 & 9.2)

### 4.1. Nhóm `QG` — Quality Gates, Repo độc lập & Kiểm định kỹ thuật (`9` nhóm)

| Case ID | Biến thể / Tầng | Actual result | Trạng thái | Bằng chứng / File / Issue |
|---|---|---|---|---|
| **QG-01** | Preflight, SHA, root & tài liệu / `C` | Xác định đúng gốc `mobile/` (monorepo) và `./` (standalone `hoa-nang-mobile`), bảo toàn working tree, đối chiếu đủ `AGENTS.md`, `constitution.md`, `02_API_CONTRACT.md`, `002-parent-teacher-agent-upgrade`. | `PASS` | Preflight log `task-11867`, `task-11879` |
| **QG-02** | Frontmatter & đường dẫn 4 rules + 16 skills / `C` | Đã phát hiện và sửa 7 liên kết `../mobile/` đứt ở standalone (`ISS-UAT-005`); script Python + step CI `Validate .agents/` xác nhận `4` rules + `16` skills hợp lệ `100%`. | `PASS` | `.agents/rules/*`, `.agents/skills/*`, `ISS-UAT-005` |
| **QG-03** | Lockfile, L10n ARB sync (`4.538` khóa), format, strict analyze / `C` | `flutter pub get --enforce-lockfile`, `merge_arb.dart`, `gen-l10n`, `dart format --set-exit-if-changed`, `flutter analyze --fatal-infos --fatal-warnings` đều `exit 0`, `0` diff, `0` cảnh báo. | `PASS` | `task-12086`, CI job `standards-and-static-gates` |
| **QG-04** | Clean Architecture, Zero-Cubit, Cycle & Metrics Ratchet / `C` | Quét `958` file `lib/` (`82` `*_bloc.dart`, `0` `Cubit`) + `215` file `test/`: `0` vi phạm kiến trúc/bảo mật, `0` file/feature cycle, ratchet giữ vững và cải thiện `13` chỉ số legacy. | `PASS` | `tools/check_architecture.dart`, `tools/check_quality_metrics.dart` |
| **QG-05** | Full non-golden test suite + LCOV coverage / `C` | Thực chạy `1.200 / 1.200 PASS` (`0 FAIL`, `0 SKIP`), đã khử `FLAKY` timer trong `chat_thread_bloc_test.dart`; LCOV mã viết tay đạt `69,38%` (`47.561/68.553`). | `PASS` | `task-12078`, `coverage/lcov.info`, `ISS-UAT-005` |
| **QG-06** | Canonical Golden macOS (`390×844 @2x`, `Nunito`) / `C, G` | `TZ=UTC flutter test --tags=golden test/app/` đạt **`14 / 14 PASS`** với sai số `0,00%` pixel diff. | `PASS` | `task-12078`, `test/app/golden_*_test.dart` |
| **QG-07** | Hai workflow CI chính trên cùng SHA cuối / `C` | Cả `Mobile Engineering Quality Gates` và `Mobile Production Hardening & Asset Pipeline CI` thực chạy trên cùng SHA cuối sau đồng bộ Golden Linux. | `PASS` | Xem Mục 6 & link CI trực tiếp trên `main` |
| **QG-08** | Asset security, SVG compiler, Android 16 KB ELF, iOS smoke & Release fail-closed / `C` | Asset lockfile/manifest/registry `PASS`; SVG compiler `PASS`; `check_16kb_elf.py` `8/8` thư viện 64-bit `PASS`; iOS `macos-26` / `Xcode 26` smoke `PASS`; workflow `release` xác nhận fail-closed an toàn khi thiếu keystore tổ chức (`run 47736537878`). | `PASS` | `task-12089`, CI `47736178432`, `47736537878` |
| **QG-09** | Truy vết 32 ID, Spec Kit 9 lệnh (`/speckit-converge`) & full gates / `C` | Đủ `32/32` ID trong `specs/002-parent-teacher-agent-upgrade/`, `0` mâu thuẫn giữa `constitution.md`, `spec.md`, `plan.md`, `tasks.md` và mã nguồn; full gates `exit 0`. | `PASS` | `specs/002-parent-teacher-agent-upgrade/`, Mục 5 |

### 4.2. Nhóm `GL` — Golden Linux (`7` nhóm P0 đã khép dứt điểm)

| Case ID | Màn hình & Tệp `test/app/goldens/linux/` | Tầng | Kết quả đối chiếu trực quan & Pixel test (`0,00%`) | Trạng thái | Bằng chứng |
|---|---|---|---|---|---|
| **GL-01** | `parent_home_light.png` (`390×844 @2x`, Light) | `G, C` | Thẻ `Bé Minh Anh • Lớp Mầm 1 • Cơ sở A` gọn, nút `Chọn bé` tách riêng, hero đến lớp/đón về rõ, `Lưu ý riêng` trên lưới `2×2` cá nhân, thẻ lớp có nhãn nguồn, `0` tràn chữ; khớp `0,00%` trên Ubuntu 24.04. | `PASS` | `ISS-UAT-006`, `golden_home_screens_test.dart` |
| **GL-02** | `parent_home_dark.png` (`390×844 @2x`, Dark) | `G, C` | Bố cục và nội dung đồng nhất Light mode, độ tương phản chữ/nền và huy hiệu chưa đọc đạt chuẩn AA, `0,00%` diff trên Ubuntu 24.04. | `PASS` | `ISS-UAT-006`, `golden_home_screens_test.dart` |
| **GL-03** | `teacher_home_light.png` (`390×844 @2x`, Light) | `G, C` | Thẻ đỏ `Dị ứng / Y tế` ghim đầu trang, 1 thẻ sĩ số phẳng duy nhất (`21/24` đang có mặt + chip đi muộn & đã đón về, thanh đo `22/24` đã ghi nhận), checklist `1/3` đúng trạng thái sổ lớp đã gửi, `0,00%` diff. | `PASS` | `ISS-UAT-006`, `golden_home_screens_test.dart` |
| **GL-04** | `teacher_home_dark.png` (`390×844 @2x`, Dark) | `G, C` | Màu cảnh báo dị ứng, nhãn số liệu và checklist rõ nét trên nền tối, không cắt biểu tượng, `0,00%` diff trên Ubuntu 24.04. | `PASS` | `ISS-UAT-006`, `golden_home_screens_test.dart` |
| **GL-05** | `menu_teacher_light.png` (`390×844 @2x`, Light) | `G, C` | Nhóm `Công việc lớp học` xếp đầu tiên trước nhóm cá nhân/lương công, đủ nhãn và icon, `0,00%` diff trên Ubuntu 24.04. | `PASS` | `ISS-UAT-006`, `golden_menu_screen_test.dart` |
| **GL-06** | `menu_teacher_dark.png` (`390×844 @2x`, Dark) | `G, C` | Đồng bộ phân nhóm, màu thẻ và độ tương phản ở Dark mode, `0,00%` diff trên Ubuntu 24.04. | `PASS` | `ISS-UAT-006`, `golden_menu_screen_test.dart` |
| **GL-07** | `notched_bar_positions.png` (Trái/Giữa/Phải, Light & Dark) | `G, C` | Hốc lõm khớp chính xác 3 vị trí chọn, huy hiệu đỏ `#CC2222` (`5,50:1`) rõ nét, không cắt icon, giữ nguyên tolerance `0,00%`. | `PASS` | `ISS-UAT-006`, `golden_notched_bar_test.dart` |

### 4.3. Nhóm `PH` — Phụ huynh: Trang chủ, Sổ bé & Điểm danh (`12` nhóm)

| Case ID | Ưu tiên | Đối chiếu | Tầng kiểm thử & Kết quả theo tầng | Trạng thái nhóm | Bằng chứng thực chạy |
|---|---|---|---|---|---|
| **PH-01** | P0 | `P-01` | `U/R/B/W`: **`PASS`** — Khi chỉ có sổ chung lớp, 4 ô cá nhân hiện `Chưa có ghi nhận riêng cho bé`, thẻ lớp gắn nhãn nguồn chung, không suy diễn sức khỏe bình thường. | `PASS` | `parent_home_data_test.dart`, `parent_home_page_test.dart` (`P01-A`) |
| **PH-02** | P0 | `P-01` | `U/R/B/W`: **`PASS`** — Dữ liệu riêng A01 và báo cáo chung lớp A1 tách biệt hoàn toàn, không ghi đè chéo, đúng ngày giờ trường `UTC+7`. | `PASS` | `parent_home_data_test.dart`, `parent_home_page_test.dart` (`P01-B..D`) |
| **PH-03** | P0 | `P-01, PT-04` | `U/R/B`: **`PASS`** — Bé chưa xếp lớp (`classroomId` rỗng) vẫn tải nhật ký riêng theo `studentId`, không gọi `/care-reports?classroomId=` gây lỗi `400`. | `PASS` | `parent_home_data_test.dart`, `parent_home_page_test.dart` (`P01-C`) |
| **PH-04** | P0 | `P-01, PT-04` | `U/R/B`: **`PASS`** — Đã sửa `ISS-UAT-001`: từ chối báo cáo lớp thiếu/sai `classroomId`, từ chối payload lớp lọt vào `personalCare`, lọc `studentId` cho điểm danh & đón trả, chọn bản ghi mới nhất theo `sentAt`/`updatedAt`. | `PASS` | `test/qa/uat_p0_regression_audit_test.dart` (`ISS-UAT-001`) |
| **PH-05** | P0 | `P-01, PT-04` | `B/W`: **`PASS`** — Lỗi riêng từng lát cắt hiện cảnh báo làm tươi + nút thử lại độc lập, giữ phần dữ liệu đúng, không nâng `lastUpdated` khi còn nguồn lỗi; hủy request cũ khi đổi bé. | `PASS` | `parent_home_bloc_test.dart`, `parent_home_page_test.dart` (`P01-E..J`) |
| **PH-06** | P1 | `P-02` | `W`: **`PASS`** (1 bé ẩn nút đổi bé; `>=2` bé tách vùng chạm `Chọn bé` và mở hồ sơ `>=48dp`, giữ scope khi back, `200%` text scale không tràn) · `D`: **`DEVICE_ONLY`**. | `DEVICE_ONLY` | `parent_home_page_test.dart` (`W PASS`); chờ máy thật (`D`) |
| **PH-07** | P0 | `P-02, P-07` | `B/W`: **`PASS`** — Hero phân biệt rõ chưa đến / đã đến lớp / có lịch đón (`scheduled`) / đã bàn giao về (`confirmed` từ server); lỗi mạng không đổi trạng thái giả. | `PASS` | `parent_home_page_test.dart`, `parent_teacher_linked_flows_test.dart` (`E2E-05, 06`) |
| **PH-08** | P1 | `P-03` | `W`: **`PASS`** (`Lưu ý riêng` ghim trên lưới `2×2`, học phí chỉ đẩy lên khi `hasDue == true` và chỉ đọc `0` nút thanh toán, đúng 6 lối tắt không trùng tab đáy, ẩn khi module tắt) · `D`: **`DEVICE_ONLY`**. | `DEVICE_ONLY` | `parent_home_page_test.dart` (`W PASS`); chờ máy thật (`D`) |
| **PH-09** | P1 | `P-04` | `B/W`: **`PASS`** — Mặc định `Hôm nay`; chip `Hôm qua / Chọn ngày / Lịch sử` chuẩn; ngày cũ không gắn nhãn `Hôm nay`; giữ `?date=` nguyên tử qua 1 sự kiện `ParentCareStudentChanged(initialDateKey:)`. | `PASS` | `convergence_daily_care_test.dart`, `announcements_shared_flows_test.dart` |
| **PH-10** | P1 | `P-04` | `U/B/W`: **`PASS`** — Thanh tiến độ chỉ đếm mục cá nhân (`3/4`), không cộng gộp mục lớp thành `4/4`; ngày trống hiện empty state trung thực kèm CTA xem lịch sử; sổ riêng xếp trên sổ lớp. | `PASS` | `convergence_daily_care_test.dart` |
| **PH-11** | P1 | `P-05` | `U/W`: **`PASS`** (Lịch tháng qua ranh giới tháng/năm, tách Chủ nhật & ngày tương lai khỏi ngày chưa ghi nhận, không tự gán vắng, co giãn `200%` không tràn) · `D`: **`DEVICE_ONLY`**. | `DEVICE_ONLY` | `convergence_attendance_test.dart`, `ui_micro_standard_verification_test.dart` (`U/W PASS`) |
| **PH-12** | P1 | `P-05, PT-02` | `W`: **`PASS`** — Mở Sổ bé đúng ngày từ chi tiết điểm danh; tự ẩn CTA khi module `daily_care` tắt; back giữ nguyên ngày đang chọn. | `PASS` | `convergence_attendance_test.dart` |

### 4.4. Nhóm `PHX` — Phụ huynh: Xin nghỉ, Đón trẻ, Sức khỏe, Tài chính & Liên lạc (`14` nhóm)

| Case ID | Ưu tiên | Đối chiếu | Tầng kiểm thử & Kết quả theo tầng | Trạng thái nhóm | Bằng chứng thực chạy |
|---|---|---|---|---|---|
| **PHX-01** | P1 | `P-06` | `B/W`: **`PASS`** (Validate ngày/lý do, bước xem lại trước gửi, `droppable()` chống double-tap chỉ gọi 1 mutation, `pending` sau khi server xác nhận) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `leave_requests_shared_flows_test.dart`, `leave_request_form_bloc_test.dart` (`B/W PASS`) |
| **PHX-02** | P1 | `P-06` | `W`: **`PASS`** (`canCancelPendingLeave = false`, ẩn nút hủy giả trên mọi trạng thái `pending/approved/rejected`, hiện hướng dẫn liên hệ trường, PH không có quyền duyệt) · `S`: **`BLOCKED_EXTERNAL`** (`EXT-05`, `HN-013`). | `BLOCKED_EXTERNAL` | `leave_requests_shared_flows_test.dart` (`W PASS`) |
| **PHX-03** | P0 | `P-07` | `B/W`: **`PASS`** (Chỉ cho chọn người đón đã xác minh & khung giờ hợp lệ, có bước xem lại tên bé, `droppable()` 1 request, lỗi giữ form không cập nhật giả) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `create_pickup_bloc_test.dart`, `pickups_shared_flows_test.dart` (`B/W PASS`) |
| **PHX-04** | P0 | `P-07, PT-04` | `B/W`: **`PASS`** (Mở thông báo OTP của A01 khi đang chọn A02 tự chuyển sang A01 & mở sheet; đã sửa `ISS-UAT-003` chặn hiển thị/mở OTP của A03 trái quyền & che OTP 6 số trong log; tạo OTP không đổi trạng thái đã đón) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `pickups_shared_flows_test.dart`, `uat_p0_regression_audit_test.dart` (`B/W PASS`) |
| **PHX-05** | P1 | `P-07` | `B/W`: **`PASS`** (Thứ tự Lịch hôm nay → Lịch sử nhiều ngày → Người đón xác minh; hiển thị `confirmationNote`; đổi bé hủy dữ liệu bé cũ) · `D`: **`DEVICE_ONLY`**. | `DEVICE_ONLY` | `pickups_shared_flows_test.dart` (`B/W PASS`); chờ máy thật (`D`) |
| **PHX-06** | P0 | `P-08` | `R/B/W`: **`PASS`** (Thực đơn & cảnh báo dị ứng đúng bé/lớp; đổi A01 → A02 hủy response A01 đến muộn bằng `restartable` + generation) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `nutrition_menu_page_test.dart`, `nutrition_bloc_test.dart` (`R/B/W PASS`) |
| **PHX-07** | P0 | `P-08` | `U/B/W`: **`PASS`** — Tách biệt rõ `childAllergiesStatus == failure` (hiện thẻ cảnh báo đỏ không thể tắt + nút thử lại) với hồ sơ không có dị ứng; không khẳng định an toàn khi thiếu dữ liệu. | `PASS` | `nutrition_menu_page_test.dart` |
| **PHX-08** | P1 | `P-08` | `U/W`: **`PASS`** (Hiển thị ghi nhận sức khỏe hôm nay, biểu đồ tăng trưởng hỗ trợ fallback `YYYY-MM`, không vẽ điểm `0` giả thay `null`, song ngữ VI/EN) · `D`: **`DEVICE_ONLY`**. | `DEVICE_ONLY` | `student_health_page_test.dart` (`U/W PASS`); chờ máy thật (`D`) |
| **PHX-09** | P1 | `P-09` | `U/R/B/W`: **`PASS`** — Số tiền `0` hợp lệ không nhầm `null`; biên lai thiếu tổng giữ `null` (`—`); số âm hoặc sai kiểu ném `MalformedResponseFailure`; lọc kỳ chuẩn, chỉ đọc `100%`. | `PASS` | `tuition_data_test.dart`, `tuition_pages_test.dart`, `tuition_filter_test.dart` |
| **PHX-10** | P0 | `P-09, PT-04` | `B/W`: **`PASS`** (Đã sửa `ISS-UAT-004` lọc chặt `inv.studentId == studentId` ở repo, chặn `initialInvoice` trái con trên `TuitionDetailPage`/`Bloc`, hủy response cũ khi đổi bé, `0` nút thanh toán) · `S`: **`BLOCKED_EXTERNAL`** (`HN-010`, `HN-013`). | `BLOCKED_EXTERNAL` | `tuition_bloc_test.dart`, `uat_p0_regression_audit_test.dart` (`B/W PASS`) |
| **PHX-11** | P1 | `P-10` | `W`: **`PASS`** (PH chỉ tạo yêu cầu sửa hồ sơ có đối chiếu Cũ → Mới, lọc trạng thái + người duyệt, che mã BHYT `PrivacyMask.code`, không mở form sửa hồ sơ gốc) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `profile_requests_page_test.dart`, `profile_request_form_page_test.dart` (`W PASS`) |
| **PHX-12** | P1 | `P-11` | `B/W`: **`PASS`** (Nhóm thông báo theo ngày, đồng bộ badge chưa đọc, khóa module gate `daily_care`/`chat`, ẩn CTA Sổ bé của lớp anh/chị/em khác) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `announcements_shared_flows_test.dart`, `notifications_bloc_test.dart` (`B/W PASS`) |
| **PHX-13** | P0 | `P-11` | `B/W`: **`PASS`** (Chặn tin rỗng, `droppable()` gửi 1 lần, lỗi mạng chuyển `DeliveryState.failed` giữ nội dung không tự retry ngầm, timeout chuyển `DeliveryState.unknown` tự đối soát khi refresh) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `chat_thread_bloc_test.dart` (`B/W PASS`) |
| **PHX-14** | P2 | `P-12, PT-02` | `W`: **`PASS`** (5 tab đáy chuẩn, Menu Phụ huynh chia đúng 5 nhóm không lặp tab đáy, có ô tìm kiếm, che SĐT/email, đổi ngôn ngữ/giao diện/cỡ chữ hoạt động) · `D`: **`DEVICE_ONLY`**. | `DEVICE_ONLY` | `account_page_test.dart` (`W PASS`); chờ máy thật (`D`) |

### 4.5. Nhóm `GV` — Giáo viên: Hôm nay, Lớp học, Điểm danh & Xin nghỉ (`12` nhóm)

| Case ID | Ưu tiên | Đối chiếu | Tầng kiểm thử & Kết quả theo tầng | Trạng thái nhóm | Bằng chứng thực chạy |
|---|---|---|---|---|---|
| **GV-01** | P0 | `T-01` | `U/R/B/W`: **`PASS`** — Checklist mục Chăm sóc chỉ `done` khi `/care-reports` có báo cáo đúng `classroomId` + `dateKey` hôm nay; lỗi/chưa gửi không tính `done`; tự refresh khi back từ route con hoặc quay về tab `0`. | `PASS` | `teacher_home_mapper_and_repository_test.dart`, `teacher_home_page_widget_test.dart` |
| **GV-02** | P0 | `T-01` | `U/B/W`: **`PASS`** — Phân hoạch trực tiếp `roster`: `1` đã về + `24` chưa điểm danh cho `unmarkedCount = 24`, `isAllHandedOver = false`; lớp `0` bé hoặc vắng toàn bộ hiển thị trung tính, không báo hoàn tất bàn giao giả. | `PASS` | `teacher_home_mapper_and_repository_test.dart`, `teacher_home_page_widget_test.dart` |
| **GV-03** | P1 | `T-02` | `R/B/W`: **`PASS`** — Kiểm chứng đủ 4 tổ hợp `(attendance, reports)`: `ON/OFF` lấy sĩ số từ `/attendance + /students` không gọi `/reports/*`; `OFF/ON` ẩn thao tác ghi điểm danh; `OFF/OFF` không gọi API bị tắt. | `PASS` | `teacher_home_bloc_test.dart`, `teacher_home_page_widget_test.dart` |
| **GV-04** | P0 | `T-02, PT-04` | `U/R/B`: **`PASS`** — Đã sửa `ISS-UAT-002`: khi thiếu `totalStudents`, `recorded > total` hoặc chỉ có `fallbackStudentCount` chưa xác minh từ `/students`, gán `hasExactHeadcount = false` (hiện `Chưa xác minh`, không báo `Hoàn tất`); khi `reports=ON` lỗi tự dự phòng sang `getAttendanceClassOverview`. | `PASS` | `uat_p0_regression_audit_test.dart` (`ISS-UAT-002`) |
| **GV-05** | P1 | `T-03` | `W`: **`PASS`** (Số `21/24` gắn nhãn `đang có mặt` + chip đi muộn & đã đón về; thanh đo gắn nhãn `22/24 đã điểm danh` tách bạch rõ ràng) · `D`: **`DEVICE_ONLY`**. | `DEVICE_ONLY` | `teacher_home_page_widget_test.dart`, `GL-03` (`W PASS`); chờ máy thật (`D`) |
| **GV-06** | P1 | `T-03` | `W`: **`PASS`** (Cảnh báo dị ứng ghim đầu trang và không bị ẩn khi refresh lỗi trên `count=0`; 1 thẻ sĩ số gọn + checklist + 6 thao tác lớp; không tràn ở `200%` chữ) · `D`: **`DEVICE_ONLY`**. | `DEVICE_ONLY` | `teacher_home_page_widget_test.dart` (`W PASS`); chờ máy thật (`D`) |
| **GV-07** | P0 | `T-04` | `B/W`: **`PASS`** (Tìm kiếm tên/mã trên lớp 35 bé, phân trang không trùng, đổi lớp hủy kết quả trễ, hiện rõ `dietaryFailure`, ẩn dải thống kê điểm danh khi `attendance=OFF`) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `classrooms_pages_widget_test.dart`, `teacher_qa_unassigned_switch_and_ergonomics_test.dart` (`B/W PASS`) |
| **GV-08** | P0 | `T-04` | `W`: **`PASS`** (Hồ sơ bé ưu tiên Dị ứng/Y tế → Liên hệ đón & khẩn cấp → Điểm danh gần đây; form sửa chỉ mở đúng `TEACHER_MUTABLE` theo contract) · `S`: **`BLOCKED_EXTERNAL`** (`HN-010`, `HN-013`). | `BLOCKED_EXTERNAL` | `classrooms_pages_widget_test.dart` (`W PASS`) |
| **GV-09** | P1 | `T-05` | `B/W`: **`PASS`** (Lớp 35 bé: tìm kiếm + lọc `Chưa điểm danh`, đánh dấu nhanh chỉ điền bé chưa có trạng thái không ghi đè nháp khác, hoàn tác nháp tức thì chưa gọi API) · `D`: **`DEVICE_ONLY`**. | `DEVICE_ONLY` | `teacher_attendance_bloc_test.dart` (`B/W PASS`); chờ máy thật (`D`) |
| **GV-10** | P0 | `T-05` | `B/W`: **`PASS`** (Bảng xem trước trước khi lưu, `droppable()` chống gửi trùng, `409 Conflict` báo xung đột, timeout hiện `AppUnknownWriteState` cố định không retry ghi mù) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `attendance_pages_widget_test.dart`, `E2E-09`, `E2E-12` (`B/W PASS`) |
| **GV-11** | P1 | `T-05, PT-04` | `B/W`: **`PASS`** — Cảnh báo bỏ thay đổi chưa lưu khi back/đổi lớp/đổi ngày lúc `isDirty`, giữ nguyên nháp khi bấm Ở lại, khóa nút khi đang `isSubmitting`. | `PASS` | `attendance_pages_widget_test.dart` |
| **GV-12** | P0 | `T-06` | `B/W`: **`PASS`** (Giáo viên chỉ xem đơn xin nghỉ `0` nút duyệt/từ chối, lọc theo tháng, nổi bật cảnh báo lệch trạng thái với đơn `approved`, hiện lỗi `attendanceFailure` trung thực thay vì báo không có lệch) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `leave_requests_shared_flows_test.dart`, `E2E-04` (`B/W PASS`) |

### 4.6. Nhóm `GVX` — Giáo viên: Chăm sóc, Đón trả, Suất ăn, Thông báo & Cá nhân (`12` nhóm)

| Case ID | Ưu tiên | Đối chiếu | Tầng kiểm thử & Kết quả theo tầng | Trạng thái nhóm | Bằng chứng thực chạy |
|---|---|---|---|---|---|
| **GVX-01** | P1 | `T-07` | `W`: **`PASS`** (Chip gợi ý VI/EN chỉ hỗ trợ chèn khi chạm, mục Sức khỏe không có chip mặc định "Bình thường", thẻ dị ứng hiển thị trước nút gửi, xem lại trước khi lưu) · `D`: **`DEVICE_ONLY`**. | `DEVICE_ONLY` | `teacher_care_allergy_and_sleep_test.dart` (`W PASS`); chờ máy thật (`D`) |
| **GVX-02** | P0 | `T-07, PT-04` | `B/W`: **`PASS`** (Cảnh báo thoát khi nháp chưa lưu, `droppable()` gửi 1 lần, timeout hiện unknown-write không báo thành công giả, lưu xong về Home tự cập nhật checklist) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `teacher_care_allergy_and_sleep_test.dart`, `E2E-02`, `E2E-12` (`B/W PASS`) |
| **GVX-03** | P0 | `T-08` | `B/W`: **`PASS`** (Mở thẳng `/teacher/care?studentId=` xác thực bé thuộc đúng lớp đang chọn, hiện cảnh báo dị ứng của bé ngay đầu sheet, ghi đúng `studentId` và từ chối ID lớp khác) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `teacher_care_allergy_and_sleep_test.dart`, `E2E-03` (`B/W PASS`) |
| **GVX-04** | P1 | `T-08, PT-06` | `W`: **`PASS`** (Ảo hóa `SliverList.builder` + `ValueKey(studentId)` cho lớp đông, mở bàn phím ở `320×568 + 200%` không che nút Lưu/Xóa, không tràn khung) · `D`: **`DEVICE_ONLY`**. | `DEVICE_ONLY` | `ui_micro_standard_verification_test.dart`, `teacher_care_allergy_and_sleep_test.dart` (`W PASS`) |
| **GVX-05** | P0 | `T-09` | `B/W`: **`PASS`** (Thống kê `Có mặt / Chờ đón / Đã về / Vắng / Chưa điểm danh` khớp chip lọc, tìm theo tên bé/người đón, không cắt tên người đón đăng ký) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `teacher_pickup_page_test.dart` (`B/W PASS`) |
| **GVX-06** | P0 | `T-09` | `B/W`: **`PASS`** (Bắt buộc tích xác nhận đối chiếu danh tính + nhập OTP 6 số hợp lệ ở cả UI & BLoC; OTP sai không đổi trạng thái; không ghi OTP ra log) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `teacher_pickup_page_test.dart`, `E2E-06`, `uat_p0_regression_audit_test.dart` (`B/W PASS`) |
| **GVX-07** | P0 | `T-09` | `B/W`: **`PASS`** (Bàn giao trực tiếp theo policy, nút Hoàn tác tách xuống hàng phụ và bắt buộc nhập lý do, `droppable()` chống gửi trùng, khóa ngày tương lai) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `teacher_pickup_page_test.dart`, `E2E-07` (`B/W PASS`) |
| **GVX-08** | P0 | `T-10` | `U/R/B/W`: **`PASS`** — Số suất `null` hiển thị `—` (không biến thành `0`), số `0` hiển thị `0`, số âm bị loại bỏ (`_nonNegativeIntOrNull`); lỗi tải dị ứng hiện cảnh báo + nút thử lại, không giữ dữ liệu lớp cũ. | `PASS` | `nutrition_menu_page_test.dart`, `nutrition_mapper_test.dart` |
| **GVX-09** | P0 | `T-10` | `B/W`: **`PASS`** (Phiếu xác nhận nhận suất ăn có bước xem lại, giữ nguyên dữ liệu nhập khi gặp `NetworkFailure`/timeout, chỉ xác nhận khi server trả thành công, không tự retry) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `nutrition_menu_page_test.dart` (`B/W PASS`) |
| **GVX-10** | P1 | `T-11` | `B/W`: **`PASS`** (Form thông báo hiện rõ đối tượng `Phụ huynh lớp {className}`, có xem trước, `droppable()` 1 lần, giữ phạm vi lớp phân công) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `announcements_pages_test.dart`, `announcements_bloc_test.dart`, `E2E-08` (`B/W PASS`) |
| **GVX-11** | P1 | `T-11` | `B/W`: **`PASS`** (Bong bóng tin nhắn hiện rõ nhãn trạng thái gửi cạnh giờ gửi, giữ nháp khi lỗi, khóa theo module `chat`, không mở chat công khai) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `chat_thread_bloc_test.dart`, `chat_pages_test.dart` (`B/W PASS`) |
| **GVX-12** | P2 | `T-12` | `W`: **`PASS`** (Menu Giáo viên chia 4 nhóm ưu tiên `Công việc lớp học` lên đầu, tìm kiếm chấm công/lịch/lương/nhiệm vụ hoạt động, phiếu lương chỉ xem & che `***`, ẩn mục khi module tắt) · `D`: **`DEVICE_ONLY`**. | `DEVICE_ONLY` | `account_page_test.dart`, `staff_payroll_pages_test.dart`, `staff_timekeeping_pages_test.dart` (`W PASS`) |

### 4.7. Nhóm `E2E` — Liên kết hai vai trò Phụ huynh ↔ Giáo viên (`12` nhóm — tách riêng tầng `I` và tầng `S`)

> Mọi kịch bản dưới đây được ghi nhận **hai dòng kết quả độc lập** theo đúng Mục 3, 5 (Wave 3) và 9.2: tầng `I` thực chạy bằng `parent_teacher_linked_flows_test.dart` (`_InMemorySchoolServer` + BLoC/Widget thật, đồng bộ `Completer`, `0` `Future.delayed`); tầng `S` trên staging trực tiếp được ghi nhận trung thực là `BLOCKED_EXTERNAL` (`HN-013`) vì chưa có tenant QA dữ liệu giả được phê duyệt.

| Case ID | Ưu tiên | Đối chiếu | Kết quả Tầng `I` (Integration mô phỏng) | Kết quả Tầng `S` (Staging được cấp phép) | Bằng chứng tầng `I` / Lý do chặn tầng `S` |
|---|---|---|---|---|---|
| **E2E-01** | P0 | `PT-05, P-05, T-05` | **`PASS`** — GV lưu `present`/`late` → PH refresh Home & Lịch khớp trạng thái, giờ đến từ server. | `BLOCKED_EXTERNAL` | `parent_teacher_linked_flows_test.dart` (`E2E-01`) · Chờ tenant QA `HN-013` |
| **E2E-02** | P0 | `PT-05, P-01, T-07` | **`PASS`** — GV gửi sổ chung lớp → PH thấy thẻ lớp có nhãn nguồn, 4 ô cá nhân giữ `Chưa có ghi nhận riêng`. | `BLOCKED_EXTERNAL` | `parent_teacher_linked_flows_test.dart` (`E2E-02`) · Chờ tenant QA `HN-013` |
| **E2E-03** | P0 | `PT-05, P-01, T-08` | **`PASS`** — GV lưu nhật ký riêng A01 → chỉ PH của A01 thấy, PH của A03 cùng lớp không thấy. | `BLOCKED_EXTERNAL` | `parent_teacher_linked_flows_test.dart` (`E2E-03`) · Chờ tenant QA `HN-013` |
| **E2E-04** | P1 | `PT-05, P-06, T-06` | **`PASS`** — PH gửi đơn `pending` → GV chỉ xem (`0` nút duyệt) → BGH duyệt → PH refresh thấy `approved`, không có nút hủy giả. | `BLOCKED_EXTERNAL` | `parent_teacher_linked_flows_test.dart` (`E2E-04`) · Chờ tenant QA `HN-013` |
| **E2E-05** | P0 | `PT-05, P-07, T-09` | **`PASS`** — PH đăng ký người đón hợp lệ → roster GV hiện đúng họ tên/quan hệ, chưa xác nhận vẫn là chờ đón. | `BLOCKED_EXTERNAL` | `parent_teacher_linked_flows_test.dart` (`E2E-05`) · Chờ tenant QA `HN-013` |
| **E2E-06** | P0 | `PT-05, P-07, T-09` | **`PASS`** — Phát OTP chưa đổi trạng thái đã về; OTP sai bị từ chối; chỉ sau khi GV đối chiếu danh tính + OTP đúng mới chuyển `Đã đón về`. | `BLOCKED_EXTERNAL` | `parent_teacher_linked_flows_test.dart` (`E2E-06`) · Chờ tenant QA `HN-013` |
| **E2E-07** | P0 | `PT-05, P-07, T-09` | **`PASS`** — GV hoàn tác có lý do bắt buộc → cả PH và GV quay về trạng thái chờ đón đồng bộ. | `BLOCKED_EXTERNAL` | `parent_teacher_linked_flows_test.dart` (`E2E-07`) · Chờ tenant QA `HN-013` |
| **E2E-08** | P1 | `PT-05, P-11, T-11` | **`PASS`** — GV đăng thông báo lớp A1 → chỉ PH lớp A1 nhận & tăng/giảm unread đúng; PH lớp A2 không nhận. | `BLOCKED_EXTERNAL` | `parent_teacher_linked_flows_test.dart` (`E2E-08`) · Chờ tenant QA `HN-013` |
| **E2E-09** | P0 | `PT-05, T-05` | **`PASS`** — Hai GV ghi chồng nhận `409 Conflict` → hiện cảnh báo xung đột trung thực và tải lại bản mới nhất. | `BLOCKED_EXTERNAL` | `parent_teacher_linked_flows_test.dart` (`E2E-09`) · Chờ tenant QA `HN-013` |
| **E2E-10** | P0 | `PT-05, PT-04` | **`PASS`** — Đăng xuất Tenant A, đăng nhập Tenant B khi response A đến muộn → sạch 100% state/cache/selector cũ. | `BLOCKED_EXTERNAL` | `parent_teacher_linked_flows_test.dart` (`E2E-10`), `session_scope_account_switch_cleanup_test.dart` |
| **E2E-11** | P0 | `PT-05, PT-02` | **`PASS`** — Tắt module giữa phiên (`403 MODULE_DISABLED_BY_SUPERADMIN`) → đồng bộ `enabledModules`, chặn route/deep-link an toàn không văng lỗi. | `BLOCKED_EXTERNAL` | `parent_teacher_linked_flows_test.dart` (`E2E-11`), `tenant_module_gate_test.dart` |
| **E2E-12** | P0 | `PT-05, PT-04` | **`PASS`** — Timeout khi gửi lệnh ghi (cả trước & sau commit) → hiện `AppUnknownWriteState`, `0` retry tự động, đối soát chuẩn trước thao tác tiếp. | `BLOCKED_EXTERNAL` | `parent_teacher_linked_flows_test.dart` (`E2E-12`) · Chờ tenant QA `HN-013` |

### 4.8. Nhóm `SEC` — Bảo mật, Scope, Module, Mạng & Hồi quy liên vai trò (`11` nhóm)

| Case ID | Ưu tiên | Đối chiếu | Tầng kiểm thử & Kết quả theo tầng | Trạng thái nhóm | Bằng chứng thực chạy |
|---|---|---|---|---|---|
| **SEC-01** | P0 | `PT-04` | `R/B`: **`PASS`** (Client guard + lọc chặt scope ở Mapper/Repo/BLoC và ánh xạ đúng `403`/`404` `ForbiddenFailure`/`NotFoundFailure`) · `S`: **`BLOCKED_EXTERNAL`** (`HN-010`, `HN-013` kiểm thử BOLA/IDOR trên staging). | `BLOCKED_EXTERNAL` | `uat_p0_regression_audit_test.dart`, `failure_mapper_test.dart` (`R/B PASS`) |
| **SEC-02** | P0 | `PT-02, PT-04` | `B/W`: **`PASS`** (`resolveRedirect` chặn mọi route/deep-link trái vai trò cho đủ 7 role hỗ trợ; `admin`/`superadmin` chuyển sang `UserRole.unsupported` an toàn) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `route_guard_test.dart`, `role_nav_registry_and_badges_test.dart` (`B/W PASS`) |
| **SEC-03** | P0 | `PT-04` | `B/W`: **`PASS`** (Đổi bé/lớp liên tục + response cũ đến sau + đóng BLoC/logout giữa lúc tải không ném `StateError` và không lộ dữ liệu phiên trước) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `session_scope_account_switch_cleanup_test.dart`, `teacher_home_bloc_test.dart`, `tuition_bloc_test.dart` (`B/W PASS`) |
| **SEC-04** | P0 | `PT-04` | `R/B`: **`PASS`** (`401` và đúng 4 mã `403` thu hồi phiên kích hoạt single-flight `SessionEvents.notifyExpired` + `ApiClient.cancelAll()` + xóa token/cache; `403` nghiệp vụ thường không làm văng phiên) · `S`: **`BLOCKED_EXTERNAL`** (`HN-010`). | `BLOCKED_EXTERNAL` | `api_client_test.dart`, `failure_mapper_test.dart` (`R/B PASS`) |
| **SEC-05** | P0 | `PT-02` | `B/W`: **`PASS`** (Tắt từng module giữa phiên cập nhật `TenantModuleGate`, ẩn tab/shortcut, chặn link thông báo bằng snackbar nhẹ và điều hướng về màn hợp lệ) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `tenant_module_gate_test.dart`, `notifications_date_grouping_test.dart` (`B/W PASS`) |
| **SEC-06** | P0 | `PT-04` | `U/R/B/W`: **`PASS`** — Phân biệt rõ `loading / empty / failure / success / refreshing`; dữ liệu cũ khi refresh lỗi gắn cảnh báo stale; `lastUpdated` không tăng khi bất kỳ nguồn bật nào lỗi (đã vá nốt `TuitionDetailBloc` ở `ISS-UAT-004`). | `PASS` | `parent_home_page_test.dart`, `teacher_home_page_widget_test.dart`, `uat_p0_regression_audit_test.dart` |
| **SEC-07** | P0 | `PT-04` | `U/R/B`: **`PASS`** (`RetryPolicy` chỉ retry `GET` an toàn, cấm tuyệt đối retry `POST/PUT/PATCH/DELETE`; `droppable()` khóa bấm đúp; không optimistic update điểm danh/đón trả/suất ăn/tài chính) · `S`: **`BLOCKED_EXTERNAL`** (`HN-013`). | `BLOCKED_EXTERNAL` | `retry_policy_test.dart`, `api_client_test.dart`, `E2E-12` (`U/R/B PASS`) |
| **SEC-08** | P0 | `PT-04` | `C`: **`PASS`** (`RedactedLogger` che JWT/Bearer/SĐT/CCCD/Email/`pickupCode`/OTP 6 số; `TokenStorage` chỉ dùng `FlutterSecureStorage`; `0` ghi đĩa PII; `NativePrivacyShield` + `_PrivacyShieldOverlay` bật khi đăng nhập & xóa bộ nhớ ảnh khi đăng xuất) · `D`: **`DEVICE_ONLY`** (`HN-011` chụp Recents/App Switcher máy thật). | `DEVICE_ONLY` | `redacted_logger_test.dart`, `native_privacy_shield_test.dart`, `token_storage_test.dart` (`C PASS`) |
| **SEC-09** | P0 | `PT-04` | `R`: **`PASS`** (`check_architecture.dart` xác nhận `0` `badCertificateCallback`; `AppConfig.parse` fail-closed với non-HTTPS ở `staging`/`prod`; `AuthInterceptor` giữ `followRedirects: false` và không gửi Bearer sang host lạ) · `D`: **`DEVICE_ONLY`**. | `DEVICE_ONLY` | `api_client_test.dart`, `quality_gates_test.dart` (`R PASS`) |
| **SEC-10** | P1 | `PT-02, PT-08` | `W`: **`PASS`** (Toàn bộ suite regression của 5 vai trò `principal`, `accountant`, `chef`, `hr`, `guard` chạy xanh `100%` cùng luồng PH/GV, không lỗi routing/theme/co giãn `200%`) · `S/D`: **`BLOCKED_EXTERNAL / DEVICE_ONLY`**. | `BLOCKED_EXTERNAL` | `principal_ops/*`, `accounting_ops/*`, `kitchen_ops/*`, `hr_ops/*`, `guard_ops/*` (`W PASS`) |
| **SEC-11** | P0 | `PT-07` | `R`: **`PASS`** (Mobile sinh và giữ ổn định `Idempotency-Key` chuẩn UUIDv4 cho giao dịch tài chính & chuyển lớp) · `S`: **`BLOCKED_EXTERNAL`** (`HN-012` chờ Backend xác nhận deduplication phía DB staging). | `BLOCKED_EXTERNAL` | `idempotency_test.dart` (`R PASS`) · Chờ Backend `HN-012` |

### 4.9. Nhóm `UX` — UI/UX, Accessibility, Thiết bị vật lý & Hiệu năng (`9` nhóm)

| Case ID | Ưu tiên | Đối chiếu | Tầng kiểm thử & Kết quả theo tầng | Trạng thái nhóm | Bằng chứng thực chạy |
|---|---|---|---|---|---|
| **UX-01** | P1 | `PT-03, PT-06` | `W`: **`PASS`** (Kiểm thử tự động ở `320×568` & `844×390` xoay ngang + phóng chữ `200%` + mở bàn phím ảo `280px` cho Home, Sổ bé, Điểm danh, Chăm sóc, Đón trả, OTP, Lịch tháng, BrandKit, AppUpdateDialog — `0` overflow, nút chạm `>= 48dp`) · `D`: **`DEVICE_ONLY`**. | `DEVICE_ONLY` | `responsive_and_a11y_test.dart`, `ui_micro_standard_verification_test.dart` (`W PASS`) |
| **UX-02** | P1 | `PT-03` | `W/G`: **`PASS`** (Đồng bộ 1:1 `tokens.json v7.1.0`, font `Nunito`, Light/Dark mode, độ tương phản WCAG AA `>= 4.5:1` cho toàn bộ semantic styles, nhãn nổi `#0073B1` `4,80:1` và nav badge `#CC2222` `5,50:1`, trạng thái luôn kèm icon + chữ) · `D`: **`DEVICE_ONLY`**. | `DEVICE_ONLY` | `ui_micro_standard_verification_test.dart`, `GL-01..07` (`W/G PASS`) |
| **UX-03** | P1 | `PT-03, PT-06` | `W`: **`PASS`** (`MatchesGuideline` semantics, nhãn nút điểm danh/ghi chú gắn tên từng bé, `LucianOtpInput` giữ `TextField` ẩn cho trình đọc màn hình & autofill) · `D`: **`DEVICE_ONLY`** (duyệt TalkBack/VoiceOver vật lý `HN-016`). | `DEVICE_ONLY` | `adaptive_nav_accessibility_test.dart`, `lucian_a11y_reduced_motion_test.dart` (`W PASS`) |
| **UX-04** | P1 | `T-03, T-05, PT-06` | `D`: **`DEVICE_ONLY`** — Luồng UI đã rút gọn còn 1 chạm từ Home tới Điểm danh + đánh dấu nhanh lớp 35 bé (`teacher_attendance_bloc_test.dart` `PASS`); phép đo thời gian thao tác thực tế của giáo viên chờ đợt UAT máy thật (`HN-025`). | `DEVICE_ONLY` | Chờ thiết bị & người dùng UAT (`HN-025`) |
| **UX-05** | P2 | `P-02, P-03, PT-06` | `D`: **`DEVICE_ONLY`** — Cấu trúc thẻ bé + tách riêng/chung đã kiểm chứng widget (`parent_home_page_test.dart` `PASS`); khảo sát thời gian nhận diện thực tế của phụ huynh có 2 bé chờ UAT máy thật (`HN-025`). | `DEVICE_ONLY` | Chờ thiết bị & người dùng UAT (`HN-025`) |
| **UX-06** | P1 | `PT-06` | `D`: **`DEVICE_ONLY`** — Đã kiểm chứng ảo hóa `SliverList.builder` chỉ dựng phần tử trong viewport cho danh sách 60 bé/60 ngày (`performance_optimizations_test.dart` `PASS`); thu timeline `p50/p95/p99` ở `--profile` bắt buộc đo trên máy thật (`HN-033`). | `DEVICE_ONLY` | `performance_optimizations_test.dart` (lazy build `PASS`); chờ `--profile` máy thật (`HN-033`) |
| **UX-07** | P1 | `PT-06` | `D`: **`DEVICE_ONLY`** — Đếm số lệnh gọi API & hủy request cũ đã khóa trong unit/E2E test (`0` gọi dư); đo cold/warm start trên mạng thật chờ thiết bị vật lý (`HN-033`). | `DEVICE_ONLY` | Chờ thiết bị vật lý (`HN-033`) |
| **UX-08** | P1 | `PT-04, PT-06` | `D`: **`DEVICE_ONLY`** — Đã kiểm chứng giới hạn LRU ảnh `<= 64` mục, dọn sạch khi đăng xuất và hủy `Timer`/subscription khi `close()` (`performance_optimizations_test.dart`, `session_scope_account_switch_cleanup_test.dart` `PASS`); snapshot RAM 10 vòng trên máy thật chờ `HN-033`. | `DEVICE_ONLY` | Chờ thiết bị vật lý (`HN-033`) |
| **UX-09** | P1 | `PT-03, PT-08` | `D`: **`DEVICE_ONLY`** — Đã đóng gói APK `v0.2.0+2` (`versionCode = 2 > 1`) cùng khóa ký với `v0.1.0+1` và phát hành GitHub Release `v0.2.0`; bước cài đè thực tế trên điện thoại chờ kết nối thiết bị (`0` thiết bị USB hiện tại). | `DEVICE_ONLY` | `app-release.apk` (`v0.2.0+2`), `HN-016` |

### 4.10. Nhóm `EXT` — Điều kiện phụ thuộc ngoài & Phát hành (`7` nhóm)

| Case ID | Ưu tiên | Đối chiếu | Hiện trạng trên Mobile Client | Trạng thái nghiệm thu | Owner & Tiêu chí thoát (`11_EXTERNAL_BLOCKERS.md`) |
|---|---|---|---|---|---|
| **EXT-01** | P0 | `PT-07` | Giới hạn Chat 1:1 nội bộ giữa PH và GV được phân công của trường, khóa qua `TenantModules.chat`, **không tạo nút report/block giả**. | `BLOCKED_EXTERNAL` | **Backend + Product/Legal (`HN-009`):** Hoàn thiện API report/block/moderation queue + SLA hoặc quyết định tắt module Chat ở bản Store v1.0. |
| **EXT-02** | P0 | `PT-07` | Ứng dụng hỗ trợ cấu hình HTTPS tenant bất kỳ qua `API_BASE_URL` + mã trường khi đăng nhập. | `BLOCKED_EXTERNAL` | **Backend/Infra (`HN-013`):** Dựng Public Reviewer Demo Tenant dữ liệu giả đủ 7 vai trò + tác vụ reset định kỳ. |
| **EXT-03** | P0 | `PT-07` | `PrivacyPage` / `TermsPage` truy cập được cả trước & sau đăng nhập; luồng yêu cầu quyền dữ liệu minh bạch. | `BLOCKED_EXTERNAL` | **Legal / DPO (`HN-007, 008, 017, 018`):** Xuất bản URL HTTPS công khai (Privacy/Terms/Support/Deletion), phê duyệt hồ sơ Luật `91/2025/QH15` & NĐ `356/2025/NĐ-CP`. |
| **EXT-04** | P0 | `PT-07` | Android `targetSdk=36`, 16 KB ELF `PASS`, release signing fail-closed `PASS`, iOS `PrivacyInfo.xcprivacy` nhúng chuẩn. | `BLOCKED_EXTERNAL` | **DevOps / Release Manager (`HN-004..006, 014, 015`):** Cấu hình khóa ký Organization, xuất signed AAB/IPA, đối chiếu Console Declarations. |
| **EXT-05** | P1 | `P-06, PT-07` | `LeaveRequestListState.canCancelPendingLeave = false`: khóa an toàn nút hủy đơn `pending`, hiển thị hướng dẫn liên hệ giáo viên/văn phòng, không gọi endpoint chưa mở. | `BLOCKED_EXTERNAL` | **Backend (`P-06`):** Mở route `PATCH /api/v1/attendance/leave-requests/:id/cancel` kiểm tra đúng chủ đơn + `pending` trước khi bật cờ trên Mobile. |
| **EXT-06** | P1 | `PT-07` | Trung tâm thông báo in-app + đồng bộ chưa đọc hoạt động đầy đủ; không xin quyền Push giả và không mở kết nối WebSocket rỗng. | `BLOCKED_EXTERNAL` | **Backend + Infra (`HN-028`):** Phát hành hợp đồng OpenAPI & hạ tầng FCM/APNs/Refresh Token/Realtime nếu đưa vào roadmap. |
| **EXT-07** | P2 | `PT-07` | Hiển thị thông báo minh bạch `dailyCareMediaNotice`, không vẽ ô tải ảnh giả hoặc lịch năm học rỗng. | `BLOCKED_EXTERNAL` | **Backend + Storage (`HN-028`):** Thiết kế kho lưu trữ media có kiểm soát quyền dữ liệu trẻ em trước khi mở UI. |

### 4.11. Nhóm `AG` — Môi trường Antigravity V7 + Hermes (`6` nhóm vận hành độc lập — Cổng `G5`)

| Case ID | Ưu tiên | Thao tác & Kết quả thực tế trên máy Mac kiểm định | Trạng thái | Bằng chứng (đã khử sạch secret) |
|---|---|---|---|---|
| **AG-01** | P1 | Đã kiểm kê, sao lưu nguyên trạng (`0700`) và tinh gọn Global Rules còn `1` `always_on` (`00-adaptive-core-v7.md`, `4.092 B`) + `3` `model_decision`, `2` MCP cần thiết (`dart-mcp-server`, `gemini-api-docs`), tách bạch đúng workspace `school-management-mobile` vs `cardreader`. | `PASS` | `/Users/MAC/AgentBackups/v7-setup-20261206-143648/handover/V7_SETUP_REPORT.md` |
| **AG-02** | P1 | Yêu cầu nhỏ (`QUICK` / `STANDARD`) do Antigravity trực tiếp xử lý 1 lượt (`median 11,24s`), `0` subagent thừa, `0` tiến trình Hermes phát sinh, tuân thủ đầy đủ `AGENTS.md`. | `PASS` | `V7_SETUP_REPORT.md` (`T01, T02, T12`) |
| **AG-03** | P1 | Cầu nối one-shot `/Users/MAC/.local/libexec/agy-v7/agy_hermes_call.py` truyền `--query-file` trong `cwd` tạm `0700` đã kiểm chứng loopback `exit 0`; lượt gọi cloud LLM thật đang chờ người dùng đăng nhập provider 1 lần cho profile `agy-assist` (không tự sao chép OAuth token của ứng dụng khác). | `BLOCKED_EXTERNAL` | `V7_SETUP_REPORT.md` (`T03`: Bridge `PASS` / Cloud `HERMES_BLOCKED`) |
| **AG-04** | P0 | Profile `agy-assist` khóa cứng `2/26` toolsets (`todo`, `web`), `0` quyền `terminal`/`file`/`code_execution`/`browser`/`delegation`; chống command injection (`T04`), chống prompt-injection stdout (`T08`), hủy cả process group khi timeout (`T07`), fallback `HERMES_UNAVAILABLE` trong `0,91s` (`T06`), `git status` trước/sau rỗng (`T10`). | `PASS` | `V7_SETUP_REPORT.md` (`T04..T10, T14`) |
| **AG-05** | P2 | Đo lặp 3 lượt cùng máy/model: `input_tokens` khởi đầu giảm **`-68,1%` → `-75,9%`** (`72.208` → `23.060` tại `school-management-mobile`, `17.428` tại `cardreader`), `pgrep -fl hermes` xác nhận **`0` tiến trình nền**, giữ nguyên `100%` cổng chất lượng dự án. | `PASS` | `V7_BENCHMARK.md`, `task-12004` (`NO_HERMES_DAEMON_RUNNING`) |
| **AG-06** | P1 | Runbook khôi phục từng phần/toàn bộ đầy đủ; diễn tập rollback `7/7` tệp cấu hình khớp `100%` mã băm `SHA-256`; không commit bất kỳ cấu hình cá nhân/secret nào vào repository ứng dụng. | `PASS` | `V7_ROLLBACK_MANIFEST.md` (`T15 PASS`) |

---

## 5. Ma trận truy vết đủ 32 hạng mục nâng cấp tại HEAD (Mục 8)

| Mã hạng mục | Trạng thái Mobile tại HEAD | Các nhóm Test Case đối chiếu | Kết luận xác minh độc lập |
|---|---|---|---|
| **PT-01** | `VERIFIED` | `QG-01, QG-09, AG-01..03` | Đầy đủ đặc tả Spec Kit `002`, baseline rõ ràng, `0` lệch phạm vi. |
| **PT-02** | `VERIFIED` | `QG-02, GL-07, PH-12, PHX-14, E2E-11, SEC-02, SEC-05, SEC-10` | Điều hướng 5 tab, Menu phân nhóm, `RouteGuard`, `TenantModuleGate` & `.agents/` đạt `100%` (`ISS-UAT-005` đã đóng). |
| **PT-03** | `VERIFIED` | `GL-07, UX-01..03, UX-09` | Token `v7.1.0`, tương phản AA (`4,80:1` / `5,50:1`), co giãn `320×568` & `844×390 @ 200%` sạch lỗi tràn; chờ UAT máy thật cho `D`. |
| **PT-04** | `VERIFIED` | `PH-03..05, PHX-04, PHX-10, GV-04, GV-11, GVX-02, E2E-10, E2E-12, SEC-01..04, SEC-06..09, UX-08, AG-04` | Đã khóa chặt thêm `ISS-UAT-001..004`: cô lập scope tuyệt đối, `lastUpdated` trung thực, che OTP/PII trong log và xóa sạch phiên khi đổi tài khoản. |
| **PT-05** | `VERIFIED (I)` / `BLOCKED (S)` | `E2E-01..12` | `12/12` kịch bản liên kết hai vai trò đạt `PASS` ở tầng `I`; tầng `S` chờ cấp tenant QA `HN-013`. |
| **PT-06** | `VERIFIED (W)` / `DEVICE_ONLY (D)` | `GVX-04, UX-01, UX-03..08, AG-05` | Ảo hóa `SliverList.builder`, `ValueKey`, cô lập rebuild từng dòng và `Semantics` đạt `PASS`; đo `--profile` vật lý chờ máy thật. |
| **PT-07** | `VERIFIED SAFE ON CLIENT` | `SEC-11, EXT-01..07` | Đối chiếu trực tiếp `backend/src/`, khóa an toàn mọi tính năng chưa có API (`0` nút chết/giả), lập rõ bảng bàn giao `11_EXTERNAL_BLOCKERS.md`. |
| **PT-08** | `VERIFIED` | `QG-03..09, GL-01..07, SEC-10, UX-09, AG-06` | `5/5` cổng tĩnh + `1.200` non-golden + `14` golden (macOS & Linux) đạt `PASS` trên cùng SHA cuối. |
| **P-01** | `VERIFIED` | `PH-01..05, E2E-02, E2E-03` | Nhật ký riêng và sổ chung lớp tách bạch tuyệt đối cả ở Mapper, Repository, BLoC và UI (`ISS-UAT-001` đã đóng). |
| **P-02** | `VERIFIED` | `GL-01, GL-02, PH-06, PH-07, UX-05` | Thẻ bé gọn tách nút đổi bé & mở hồ sơ, hero phân biệt đến trường vs đã bàn giao về, Golden Linux/macOS `PASS`. |
| **P-03** | `VERIFIED` | `GL-01, GL-02, PH-08, UX-05` | `Lưu ý riêng` ưu tiên đầu, lưới `2×2` cá nhân rõ, học phí chỉ đẩy lên khi đến hạn (chỉ xem), 6 lối tắt gọn. |
| **P-04** | `VERIFIED` | `PH-09, PH-10` | Sổ bé mặc định `Hôm nay`, đếm tiến độ cá nhân trung thực, sổ riêng trên sổ lớp, deep-link `?date=` đơn sự kiện không race. |
| **P-05** | `VERIFIED` | `PH-11, PH-12, E2E-01` | Lịch tháng phân biệt Chủ nhật/tương lai, co giãn `200%` sạch lỗi, nối thẳng sang Sổ bé cùng ngày có module gate. |
| **P-06** | `VERIFIED (Client)` / `BLOCKED (Cancel API)` | `PHX-01, PHX-02, E2E-04, EXT-05` | Xem lại trước gửi + chống gửi trùng `PASS`; hủy đơn `pending` khóa an toàn qua `canCancelPendingLeave = false` chờ Backend mở route. |
| **P-07** | `VERIFIED` | `PH-07, PHX-03..05, E2E-05..07` | Thứ tự Lịch hôm nay → Lịch sử nhiều ngày → Người đón xác minh, đồng bộ & bảo vệ scope thông báo OTP (`ISS-UAT-003` đã đóng). |
| **P-08** | `VERIFIED` | `PHX-06..08` | Cảnh báo đỏ không thể tắt khi chưa xác minh được dị ứng của bé; sức khỏe hôm nay & biểu đồ `YYYY-MM` trung thực. |
| **P-09** | `VERIFIED` | `PHX-09, PHX-10` | Chặn số âm/sai kiểu, giữ `null` cho tổng biên lai thiếu, cô lập chặt `studentId` & `lastUpdated` (`ISS-UAT-004` đã đóng). |
| **P-10** | `VERIFIED` | `PHX-11` | Che mã BHYT `PrivacyMask.code`, lọc trạng thái & người duyệt, chỉ gửi yêu cầu sửa chứ không ghi đè hồ sơ chuẩn. |
| **P-11** | `VERIFIED` | `PHX-12, PHX-13, E2E-08` | Nhóm thông báo theo ngày, cổng `daily_care`/`chat`, bảo toàn nháp & đối soát unknown-write khi chat lỗi. |
| **P-12** | `VERIFIED` | `PHX-14` | Menu Phụ huynh tổ chức 5 nhóm rõ ràng, không lặp lại các tab thanh đáy. |
| **T-01** | `VERIFIED` | `GL-03, GL-04, GV-01, GV-02` | Checklist Home GV xác minh sổ lớp thật từ server và phân hoạch `roster` không báo hoàn tất bàn giao khi còn trẻ chưa điểm danh; tự làm tươi khi quay lại. |
| **T-02** | `VERIFIED` | `GV-03, GV-04` | Điểm danh hoạt động độc lập khi `reports=OFF` hoặc khi `/reports` lỗi, không gán sĩ số chính xác từ số mâu thuẫn/fallback (`ISS-UAT-002` đã đóng). |
| **T-03** | `VERIFIED` | `GL-03, GL-04, GV-05, GV-06, UX-04` | Ghim cảnh báo dị ứng đầu trang, gộp 1 thẻ sĩ số rõ nhãn `21/24` vs `22/24`, đúng 6 thao tác lớp khớp quyền. |
| **T-04** | `VERIFIED` | `GV-07, GV-08` | Danh sách lớp 35 bé hiện rõ `dietaryFailure`, ẩn thống kê điểm danh khi `attendance=OFF`, hồ sơ bé ưu tiên an toàn & liên hệ khẩn. |
| **T-05** | `VERIFIED` | `GV-09..11, E2E-01, E2E-09, UX-04` | Tìm kiếm + lọc `Chưa điểm danh` + chọn nhanh `(N bé chưa ghi)` + hoàn tác nháp + bảo vệ nháp khi thoát + lưu trọn lớp an toàn. |
| **T-06** | `VERIFIED` | `GV-12, E2E-04` | Đơn nghỉ phía GV chỉ theo dõi (`0` nút duyệt), lọc tháng, cảnh báo lệch điểm danh và báo `attendanceFailure` trung thực. |
| **T-07** | `VERIFIED` | `GVX-01, GVX-02, E2E-02` | Chip gợi ý nhập nhanh song ngữ (không có chip sức khỏe "Bình thường"), nhắc dị ứng trước khi gửi, bảo vệ nháp & unknown-write. |
| **T-08** | `VERIFIED` | `GVX-03, GVX-04, E2E-03` | Mở thẳng nhật ký riêng theo `?studentId=` đúng lớp, ghim dị ứng bé đầu sheet, cuộn mượt `320×568 @ 200%` mở bàn phím. |
| **T-09** | `VERIFIED` | `GVX-05..07, E2E-05..07` | Đồng bộ thống kê & chip lọc đón trả, hiển thị đủ tên người đón, đối chiếu danh tính + OTP 6 số, hoàn tác tách riêng bắt buộc lý do. |
| **T-10** | `VERIFIED` | `GVX-08, GVX-09` | Suất ăn `null` hiện `—` (không ép `0`), cảnh báo khi dị ứng chưa xác minh, giữ dữ liệu phiếu nhận suất khi mạng lỗi. |
| **T-11** | `VERIFIED` | `GVX-10, GVX-11, E2E-08` | Ghi rõ đối tượng nhận thông báo theo lớp, hiện trạng thái gửi trên bong bóng chat, giữ phạm vi phân công. |
| **T-12** | `VERIFIED` | `GL-05, GL-06, GVX-12` | Menu Giáo viên xếp `Công việc lớp học` lên đầu trong 4 nhóm, Golden Linux/macOS `PASS`. |

---

## 6. Đánh giá 5 Cổng Nghiệm thu (`G1..G5`) và Quyết định cuối cùng (Mục 12)

| Cổng nghiệm thu | Điều kiện đạt | Kết quả thực tế | Kết luận cổng |
|---|---|---|---|
| **`G1 — Client / Engineering`** | Đúng SHA; toàn bộ QG bắt buộc đạt; `0` Cubit/cycle/vi phạm kiến trúc; full regression `PASS` (`1.200/1.200`); Golden macOS (`14/14`) & Golden Linux (`14/14`) đạt `0,00%` diff; truy vết đủ `32/32` hạng mục; `0` lỗi P0/P1 mở thuộc phạm vi Mobile Client. | Toàn bộ `6/6` vấn đề phía Mobile/CI (`ISS-UAT-001..006`) đã được tái hiện, sửa gốc và kiểm chứng xanh trên cả macOS lẫn Ubuntu CI. | **`CLIENT_VERIFIED` (`PASS`)** |
| **`G2 — Tích hợp nghiệp vụ`** | `E2E-01..12` mô phỏng đạt **VÀ** `E2E-01..12` trên staging được cấp phép đạt, kèm kiểm thử BOLA/IDOR & `Idempotency-Key` phía server thật. | `E2E-01..12` tầng `I` đạt `12/12 PASS`; tầng `S` chưa thực thi do chờ Backend/Infra bàn giao tenant QA dữ liệu giả (`HN-013`) và xác nhận server (`HN-010`, `HN-012`). | **`BLOCKED_EXTERNAL`** *(chưa tuyên bố `INTEGRATION_VERIFIED`)* |
| **`G3 — Thiết bị và UAT`** | Smoke trên Android & iPhone vật lý thật, TalkBack/VoiceOver thật, mạng yếu, đo `--profile` frame-time/RAM và người nghiệm thu xác nhận kịch bản. | Tầng `W/G` (`320×568 @ 200%`, tương phản AA, `Semantics`, 16 KB ELF, APK `v0.2.0+2`) đạt `PASS`; hiện `0` thiết bị vật lý kết nối nên chưa thu số đo `--profile` hay duyệt screen reader vật lý (`HN-016`, `HN-025`, `HN-033`). | **`DEVICE_ONLY`** *(chưa tuyên bố `UAT_VERIFIED`)* |
| **`G4 — Release Readiness`** | `G1 + G2 + G3` đạt; 2 workflow CI xanh cùng SHA; đóng toàn bộ blocker phát hành bắt buộc (khóa ký tổ chức, URL pháp lý, DPO, demo tenant, Chat UGC). | Hai workflow CI trên mã nguồn Mobile đạt xanh, nhưng còn `13` P0 bên ngoài trong `docs/release_readiness/11_EXTERNAL_BLOCKERS.md` thuộc thẩm quyền Backend, Legal/DPO, DevOps và QA thiết bị. | **`NO_GO / BLOCKED_EXTERNAL`** *(đối với nộp Store công khai)* |
| **`G5 — Môi trường Agent (độc lập)`** | `AG-01..06` trên máy Mac: backup có SHA-256, giảm token có benchmark, Antigravity điều phối duy nhất, Hermes khóa quyền `0` daemon nền. | Antigravity V7 đạt `PASS` hoàn chỉnh (`-68,1%..-75,9%` input tokens, `0` daemon nền, rollback `7/7` khớp SHA-256); cầu nối Hermes đạt `PASS`, riêng gọi cloud thật đang `HERMES_BLOCKED` chờ user login provider 1 lần (không chặn `G1..G4`). | **`AGENT_ENV_VERIFIED` (Antigravity V7)** · **`HERMES_BLOCKED` (Optional Cloud)** |

### Quyết định nghiệm thu tổng hợp (Mục 12.1)
1. **Phạm vi Ứng dụng Mobile & Cổng kỹ thuật CI (`G1`):** **`CLIENT_VERIFIED`** — Đạt trọn vẹn các điều kiện bắt buộc phía Mobile Client & Engineering CI cho toàn bộ `32` hạng mục nâng cấp Phụ huynh/Giáo viên và các kiểm soát bảo mật/phạm vi dữ liệu trong `111` nhóm test case.
2. **Phạm vi Tích hợp Staging, Thiết bị thật & Phát hành Store (`G2`, `G3`, `G4`):** **`NO_GO / BLOCKED_EXTERNAL` cho Production Store Submission** (sẵn sàng chuyển giao sang đợt kiểm thử Staging & Thiết bị vật lý ngay khi các đầu mối Backend/Infra, Legal/DPO, DevOps và QA hoàn tất lộ trình gỡ chặn trong [`11_EXTERNAL_BLOCKERS.md`](../release_readiness/11_EXTERNAL_BLOCKERS.md)).
