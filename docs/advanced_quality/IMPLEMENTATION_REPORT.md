# Hoa Nắng Mobile — Báo Cáo Triển Khai & Tái Cấu Trúc (`IMPLEMENTATION_REPORT.md`)

- **Nhánh thực thi:** `feat/green-sunshine-rebuild-v3` (giữ nguyên toàn bộ lịch sử commit cục bộ, không tự push thẳng `main` theo mục 1 & 10 tài liệu V2).
- **Nguyên tắc tuân thủ:** Không tạo lại project, không thay kiến trúc Clean Architecture / Full BLoC / GetIt / GoRouter / Dio / `Result<T>` / Design System Green & Sunshine; không sửa backend/web; ưu tiên sửa nguyên nhân gốc và tái sử dụng thành phần hiện có.

---

## 1. Phân tách Diff theo các Batch nguyên tử

| Batch | Commit SHA | Số file chạm | Mục tiêu duy nhất |
|---|---|---:|---|
| **Baseline V2** | `ebb53b0` (`2be3ec4` trên `hoa-nang-mobile`) | — | Mốc đầu vào đã gồm hoàn thiện Production Hardening, 22 icon Banana và 5.072 khóa đa ngôn ngữ VI/EN. |
| **Batch 1 — `CODE-01`** | `2a78df2` | 19 | Chuyển giới hạn cứng `350` dòng/file & `40` dòng/hàm logic sang tín hiệu **advisory**; migrate `quality_baseline.json` (v1 → v2); bỏ chạy lặp `check_architecture.dart` trong CI; cập nhật `AGENTS.md`, rules, skills, docs, `.githooks/pre-commit` và bổ sung 6 ca test fixture trong `quality_gates_test.dart`. |
| **Batch 3A — Core & Classic (`F-01..F-22`)** | `8f6dc41` | 118 *(2 file xóa, 2 file test mới)* | Sửa toàn bộ lỗi gốc P0/P1/P2 ở `core/`, `app/`, `F-01..F-22` (concurrency/race Home & Attendance/Care/Chat/StaffTasks, `SchoolTime` & ISO UTC, `requireMoney`/fail-closed mappers, `route_guard` `hrInternalAnyOf`, `awaitBlocIdle`, `FormGuardScope`, timer nền, A11y) và dọn pass-through `CODE-02`. |
| **Batch 3B — 5 Phân hệ Ops (`F-23..F-27` + `guard_shell`)** | `9e2119f` | 132 *(1 file xóa, 1 base mới, 2 file test mới)* | Sửa toàn bộ lỗi gốc P0/P1 an toàn trẻ em, tài chính, dinh dưỡng, phân quyền HR và cổng bảo vệ (`principal_ops`, `accounting_ops`, `kitchen_ops`, `hr_ops`, `guard_ops`, `guard_shell.dart`) kèm dọn pass-through `HrDrilldownRemote` và chuẩn hóa mixin `HrOpsRepositoryImpl` / `PrincipalOpsRepositoryImpl`. |
| **Batch 4 — Hồ sơ bằng chứng** | *(commit tiếp theo)* | 6 | Bổ sung 5 báo cáo chuẩn hóa trong `mobile/docs/advanced_quality/` và dẫn chiếu ngắn gọn trong `mobile/README.md`. |

---

## 2. Call Graph Before / After cho các điểm Refactor (`CODE-02`)

### 2.1 `parent_home` & `teacher_home` (Gỡ 12 UseCase pass-through 1-1 + 12 đăng ký DI thừa)
- **Before:**
  ```text
  ParentHomePage -> ParentHomeBloc
    -> [GetParentUnreadCount | GetParentTodayAttendance | GetParentTodayCare
        | GetParentTodayMenu | GetParentTuitionDue | GetParentRecentAnnouncements] (6 wrapper 1 dòng)
    -> ParentHomeRepository -> ParentHomeRepositoryImpl -> ApiClient

  TeacherHomePage -> TeacherHomeBloc
    -> [GetTeacherUnreadCount | GetTeacherClassOverview | GetTeacherPickupOverview
        | GetTeacherPendingLeaves | GetTeacherDietaryAlerts | GetTeacherOperationalAlerts] (6 wrapper 1 dòng)
    -> TeacherHomeRepository -> TeacherHomeRepositoryImpl -> ApiClient
  ```
- **After (`8f6dc41`):**
  ```text
  ParentHomePage  -> ParentHomeBloc  -> ParentHomeRepository  -> ParentHomeRepositoryImpl  -> ApiClient
  TeacherHomePage -> TeacherHomeBloc -> TeacherHomeRepository -> TeacherHomeRepositoryImpl -> ApiClient
  ```
- **Kiểm chứng:** `parent_home_usecases.dart` và `teacher_home_usecases.dart` đã bị xóa; constructor của hai BLoC rút từ 7 tham số xuống 2 tham số (`repository` + optional `clock`/`isModuleEnabled`); toàn bộ test `parent_home` & `teacher_home` + 14 golden PASS `0.00%`.

### 2.2 `auth` & `chat` DI (Gỡ 2 UseCase pass-through + bỏ khối `sl.unregister` chồng chéo)
- **Before:**
  ```text
  AuthBloc -> RestoreSessionUseCase / LogoutUseCase -> AuthRepository (song song với việc AuthBloc đã inject AuthRepository)
  injector.dart -> registerChatModule(sl) [thiếu chatRepository] -> sl.unregister x2 -> registerFactory x2 [thêm chatRepository]
  ```
- **After (`8f6dc41`):**
  ```text
  AuthBloc -> AuthRepository (giữ LoginUseCase & ChangePasswordUseCase vì có validation thật)
  injector.dart -> registerChatModule(sl) [truyền thẳng sl<ChatRepository>(), 0 unregister]
  ```

### 2.3 `hr_ops` (`HrDrilldown` & `HrOpsRepositoryImpl`) và `principal_ops` (`PrincipalOpsRepositoryImpl`)
- **Before:**
  ```text
  HrTimetableBloc / HrTodayOpsBloc -> HrDrilldownRepository -> HrDrilldownRepositoryImpl -> HrDrilldownRemote -> ApiClient
  Hr*Bloc -> HrOpsRepository -> HrOpsRepositoryImpl (26 hàm forward 1-1) -> 4 Remote classes -> ApiClient
  ```
- **After (`9e2119f`):**
  ```text
  HrTimetableBloc / HrTodayOpsBloc -> HrDrilldownRepository -> HrDrilldownRepositoryImpl(ApiClient) -> ApiClient
  Hr*Bloc -> HrOpsRepository -> HrOpsRepositoryImpl (extends HrOpsBaseRepository with 4 cohesive mixins) -> ApiClient
  ```
- **Lợi ích đo được:** Xóa hoàn toàn `hr_drilldown_remote.dart`, xóa tầng forward trùng lặp ở `HrOpsRepositoryImpl` & `PrincipalOpsRepositoryImpl`, và giảm đồng thời **9 mục nợ `god-class-methods`** trong `quality_baseline.json` (từ `29` mục xuống còn `20` mục giữ trần, `0` mục tăng).

---

## 3. Di trú Baseline Chất lượng (`tools/quality_baseline.json` v1 → v2)

| Thay đổi | Chi tiết |
|---|---|
| **Chuyển sang Advisory (không chặn build)** | `file-length > 250 / > 350` dòng (`10` file >350 dòng có trách nhiệm gắn kết như `chef_menu_editor_sheet.dart` 466L, `teacher_home_bloc.dart` 400L, `accountant_tuition_bloc.dart` 383L) và `logic-function-length > 40` (`25` khóa `logic-function-length::*` cũ đã gỡ khỏi `entries`). |
| **Giữ nguyên Ratchet chặn cứng** | `logic-nesting-depth <= 4`, `positional-params <= 3`, `bloc-handler-count <= 12`, `god-class-methods <= 18`, `deep-relative-import <= 4` (**29** trần cấu trúc cũ giữ nguyên tuyệt đối, không `--seed` che lỗi). |
| **Tiến bộ thực đo sau Batch 3** | `Quality metrics scanned 929 files: 20 baseline-held, 9 improved, 0 NEW, 0 GREW.` |

---

## 4. Các đánh đổi & Bất biến đã bảo toàn

1. **Không ép tách file cơ học:** 10 file có thêm logic guard/recovery/typed `.wait` vượt 350 dòng (354–466 dòng) được giữ nguyên liền mạch theo đúng chính sách `CODE-01` để đọc từ trên xuống dưới không phải nhảy file vụn.
2. **Bảo toàn 100% hợp đồng API & tương thích ngược:** Mọi tham số mới (`Cancellation? cancellation`, `String? requestId`, `bool guardModuleEnabled`, `HrEmployee? existingTarget`) đều là named parameter tùy chọn có giá trị mặc định an toàn.
3. **Không thay đổi hình ảnh hiển thị ở locale `vi`:** Toàn bộ 14 ảnh golden (`parent_home`, `teacher_home`, `menu_teacher`, `login`, `splash`, `onboarding`, `notched_bar`, `components`) giữ `0.00%` pixel diff.
4. **Không sửa backend/web:** Mọi lỗ hổng phụ thuộc server (idempotency/optimistic version trên các endpoint phi tài chính, `GET /finance/invoices/:id`, `remainingAmount` trên `/finance/invoices`, OTP `ttlSeconds`, `/health` probe, `X-Request-Id`) đều được tách riêng sang [BACKEND_DEPENDENCIES.md](BACKEND_DEPENDENCIES.md) với cơ chế fail-closed an toàn phía mobile.
