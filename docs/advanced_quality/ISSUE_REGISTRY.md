# Hoa Nắng Mobile — Sổ Đăng Ký Vấn Đề Kiểm Định Nâng Cao V2 (`ISSUE_REGISTRY.md`)

- **Phạm vi:** Hoa Nắng Mobile (`mobile/` — Flutter `3.44.4` / Dart `3.12.2`, Android/iOS). Không sửa backend/web.
- **Baseline tham chiếu tài liệu V2:** `e704df6b` (`hoa-nang-mobile` `main`).
- **Baseline thực tế lúc bắt đầu đợt kiểm định:** `ebb53b0` (monorepo `feat/green-sunshine-rebuild-v3`) / `2be3ec4` (`hoa-nang-mobile` `main`).
- **Các commit thực thi đợt V2:**
  - Batch 1 (`CODE-01` quy chuẩn & cổng chất lượng): `2a78df2`
  - Batch 3A (Core, Home, Routing, `F-01..F-22` & `CODE-02` UseCase): `8f6dc41`
  - Batch 3B (`F-23..F-27`, `guard_shell.dart` & `CODE-02` HR): `9e2119f`
- **Liên kết hồ sơ phát hành trước:** `docs/release_readiness/01_ISSUE_REGISTRY.md` (`HN-001`–`HN-035`).

---

## 1. Tổng hợp trạng thái (Khớp 100% Inventory)

| Trạng thái | P0 | P1 | P2 | Tổng |
|---|---:|---:|---:|---:|
| **`VERIFIED`** (đã sửa gốc + test tái hiện FAIL→PASS hoặc xác minh trực tiếp trên mã/test thực) | 18 | 19 | 8 | **45** |
| **`BLOCKED_EXTERNAL`** (chặn bởi hợp đồng backend/web hoặc thiếu thiết bị thật iOS/Android Recents/staging E2E) | 2 | 4 | 1 | **7** |
| **`NOT_APPLICABLE`** | 0 | 0 | 0 | **0** |
| **`CONFIRMED` / `FIXED_PENDING_TEST` / `TO_VERIFY` (còn mở)** | 0 | 0 | 0 | **0** |
| **Tổng số hạng mục trong sổ đăng ký** | **20** | **23** | **9** | **52** |

---

## 2. Đối chiếu lại `OBS-01..12` trên HEAD thực tế (`ebb53b0` → `9e2119f`)

| ID | Trạng thái trên HEAD mới | Bằng chứng thực tế |
|---|---|---|
| **OBS-01** | `VERIFIED` | Inventory thực đo sau Batch 3B: `27` feature, `68` pages, `79` BLoCs, `107` sheets, `929` file viết tay trong `lib/` (`933` gồm `lib/l10n/gen/`), `195` file test. |
| **OBS-02** | `VERIFIED` (Đã xử lý tại `CODE-01` / `2a78df2`) | Đã bỏ lỗi cứng `>350` dòng/file và bỏ chặn ratchet `logic-function-length >40` sang advisory ở `AGENTS.md`, rules, skills, docs, hooks, CI, `check_file_length.sh`, `check_quality_metrics.dart`, `quality_baseline.json`. |
| **OBS-03** | `VERIFIED` (Đã xử lý tại `CODE-01` / `2a78df2`) | Đã di chuyển toàn bộ 25 mục `logic-function-length::*` ra khỏi `quality_baseline.json` (schema v2) thành tín hiệu advisory không chặn; giữ nguyên 29 trần structural khác (sau Batch 3 giảm thêm 9 mục xuống 20 held). |
| **OBS-04** | `VERIFIED` (Đã sửa gốc tại `STATE-01` / `8f6dc41`) | Đã xác nhận lỗi race thật ở `ParentHomeBloc`/`TeacherHomeBloc._onRetrySection` + lỗ hổng bỏ qua `_isModuleEnabled` khi retry; đã sửa bằng per-section `Cancellation` + generation map + module guard và khóa bằng Completer race tests. |
| **OBS-05** | `VERIFIED` (Đã sửa gốc tại `STATE-05` / `8f6dc41`) | Đã thêm `updatedAt` riêng từng slice (`HomeSectionState`, `SectionSlice`), giữ `failure` khi refresh lỗi ở `TeacherHomeBloc._mergeSlice`, cập nhật `lastUpdated` và xóa `refreshFailure` khi retry slice thành công. |
| **OBS-06** | `VERIFIED` (Đã sửa tại `PERF-02` / `8f6dc41`, `9e2119f`) | Chuyển toàn bộ untyped `Future.wait([...])` có positional cast `results[i] as ...` sang Dart 3 typed record `(...).wait` ở `TeacherHomeBloc`, `TeacherAttendanceBloc`, `ClassStudentsBloc`, `StudentDetailBloc`, `UnreadBadgesBloc`, `ChefDailyBloc`, `ChefMenusBloc`, và 4 BLoC `principal_ops`. |
| **OBS-07** | `VERIFIED` (Đã khắc phục trước đợt V2 — liên kết `HN-001`) | Trên `9e2119f`: `979/979` non-golden PASS + `14/14` Golden PASS (`0.00%` diff) + `51/51` `TZ=Asia/Ho_Chi_Minh` PASS. |
| **OBS-08** | `VERIFIED` (Đã khắc phục trước đợt V2 + mở rộng tại `DATA-01` / `8f6dc41`) | `hr_drilldown_sheets_test.dart` và `guard_shell_and_core_states_test.dart` PASS dưới cả `TZ=UTC` và `TZ=Asia/Ho_Chi_Minh`. Bổ sung sửa gốc `SchoolTime.parseDateKey` & `LeaveRequestMapper._normalizeDateKey` không cắt `substring(0, 10)` trên ISO UTC. |
| **OBS-09** | `VERIFIED` (Đã khắc phục — liên kết `HN-001` & tinh gọn tại `2a78df2`) | `.github/workflows/mobile-quality-gates.yml` và `mobile-asset-pipeline-ci.yml` tự nhận diện `mobile/` vs root và không còn gọi lặp `check_architecture.dart`. |
| **OBS-10** | `VERIFIED` (Đã khắc phục tại `ebb53b0`, tinh gọn thêm tại `8f6dc41`, `9e2119f`) | `RoleNavRegistry` + `5.072` khóa l10n VI/EN (`localization_purity_test.dart` PASS), `UnreadBadgesBloc` nối badge chat/bell + thêm guard generation tránh stale overwrite; căn chỉnh `route_guard` & `guard_shell.dart`. |
| **OBS-11** | `VERIFIED` (mã nguồn) / `BLOCKED_EXTERNAL` (chụp Recents máy thật Android/iOS) | Hold 450ms đã gỡ ở `app.dart:79-82` (`HN-022`); `shouldObscureAppForLifecycle` chỉ che ở `hidden`/`paused`; khởi chạy thật trên `V2419A` release đạt `+191ms` `Fully drawn`, 0 crash. |
| **OBS-12** | `VERIFIED` | Tái sử dụng toàn bộ `SchoolTime`, `SessionScope`, `ApiClient.sessionGeneration`, `Cancellation`, `Result<T>`, `AsyncContent`, `FormGuardScope`, `PrivacyMask` — không dựng kiến trúc/wrapper thay thế. |

---

## 3. Sổ chi tiết các Issue cốt lõi (`CODE`, `STATE`, `DATA`, `NET`, `APP`, `UX`, `PERF`, `STORE`, `OBSERVE`, `QA`)

### Nhóm 3.1 — Quy chuẩn mã nguồn & Kiến trúc (`CODE-01`..`CODE-05`)

```text
ID: CODE-01
Status: VERIFIED
Severity: P1
Baseline SHA / final SHA: ebb53b0 -> 2a78df2
File + symbol + line: mobile/tools/check_quality_metrics.dart, mobile/tools/check_file_length.sh, mobile/tools/quality_baseline.json, .githooks/pre-commit, mobile/AGENTS.md, .agents/rules/01-02, .agents/skills/*, mobile/docs/CODING_STANDARD.md, mobile/docs/engineering/*, .github/workflows/*.yml, mobile/test/tools/quality_gates_test.dart
Evidence / repro: Baseline vẫn báo lỗi cứng exit 1 cho file >350 dòng (kể cả --seed) và chặn ratchet logic-function-length >40 dòng.
Expected vs actual: Độ dài file/hàm chỉ là tín hiệu advisory; các luật kiến trúc/bảo mật/structural (nesting >4, params >3, BLoC >12, class >18, import >4, Cubit, cycles) vẫn chặn cứng.
Root cause: Cổng cũ cài đặt _fileHardLines = 350 và đưa logic-function-length vào bản ghi blocking ratchet.
Mobile-only fix: Chuyển file-length (>250/>350) và logic-function-length (>40) sang advisory; nâng schema quality_baseline.json lên v2 (chỉ gỡ 25 khóa logic-function-length, giữ nguyên 29 khóa structural); cập nhật đồng bộ AGENTS/rules/skills/docs/hooks/CI.
Why no new abstraction: Sửa trực tiếp script/rule hiện có.
Test before / test after: quality_gates_test.dart chứng minh fixture 420 dòng & hàm phẳng 52 dòng exit 0 (advisory), trong khi Cubit/FILE_CYCLE/DOMAIN_PKG/UI_TO_DATA/nesting >4/params >3/GREW vẫn exit 1 (6/6 PASS).
Remaining risk / external owner: Không.
```

```text
ID: CODE-02
Status: VERIFIED
Severity: P1
Baseline SHA / final SHA: ebb53b0 -> 8f6dc41, 9e2119f
File + symbol + line: parent_home_usecases.dart (deleted), teacher_home_usecases.dart (deleted), auth_usecases.dart, hr_drilldown_remote.dart (deleted), hr_ops_base.dart, hr_ops_repository_impl.dart, principal_ops_repository_impl.dart, student.dart
Evidence / repro: 12 UseCase pass-through 1-1 ở parent_home/teacher_home, 2 UseCase pass-through ở auth, HrDrilldownRemote 3 hàm forward 1-1, duplicate normalizeAllergySeverity.
Expected vs actual: Gọi thẳng Repository interface từ BLoC khi không có nghiệp vụ/validation/điều phối đa repo; giữ nguyên các UseCase có giá trị thật (10 file / 20 symbol như SaveClassAttendance, resolveNotificationLink, UpdatePersonalProfile, Pickup OTP/Handover).
Root cause: Lớp wrapper tạo máy móc theo mẫu sơ đồ cũ hoặc để né trần 350 dòng.
Mobile-only fix: Xóa parent_home_usecases.dart (6 class), teacher_home_usecases.dart (6 class), RestoreSessionUseCase/LogoutUseCase, hr_drilldown_remote.dart (3 hàm); hợp nhất HrOpsRepositoryImpl qua HrOpsBaseRepository + mixins; gộp normalizeAllergySeverity.
Why no new abstraction: Loại bỏ trực tiếp các lớp forward trung gian, giảm 9 mục nợ trong quality_baseline.json.
Test before / test after: Toàn bộ test parent_home, teacher_home, auth, hr_ops, students PASS (100% giữ nguyên hành vi + thêm test HrDrilldownRepositoryImpl gọi thẳng ApiClient kèm Cancellation).
Remaining risk / external owner: Một số UseCase pass-through nhỏ lẻ ở feature classic (tuition/nutrition/staff_payroll/staff_timekeeping) được giữ nguyên để không gây diff lan rộng không cần thiết ngoài phạm vi ưu tiên.
```

```text
ID: CODE-03
Status: VERIFIED
Severity: P1
Baseline SHA / final SHA: ebb53b0 -> 8f6dc41
File + symbol + line: lib/app/di/injector.dart:75-91, lib/features/chat/chat_module.dart:24-35, lib/features/parent_home/parent_home_module.dart:28, lib/features/teacher_home/teacher_home_module.dart:28
Evidence / repro: ChatModule đăng ký ConversationsBloc/ChatThreadBloc thiếu chatRepository rồi injector.dart unregister và đăng ký đè; hai home module fallback isModuleEnabled ?? true (fail-open khi mất phiên).
Expected vs actual: ChatModule tự truyền sl<ChatRepository>() đúng một lần; khi session == null phải fail-closed (false).
Root cause: Patch lịch sử đặt ở injector.dart thay vì trong chat_module.dart; toán tử ?? true mặc định mở.
Mobile-only fix: Đưa chatRepository vào chat_module.dart, xóa khối unregister lặp ở injector.dart; đổi ?? true -> ?? false ở parent_home_module.dart và teacher_home_module.dart.
Why no new abstraction: Sửa trực tiếp tại composition root hiện hữu.
Test before / test after: di_and_router_test.dart, parent_home_bloc_test.dart, teacher_home_bloc_test.dart PASS.
Remaining risk / external owner: 3 widget settings đọc sl<AppConfig>() (immutable config, không giữ state user) được ghi nhận P2 chấp nhận được.
```

```text
ID: CODE-04
Status: VERIFIED
Severity: P1
Baseline SHA / final SHA: ebb53b0 -> 8f6dc41, 9e2119f
File + symbol + line: HomeSectionState, SectionSlice, AccountantCashbookState, PrincipalApprovalsState, PrincipalOperationsState, ChefDailyState, ChefMenusState, GuardGatePickupState, GuardDashboardState, GuardSafetyState, NotificationsState, StaffTasksState
Evidence / repro: Một số State thiếu cờ xóa trường nullable (clearPeriodInfo, clearCashbook, clearSummary, clearPartialFailure) hoặc thiếu updatedAt trong Equatable props.
Expected vs actual: Mọi State bất biến có Equatable props đầy đủ, copyWith xóa được trường nullable khi đổi tháng/ngày/phạm vi.
Root cause: State ban đầu chỉ định nghĩa cờ xóa cho failure chung mà chưa có cho slice/period.
Mobile-only fix: Bổ sung cờ clear* và props tường minh cho các State liên quan; không dùng dynamic.
Why no new abstraction: Mở rộng trực tiếp copyWith hiện có.
Test before / test after: Regression tests ở batch3a, principal_ops, accounting_ops, kitchen_ops, hr_ops, guard_ops PASS.
Remaining risk / external owner: Không.
```

```text
ID: CODE-05
Status: VERIFIED
Severity: P2
Baseline SHA / final SHA: ebb53b0 -> 8f6dc41, 9e2119f
File + symbol + line: Toàn repo lib/features/** (kiểm kê dead files & symbols)
Evidence / repro: Quét toàn bộ 27 feature cho thấy 0 file Dart mồ côi; phát hiện 3 file wrapper pass-through đã xóa có kiểm chứng (parent_home_usecases.dart, teacher_home_usecases.dart, hr_drilldown_remote.dart) và 2 trường chờ backend (ThreadItem.clientMessageId, UnreadChatSynced).
Expected vs actual: Không xóa code đang dùng hoặc seam hợp lệ; chỉ dọn phần pass-through đã xác nhận.
Root cause: Di sản từ giai đoạn phát triển trước.
Mobile-only fix: Chỉ xóa 3 file pass-through đã thay bằng gọi repo trực tiếp; giữ nguyên ThreadItem.clientMessageId làm seam chờ backend idempotency chat.
Why no new abstraction: Không thêm abstraction.
Test before / test after: check_architecture.dart + flutter analyze --fatal-infos --fatal-warnings 0 issue.
Remaining risk / external owner: Không.
```

---

### Nhóm 3.2 — Concurrency, Race Conditions & State Integrity (`STATE-01`..`STATE-07`)

```text
ID: STATE-01
Status: VERIFIED
Severity: P0
Baseline SHA / final SHA: ebb53b0 -> 8f6dc41
File + symbol + line: lib/features/parent_home/presentation/bloc/parent_home_bloc.dart:41-195, lib/features/teacher_home/presentation/bloc/teacher_home_bloc.dart:38-228
Evidence / repro: _onRetrySection dùng concurrent() và dùng chung _cancellation của _onLoad; 2 lần retry cùng section trả ngược thứ tự ghi đè dữ liệu mới; retry bỏ qua _isModuleEnabled(); TeacherHomeBloc._singleSlice biến CancelledFailure thành LoadStatus.failure.
Expected vs actual: Retry cùng section phải hủy request cũ (latest-wins), full load hủy mọi section retry, retry section thuộc module bị tắt phải fail-closed không gọi API, CancelledFailure bị bỏ qua.
Root cause: Thiếu map Cancellation & generation theo từng section và thiếu kiểm tra _isModuleEnabled trong _onRetrySection.
Mobile-only fix: Thêm _sectionCancels/_sectionGens + _loadGen (hủy sạch trong _onLoad và close()); kiểm tra _isModuleEnabled trước khi gọi repo; bỏ qua CancelledFailure trong _singleSlice.
Why no new abstraction: Dùng ngay Cancellation hiện hữu trong core/result.
Test before / test after: Completer out-of-order retry test, full-load vs retry race test và module-disabled retry test ở parent_home_bloc_test.dart & teacher_home_bloc_test.dart (FAIL trước → PASS sau).
Remaining risk / external owner: Không.
```

```text
ID: STATE-02
Status: VERIFIED
Severity: P0
Baseline SHA / final SHA: ebb53b0 -> 8f6dc41
File + symbol + line: lib/app/shell/unread_badges_bloc.dart:26-85, lib/app/shell/selection_scope.dart:31,128, lib/features/teacher_home/presentation/pages/teacher_home_page.dart, class_students_page.dart, teacher_attendance_page.dart, student_health_page.dart, profile_requests_page.dart
Evidence / repro: (1) UnreadBadgesRefreshed trả chậm ghi đè UnreadNotificationsSynced(0); (2) ChildScope không bắn onChanged khi trẻ chuyển lớp giữ nguyên studentId; (3) Teacher bị gỡ khỏi mọi lớp (selectedId == null) vẫn thấy dữ liệu lớp cũ trên TeacherHome/ClassStudents/Attendance; (4) StudentHealthPage & ProfileRequestsPage bỏ qua ChildScope.
Expected vs actual: Scope đổi hoặc bị thu hồi phải xóa dữ liệu cũ ngay; refresh chậm không ghi đè sync mới hơn.
Root cause: Thiếu generation counter cho local sync ở UnreadBadgesBloc; ClassSelectionListener không có nhánh onCleared; 2 trang bỏ qua ChildScope.
Mobile-only fix: Thêm _notifSyncGen/_chatSyncGen ở UnreadBadgesBloc; thêm so sánh classroomId ở ChildScope; thêm onCleared ở ClassSelectionListener + event ScopeCleared; bọc ChildScope cho StudentHealthPage & ProfileRequestsPage.
Why no new abstraction: Mở rộng trực tiếp SessionScope/SelectionScope đang có.
Test before / test after: batch3a_app_shell_regression_test.dart, role_nav_registry_and_badges_test.dart, student_health & profile_requests tests PASS.
Remaining risk / external owner: Không.
```

```text
ID: STATE-03
Status: VERIFIED
Severity: P0
Baseline SHA / final SHA: ebb53b0 -> 8f6dc41, 9e2119f
File + symbol + line: teacher_attendance_bloc.dart, teacher_care_bloc.dart, staff_tasks_bloc.dart, chat_thread_bloc.dart, chat_thread_polling_part.dart, chef_menus_bloc.dart, guard_gate_pickup_bloc.dart, principal_*_bloc.dart, hr_*_bloc.dart, accountant_*_bloc.dart, student_detail_bloc.dart, my_timekeeping_bloc.dart, notifications_bloc.dart
Evidence / repro: (1) ChefMenusBloc._loadClassroomData & GuardGatePickupBloc._reloadRosterAndPickups không chặn response lớp cũ (rò rỉ dị ứng/trẻ sang lớp mới!); (2) TeacherAttendanceBloc._onLoad ghi đè nháp khi đang submit & _onSubmit để kẹt submitStatus=submitting; (3) ChatThreadBloc markRead khi !_visible & không check _generation; (4) Principal/HR BLoC thiếu Cancellation và cross-bucket race; (5) StaffTasksBloc._fetch bỏ qua cancel & filter scope; (6) AccountantCashbookBloc dùng chung _moreCancel làm kẹt spinner.
Expected vs actual: Mọi BLoC hủy in-flight khi đổi scope/tháng/ngày/close(), so generation + scope sau await, không trộn dữ liệu khác lớp/tháng/ngày.
Root cause: Các event thuộc các bucket on<T> độc lập dùng chung state mà thiếu _loadGen/Cancellation hoặc thiếu kiểm tra sau await.
Mobile-only fix: Truyền Cancellation? xuyên suốt repository + bổ sung _loadGen/scope checks + tách _entriesMoreCancel/_auditMoreCancel + guard _visible trong ChatThreadBloc.
Why no new abstraction: Chỉ sử dụng Cancellation & generation int cục bộ trong từng BLoC.
Test before / test after: Toàn bộ race tests Completer mới ở 10+ file test BLoC (FAIL trước → PASS sau).
Remaining risk / external owner: Không.
```

```text
ID: STATE-04
Status: VERIFIED (phần mobile) / BLOCKED_EXTERNAL (idempotency/version backend cho non-finance)
Severity: P0
Baseline SHA / final SHA: ebb53b0 -> 8f6dc41, 9e2119f
File + symbol + line: teacher_attendance_bloc.dart, teacher_care_bloc.dart, announcement_form_bloc.dart, profile_request_form_bloc.dart, staff_leave_form_bloc.dart, create_pickup_bloc.dart, principal_*_bloc.dart, hr_*_bloc.dart, chef_daily_bloc.dart, guard_safety_bloc.dart, chat_thread_merge.dart, internal_directive_sheet.dart, hr_internal_sheets.dart
Evidence / repro: Thiếu guard SubmitStatus.success (double-submit trước pop) ở 4 form BLoC; TeacherCareBloc & CreatePickupBloc cho sửa nháp khi đang submitting; mutation ở Principal/HR không chặn nhau giữa các bucket; sendInternalAnnouncement tạo mới requestId mỗi lần gọi; ChatThreadMerge bỏ sót đối soát DeliveryState.unknown khi poll đã chèn tin trước POST timeout; ChefDailyBloc & GuardSafetyBloc thiếu recovery banner khi timeout.
Expected vs actual: Không double-submit, không optimistic success, ghim requestId theo phiên compose, hòa giải unknown message đúng khi poll đến trước, hiện banner yêu cầu tải lại khi timeout.
Root cause: droppable() chỉ chặn trong lúc handler chạy, không chặn sau khi emit success hay giữa 2 bucket mutation khác nhau.
Mobile-only fix: Guard submitting || success trên toàn bộ form/ops mutation; khóa chỉnh sửa khi đang submitting; ghim requestId một lần theo sheet; hòa giải unknown trên toàn latest.items; thêm writeRecoveryFailure/unknownOutcome cho ChefDailyBloc & GuardSafetyBloc.
Why no new abstraction: Sửa cục bộ trong từng BLoC/sheet hiện có.
Test before / test after: Regression tests trên tất cả các BLoC trên PASS.
Remaining risk / external owner: Backend chưa có version/Idempotency-Key cho một số mutation phi tài chính (xem BACKEND_DEPENDENCIES.md).
```

```text
ID: STATE-05
Status: VERIFIED
Severity: P1
Baseline SHA / final SHA: ebb53b0 -> 8f6dc41, 9e2119f
File + symbol + line: parent_home_state.dart, parent_home_bloc.dart, teacher_home_entities.dart, teacher_home_bloc.dart, async_content.dart:84-85, principal_approvals/operations, accountant_cashbook/tuition/expenses, chef_daily, hr_*, guard_*
Evidence / repro: Timestamp chung đánh dấu mới toàn dashboard dù nhiều slice fail; AsyncContent fallback về success khi LoadStatus.failure nhưng failure == null; các màn ops nuốt partialFailure thành trạng thái rỗng/thành công giả.
Expected vs actual: Mỗi slice mang updatedAt riêng; partialFailure hiển thị banner cảnh báo + nút Thử lại rõ ràng; LoadStatus.failure luôn hiện AppErrorState.
Root cause: Một cờ lastUpdated chung và điều kiện `when failure != null` bị lọt nhánh `_`.
Mobile-only fix: Thêm updatedAt theo slice + giữ slice failure ở TeacherHome; sửa nhánh LoadStatus.failure ở AsyncContent; thêm partialFailure + AppNoticeBanner/LucianInlineAlert có Retry ở các màn ops.
Why no new abstraction: Tái sử dụng AppNoticeBanner, LucianInlineAlert và AsyncContent hiện có.
Test before / test after: batch3a_core_regression_test.dart, parent_home_bloc_test.dart, teacher_home_bloc_test.dart, principal/accounting/kitchen/hr/guard regression tests PASS.
Remaining risk / external owner: Không.
```

```text
ID: STATE-06
Status: VERIFIED
Severity: P1
Baseline SHA / final SHA: ebb53b0 -> 8f6dc41
File + symbol + line: teacher_care_page.dart:187-199, teacher_pickup_page.dart:159-170, timesheets_page.dart:38-52, timekeeping_page.dart, staff_tasks_page.dart
Evidence / repro: BlocListener gộp kiểm tra state.failure cũ trước submitStatus/actionStatus -> nuốt phản hồi submit/bàn giao hoặc bắn lặp thông báo cũ khi LoadMore lỗi.
Expected vs actual: Mỗi kết quả (refresh error vs mutation outcome) được nghe độc lập bằng listenWhen chuẩn, bắn đúng 1 lần.
Root cause: Ghép 2 chiều side-effect vào chung 1 if/else trong một BlocListener.
Mobile-only fix: Tách thành MultiBlocListener độc lập với listenWhen tách bạch.
Why no new abstraction: Chuẩn flutter_bloc thuần túy.
Test before / test after: Widget tests tương ứng PASS.
Remaining risk / external owner: Không.
```

```text
ID: STATE-07
Status: VERIFIED
Severity: P1
Baseline SHA / final SHA: ebb53b0 -> 8f6dc41, 9e2119f
File + symbol + line: lib/core/bloc/load_status.dart:23-25 (awaitBlocIdle), staff_tasks_bloc.dart, chef_menus_bloc.dart
Evidence / repro: Khi refresh là no-op (scope null) hoặc lỗi lặp giống hệt trước mà handler không emit loading/refreshing, bloc.stream không phát state mới -> RefreshIndicator treo vô hạn.
Expected vs actual: awaitBlocIdle luôn kết thúc trong mọi nhánh (no-op, error, cancel, timeout).
Root cause: firstWhere trên broadcast stream không có timeout/settle khi không chuyển sang busy.
Mobile-only fix: Bổ sung bounded timeout (30s) + microtask/settle kiểm tra không-busy trong awaitBlocIdle; đảm bảo StaffTasksBloc & ChefMenusBloc luôn emit loading/refreshing và dùng restartable() cho refresh.
Why no new abstraction: Sửa thẳng hàm awaitBlocIdle hiện có.
Test before / test after: batch3a_core_regression_test.dart & chef_menus_and_history_bloc_test.dart PASS.
Remaining risk / external owner: Không.
```

---

### Nhóm 3.3 — Dữ liệu thời gian, tài chính, hợp đồng DTO & Mạng (`DATA-01`..`DATA-05`, `NET-01`..`NET-03`)

```text
ID: DATA-01
Status: VERIFIED
Severity: P0
Baseline SHA / final SHA: ebb53b0 -> 8f6dc41, 9e2119f
File + symbol + line: lib/core/formatting/formatters.dart:30-33,65-72, personal_profile_usecases.dart:50-58, leave_request_mapper.dart:35-38, chef_menu_editor_sheet.dart (snapToMonday), hr_timetable_bloc.dart, hr_attendance_mapper.dart, hr_payroll_comms_mapper.dart, student_detail_bloc.dart, chat_thread_page.dart, notifications_page.dart
Evidence / repro: SchoolTime.parseDateKey & LeaveRequestMapper._normalizeDateKey cắt substring(0,10) làm lệch 1 ngày với ISO UTC '2026-12-03T17:00:00.000Z'; DateTime.tryParse('2026-02-31') tự cuộn sang 03/03; snapToMonday lệch tuần với UTC startDate; .add/.subtract(Duration(days:)) sai qua DST; HR mapper dùng DateTime.now().year thay vì SchoolTime.now().year.
Expected vs actual: Cùng instant cho kết quả đồng nhất ở TZ=UTC và TZ=Asia/Ho_Chi_Minh; ngày lịch bất hợp lệ bị từ chối (null).
Root cause: Cắt chuỗi ISO thô và cộng trừ Duration trên DateTime naive.
Mobile-only fix: Validate nghiêm ngày yyyy-MM-dd (chống overflow) và chuyển ISO timestamp qua SchoolTime.toSchool(); dùng phép toán lịch DateTime(y, m, d ± delta) và SchoolTime.now().year.
Why no new abstraction: Mở rộng trực tiếp SchoolTime hiện có.
Test before / test after: batch3a_core_regression_test.dart, formatters_timezone_test.dart, chef_screens_widget_test.dart, hr_ops_mapper_test.dart, leave_request tests PASS trên CẢ TZ=UTC và TZ=Asia/Ho_Chi_Minh (51/51 PASS).
Remaining risk / external owner: Không.
```

```text
ID: DATA-02
Status: VERIFIED (mobile) / BLOCKED_EXTERNAL (server remainingAmount trên GET /finance/invoices)
Severity: P0
Baseline SHA / final SHA: ebb53b0 -> 8f6dc41, 9e2119f
File + symbol + line: staff_payroll_mapper.dart, parent_home_mapper.dart, personal_profile_mapper.dart, tuition_ops_entities.dart:49, accounting_period.dart:149, expense_ops_entities.dart:25, hr_employee_form_sheet.dart:99, hr_payroll_comms_mapper.dart:40-41
Evidence / repro: StaffPayrollMapper & ParentHomeMapper.tuitionDue dùng intOr biến chuỗi tiền tệ/sai kiểu thành 0 ₫ và .round() không kiểm isFinite; AccountantInvoice/ClassFinanceStat.remainingAmount gọi .clamp(0, totalAmount) văng ArgumentError khi totalAmount < 0; hr_employee_form_sheet tự bật lowMonthlySalaryConfirmed: true không hỏi xác nhận; ngày nghỉ hưởng lương/không lương bị cắt lẻ qua intOr.
Expected vs actual: Dùng requireMoney/optionalMoney thống nhất; không crash khi số dư âm; luôn hỏi xác nhận trước khi gửi lương thấp bất thường; giữ số ngày nghỉ lẻ kiểu double.
Root cause: Sót migration từ HN-014 và giả định totalAmount >= 0.
Mobile-only fix: Áp dụng requireMoney/optionalMoney + isFinite guard; đổi .clamp(0, totalAmount) sang math.max(0, totalAmount - paidAmount) (ưu tiên remainingAmount từ server nếu có); thêm showAppConfirmDialog cho lương < 1.000.000 ₫; chuyển ngày nghỉ HR sang double.
Why no new abstraction: Tái sử dụng JsonReader.requireMoney/optionalMoney hiện có.
Test before / test after: accounting_ops_audit_regression_test.dart, staff_payroll & parent_home tests, hr_drilldown_sheets_test.dart PASS.
Remaining risk / external owner: Backend cần trả remainingAmount trực tiếp trên GET /finance/invoices (xem BACKEND_DEPENDENCIES.md).
```

```text
ID: DATA-03
Status: VERIFIED
Severity: P0
Baseline SHA / final SHA: ebb53b0 -> 8f6dc41, 9e2119f
File + symbol + line: nutrition_mapper.dart, teacher_home_mapper.dart, staff_timekeeping_mapper.dart, staff_payroll_mapper.dart, staff_payroll_entities.dart, principal_task.dart, student_mapper.dart, classroom_repository_impl.dart, principal_approval_mapper.dart, accounting_overview_mapper.dart, cashbook_audit_mapper.dart, expense_payroll_mapper.dart, kitchen_safety_mapper.dart, kitchen_inventory_mapper.dart, kitchen_daily_mapper.dart, hr_payroll_comms_mapper.dart, hr_drilldown_mapper.dart, guard_ops_base.dart
Evidence / repro: (1) NutritionMapper._studentAlert đánh rơi dị ứng dạng String; (2) dietaryAlerts và GuardOpsBaseRepository.readList biến JSON hỏng thành [] (0 dị ứng / 0 sự cố!); (3) Nhiều mapper tự gán mặc định an toàn giả ('present', 1.0 workday, 'confirmed', 'open', 'allowed', 'delivered', 'published', 4°C, 'available', attendanceComplete=true, StaffLeaveType.annual, PrincipalTaskStatus.pendingAcceptance); (4) Student/Classroom chấp nhận _id rỗng; growth bỏ qua chuỗi số/NaN.
Expected vs actual: Fail-closed hoàn toàn: payload hỏng -> MalformedResponseFailure; trường khuyết/lạ -> 'unknown'/null/false (không bao giờ biến thành trạng thái an toàn/đã chốt giả); hỗ trợ đủ dị ứng dạng String lẫn Object.
Root cause: Giá trị mặc định lạc quan khi parse JSON.
Mobile-only fix: Sửa đồng bộ toàn bộ 18 mapper/entity theo nguyên tắc fail-closed; dùng requireDataList() chuẩn cho dietaryAlerts & guard_ops.
Why no new abstraction: Tái sử dụng requireDataList / JsonReader hiện có.
Test before / test after: Mapper/unit tests FAIL trước → PASS sau trên tất cả 18 điểm sửa.
Remaining risk / external owner: Không.
```

```text
ID: DATA-04
Status: VERIFIED
Severity: P1
Baseline SHA / final SHA: ebb53b0 -> 8f6dc41, 9e2119f
File + symbol + line: teacher_pickup_otp_bloc.dart, guard_quick_search_bloc.dart, hr_payroll_comms_bloc.dart, accountant_cashbook_bloc.dart, notifications_bloc.dart, staff_tasks_bloc.dart
Evidence / repro: OTP student search & GuardQuickSearchBloc bắn API mỗi phím gõ (0ms debounce); HR audit load-more thiếu dedup ID và thiếu guard đổi category; Notifications unreadOnly giữ item đã đọc; StaffTasks filter rỗng ẩn luôn thanh filter.
Expected vs actual: Debounce thực (280–300ms), dedup ID ổn định, tách cancel phân trang, filter đổi reset sạch và không bẫy người dùng.
Root cause: Nhầm restartable() với debounce và thiếu guard danh mục/dedup.
Mobile-only fix: Thêm debounce cấu hình được (280–300ms), dedup `(source, id)` + kiểm tra category sau await, lọc item đã đọc khi unreadOnly, đưa thanh filter lên trên AsyncContent.
Why no new abstraction: Dùng Future.delayed hủy tự động qua restartable() (không thêm rxdart).
Test before / test after: guard_g01_g12_bloc_test.dart, hr_drilldown_blocs_test.dart, pickups/notifications/staff_tasks tests PASS.
Remaining risk / external owner: Không.
```

```text
ID: DATA-05
Status: VERIFIED
Severity: P1
Baseline SHA / final SHA: ebb53b0 -> 8f6dc41, 9e2119f
File + symbol + line: tuition_detail_bloc.dart, chef_daily_bloc.dart, chef_safety_inventory_bloc.dart, guard_logs_bloc.dart, guard_safety_bloc.dart, accountant_cashbook/tuition/expenses_bloc.dart, hr_attendance/staffing/payroll_comms_bloc.dart, principal_approvals/reports_bloc.dart
Evidence / repro: Hóa đơn bị xóa vẫn hiển thị success sau refresh ở TuitionDetailBloc; dữ liệu ngày/tháng cũ rò rỉ sang ngày/tháng mới khi tải lỗi một phần.
Expected vs actual: Reload xác minh từ server xóa sạch dữ liệu đã bị thu hồi hoặc lệch ngày/tháng; lỗi tải một phần không che khuất bởi dữ liệu cũ.
Root cause: Khởi tạo biến từ state cũ và fallback `?? state.oldData` không xét đổi scope/date/month.
Mobile-only fix: Xóa dữ liệu theo date/month ngay khi đổi scope và đánh dấu NotFoundFailure khi hóa đơn biến mất khỏi danh sách.
Why no new abstraction: Sửa trực tiếp các handler reload hiện có.
Test before / test after: Regression tests trên tất cả các BLoC trên PASS.
Remaining risk / external owner: Không.
```

```text
ID: NET-01 / NET-02 / NET-03
Status: VERIFIED (NET-01 & NET-03 matrix) / BLOCKED_EXTERNAL (NET-02 captive portal /health endpoint)
Severity: P0 (NET-01) / P1 (NET-02, NET-03)
Baseline SHA / final SHA: ebb53b0 -> 8f6dc41
File + symbol + line: lib/core/network/auth_interceptor.dart:25-32, api_client.dart, retry_policy.dart, failure_mapper.dart, network_info.dart, docs/release_readiness/05_API_CONTRACT_MATRIX.md
Evidence / repro: AuthInterceptor không xóa header Authorization cũ khi token null/rỗng; ApiClient sessionGeneration, RetryPolicy GET-only + Retry-After, ConnectivityNetworkInfo non-blocking đều đã được xác minh qua test.
Expected vs actual: Header Authorization cũ bị xóa sạch khi không có token; không bao giờ retry mutation; không tin Wi-Fi link thay cho kết quả request thực.
Root cause: Thiếu nhánh `else { options.headers.remove('Authorization'); }`.
Mobile-only fix: Bổ sung nhánh xóa Authorization khi token null/rỗng trong AuthInterceptor.
Why no new abstraction: Sửa 2 dòng tại interceptor hiện có.
Test before / test after: batch3a_core_regression_test.dart, api_client_test.dart, retry_policy_test.dart, failure_mapper_test.dart PASS.
Remaining risk / external owner: Captive portal active probe phụ thuộc endpoint `/health` nhẹ của backend (xem BACKEND_DEPENDENCIES.md); hiện fallback an toàn dựa vào kết quả request thật.
```

---

### Nhóm 3.4 — Vòng đời, Điều hướng, UX, Hiệu năng, Lưu trữ & Kiểm thử (`APP-01..05`, `UX-01..10`, `PERF-01..05`, `STORE-LOCAL-01`, `OBSERVE-01..02`, `QA-01..07`)

| ID | Mức | Trạng thái | Tóm tắt bằng chứng / Sửa gốc / Blocker |
|---|---|---|---|
| **APP-01** | P0 | `VERIFIED` (code & release boot) / `BLOCKED_EXTERNAL` (chụp Recents Android/iOS) | `app.dart` không nháy overlay khi login (`hidden`/`paused` only), xóa `imageCache` khi logout, native `FLAG_SECURE` & `SceneDelegate.swift` + `native_privacy_shield_test.dart` PASS; cài thật trên `V2419A` PID `11357`, `+191ms`. |
| **APP-02** | P0 | `VERIFIED` (`8f6dc41`, `9e2119f`) | Căn chỉnh `route_guard.dart` (`/timesheets`, `/internal-notices`) & `facebook_menu_all_shortcuts.dart` theo `TenantModules.hrInternalAnyOf`; bọc `TenantModuleGate` cho `/guard/home` của bảo vệ trong `guard_shell.dart` và bỏ qua `getEmergencyMode()` cho support staff khi tắt `guard`; vá `HrHierarchyGuard` khi sửa nhân sự hiện hữu. |
| **APP-03** | P1 | `VERIFIED` (`8f6dc41`, `9e2119f`) | Sửa `FormGuardScope` (`canPop: !isDirty && !saving` + `canPop()` fallback), nối `saving` cho 4 trang form và bọc `FormGuardScope` cho `hr_employee_form_sheet.dart` & `chef_menu_editor_sheet.dart`. |
| **APP-04** | P1 | `VERIFIED` (`8f6dc41`) | Dừng `Timer.periodic` khi vào nền (`onPause`/`onHide`) ở `TeacherPickupOtpVerifyStep` và `LucianRollingBanner`; `ChatThreadBloc` dừng polling khi 403/404 hoặc background. |
| **APP-05** | P1 | `VERIFIED` (`8f6dc41`) | `PersonalProfileEditPage` xử lý an toàn khi `!context.canPop()` (cold deep link) và luôn bắn `AuthUserProfileSynced` kể cả mở trực tiếp không qua `extra`. |
| **UX-01..03** | P1 | `VERIFIED` (`8f6dc41`, `9e2119f`) | Giữ nháp menu khi lưu lỗi, không cắt món phụ & Thứ Bảy; sửa lỗi nuốt search error ở `ChefMenusBloc` & `GuardGatePickupBloc`; xóa ô tìm kiếm pickup khi đổi lớp; đưa filter chip lên trên `AsyncContent` ở `StaffTasksPage`. |
| **UX-04** | P1 | `VERIFIED` (`ebb53b0` → `9e2119f`) | Toàn bộ `5.072` khóa VI/EN (`4.269` UI + `803` `PureL10n`), `localization_purity_test.dart` PASS (0 chuỗi tiếng Việt hardcode người dùng, 0 từ Việt rò rỉ trong EN). |
| **UX-05** | P1 | `VERIFIED` (`8f6dc41`, `9e2119f`) | `RoleNavRegistry` + `UnreadBadgesBloc` (có sync gen guard) + `LucianNotchedNavBar` + `guard_shell.dart` verified ở 320dp/200% & tablet rail. |
| **UX-06, UX-10** | P1 | `VERIFIED` (`8f6dc41`, `9e2119f`) | Bề mặt `partialFailure`, `operationsFailure`, `rosterFailure`, `emergencyFailure`, `unknownOutcome`/`writeRecoveryFailure` rõ ràng; loại bỏ trạng thái xanh/trống giả trên toàn bộ 27 feature. |
| **UX-07** | P1 | `VERIFIED` (code/widget) / `BLOCKED_EXTERNAL` (TalkBack/VoiceOver máy thật) | Bổ sung `unreadCount` vào `Semantics.label` của `LucianBellButton`, nâng `InkWell` của `HnSegmentedTabs` lên đúng `48dp` (`AppSizes.minTouch`); `responsive_and_a11y_test.dart` PASS. |
| **UX-08, UX-09** | P2 | `VERIFIED` | 30/30 widget hoạt ảnh tôn trọng `MediaQuery.disableAnimationsOf(context)`; `14/14` Golden Light/Dark PASS `0.00%` diff. |
| **PERF-01** | P1 | `VERIFIED` (Android `V2419A`) / `BLOCKED_EXTERNAL` (iOS thật) | Cold start release trên `V2419A` thực đo `Displayed / Fully drawn: +191ms` (mục tiêu `<= 3s`); đã gỡ 450ms hold giả. |
| **PERF-02..05** | P1/P2 | `VERIFIED` (code/bundle) / `BLOCKED_EXTERNAL` (DevTools frame p95 trên máy thật) | Loại bỏ 10 điểm untyped `Future.wait` cast; APK release `87.5 MB` (fat APK 3 ABI, R8 + shrinkResources), 16 KB ELF 8/8 PASS, Asset Pipeline `25/25` SVG + 83 PNG kit hợp lệ. |
| **STORE-LOCAL-01** | P0 | `VERIFIED` | `SecureTokenStorage` tuần tự fail-closed, 0 PII xuống đĩa, Android `allowBackup="false"` + `cleartextTrafficPermitted="false"`, `SettingsBloc` bọc `try/catch` an toàn khi lỗi lưu prefs. |
| **OBSERVE-01..02** | P1/P2 | `VERIFIED` (mobile) / `BLOCKED_EXTERNAL` (`X-Request-Id` backend) | `RedactedLogger` + `RedactedLogInterceptor` (mở rộng redact UUID & ObjectId không phân biệt hoa/thường), `0` `print()`/`debugPrint()`/`RAW_DEV_LOG`. |
| **QA-01..07** | P0/P1 | `VERIFIED` (`2a78df2`, `8f6dc41`, `9e2119f`) / `BLOCKED_EXTERNAL` (E2E máy thật 7 role + iOS) | Full gates + `979` non-golden + `14` golden (`0.00%`) + `51` `TZ=Asia/Ho_Chi_Minh` PASS; LCOV thực đo `66.53%`; 5 tài liệu bằng chứng khớp SHA mới. |
