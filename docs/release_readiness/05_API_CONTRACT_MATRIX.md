# 05 — MA TRẬN HỢP ĐỒNG API ĐẦY ĐỦ (`248` ENDPOINTS ĐÃ ĐỐI SOÁT)

**Ngày cập nhật:** `2026-12-08` (`v0.2.5+7`)  
**Cơ sở kiểm toán:** Đối soát trực tiếp toàn bộ điểm gọi của Kindexa (`lib/features/**/data/**` & `lib/core/network/api_endpoints.dart`) với SaaS backend router thực tế (`backend/src/saas/assembleSaasApp.js` và `backend/src/saas/routes/school*.js`).  
**Tổng hợp:**
- **Baseline R3 Audit:** `234` cặp `(HTTP method, path)` duy nhất → **`234/234` khớp tuyến SaaS `/api/v1/*`**.
- **Bổ sung Wave 1 → `v0.2.5+7` (`G2 / NET-01`):** `+13` endpoint SaaS thật đã có trên backend (`GET /chat/unread`, `PATCH /chat/conversations/:id/archive`, `POST /students`, `PUT /students/:id`, `POST /students/:id/growth-records`, `DELETE /students/:id/growth-records/:recordId`, `POST /students/:id/vaccinations`, `DELETE /students/:id/vaccinations/:vaxId`, `GET /timekeeping/adjustments`, `POST /timekeeping/adjustments`, `PATCH /timekeeping/adjustments/:id`, `POST /timekeeping/adjustments/:id/submit`, `POST /timekeeping/adjustments/:id/cancel`) + `1` endpoint chờ backend và đã khóa cờ `ParentCancelLeaveFeature.enabled=false` (`PATCH /attendance/leave-requests/:id/cancel` — `GAP-BE-01`) → **Tổng cộng `248/248` cặp `(HTTP method, path)` trong repository đã được đối soát 100%** (`247` tuyến SaaS hoạt động + `1` tuyến khóa feature-flag an toàn). *(Ngoài ra `app_update` có 1 điểm gọi ngoài `GET https://api.github.com/repos/danhhoa20005/kindexa/releases/latest` đã bị khóa cứng `ENABLE_GITHUB_SELF_UPDATE=false` trên Store build theo `HN-REL-09`, chỉ bật khi truyền cờ nội bộ và đặt `followRedirects: false`).*
- **Sửa lỗi phía Mobile (`HN-027`, `HN-012` & `G2 / BIZ-01..05`):** Đã sửa & kiểm thử **`5/5` vấn đề phía Mobile** (`HN-027-M1`, `M2`, `M3`, `M7`, `M8`), bổ sung `identityVerified: true` cho `PickupMapper.confirmBody`, chuẩn hóa fail-closed strict list/allergy/money trên toàn bộ mapper trọng yếu, và chuẩn hóa `IdempotencyKeySlot` xoay khóa tự động khi sửa payload sau lỗi trên tất cả 5 nhóm sheet giao dịch tiền tệ/chuyển lớp (`tuition_payment_sheets.dart`, `accounting_disburse_sheets.dart`, `operating_expense_sheets.dart`, `tuition_refund_sheets.dart`, `hr_student_transfer_sheets.dart`) cũng như Principal `transferStudent`.
- **Tồn đọng phía Backend (được ghi rõ, không sửa backend ngoài phạm vi):** `HN-027-M4`, `HN-027-M5`, `HN-027-M6`, `HN-009` (Chat UGC moderation/report/block), `HN-028` (Refresh token, Backend Device Binding `PUT /push/devices/current` & `DELETE /push/devices/:bindingId`, Server FCM Event Outbox, WebSocket/SSE, Upload ảnh — Mobile đã hoàn tất toàn bộ tầng client FCM FID & seam tại `M1` mà **không** thêm route giả vào `ApiEndpoints`; chi tiết bàn giao tại [`docs/handoff/CHAT_PUSH_BACKEND_CONTRACT.md`](../handoff/CHAT_PUSH_BACKEND_CONTRACT.md)).

**Chú giải trạng thái:**
- `OK`: Khớp hoàn toàn hợp đồng mobile ↔ backend.
- `FIXED IN MOBILE`: Sai lệch phát hiện lúc kiểm toán R3 đã được khắc phục và xác minh bằng test trong Wave 1.
- `DRIFT (Backend)`: Sai lệch nằm ở logic controller backend; mobile đã phòng thủ tối đa phía giao diện.
- `RISK (Backend)`: Lệch cấu hình module gate chéo giữa backend và shell vai trò khi tắt chọn lọc module.

---

## Tóm tắt Kết quả Xử lý `HN-027-M1` – `HN-027-M8`

| Mã | Mức độ | Mô tả sai lệch kiểm toán R3 | Trạng thái sau Wave 1 | Bằng chứng & Tệp liên quan |
|---|---|---|---|---|
| **HN-027-M1** | High (Bug) | `/auth/login` & `/auth/me` trả `user.employeeInfo.employeeId`, còn mobile trước đây chỉ đọc `employeeCode`. | **`FIXED IN MOBILE`** | `lib/features/auth/data/mappers/auth_mapper.dart:18-21` ưu tiên `employeeId`, fallback `employeeCode`. Test: `auth_mapper_contract_test.dart`. |
| **HN-027-M2** | High (Bug) | `GET/PUT /auth/me/profile` populate `linkedChildren[].classroomId.{name,fullName}` (không có `className`/`currentClassName`). | **`FIXED IN MOBILE`** | `lib/features/personal_profile/data/mappers/personal_profile_mapper.dart:28-34` đọc lần lượt `currentClassName`, `className`, `classroomId.fullName`, `classroomId.name`. Test: `personal_profile_mapper_contract_test.dart`. |
| **HN-027-M3** | High (Bug) | `schoolAuthMiddleware.js:42` kiểm tra `startsWith('/internal/')`, nên `GET /hr/internal` chỉ nhận module `hr` (trả `403` nếu chỉ bật `notifications` mà tắt `hr`). | **`FIXED IN MOBILE`** *(lưu ý backend vẫn giữ luật `startsWith('/internal/')`)* | `RoleNavRegistry.hrPayrollModules = [TenantModules.hr]` (`role_nav_registry.dart:82`) và `route_guard.dart:32` khóa chặt tab & route `/hr/payroll` theo `hr`. Test: `role_nav_registry_and_badges_test.dart`. |
| **HN-027-M4** | Medium (Drift) | `POST /pickups/direct-handover`: `guard_gate_ops_mixin.dart:66-75` gửi `identityVerified, photoCompared, vehicleCompared, otpId`; backend `pickupController.js:330-341,494` bỏ qua cả 4 trường và gán cứng `authorizationMethod: 'registered'`. | **`DRIFT (Backend)`** | Cần đội Backend cập nhật `pickupController.directHandover` để ghi nhận kiểm chứng danh tính & OTP (hoặc phản hồi lỗi rõ ràng). |
| **HN-027-M5** | Low (Drift) | `POST /hr/leave-requests`: Route cho cả 7 vai trò, nhưng controller `hrController.js:1250` chặn `principal`. | **`DRIFT (Backend)`** *(Mobile đã phòng thủ)* | Mobile ẩn hoàn toàn route & nút tạo đơn nghỉ cho `principal` qua `canSubmitStaffLeave` (`staff_payroll_routes.dart:413`). |
| **HN-027-M6** | Medium (Risk) | Lệch ghép module chéo khi tenant tắt chọn lọc `reports` hoặc `timekeeping`: Teacher Home gọi `/reports/dashboard`, `/reports/class/:id`; Accountant gọi `/reports`, `/reports/:id`; Guard gọi `/timekeeping/live-events`. | **`RISK (Backend)`** | Cần Backend cân nhắc `anyOf` hoặc Mobile xử lý partial error mềm khi phân hệ phụ bị tắt. |
| **HN-027-M7** | Low (Security) | `_blockedTenantStatuses` trước Wave 1 thiếu trạng thái `'terminated'`. | **`FIXED IN MOBILE`** | `lib/features/auth/data/mappers/auth_mapper.dart:11` bổ sung `'terminated'`. Test: `auth_mapper_contract_test.dart`. |
| **HN-027-M8** | Low (Defense) | `photoURL` người đón trả nạp thẳng `Image.network` chưa ép chặt lược đồ `https://`. | **`FIXED IN MOBILE`** | `guard_picker_photo_card.dart:16` và `handover_verification_widgets.dart:88` chỉ chấp nhận `uri.scheme == 'https'` và `host.isNotEmpty`. |

---

## A. Auth & Personal Profile (`/auth` — `6` endpoints)
*Module Gate: không (core).*

| Method | Path | Mobile Caller (`file:line`) | Backend Route & Handler (`file:line`) | Role Guard | Query / Body / Response / Pagination Notes | Status |
|---|---|---|---|---|---|---|
| `POST` | `/auth/login` | `auth_remote_data_source.dart:14` | `schoolAuthRoutes.js:9` → `schoolAuthController.login` | public | Body: `{schoolCode, username, password}`. Resp: top-level `{token, tenant, user}`. Đã sửa đọc `employeeId` fallback `employeeCode` (`auth_mapper.dart:18-21`) & chặn `'terminated'` (`auth_mapper.dart:11`). | **`FIXED IN MOBILE` (`M1`, `M7`)** |
| `GET` | `/auth/me` | `auth_remote_data_source.dart:21` | `schoolAuthRoutes.js:10` → `schoolAuthController.getMe` | any-auth | Resp: `{data: user, tenant}`. Đã sửa `M1` & `M7` tại `auth_mapper.dart`. | **`FIXED IN MOBILE` (`M1`, `M7`)** |
| `GET` | `/auth/me/profile` | `personal_profile_repository_impl.dart:22` | `schoolAuthRoutes.js:11` → `personalProfileController.getMyProfile` | any-auth | Resp: `{data: {user, personal, employee, permissions, assignedClassrooms, linkedChildren}}`. Đã sửa đọc `classroomId.{fullName,name}` tại `personal_profile_mapper.dart:28-34`. | **`FIXED IN MOBILE` (`M2`)** |
| `PUT` | `/auth/me/profile` | `personal_profile_repository_impl.dart:30` | `schoolAuthRoutes.js:12` → `personalProfileController.updateMyProfile` | any-auth | Body: whitelisted personal/family/bank fields. Đã sửa đọc `linkedChildren` (`M2`). | **`FIXED IN MOBILE` (`M2`)** |
| `POST` | `/auth/me/password` | `auth_remote_data_source.dart:25` | `schoolAuthRoutes.js:13` → `authController.changeMyPassword` | any-auth | Body: `{currentPassword, newPassword}`. Tăng `User.authVersion` (thu hồi token cũ). | `OK` |
| `POST` | `/auth/logout` | `auth_remote_data_source.dart:35` | `schoolAuthRoutes.js:14` → `schoolAuthController.logout` | any-auth | Body: `{allDevices?}`. Thu hồi `jti` (`RevokedSession`) hoặc tăng `User.authVersion`. | `OK` |

---

## B. Students & Classrooms (`/students`, `/classrooms` — `17` endpoints)
*Module Gate: `students` (`/students*`), `classrooms` (`/classrooms*`).*

| Method | Path | Mobile Caller (`file:line`) | Backend Route & Handler (`file:line`) | Role Guard | Query / Body / Response / Pagination Notes | Status |
|---|---|---|---|---|---|---|
| `GET` | `/students` | `student_repository_impl.dart:25,46`, `hr_staffing_remote.dart:109`, `principal_modules_remote_source.dart:65` | `schoolStudentRoutes.js:93` → `studentController.getAllStudents` | any-auth (scoped) | Query: `classroomId, status, schoolYear, search, page, limit` (max 100). Resp: `{data[], pagination:{page,limit,total,totalPages}}`. | `OK` |
| `POST` | `/students` | `student_repository_impl.dart:100` | `schoolStudentRoutes.js:96` → `studentController.createStudent` | `admin, principal, teacher, hr` | Body: `CreateStudentInput.toJson()`. Resp: `{data: serializedStudent}`. | `OK` |
| `GET` | `/students/:id` | `student_repository_impl.dart:73` | `schoolStudentRoutes.js:108` → `studentController.getStudentById` | any-auth (scoped) | Resp: `{data: serializedStudent}` (ẩn `identityCard` người đón với phụ huynh; kiểm tra `detail.summary.id == targetId`). | `OK` |
| `PUT` | `/students/:id` | `student_repository_impl.dart:108` | `schoolStudentRoutes.js:109` → `studentController.updateStudent` | `admin, principal, teacher, hr` | Body: `UpdateStudentTeacherInput.toJson()` (chỉ trường được phép theo vai trò). | `OK` |
| `POST` | `/students/:id/growth-records` | `student_repository_impl.dart:116` | `schoolStudentRoutes.js:114` → `studentController.upsertGrowthRecord` | `admin, principal, teacher` | Body: `{recordedAt, height, weight, note?}`. Resp: `{data: serializedStudent}`. | `OK` |
| `DELETE` | `/students/:id/growth-records/:recordId` | `student_repository_impl.dart:124` | `schoolStudentRoutes.js:115` → `studentController.deleteGrowthRecord` | `admin, principal, teacher` | Xóa bản ghi chiều cao/cân nặng theo `recordId`. Resp: `{data: serializedStudent}`. | `OK` |
| `POST` | `/students/:id/vaccinations` | `student_repository_impl.dart:132` | `schoolStudentRoutes.js:116` → `studentController.addVaccination` | `admin, principal, teacher` | Body: `{vaccineName, doseNumber?, vaccinatedAt, facility?, note?}`. Resp: `{data: serializedStudent}`. | `OK` |
| `DELETE` | `/students/:id/vaccinations/:vaxId` | `student_repository_impl.dart:140` | `schoolStudentRoutes.js:117` → `studentController.deleteVaccination` | `admin, principal, teacher` | Xóa mũi tiêm chủng theo `vaxId`. Resp: `{data: serializedStudent}`. | `OK` |
| `PATCH` | `/students/:id/status` | `principal_modules_remote_source.dart:74` | `schoolStudentRoutes.js:110` → `studentController.changeStudentStatus` | `admin, principal` | Body: `{status, reason, effectiveDate?}`. | `OK` |
| `POST` | `/students/:id/transfer` | `hr_staffing_remote.dart:130`, `principal_modules_remote_source.dart:86` | `schoolStudentRoutes.js:98` → `studentController.transferStudentClassroom` | `admin, hr, principal` (inline) | **Bắt buộc `Idempotency-Key` (16–128 ký tự)** — Wave 1 đã ghim khóa theo phiên modal ở cả HR (`hr_student_transfer_tab.dart:177`) & Principal (`ops_student_sheets.dart:151`). Body: `{toClassroomId, reason, effectiveDate?}`. | `OK` *(Pinned `HN-012`)* |
| `GET` | `/students/:id/daily-reports` | `daily_care_repository_impl.dart:43` | `schoolStudentRoutes.js:94` → `studentController.getDailyReports` | `admin, principal, teacher, parent` | Resp: `{data[]}` (60 báo cáo gần nhất). | `OK` |
| `PUT` | `/students/:id/daily-reports` | `daily_care_repository_impl.dart:56` | `schoolStudentRoutes.js:112` → `studentController.saveDailyReport` | `admin, principal, teacher` | Body: `{reportDate, activities, meals, sleep, health}`. | `OK` |
| `GET` | `/students/:id/transfer-history` | `hr_staffing_remote.dart:116` | `schoolStudentRoutes.js:95` → `studentController.getStudentTransferHistory` | `admin, hr, principal, teacher, parent` | Resp: `{data[]}` (sanitized cho phụ huynh). | `OK` |
| `GET` | `/classrooms` | `classroom_repository_impl.dart:18`, `hr_staffing_remote.dart:22`, `principal_modules_remote_source.dart:20` | `schoolClassroomRoutes.js:41` → `classroomController.getAllClassrooms` | `admin, principal, teacher, hr` | Query: `schoolYear?, status?, search?`. Resp: `{data[]}`. | `OK` |
| `POST` | `/classrooms` | `principal_modules_remote_source.dart:33` | `schoolClassroomRoutes.js:69` → `classroomController.createClassroom` | `admin, principal` | Body: `{name, fullName, ageGroup, schoolYear, campus, maxSize, roomNumber?}`. | `OK` |
| `GET` | `/classrooms/teacher-candidates` | `hr_staffing_remote.dart:27`, `principal_modules_remote_source.dart:47` | `schoolClassroomRoutes.js:42` → `classroomController.getTeacherCandidates` | `admin, principal, hr` (inline) | Resp: `{data[]}`. | `OK` |
| `PUT` | `/classrooms/:id/homeroom-teacher` | `hr_staffing_remote.dart:32`, `principal_modules_remote_source.dart:54` | `schoolClassroomRoutes.js:52` → `classroomController.assignHomeroomTeacher` | `admin, principal, hr` (inline) | Body: `{teacherId}`. | `OK` |

---

## C. Attendance, Leave & Class Communication (`/attendance`, `/class-communication` — `13` endpoints)
*Module Gate: `attendance`; `daily_care` (`/care-reports`); `anyOf(daily_care, chat, notifications)` (`/announcements`).*

| Method | Path | Mobile Caller (`file:line`) | Backend Route & Handler (`file:line`) | Role Guard | Query / Body / Response Notes | Status |
|---|---|---|---|---|---|---|
| `GET` | `/attendance/student/:studentId` | `attendance_repository_impl.dart:28`, `parent_home_repository_impl.dart:32` | `schoolAttendanceRoutes.js:97` → `getAttendanceByStudent` | `parent, teacher, admin, principal` | Query: `month?, year?, startDate?, endDate?`. Resp: `{data[]}`. | `OK` |
| `GET` | `/attendance/class/:classroomId` | `attendance_repository_impl.dart:44`, `leave_request_repository_impl.dart:56` | `schoolAttendanceRoutes.js:100` → `getAttendanceByClass` | `teacher, admin, principal` | Query: `date` (`YYYY-MM-DD`). Resp: `{data[]}`. | `OK` |
| `POST` | `/attendance/bulk` | `attendance_repository_impl.dart:60` | `schoolAttendanceRoutes.js:79` → `createBulkAttendance` | `teacher, admin` | Body: `{classroomId, attendDate, records:[{studentId, status, note?}]}`. | `OK` |
| `PUT` | `/attendance/:id` | `attendance_repository_impl.dart:72` | `schoolAttendanceRoutes.js:103` → `updateAttendance` | `admin, teacher` | Body: `{status, note?}`. | `OK` |
| `GET` | `/attendance/leave-requests` | `leave_request_repository_impl.dart:20`, `teacher_home_repository_impl.dart:56`, `principal_modules_remote_source.dart:94` | `schoolAttendanceRoutes.js:88` → `getLeaveRequests` | `parent, teacher, admin, principal` | Query: `studentId?, classroomId?, status?`. Resp: `{data[]}`. | `OK` |
| `POST` | `/attendance/leave-requests` | `leave_request_repository_impl.dart:28` | `schoolAttendanceRoutes.js:85` → `createLeaveRequest` | `parent` | Body: `{studentId, fromDate, toDate, reason}`. | `OK` |
| `PATCH` | `/attendance/leave-requests/:id/cancel` | `leave_request_repository_impl.dart:40` | *(Chưa mở trên `schoolAttendanceRoutes.js` — `GAP-BE-01`)* | `parent` | **Khóa an toàn phía UI (`ParentCancelLeaveFeature.enabled = false` mặc định qua `--dart-define=ENABLE_PARENT_CANCEL_LEAVE`):** UI ẩn nút hủy đơn khi cờ tắt để không bao giờ phát sinh `404` trên sản phẩm thật. | **`FEATURE-GATED` (`GAP-BE-01`)** |
| `PATCH` | `/attendance/leave-requests/:id/review` | `principal_modules_remote_source.dart:101` | `schoolAttendanceRoutes.js:91` → `reviewLeaveRequest` | `admin, principal` | Body: `{status: approved\|rejected, reviewNote?}`. | `OK` |
| `GET` | `/attendance/reports/absence` | `principal_modules_remote_source.dart:205` | `schoolAttendanceRoutes.js:94` → `getAbsenceReport` | `teacher, admin, principal` | Query: `startDate?, endDate?, classroomId?`. | `OK` |
| `GET` | `/class-communication/care-reports` | `daily_care_repository_impl.dart:24`, `parent_home_repository_impl.dart:51` | `schoolClassroomCommunicationRoutes.js:28` → `listClassCareReports` | `admin, principal, teacher, parent` | Query: `classroomId?, studentId?, date?`. | `OK` |
| `PUT` | `/class-communication/care-reports` | `daily_care_repository_impl.dart:35` | `schoolClassroomCommunicationRoutes.js:29` → `saveClassCareReport` | `admin, principal, teacher` | Body: `{classroomId, date, meals, sleep, health, activities, studentNotes[]}`. | `OK` |
| `GET` | `/class-communication/announcements` | `announcements_repository_impl.dart:21`, `parent_home_repository_impl.dart:87` | `schoolClassroomCommunicationRoutes.js:26` → `listAnnouncements` | `admin, principal, teacher, parent` | Query: `classroomId?, limit?`. | `OK` |
| `POST` | `/class-communication/announcements` | `announcements_repository_impl.dart:37` | `schoolClassroomCommunicationRoutes.js:27` → `createAnnouncement` | `admin, principal, teacher` | Body: `{classroomId, title, content, priority?}`. | `OK` |

---

## D. Pickups (`/pickups` — `11` endpoints)
*Module Gate: `pickups`.*

| Method | Path | Mobile Caller (`file:line`) | Backend Route & Handler (`file:line`) | Role Guard | Query / Body / Response Notes | Status |
|---|---|---|---|---|---|---|
| `GET` | `/pickups` | `pickup_repository_impl.dart:28`, `guard_gate_ops_mixin.dart:41` | `schoolPickupRoutes.js:44` → `listPickupRecords` | `parent, teacher, admin, principal, guard` | Query: `date?, studentId?, classroomId?, status?`. Mobile đã ép `https://`-only trước khi nạp `photoURL` (`guard_picker_photo_card.dart:16`, `handover_verification_widgets.dart:88`). | **`FIXED IN MOBILE` (`M8`)** |
| `POST` | `/pickups` | `pickup_repository_impl.dart:39` | `schoolPickupRoutes.js:45` → `createPickupRecord` | `parent, admin` | Body: `{studentId, pickupDate, expectedTime, pickerName, pickerRelationship, pickerPhone, note?}`. | `OK` |
| `GET` | `/pickups/classrooms` | `guard_gate_ops_mixin.dart:18` | `schoolPickupRoutes.js:35` → `listPickupClassrooms` | `teacher, admin, principal, guard` | Resp: `{data[]}`. | `OK` |
| `GET` | `/pickups/students-search` | `pickup_repository_impl.dart:104` | `schoolPickupRoutes.js:36` → `searchStudents` | `teacher, admin, principal, guard` | Query: `q`. | `OK` |
| `POST` | `/pickups/pickup-otp` | `pickup_repository_impl.dart:115`, `guard_gate_ops_mixin.dart:137` | `schoolPickupRoutes.js:37` → `requestPickupOtp` | `teacher, admin, principal, guard` | Body: `{studentId, pickerName, relationship, phone, identityCard?, photoURL?}`. | `OK` |
| `POST` | `/pickups/pickup-otp/:id/verify` | `pickup_repository_impl.dart:123`, `guard_gate_ops_mixin.dart:153` | `schoolPickupRoutes.js:38` → `verifyPickupOtp` | `teacher, admin, principal, guard` | Body: `{otpCode}`. | `OK` |
| `GET` | `/pickups/class-roster/:classroomId` | `pickup_repository_impl.dart:60`, `guard_gate_ops_mixin.dart:28`, `teacher_home_repository_impl.dart:44` | `schoolPickupRoutes.js:39` → `getClassroomPickupRoster` | `teacher, admin, principal, guard` | Query: `date?`. `authorizedPickers[].photoURL` đã ép `https://`-only (`M8`). | **`FIXED IN MOBILE` (`M8`)** |
| `POST` | `/pickups/direct-handover` | `pickup_repository_impl.dart:82`, `guard_gate_ops_mixin.dart:78` | `schoolPickupRoutes.js:40` → `directHandover` | `teacher, admin, principal, guard` | **DRIFT-M4 (Backend):** `guard_gate_ops_mixin.dart:66-75` gửi `identityVerified, photoCompared, vehicleCompared, otpId`; backend `pickupController.js:330-341,494` bỏ qua cả 4 trường và gán cứng `authorizationMethod:'registered'`. | **`DRIFT (Backend M4)`** |
| `PATCH` | `/pickups/:id/confirm` | `pickup_repository_impl.dart:72`, `guard_gate_ops_mixin.dart:50` | `schoolPickupRoutes.js:46` → `confirmPickupRecord` | `teacher, admin, guard, principal` | Body: `{identityVerified, photoCompared, vehicleCompared, otpId?, note?}`. Backend kiểm tra cờ xác minh (`pickupController.js:764-766`). | `OK` |
| `PATCH` | `/pickups/:id/cancel` | `pickup_repository_impl.dart:47` | `schoolPickupRoutes.js:47` → `cancelPickupRecord` | `parent, admin` | Body: `{reason?}`. | `OK` |
| `POST` | `/pickups/:id/undo-handover` | `pickup_repository_impl.dart:90`, `guard_gate_ops_mixin.dart:84` | `schoolPickupRoutes.js:41` → `undoHandover` | `teacher, admin, principal, guard` | Body: `{reason}`. | `OK` |

---

## E. Nutrition / Kitchen & Procurement (`/nutrition`, `/procurement` — `49` endpoints)
*Module Gate: `nutrition` (`/nutrition*`), `procurement` (`/procurement*`).*

| Method | Path | Mobile Caller (`file:line`) | Backend Route & Handler (`file:line`) | Role Guard | Query / Body / Response Notes | Status |
|---|---|---|---|---|---|---|
| `GET` | `/nutrition/classrooms` | `kitchen_daily_menu_ops_mixin.dart:94` | `schoolNutritionRoutes.js:74` → `getKitchenClassrooms` | `admin, principal, chef, teacher` | Query: `schoolYear?`. Resp: `{data[], count}`. | `OK` |
| `GET` | `/nutrition/menus` | `kitchen_daily_menu_ops_mixin.dart:108`, `nutrition_repository_impl.dart:20`, `parent_home_repository_impl.dart:65`, `principal_core_remote_source.dart:194` | `schoolNutritionRoutes.js:75` → `getMenus` | `admin, principal, chef, teacher, parent` | Query: `classroomId?, weekNumber?, schoolYear?, status?, startDate?`. Phụ huynh nhận bản đã lọc an toàn. | `OK` |
| `POST` | `/nutrition/menus` | `kitchen_daily_menu_ops_mixin.dart:121` | `schoolNutritionRoutes.js:78` → `createMenu` | `admin, chef` | Body: `{classroomId, startDate, dietaryType, medicalNotes, allergensExcluded, days}`. | `OK` |
| `GET` | `/nutrition/menus/:id` | `principal_drilldown_repository_impl.dart:22` | `schoolNutritionRoutes.js:77` → `getMenuById` | `admin, principal, chef, teacher, parent` | Resp: `{data}`. | `OK` |
| `PUT` | `/nutrition/menus/:id` | `kitchen_daily_menu_ops_mixin.dart:142` | `schoolNutritionRoutes.js:79` → `updateMenu` | `admin, chef` | Body: `{days, dietaryType?, medicalNotes?, allergensExcluded?}` (chỉ bản nháp). | `OK` |
| `POST` | `/nutrition/menus/:id/submit` | `kitchen_daily_menu_ops_mixin.dart:187` | `schoolNutritionRoutes.js:80` → `submitMenuForApproval` | `admin, chef` | Body: `{note?}`. | `OK` |
| `POST` | `/nutrition/menus/:id/approve` | `principal_core_remote_source.dart:200` | `schoolNutritionRoutes.js:81` → `approveMenu` | `admin, principal` | Body: `{note?}` (chặn tự duyệt). | `OK` |
| `POST` | `/nutrition/menus/:id/return` | `principal_core_remote_source.dart:205` | `schoolNutritionRoutes.js:82` → `returnMenuForRevision` | `admin, principal` | Body: `{reason}`. | `OK` |
| `POST` | `/nutrition/menus/clone` | `kitchen_daily_menu_ops_mixin.dart:173` | `schoolNutritionRoutes.js:84` → `cloneMenu` | `admin, chef` | Body: `{sourceMenuId, targetClassroomId, targetWeekNumber, targetSchoolYear, targetStartDate, targetEndDate}`. | `OK` |
| `POST` | `/nutrition/menus/check-allergies` | `kitchen_daily_menu_ops_mixin.dart:158` | `schoolNutritionRoutes.js:85` → `checkAllergiesDryRun` | `admin, chef, teacher` | Body: `{classroomId, days}`. Resp: `{count, warnings[]}`. | `OK` |
| `GET` | `/nutrition/classrooms/:id/dietary-alerts` | `kitchen_daily_menu_ops_mixin.dart:102`, `nutrition_repository_impl.dart:28`, `principal_drilldown_repository_impl.dart:76` | `schoolNutritionRoutes.js:76` → `getClassroomDietaryAlerts` | `admin, principal, chef, teacher` | Resp: `{classroomName, count, blockedAllergens[], data[]}`. | `OK` |
| `GET` | `/nutrition/dishes` | `kitchen_daily_menu_ops_mixin.dart:194` | `schoolNutritionRoutes.js:88` → `getDishes` | `admin, principal, chef, teacher` | Query: `search?, category?`. | `OK` |
| `POST` | `/nutrition/dishes` | `kitchen_daily_menu_ops_mixin.dart:213` | `schoolNutritionRoutes.js:90` → `createDish` | `admin, chef` | Body: `{name, category, calories, servingSizeGram, protein, fat, carbs, allergens, recipe}`. | `OK` |
| `PUT` | `/nutrition/dishes/:id` | `kitchen_daily_menu_ops_mixin.dart:232` | `schoolNutritionRoutes.js:91` → `updateDish` | `admin, chef` | Cùng trường như tạo món. | `OK` |
| `DELETE` | `/nutrition/dishes/:id` | `kitchen_daily_menu_ops_mixin.dart:239` | `schoolNutritionRoutes.js:92` → `deleteDish` | `admin, chef` | Vô hiệu hóa mềm nếu đã dùng trong thực đơn; xóa cứng nếu chưa. | `OK` |
| `GET` | `/nutrition/ingredients` | `kitchen_safety_inventory_ops_mixin.dart:92` | `schoolNutritionRoutes.js:94` → `getIngredients` | `admin, principal, chef, accountant` | Query: `category?`. | `OK` |
| `POST` | `/nutrition/ingredients` | `kitchen_safety_inventory_ops_mixin.dart:104` | `schoolNutritionRoutes.js:95` → `createIngredient` | `admin, chef` | Body: `{name, category, unit, minStockAlert, description}`. | `OK` |
| `GET` | `/nutrition/inventory` | `kitchen_safety_inventory_ops_mixin.dart:117` | `schoolNutritionRoutes.js:100` → `getInventoryList` | `admin, principal, chef, accountant` | Resp: `{count, data[]}`. | `OK` |
| `POST` | `/nutrition/inventory/import` | `kitchen_safety_inventory_ops_mixin.dart:157` | `schoolNutritionRoutes.js:101` → `importStock` | `admin, chef, accountant` | Body: `{ingredientId, quantity, unit, costPerUnit, expiryDate, supplierName, storageLocation, supplierId?, batchNumber?}`. | `OK` |
| `POST` | `/nutrition/inventory/export` | `kitchen_safety_inventory_ops_mixin.dart:181` | `schoolNutritionRoutes.js:102` → `exportStock` | `admin, chef` | Body: `{ingredientId, quantity, mealDate, mealType, reason}` (phân bổ FEFO). | `OK` |
| `POST` | `/nutrition/inventory/:id/dispose` | `kitchen_safety_inventory_ops_mixin.dart:213` | `schoolNutritionRoutes.js:103` → `disposeInventoryLot` | `admin, chef` | Body: `{reason}`. | `OK` |
| `POST` | `/nutrition/inventory/:id/return` | `kitchen_safety_inventory_ops_mixin.dart:200` | `schoolNutritionRoutes.js:104` → `returnUnusedFood` | `admin, chef` | Body: `{quantity, rawAndSafe: true, sourceExportTransactionId, reason}`. | `OK` |
| `GET` | `/nutrition/inventory/alerts` | `kitchen_safety_inventory_ops_mixin.dart:122`, `principal_drilldown_repository_impl.dart:93` | `schoolNutritionRoutes.js:107` → `getInventoryAlertsController` | `admin, principal, chef, accountant` | Resp: `{data}`. | `OK` |
| `GET` | `/nutrition/inventory/transactions` | `kitchen_safety_inventory_ops_mixin.dart:138` | `schoolNutritionRoutes.js:108` → `getTransactions` | `admin, principal, chef, accountant` | Query: `type?, startDate?, endDate?` (limit 100). | `OK` |
| `GET` | `/nutrition/suppliers` | `kitchen_resources_ops_mixin.dart:93` | `schoolNutritionRoutes.js:111` → `getSuppliers` | `admin, principal, chef, accountant` | Resp: `{count, data[]}`. | `OK` |
| `POST` | `/nutrition/suppliers` | `kitchen_resources_ops_mixin.dart:108` | `schoolNutritionRoutes.js:112` → `createSupplier` | `admin, chef` | Body: `{name, code, phone, contactPerson, email?, address, categories, note}`. | `OK` |
| `GET` | `/nutrition/equipment` | `kitchen_resources_ops_mixin.dart:124` | `schoolNutritionRoutes.js:116` → `getEquipments` | `admin, principal, chef` | Resp: `{count, data[]}`. | `OK` |
| `POST` | `/nutrition/equipment` | `kitchen_resources_ops_mixin.dart:137` | `schoolNutritionRoutes.js:117` → `createEquipment` | `admin, chef` | Body: `{name, code, category, condition, location, notes}`. | `OK` |
| `POST` | `/nutrition/equipment/:id/maintenance` | `kitchen_resources_ops_mixin.dart:159` | `schoolNutritionRoutes.js:118` → `logEquipmentMaintenance` | `admin, chef` | Body: `{description, cost, technician, notes, newCondition?}`. | `OK` |
| `GET` | `/nutrition/food-samples` | `kitchen_safety_inventory_ops_mixin.dart:45` | `schoolNutritionRoutes.js:126` → `getFoodSamples` | `admin, principal, chef` | Resp: `{count, data[]}` (limit 100). | `OK` |
| `POST` | `/nutrition/food-samples` | `kitchen_safety_inventory_ops_mixin.dart:62` | `schoolNutritionRoutes.js:127` → `createFoodSample` | `admin, chef` | Body: `{sampleCode, mealDate, mealType, dishName, dishCategory, sampleWeightGram, sampleUnit, storageTemperature, storageFridge, notes}` (hôm nay, 2–8°C, >=100g/150ml). | `OK` |
| `PUT` | `/nutrition/food-samples/:id/dispose` | `kitchen_safety_inventory_ops_mixin.dart:85` | `schoolNutritionRoutes.js:128` → `disposeFoodSample` | `admin, chef` | Body: `{status, notes}` (`disposed_normal` yêu cầu >=24h). | `OK` |
| `GET` | `/nutrition/food-inspections` | `kitchen_safety_inventory_ops_mixin.dart:26` | `schoolNutritionRoutes.js:130` → `getFoodInspections` | `admin, principal, chef` | Lịch sử chỉ đọc (limit 50). Mobile tránh đúng `POST` (HTTP 410). | `OK` |
| `GET` | `/nutrition/safety/day` | `kitchen_safety_inventory_ops_mixin.dart:17` | `schoolNutritionRoutes.js:132` → `kitchenSafety.getKitchenSafetyDay` | `admin, principal, chef` | Query: `date`. | `OK` |
| `PUT` | `/nutrition/safety/:mealType/steps/:step` | `kitchen_safety_inventory_ops_mixin.dart:38` | `schoolNutritionRoutes.js:133` → `kitchenSafety.recordKitchenSafetyStep` | `chef` | Body: `{date, checks, note}`. | `OK` |
| `GET` | `/nutrition/servings/daily` | `kitchen_daily_menu_ops_mixin.dart:17`, `principal_modules_remote_source.dart:212` | `schoolNutritionRoutes.js:136` → `getDailyServingPlan` | `admin, principal, chef, teacher` | Query: `date`. | `OK` |
| `GET` | `/nutrition/servings/operations` | `kitchen_daily_menu_ops_mixin.dart:29`, `nutrition_repository_impl.dart:37`, `teacher_home_repository_impl.dart:66` | `schoolNutritionRoutes.js:137` → `servingOperations.getMealServings` | `admin, principal, chef, teacher` | Query: `date`. | `OK` |
| `PUT` | `/nutrition/servings/operations/:classroomId/cooked` | `kitchen_daily_menu_ops_mixin.dart:55` | `schoolNutritionRoutes.js:140` → `servingOperations.recordCooked` | `chef` | Body: `{date, count, note}`. | `OK` |
| `PUT` | `/nutrition/servings/operations/:classroomId/delivered` | `kitchen_daily_menu_ops_mixin.dart:68` | `schoolNutritionRoutes.js:141` → `servingOperations.recordDelivered` | `chef` | Body: `{date, count, note}`. | `OK` |
| `PUT` | `/nutrition/servings/operations/:classroomId/received` | `nutrition_repository_impl.dart:54` | `schoolNutritionRoutes.js:142` → `servingOperations.confirmReceived` | `teacher` | Body: `{date, count, note}`. | `OK` |
| `GET` | `/nutrition/servings/reconciliation` | `kitchen_daily_menu_ops_mixin.dart:41`, `principal_drilldown_repository_impl.dart:85` | `schoolNutritionRoutes.js:138` → `kitchenReconciliation.getReconciliation` | `admin, principal, chef` | Query: `date`. | `OK` |
| `POST` | `/nutrition/servings/reconciliation/close` | `kitchen_daily_menu_ops_mixin.dart:81` | `schoolNutritionRoutes.js:139` → `kitchenReconciliation.closeReconciliation` | `chef` | Body: `{date, leftoverCookedCount, disposedCookedCount, note}`. | `OK` |
| `GET` | `/nutrition/requests` | `kitchen_resources_ops_mixin.dart:13`, `principal_core_remote_source.dart:211` | `schoolNutritionRoutes.js:144` → `getKitchenRequests` | `admin, principal, accountant, chef` | Query: `status?`. | `OK` |
| `POST` | `/nutrition/requests` | `kitchen_resources_ops_mixin.dart:26` | `schoolNutritionRoutes.js:145` → `createKitchenRequest` | `admin, chef` | Body: `{requestCode, requestType, title, priority, neededByDate?, items[]}`. | `OK` |
| `PUT` | `/nutrition/requests/:id/approve` | `principal_core_remote_source.dart:221` | `schoolNutritionRoutes.js:146` → `approveKitchenRequest` | `admin, principal, accountant` | Body: `{status: approved\|rejected, approvalNotes?}`. | `OK` |
| `GET` | `/procurement/items` | `kitchen_resources_ops_mixin.dart:51` | `schoolProcurementRoutes.js:42` → `getItems` | any-auth | Module: `procurement` (`RoleNavRegistry.chefInventoryModules` gồm `anyOf(nutrition, procurement)`). | `OK` |
| `GET` | `/procurement/requests` | `kitchen_resources_ops_mixin.dart:57`, `principal_core_remote_source.dart:228` | `schoolProcurementRoutes.js:48` → `getProcurementRequests` | any-auth | Module: `procurement`. | `OK` |
| `POST` | `/procurement/requests` | `kitchen_resources_ops_mixin.dart:69` | `schoolProcurementRoutes.js:47` → `createProcurementRequest` | `admin, principal, teacher, accountant, chef` | Body: `{category, requesterDepartment, urgency, reason, items[]}`. | `OK` |
| `PUT` | `/procurement/requests/:id/approve` | `principal_core_remote_source.dart:241` | `schoolProcurementRoutes.js:49` → `approveProcurementRequest` | `admin, principal` | Body: `{status, note?}`. | `OK` |

---

## F. Finance & Accounting (`/finance` — `33` endpoints)
*Module Gate: `finance`.*

| Method | Path | Mobile Caller (`file:line`) | Backend Route & Handler (`file:line`) | Role Guard | Query / Body / Pagination Notes | Status |
|---|---|---|---|---|---|---|
| `GET` | `/finance/classrooms` | `accounting_cashbook_datasource.dart:52` | `schoolFinanceRoutes.js:110` → `getFinanceClassrooms` | `admin, principal, accountant` | Resp: `{data:[{_id, name}]}`. | `OK` |
| `GET` | `/finance/procurement-overview` | `accounting_cashbook_datasource.dart:34` | `schoolFinanceRoutes.js:111` → `getAccountingProcurementOverview` | `admin, principal, accountant` | Query: `period` (`MM-YYYY`). | `OK` |
| `GET` | `/finance/fee-schedules` | `accounting_tuition_datasource.dart:134` | `schoolFinanceRoutes.js:114` → `getFeeSchedules` | `admin, principal, accountant` | Query: `period` (`MM-YYYY`). | `OK` |
| `PUT` | `/finance/fee-schedules` | `accounting_tuition_datasource.dart:140` | `schoolFinanceRoutes.js:115` → `saveFeeSchedule` | `admin, accountant` | Body: `{classroomId?, period, tuitionBase, mealFee, busFee, extraFee, discount, dueDate, note, additionalItems?}`. | `OK` |
| `DELETE` | `/finance/fee-schedules/:id` | `accounting_tuition_datasource.dart:157` | `schoolFinanceRoutes.js:116` → `deleteFeeSchedule` | `admin, accountant` | Yêu cầu kỳ kế toán đang mở. | `OK` |
| `POST` | `/finance/tuition/bulk/preview` | `accounting_tuition_datasource.dart:93` | `schoolFinanceRoutes.js:121` → `previewBulkTuitionFees` | `admin, principal, accountant` | Body: cấu hình tạo học phí hàng loạt + khấu trừ tiền ăn. | `OK` |
| `POST` | `/finance/tuition/bulk` | `accounting_tuition_datasource.dart:98` | `schoolFinanceRoutes.js:120` → `createBulkTuitionFees` | `admin, accountant` | Cùng body; ghi hàng loạt nguyên tử. | `OK` |
| `GET` | `/finance/tuition/student/:studentId` | `accounting_detail_datasource.dart:18`, `parent_home_repository_impl.dart:74`, `tuition_repository_impl.dart:19` | `schoolFinanceRoutes.js:127` → `getTuitionByStudent` | `admin, principal, accountant, parent` | Phụ huynh bị giới hạn theo con liên kết. | `OK` |
| `GET` | `/finance/tuition/:id/adjustments` | `accounting_detail_datasource.dart:23`, `tuition_repository_impl.dart:35` | `schoolFinanceRoutes.js:131` → `getInvoiceAdjustments` | `admin, principal, accountant, parent` | Phụ huynh chỉ nhận trường đã lọc (`type amount reason paidAt createdAt`). | `OK` |
| `POST` | `/finance/tuition/:id/adjustments` | `accounting_tuition_datasource.dart:62` | `schoolFinanceRoutes.js:130` → `adjustTuitionFee` | `admin, accountant` | Body: `{type: discount\|surcharge, amount, reason}`. | `OK` |
| `GET` | `/finance/invoices` | `accounting_tuition_datasource.dart:31` | `schoolFinanceRoutes.js:124` → `getInvoices` | `admin, principal, accountant` | Query: `classroomId?, period?, status?, search?, page, limit` (max 100). Resp: `{data[], pagination}`. | `OK` |
| `GET` | `/finance/debts` | `accounting_tuition_datasource.dart:110`, `principal_drilldown_repository_impl.dart:67` | `schoolFinanceRoutes.js:125` → `getDebtReport` | `admin, principal, accountant` | Query: `classroomId?, period?, page, limit`. Resp: `{data[], summary, pagination}`. | `OK` |
| `POST` | `/finance/debts/remind` | `accounting_tuition_datasource.dart:123` | `schoolFinanceRoutes.js:126` → `sendDebtReminders` | `admin, accountant` | Body: `{period, classroomId?, overdueOnly?}`. Chống gửi đúp trong ngày. | `OK` |
| `POST` | `/finance/payment` | `accounting_tuition_datasource.dart:48` | `schoolFinanceRoutes.js:134` → `makePayment` | `admin, accountant` | Ghim `Idempotency-Key` theo phiên modal (`tuition_payment_sheets.dart:136`). Body: `{invoiceId, amount, method, txnRef?, note?}`. | `OK` *(Pinned `HN-012`)* |
| `GET` | `/finance/payment/invoice/:invoiceId` | `accounting_tuition_datasource.dart:68`, `tuition_repository_impl.dart:27` | `schoolFinanceRoutes.js:135` → `getPaymentsByInvoice` | `admin, principal, accountant, parent` | Giới hạn theo học sinh của phụ huynh. | `OK` |
| `GET` | `/finance/receipt/:paymentId` | `accounting_tuition_datasource.dart:73`, `tuition_repository_impl.dart:43` | `schoolFinanceRoutes.js:136` → `getReceipt` | `admin, principal, accountant, parent` | Giới hạn theo học sinh của phụ huynh. | `OK` |
| `GET` | `/finance/expense-orders` | `accounting_expenses_datasource.dart:76` | `schoolFinanceRoutes.js:139` → `getExpenseOrders` | `admin, principal, accountant` | Các PO đã duyệt/đặt hàng sẵn sàng chi. | `OK` |
| `GET` | `/finance/expenses` | `accounting_expenses_datasource.dart:86` | `schoolFinanceRoutes.js:140` → `getPurchaseExpenses` | `admin, principal, accountant` | Query: `period?, page`. | `OK` |
| `POST` | `/finance/expenses` | `accounting_expenses_datasource.dart:96` | `schoolFinanceRoutes.js:141` → `recordPurchaseExpense` | `admin, accountant` | Ghim `Idempotency-Key` theo phiên modal. | `OK` *(Pinned `HN-012`)* |
| `GET` | `/finance/operating-expense-requests` | `accounting_expenses_datasource.dart:116`, `principal_core_remote_source.dart:97` | `schoolFinanceRoutes.js:145` → `operating.listOperatingExpenseRequests` | `admin, principal, accountant` | Query: `status?, page`. | `OK` |
| `POST` | `/finance/operating-expense-requests` | `accounting_expenses_datasource.dart:126` | `schoolFinanceRoutes.js:146` → `operating.createOperatingExpenseRequest` | `accountant` *(mobile không hỗ trợ admin)* | Ghim `Idempotency-Key` theo phiên modal (`operating_expense_sheets.dart:61`). | `OK` *(Pinned `HN-012`)* |
| `PATCH` | `/finance/operating-expense-requests/:id/review` | `principal_core_remote_source.dart:107` | `schoolFinanceRoutes.js:147` → `operating.reviewOperatingExpenseRequest` | `admin, principal` | Body: `{approved, note?}`. | `OK` |
| `GET` | `/finance/operating-expenses` | `accounting_expenses_datasource.dart:143` | `schoolFinanceRoutes.js:144` → `operating.getOperatingExpenses` | `admin, principal, accountant` | Query: `month?, page`. | `OK` |
| `POST` | `/finance/operating-expenses` | `accounting_expenses_datasource.dart:153` | `schoolFinanceRoutes.js:148` → `operating.recordOperatingExpense` | `accountant` | Ghim `Idempotency-Key` theo phiên modal (`operating_expense_sheets.dart:187`). | `OK` *(Pinned `HN-012`)* |
| `GET` | `/finance/cashbook` | `accounting_cashbook_datasource.dart:63` | `schoolFinanceRoutes.js:151` → `getCashbook` | `admin, principal, accountant` | Query: `month? / startDate? / endDate?`. | `OK` |
| `PUT` | `/finance/cashbook/reconciliation` | `accounting_cashbook_datasource.dart:72` | `schoolFinanceRoutes.js:152` → `saveDailyReconciliation` | `admin, accountant` | Body: `{date, actualCashBalance, actualBankBalance, note?}`. | `OK` |
| `GET` | `/finance/accounting-period/:month` | `accounting_cashbook_datasource.dart:18`, `principal_core_remote_source.dart:134` | `schoolFinanceRoutes.js:153` → `accountingPeriod.getPeriod` | `admin, principal, accountant` | Path: `month` (`YYYY-MM`). | `OK` |
| `POST` | `/finance/accounting-period/:month/close` | `principal_core_remote_source.dart:140` | `schoolFinanceRoutes.js:154` → `accountingPeriod.closePeriod` | `admin, principal` | Body: `{note?}`. | `OK` |
| `POST` | `/finance/accounting-period/:month/reopen` | `principal_core_remote_source.dart:146` | `schoolFinanceRoutes.js:155` → `accountingPeriod.reopenPeriod` | `admin, principal` | Body: `{reason}`. | `OK` |
| `GET` | `/finance/refund-requests` | `accounting_tuition_datasource.dart:162`, `principal_core_remote_source.dart:114` | `schoolFinanceRoutes.js:158` → `refunds.listRefundRequests` | `admin, principal, accountant` | Query: `invoiceId?, status?`. | `OK` |
| `POST` | `/finance/refund-requests` | `accounting_tuition_datasource.dart:171` | `schoolFinanceRoutes.js:159` → `refunds.createRefundRequest` | `admin, accountant` | Body: `{invoiceId, amount, reason}`. | `OK` |
| `PATCH` | `/finance/refund-requests/:id/review` | `principal_core_remote_source.dart:124` | `schoolFinanceRoutes.js:160` → `refunds.reviewRefundRequest` | `admin, principal` | Body: `{approved, note?}`. | `OK` |
| `POST` | `/finance/refund-requests/:id/pay` | `accounting_tuition_datasource.dart:179` | `schoolFinanceRoutes.js:161` → `refunds.payRefundRequest` | `admin, accountant` | Ghim `Idempotency-Key` theo phiên modal (`tuition_refund_sheets.dart`). | `OK` *(Pinned `HN-012`)* |

---

## G. Chat, Notifications, Feedback & Profile Requests (`20` endpoints: `18` baseline + `2` Wave 1)
*Module Gate: `chat`; `notifications`; `feedback`; `anyOf(feedback, pickups)` (`/student-profile-change-requests`).*

| Method | Path | Mobile Caller (`file:line`) | Backend Route & Handler (`file:line`) | Role Guard | Query / Body / Response Notes | Status |
|---|---|---|---|---|---|---|
| `GET` | `/chat/contacts` | `chat_repository_impl.dart:50` | `schoolChatRoutes.js:34` → `listContacts` | `parent, teacher` (router-level L31) | Lọc theo học sinh đang học / giáo viên chủ nhiệm. *(Lưu ý `HN-009`: backend chưa có API UGC block/report).* | `OK` *(HN-009 external)* |
| `GET` | `/chat/unread` | `chat_repository_impl.dart:124` (`UnreadBadgesBloc`) | `schoolChatRoutes.js:35` → `listUnread` | `parent, teacher` | *(Mới nối Wave 1)* Resp: `{total}` — nguồn thật cho badge tab Tin nhắn Phụ huynh/Giáo viên (`HN-021`). | `OK` *(Wave 1)* |
| `GET` | `/chat/conversations` | `chat_repository_impl.dart:25` | `schoolChatRoutes.js:36` → `listConversations` | `parent, teacher` | Query: `page, limit, search?`. Resp: `{data[], pagination}`. | `OK` |
| `POST` | `/chat/conversations` | `chat_repository_impl.dart:61` | `schoolChatRoutes.js:37` → `openConversation` | `parent, teacher` | Body: `{userId, studentId}`. | `OK` |
| `GET` | `/chat/conversations/:id` | `chat_repository_impl.dart:38` | `schoolChatRoutes.js:38` → `getConversation` | `parent, teacher` | Giới hạn đúng người tham gia hội thoại. | `OK` |
| `GET` | `/chat/conversations/:id/messages` | `chat_repository_impl.dart:77` | `schoolChatRoutes.js:39` → `listMessages` | `parent, teacher` | Query: `before?, limit`. Resp: `{data[], hasMore}` (polled 10s–60s). | `OK` |
| `POST` | `/chat/conversations/:id/messages` | `chat_repository_impl.dart:89` | `schoolChatRoutes.js:40` → `sendMessage` | `parent, teacher` | Body: `{body}` (chỉ văn bản 1–2000 ký tự). | `OK` |
| `PATCH` | `/chat/conversations/:id/messages/:messageId` | `chat_repository_impl.dart:98` | `schoolChatRoutes.js:41` → `updateMessage` | `parent, teacher` | Chỉ sửa tin nhắn của chính mình. | `OK` |
| `DELETE` | `/chat/conversations/:id/messages/:messageId` | `chat_repository_impl.dart:108` | `schoolChatRoutes.js:42` → `deleteMessage` | `parent, teacher` | Chỉ xóa mềm tin nhắn của chính mình. | `OK` |
| `PATCH` | `/chat/conversations/:id/read` | `chat_repository_impl.dart:116` | `schoolChatRoutes.js:43` → `markRead` | `parent, teacher` | Đánh dấu đã đọc & đồng bộ lại `UnreadBadgesBloc`. | `OK` |
| `PATCH` | `/chat/conversations/:id/archive` | `chat_repository_impl.dart:132` | `schoolChatRoutes.js:44` → `setConversationArchived` | `parent, teacher` | *(Mới nối Wave 1)* Body: `{archived: bool}`. Lưu trữ/bỏ lưu trữ hội thoại thật (`HN-009` phần mobile trung thực). | `OK` *(Wave 1)* |
| `GET` | `/notifications` | `notifications_repository_impl.dart:26`, `parent_home_repository_impl.dart:19`, `teacher_home_repository_impl.dart:21`, `unread_badges_bloc.dart:45` | `schoolNotificationRoutes.js:28` → `getMyNotifications` | any-auth | Query: `page?, limit?, unreadOnly?`. Resp: `{data[], unreadCount, pagination?}`. Nguồn thật cho chuông 7 shell (`HN-021`). | `OK` |
| `PATCH` | `/notifications/read-all` | `notifications_repository_impl.dart:48` | `schoolNotificationRoutes.js:31` → `markAllRead` | any-auth | Đánh dấu tất cả thông báo cá nhân đã đọc. | `OK` |
| `PATCH` | `/notifications/:id/read` | `notifications_repository_impl.dart:40` | `schoolNotificationRoutes.js:34` → `markRead` | any-auth | Đánh dấu 1 thông báo đã đọc. | `OK` |
| `GET` | `/parent-feedback` | `feedback_repository_impl.dart:20`, `principal_modules_remote_source.dart:111` | `schoolParentFeedbackRoutes.js:26` → `listFeedback` | `parent, admin, principal` | Query: `status?, studentId?`. | `OK` |
| `POST` | `/parent-feedback` | `feedback_repository_impl.dart:31` | `schoolParentFeedbackRoutes.js:25` → `createFeedback` | `parent` | Body: `{studentId?, category, subject, message}`. | `OK` |
| `PATCH` | `/parent-feedback/:id/respond` | `principal_modules_remote_source.dart:121` | `schoolParentFeedbackRoutes.js:27` → `respondFeedback` | `admin, principal` | Body: `{status, response}`. | `OK` |
| `GET` | `/student-profile-change-requests` | `profile_request_repository_impl.dart:21`, `principal_modules_remote_source.dart:128` | `schoolStudentProfileChangeRequestRoutes.js:26` → `listRequests` | `parent, admin, principal` | Query: `studentId?, status?`. | `OK` |
| `POST` | `/student-profile-change-requests` | `profile_request_repository_impl.dart:37` | `schoolStudentProfileChangeRequestRoutes.js:25` → `createRequest` | `parent` | Body: `{studentId, changes}`. Chỉ cho phép trường whitelist. | `OK` |
| `PATCH` | `/student-profile-change-requests/:id/review` | `principal_modules_remote_source.dart:138` | `schoolStudentProfileChangeRequestRoutes.js:27` → `reviewRequest` | `admin, principal` | Body: `{status, reviewNote?}`. | `OK` |

---

## H. Reports & Principal Operations (`/reports` — `15` endpoints)
*Module Gate: `anyOf(finance, reports)` (`/reports/finance`, `/reports/accounting-summary`); `reports` (các tuyến còn lại).*

| Method | Path | Mobile Caller (`file:line`) | Backend Route & Handler (`file:line`) | Role Guard | Query / Body / Response Notes | Status |
|---|---|---|---|---|---|---|
| `GET` | `/reports/dashboard` | `teacher_home_repository_impl.dart:75` | `schoolPrincipalReportRoutes.js:17` → `getDashboardStats` | `principal, admin, teacher` | **RISK-M6 (Backend):** Yêu cầu module `reports`; Home của Teacher không khóa theo `reports`. | **`RISK (Backend M6)`** |
| `GET` | `/reports/executive-summary` | `principal_core_remote_source.dart:25` | `schoolPrincipalReportRoutes.js:16` → `getExecutiveSummary` | `principal, admin` | Query: `month?`. Server ẩn `finance`/`payroll` cho `vice_principal`. Khớp 100% `PrincipalDashboardMapper`. | `OK` |
| `GET` | `/reports/principal-work` | `principal_core_remote_source.dart:30` | `schoolPrincipalReportRoutes.js:19` → `getPrincipalWork` | `principal, admin` | Số lượng hồ sơ chờ duyệt theo hàng đợi. | `OK` |
| `GET` | `/reports/principal-decisions` | `principal_drilldown_repository_impl.dart:28` | `schoolPrincipalReportRoutes.js:20` → `getPrincipalDecisions` | `principal, admin` | Nhật ký quyết định phê duyệt gần đây. | `OK` |
| `GET` | `/reports/principal-alerts` | `principal_core_remote_source.dart:35` | `schoolPrincipalReportRoutes.js:21` → `getPrincipalAlerts` | `principal, admin` | Query: `date?`. 5 nhóm cảnh báo khớp `PrincipalDashboardMapper`. | `OK` |
| `GET` | `/reports/class-quality` | `principal_modules_remote_source.dart:183` | `schoolPrincipalReportRoutes.js:18` → `getClassQualityReport` | `principal, admin` | Query: `date? / month?`. | `OK` |
| `GET` | `/reports/principal-tasks` | `staff_tasks_repository_impl.dart:25` | `schoolPrincipalReportRoutes.js:23` → `getTasks` | 7 vai trò nhân sự | Query: `status?, priority?`. | `OK` |
| `POST` | `/reports/principal-tasks` | `staff_tasks_repository_impl.dart:57` | `schoolPrincipalReportRoutes.js:24` → `createTask` | `principal, admin` | Body: `{title, description, assigneeId, department?, priority, dueDate}`. | `OK` |
| `GET` | `/reports/principal-tasks/staff` | `staff_tasks_repository_impl.dart:40` | `schoolPrincipalReportRoutes.js:22` → `getDepartmentStaff` | `principal, admin` | Danh sách nhân sự có thể giao việc. | `OK` |
| `PATCH` | `/reports/principal-tasks/:id/status` | `staff_tasks_repository_impl.dart:78` | `schoolPrincipalReportRoutes.js:25` → `updateTaskStatus` | 7 vai trò nhân sự | Body: `{status, progressNote?}`. | `OK` |
| `GET` | `/reports/accounting-summary` | `accounting_cashbook_datasource.dart:43`, `principal_modules_remote_source.dart:171` | `schoolReportRoutes.js:47` → `getAccountingReport` | `admin, principal, accountant` | Query: `month`. Module: `anyOf(finance, reports)`. | `OK` |
| `GET` | `/reports/finance` | `accounting_cashbook_datasource.dart:24`, `principal_modules_remote_source.dart:176` | `schoolReportRoutes.js:51` → `getFinanceReport` | `admin, principal, accountant` | Query: `period / month`. Module: `anyOf(finance, reports)`. | `OK` |
| `GET` | `/reports` | `accounting_detail_datasource.dart:34`, `principal_drilldown_repository_impl.dart:101` | `schoolReportRoutes.js:54` → `getReports` | `admin, principal, accountant` | Query: `reportType?, period?, limit?`. **RISK-M6 (Backend):** Yêu cầu `reports` (Accountant shell chỉ khóa `finance`). | **`RISK (Backend M6)`** |
| `GET` | `/reports/:id` | `accounting_detail_datasource.dart:42`, `principal_drilldown_repository_impl.dart:111` | `schoolReportRoutes.js:57` → `getReportById` | `admin, principal, accountant` | Tương tự **RISK-M6** cho Accountant khi tắt `reports`. | **`RISK (Backend M6)`** |
| `GET` | `/reports/class/:classroomId` | `teacher_home_repository_impl.dart:31`, `principal_drilldown_repository_impl.dart:43` | `schoolReportRoutes.js:50` → `getClassReport` | `admin, principal, teacher, accountant` | Tương tự **RISK-M6** cho Teacher Home khi tắt `reports`. | **`RISK (Backend M6)`** |

---

## I. Timekeeping & Biometrics (`/timekeeping` — `18` endpoints)
*Module Gate: `timekeeping`.*

| Method | Path | Mobile Caller (`file:line`) | Backend Route & Handler (`file:line`) | Role Guard | Query / Body / Response Notes | Status |
|---|---|---|---|---|---|---|
| `GET` | `/timekeeping/me` | `staff_timekeeping_repository_impl.dart:20` | `schoolTimekeepingRoutes.js:81` → `getMyTimekeeping` | 7 vai trò nhân sự | Resp: `{data:{records[], corrections[]}}` (31 bản ghi gần nhất). | `OK` |
| `GET` | `/timekeeping/daily` | `hr_attendance_remote.dart:14`, `principal_drilldown_repository_impl.dart:58` | `schoolTimekeepingRoutes.js:82` → `getDailyTimekeeping` | `admin, principal, hr` | Query: `date` (`YYYY-MM-DD`). Resp: `{data:{date, rows[]}}`. | `OK` |
| `POST` | `/timekeeping/corrections` | `staff_timekeeping_repository_impl.dart:29` | `schoolTimekeepingRoutes.js:93` → `createCorrectionRequest` | `admin, principal, teacher, accountant, chef, hr` *(không có guard)* | Mobile kiểm tra qua `canSubmitTimekeepingCorrection` (`auth_entities.dart:41`). | `OK` |
| `GET` | `/timekeeping/corrections/pending` | `hr_attendance_remote.dart:20`, `principal_core_remote_source.dart:166` | `schoolTimekeepingRoutes.js:94` → `getPendingCorrectionRequests` | `admin, principal, hr` | Resp: `{data[]}`. | `OK` |
| `PATCH` | `/timekeeping/corrections/:id/approve` | `principal_core_remote_source.dart:176` | `schoolTimekeepingRoutes.js:95` → `approveCorrectionRequest` | `admin, principal` | Body: `{version?, reviewNote?}`. | `OK` |
| `PATCH` | `/timekeeping/corrections/:id/reject` | `principal_core_remote_source.dart:188` | `schoolTimekeepingRoutes.js:96` → `rejectCorrectionRequest` | `admin, principal` | Body: `{version?, reviewNote\|reason}`. | `OK` |
| `GET` | `/timekeeping/adjustments` | `staff_timekeeping_repository_impl.dart:46` | `schoolTimekeepingRoutes.js:97` → `listAdjustments` | nhân sự nội bộ | Query: `limit`. Resp: `{data[]}` (quy trình điều chỉnh công có phiên bản `version`). | `OK` |
| `POST` | `/timekeeping/adjustments` | `staff_timekeeping_repository_impl.dart:65` | `schoolTimekeepingRoutes.js:98` → `createAdjustmentDraft` | nhân sự nội bộ | Body: `{workDate, adjustmentType, requestedTime, requestedDayOffset, reason}`. | `OK` |
| `PATCH` | `/timekeeping/adjustments/:id` | `staff_timekeeping_repository_impl.dart:92` | `schoolTimekeepingRoutes.js:99` → `updateAdjustment` | nhân sự nội bộ | Body: `{version, workDate?, adjustmentType?, requestedTime?, requestedDayOffset?, reason?}` (OCC). | `OK` |
| `POST` | `/timekeeping/adjustments/:id/submit` | `staff_timekeeping_repository_impl.dart:115` | `schoolTimekeepingRoutes.js:100` → `submitAdjustment` | nhân sự nội bộ | Body: `{version}` (gửi duyệt bản nháp). | `OK` |
| `POST` | `/timekeeping/adjustments/:id/cancel` | `staff_timekeeping_repository_impl.dart:132` | `schoolTimekeepingRoutes.js:101` → `cancelAdjustment` | nhân sự nội bộ | Body: `{version, cancelReason}` (thu hồi yêu cầu). | `OK` |
| `GET` | `/timekeeping/live-events` | `hr_attendance_remote.dart:26`, `guard_logs_safety_ops_mixin.dart:52` | `schoolTimekeepingRoutes.js:103` → `deviceCtrl.getCampusRecentLiveEvents` | `admin, principal, teacher, guard, hr` | Query: `limit`. **RISK-M6 (Backend):** Yêu cầu `timekeeping`; Guard shell chỉ khóa theo `guard`/`pickups`. | **`RISK (Backend M6)`** |
| `GET` | `/timekeeping/biometric-overview` | `hr_attendance_remote.dart:42` | `schoolTimekeepingRoutes.js:108` → `deviceCtrl.getBiometricOverview` | `admin, principal, hr` | Query: `limit`. | `OK` |
| `GET` | `/timekeeping/devices` | `hr_attendance_remote.dart:47` | `schoolTimekeepingRoutes.js:113` → `deviceCtrl.listDevices` | `admin, principal, hr` | Resp: `{data[], webhookMeta}`. | `OK` |
| `GET` | `/timekeeping/devices-unmapped` | `hr_attendance_remote.dart:52` | `schoolTimekeepingRoutes.js:120` → `deviceCtrl.getUnmappedEvents` | `admin, principal, hr` | 50 sự kiện chưa ánh xạ gần nhất. | `OK` |
| `GET` | `/timekeeping/devices/:id/person-mappings` | `hr_attendance_remote.dart:57` | `schoolTimekeepingRoutes.js:139` → `deviceCtrl.listPersonMappings` | `admin, principal, hr` | Populate `userId`, `studentId`. | `OK` |
| `POST` | `/timekeeping/devices/:id/person-mappings` | `hr_attendance_remote.dart:70` | `schoolTimekeepingRoutes.js:140` → `deviceCtrl.upsertPersonMapping` | `admin, hr` | Body: `{externalPersonId, subjectType, subjectId, metadata?}`. Tự backfill lượt quét cũ chưa ánh xạ. | `OK` |
| `DELETE` | `/timekeeping/devices/:id/person-mappings/:mappingId` | `hr_attendance_remote.dart:82` | `schoolTimekeepingRoutes.js:141` → `deviceCtrl.deletePersonMapping` | `admin, hr` | Xóa bản ghi ánh xạ thiết bị. | `OK` |

---

## J. System Accounts & HR / Payroll / Internal Comms / Audit (`/system`, `/hr` — `41` endpoints)
*Module Gate: `accounts` (`/system/accounts*`); `none` (`/hr/audit*`); `anyOf(notifications, hr)` (`/hr/internal/*` có dấu `/` cuối); `hr` (toàn bộ `/hr*` còn lại, bao gồm `GET /hr/internal`).*

| Method | Path | Mobile Caller (`file:line`) | Backend Route & Handler (`file:line`) | Role Guard | Query / Body / Pagination Notes | Status |
|---|---|---|---|---|---|---|
| `GET` | `/system/accounts` | `hr_directory_remote.dart:75` | `schoolSystemUserRoutes.js:66` → `listInternalAccounts` | `admin, hr` | Query: `limit, search?, role?, status?`. | `OK` |
| `POST` | `/system/accounts` | `hr_directory_remote.dart:94` | `schoolSystemUserRoutes.js:67` → `createInternalAccount` | `admin, hr` | Body: `{username, password, role, position?, profile, campus?, departmentCode?, employeeCode?}`. | `OK` |
| `PATCH` | `/system/accounts/:id` | `hr_directory_remote.dart:115` | `schoolSystemUserRoutes.js:69` → `updateInternalAccount` | `admin, hr` | Đồng bộ giao dịch User + Employee & tăng `authVersion`. | `OK` |
| `PATCH` | `/system/accounts/:id/role` | `hr_directory_remote.dart:142` | `schoolSystemUserRoutes.js:68` → `updateInternalAccountRole` | `admin, hr` | Body: `{role, position?, releaseClassroomAssignments?}`. | `OK` |
| `DELETE` | `/system/accounts/:id` | `hr_directory_remote.dart:154` | `schoolSystemUserRoutes.js:70` → `deactivateInternalAccount` | `admin, hr` | Vô hiệu hóa mềm (`status='inactive'`), chặn tự vô hiệu hóa. | `OK` |
| `GET` | `/hr/departments` | `hr_directory_remote.dart:18` | `schoolHrRoutes.js:67` → `hrController.getDepartments` | `admin, principal, accountant, hr` | Resp: `{data[]}`. | `OK` |
| `POST` | `/hr/staff-accounts/sync` | `hr_directory_remote.dart:82` | `schoolHrRoutes.js:73` → `hrController.syncStaffAccounts` | `admin, hr` | Liên kết tài khoản nội bộ đang hoạt động với hồ sơ Employee. | `OK` |
| `GET` | `/hr/employees` | `hr_directory_remote.dart:25` | `schoolHrRoutes.js:77` → `hrController.getEmployees` | `admin, principal, accountant, hr` | Query: `status?, departmentId?, search?`. | `OK` |
| `POST` | `/hr/employees` | `hr_directory_remote.dart:38` | `schoolHrRoutes.js:83` → `hrController.createEmployee` | `admin, hr` | Body qua `HrDirectoryMapper.employeeDraftToJson`. | `OK` |
| `GET` | `/hr/employees/:id` | `hr_drilldown_remote.dart:29` | `schoolHrRoutes.js:82` → `hrController.getEmployeeById` | `admin, principal, accountant, hr` | Hiển thị theo phạm vi vai trò. | `OK` |
| `PUT` | `/hr/employees/:id` | `hr_directory_remote.dart:51,61` | `schoolHrRoutes.js:84` → `hrController.updateEmployee` | `admin, hr` | Bao gồm `'notes'` & `salaryConfig` trong `EMPLOYEE_FIELDS` (`hrController.js:61-95`). | `OK` |
| `GET` | `/hr/employees/:id/history` | `hr_directory_remote.dart:68` | `schoolHrRoutes.js:78` → `hrController.getEmployeeHistory` | `admin, principal, hr` | 100 sự kiện lịch sử gần nhất. | `OK` |
| `GET` | `/hr/staffing` | `hr_staffing_remote.dart:17`, `principal_drilldown_repository_impl.dart:51` | `schoolHrRoutes.js:89` → `staffingController.getStaffing` | `admin, principal, hr` | Query: `date`. | `OK` |
| `GET` | `/hr/staffing/timetable` | `hr_drilldown_remote.dart:19` | `schoolHrRoutes.js:88` → `staffingController.getTimetable` | `admin, principal, hr` | Query: `startDate, days`. | `OK` |
| `PUT` | `/hr/staffing/classrooms/:id` | `hr_staffing_remote.dart:43` | `schoolHrRoutes.js:91` → `staffingController.assignClassroomStaff` | `admin, hr` | Body: `{teachers[]}`. | `OK` |
| `POST` | `/hr/staffing/shifts` | `hr_staffing_remote.dart:63` | `schoolHrRoutes.js:92` → `staffingController.createShift` | `admin, hr` | Tạo ca làm việc nhân sự. | `OK` |
| `DELETE` | `/hr/staffing/shifts/:id` | `hr_staffing_remote.dart:77` | `schoolHrRoutes.js:93` → `staffingController.cancelShift` | `admin, hr` | Hủy ca làm việc. | `OK` |
| `POST` | `/hr/staffing/replacements` | `hr_staffing_remote.dart:90` | `schoolHrRoutes.js:94` → `staffingController.createReplacement` | `admin, hr` | Tạo phân công dạy thay. | `OK` |
| `DELETE` | `/hr/staffing/replacements/:id` | `hr_staffing_remote.dart:104` | `schoolHrRoutes.js:95` → `staffingController.cancelReplacement` | `admin, hr` | Hủy phân công dạy thay. | `OK` |
| `GET` | `/hr/my-staffing` | `staff_timekeeping_repository_impl.dart:46` | `schoolHrRoutes.js:90` → `staffingController.getMyStaffing` | 7 vai trò nhân sự | Lịch trực/phân công cá nhân. | `OK` |
| `GET` | `/hr/my-payroll` | `staff_payroll_repository_impl.dart:23` | `schoolHrRoutes.js:106` → `hrController.getMyPayroll` | 7 vai trò nhân sự | Query: `month, year`. Chỉ trả phiếu lương `confirmed\|paid` của bản thân. | `OK` |
| `GET` | `/hr/payroll` | `accounting_expenses_datasource.dart:29`, `hr_payroll_comms_remote.dart:19`, `principal_core_remote_source.dart:76` | `schoolHrRoutes.js:108` → `hrController.getPayrollByMonth` | `admin, principal, accountant, hr` | Query: `month, year`. Resp: `{data:{payrolls[], summary}}`. | `OK` |
| `POST` | `/hr/payroll/generate` | `hr_payroll_comms_remote.dart:25` | `schoolHrRoutes.js:105` → `hrController.generateMonthlyPayroll` | `admin, hr` | Body: `{month, year}`. Yêu cầu kỳ kế toán mở. | `OK` |
| `PATCH` | `/hr/payroll/:id/adjustments` | `accounting_expenses_datasource.dart:38` | `schoolHrRoutes.js:111` → `hrController.updatePayrollAdjustment` | `admin, accountant` | Chỉ phiếu nháp; `{allowances, deductions, note, insuranceConfirmed, insuranceBasisNote}`. | `OK` |
| `PATCH` | `/hr/payroll/:id/status` | `accounting_expenses_datasource.dart:56,63`, `principal_core_remote_source.dart:84` | `schoolHrRoutes.js:109` → `hrController.updatePayrollStatus` | `admin, principal, accountant` | `reviewed` (kế toán), `confirmed` (hiệu trưởng, chặn tự duyệt), `paid` (kế toán + `paymentReference, paymentMethod, paidDate`). | `OK` |
| `PATCH` | `/hr/payroll/:id/reopen` | `principal_core_remote_source.dart:92` | `schoolHrRoutes.js:110` → `hrController.reopenConfirmedPayroll` | `admin, principal` | Body: `{reason}` (10–500 ký tự). | `OK` |
| `GET` | `/hr/leave-requests` | `hr_attendance_remote.dart:37`, `principal_core_remote_source.dart:152` | `schoolHrRoutes.js:101` → `hrController.getLeaveRequests` | `admin, principal, hr` | Query: `year?, status?, leaveType?, page?, limit?`. | `OK` |
| `POST` | `/hr/leave-requests` | `staff_payroll_repository_impl.dart:43` | `schoolHrRoutes.js:98` → `hrController.createLeaveRequest` | Route: 7 vai trò; **Controller L1250 chặn `principal`** | **DRIFT-M5 (Backend):** Mobile đã ẩn tuyến & nút gửi đơn cho `principal` qua `canSubmitStaffLeave` (`auth_entities.dart:44`, `staff_payroll_routes.dart:413`). | **`DRIFT (Backend M5)`** |
| `GET` | `/hr/leave-requests/overview` | `hr_attendance_remote.dart:32` | `schoolHrRoutes.js:100` → `hrController.getLeaveOverview` | `admin, principal, hr` | Query: `year, date`. | `OK` |
| `PATCH` | `/hr/leave-requests/:id/review` | `principal_core_remote_source.dart:159` | `schoolHrRoutes.js:102` → `hrController.processLeaveRequest` | `admin, principal` | Body: `{approved: bool, rejectionReason?}`. | `OK` |
| `GET` | `/hr/my-leave-requests` | `staff_payroll_repository_impl.dart:34` | `schoolHrRoutes.js:99` → `hrController.getMyLeaveRequests` | 7 vai trò nhân sự | 50 đơn xin nghỉ cá nhân gần nhất. | `OK` |
| `GET` | `/hr/internal` | `hr_payroll_comms_remote.dart:30`, `principal_drilldown_repository_impl.dart:117` | `schoolHrRoutes.js:114` → `internalCommunicationController.overview` | `admin, principal, hr` | Query: `announcementPage?, timesheetPage?`. **Đã sửa phía Mobile (`HN-027-M3`):** `RoleNavRegistry.hrPayrollModules = [TenantModules.hr]` & `route_guard.dart:32` khóa chặt tab/route theo `hr` khớp backend `schoolAuthMiddleware.js:42`. | **`FIXED IN MOBILE` (`M3`)** |
| `POST` | `/hr/internal/announcements` | `hr_payroll_comms_remote.dart:42`, `principal_core_remote_source.dart:63` | `schoolHrRoutes.js:115` → `internalCommunicationController.sendAnnouncement` | `admin, principal, hr` | Module: `anyOf(notifications, hr)`. Gửi kèm `requestId` chống gửi đúp. | `OK` |
| `GET` | `/hr/internal/announcements/:id/receipts` | `principal_drilldown_repository_impl.dart:123` | `schoolHrRoutes.js:116` → `internalCommunicationController.getAnnouncementReceipts` | `admin, principal, hr` | Module: `anyOf(notifications, hr)`. | `OK` |
| `POST` | `/hr/internal/timesheets` | `hr_payroll_comms_remote.dart:62` | `schoolHrRoutes.js:118` → `internalCommunicationController.publishTimesheet` | `admin, hr` | Body: `{employeeId, period}`. | `OK` |
| `GET` | `/hr/internal/my-announcements` | `staff_timekeeping_repository_impl.dart:86` | `schoolHrRoutes.js:117` → `internalCommunicationController.myAnnouncements` | 7 vai trò nhân sự | Query: `page?`. Resp: `{data[], pagination}`. | `OK` |
| `GET` | `/hr/internal/my-timesheets` | `staff_timekeeping_repository_impl.dart:57` | `schoolHrRoutes.js:119` → `internalCommunicationController.myTimesheets` | 7 vai trò nhân sự | Query: `page?, period?`. Resp: `{data[], pagination}`. | `OK` |
| `PATCH` | `/hr/internal/timesheets/:id/respond` | `staff_timekeeping_repository_impl.dart:74` | `schoolHrRoutes.js:120` → `internalCommunicationController.respondTimesheet` | 7 vai trò nhân sự | Body: `{status: confirmed\|disputed, note?}`. | `OK` |
| `GET` | `/hr/audit` | `accounting_cashbook_datasource.dart:95`, `hr_payroll_comms_remote.dart:75`, `principal_modules_remote_source.dart:197` | `schoolHrRoutes.js:124` → `hrAuditController.list` | `admin, principal, hr, accountant` | Module: `none` (luôn mở tại `schoolAuthMiddleware.js:38`). Query: `category?, page`. | `OK` |
| `GET` | `/hr/audit/options` | `hr_payroll_comms_remote.dart:69` | `schoolHrRoutes.js:123` → `hrAuditController.options` | `admin, principal, hr, accountant` | Module: `none`. | `OK` |
| `GET` | `/hr/audit/:source/:id` | `hr_drilldown_remote.dart:24` | `schoolHrRoutes.js:125` → `hrAuditController.detail` | `admin, principal, hr, accountant` | Module: `none`. | `OK` |

---

## K. Guard & Gate Operations (`/guard` — `25` endpoints)
*Module Gate: `guard`.*

| Method | Path | Mobile Caller (`file:line`) | Backend Route & Handler (`file:line`) | Role Guard | Query / Body / Response Notes | Status |
|---|---|---|---|---|---|---|
| `GET` | `/guard/dashboard` | `guard_logs_safety_ops_mixin.dart:45`, `principal_modules_remote_source.dart:148` | `schoolGuardRoutes.js:22` → `getDashboard` | `guard, admin, principal` | Query: `date?`. | `OK` |
| `GET` | `/guard/students` | `guard_gate_ops_mixin.dart:94` | `schoolGuardRoutes.js:24` → `searchStudents` | `guard, admin, principal` | Query: `q`. Mobile đã ép `https://`-only cho `photoURL` (`guard_picker_photo_card.dart:16`). | **`FIXED IN MOBILE` (`M8`)** |
| `GET` | `/guard/gate-events` | `guard_gate_ops_mixin.dart:103` | `schoolGuardRoutes.js:25` → `listGateEvents` | `guard, admin, principal` | Query: `date?`. | `OK` |
| `POST` | `/guard/gate-events` | `guard_gate_ops_mixin.dart:117` | `schoolGuardRoutes.js:26` → `recordGateEvent` | `guard, admin, principal` | Hỗ trợ idempotency qua `clientEventId` (`guardController.js:145+`). | `OK` |
| `GET` | `/guard/visitors` | `guard_logs_safety_ops_mixin.dart:61` | `schoolGuardRoutes.js:27` → `listVisitors` | `guard, admin, principal` | Query: `date?`. | `OK` |
| `POST` | `/guard/visitors` | `guard_logs_safety_ops_mixin.dart:67` | `schoolGuardRoutes.js:28` → `createVisitor` | `guard, admin, principal` | Hỗ trợ idempotency qua `clientEventId`. | `OK` |
| `PATCH` | `/guard/visitors/:id/check-out` | `guard_logs_safety_ops_mixin.dart:87` | `schoolGuardRoutes.js:29` → `checkoutVisitor` | `guard, admin, principal` | Idempotent nếu khách đã check-out. | `OK` |
| `GET` | `/guard/incidents` | `guard_logs_safety_ops_mixin.dart:129`, `principal_modules_remote_source.dart:153` | `schoolGuardRoutes.js:32` → `listIncidents` | `guard, admin, principal` | Query: `status?, severity?`. | `OK` |
| `POST` | `/guard/incidents` | `guard_logs_safety_ops_mixin.dart:135` | `schoolGuardRoutes.js:33` → `createIncident` | `guard, admin, principal` | Hỗ trợ idempotency qua `clientEventId`. | `OK` |
| `PATCH` | `/guard/incidents/:id` | `guard_logs_safety_ops_mixin.dart:156`, `principal_modules_remote_source.dart:164` | `schoolGuardRoutes.js:34` → `updateIncident` | `guard, admin, principal` | Cập nhật trạng thái/xử lý sự cố. | `OK` |
| `PATCH` | `/guard/incidents/:id/acknowledge` | `principal_modules_remote_source.dart:158` | `schoolGuardRoutes.js:35` → `acknowledgeIncident` | `admin, principal` | Ban Giám hiệu tiếp nhận sự cố. | `OK` |
| `PATCH` | `/guard/incidents/:id/management-instruction` | `principal_drilldown_repository_impl.dart:35` | `schoolGuardRoutes.js:36` → `addManagementInstruction` | `admin, principal` | Thêm chỉ đạo xử lý từ Ban Giám hiệu. | `OK` |
| `GET` | `/guard/handovers` | `guard_logs_safety_ops_mixin.dart:164` | `schoolGuardRoutes.js:39` → `listHandovers` | `guard, admin, principal` | Query: `date?`. | `OK` |
| `POST` | `/guard/handovers` | `guard_logs_safety_ops_mixin.dart:175` | `schoolGuardRoutes.js:41` → `createHandover` | `guard, admin, principal` | Tạo biên bản bàn giao ca trực. | `OK` |
| `GET` | `/guard/receivers` | `guard_logs_safety_ops_mixin.dart:169` | `schoolGuardRoutes.js:40` → `listReceivers` | `guard, admin, principal` | Danh sách bảo vệ đủ điều kiện nhận ca. | `OK` |
| `PATCH` | `/guard/handovers/:id/accept` | `guard_logs_safety_ops_mixin.dart:189` | `schoolGuardRoutes.js:42` → `acceptHandover` | `guard, admin, principal` | Xác nhận nhận ca trực. | `OK` |
| `POST` | `/guard/qr/resolve` | `guard_gate_ops_mixin.dart:131` | `schoolGuardRoutes.js:45` → `resolveQrCode` | `guard, admin, principal` | Body: `{qrCode}`. | `OK` |
| `GET` | `/guard/deliveries` | `guard_logs_safety_ops_mixin.dart:98` | `schoolGuardRoutes.js:50` → `listSupplierDeliveries` | `guard, admin, principal` | Query: `date?`. | `OK` |
| `POST` | `/guard/deliveries` | `guard_logs_safety_ops_mixin.dart:104` | `schoolGuardRoutes.js:52` → `createSupplierDelivery` | `guard, admin, principal` | Hỗ trợ idempotency qua `clientEventId` (`guardController.js:848-867`). | `OK` |
| `GET` | `/guard/deliveries/expected-orders` | `guard_logs_safety_ops_mixin.dart:92` | `schoolGuardRoutes.js:51` → `listExpectedDeliveries` | `guard, admin, principal` | Danh sách đơn mua hàng (`ordered`) dự kiến giao. | `OK` |
| `PATCH` | `/guard/deliveries/:id/check-out` | `guard_logs_safety_ops_mixin.dart:123` | `schoolGuardRoutes.js:53` → `checkoutSupplierDelivery` | `guard, admin, principal` | Hoàn tất lượt giao hàng nhà cung cấp. | `OK` |
| `GET` | `/guard/emergency-mode` | `guard_logs_safety_ops_mixin.dart:17`, `principal_core_remote_source.dart:40` | `schoolGuardRoutes.js:56` → `getEmergencyMode` | `guard, admin, principal, teacher` | Trạng thái chế độ khẩn cấp đang bật hoặc `data: null`. | `OK` |
| `POST` | `/guard/emergency-mode` | `guard_logs_safety_ops_mixin.dart:25` | `schoolGuardRoutes.js:57` → `activateEmergencyMode` | `guard, admin, principal` | Body: `{level, title, instructions}`. Gửi thông báo toàn bộ nhân sự hoạt động. | `OK` |
| `PATCH` | `/guard/emergency-mode/:id/resolve` | `principal_core_remote_source.dart:47` | `schoolGuardRoutes.js:58` → `resolveEmergencyMode` | Route: `guard, admin, principal`; **Controller L973: chỉ `admin, principal`** | Body: `{resolutionNote}`. Mobile chỉ gọi từ `principal_ops` (`principal_core_remote_source.dart:47`), nên an toàn. | `OK` |
| `GET` | `/guard/reports` | `principal_modules_remote_source.dart:191` | `schoolGuardRoutes.js:59` → `getGuardReport` | `admin, principal` | Query: `startDate?, endDate?` (tối đa 92 ngày). | `OK` |

---

## L. Hằng số `ApiEndpoints` chưa dùng & Các hợp đồng Backend còn thiếu

### L.1. 22 hằng số trong `ApiEndpoints` chưa gọi từ Mobile (đều hợp lệ trên SaaS backend)
`publicMeta` (`/multi-school/public-meta`, L13), `systemCampuses` (`/system/campuses`, L14), `classroom` (`/classrooms/:id`, L24), `menuArchive` (`/nutrition/menus/:id/archive`, L60), `nutritionIngredient` (`/nutrition/ingredients/:id`, L67), `nutritionSupplier` (`/nutrition/suppliers/:id`, L76), `nutritionStaff` (`/nutrition/staff`, L79), `nutritionFinancialsDaily` (`/nutrition/financials/daily`, L92), `procurementSuppliers` (`/procurement/suppliers`, L100), `procurementOrders` (`/procurement/orders`, L101), `procurementOrderStatus` (`/procurement/orders/:id/status`, L102), `financeTuition` (`/finance/tuition`, L109), `tuitionByClass` (`/finance/tuition/class/:classroomId`, L113), `tuitionCancel` (`/finance/tuition/cancel/:id`, L114), `reportPublish` (`/reports/publish/:id`, L169), `timekeepingCheckIn` (`/timekeeping/check-in`, L174), `timekeepingRecalculate` (`/timekeeping/recalculate/:date`, L180), `hrStaffAccounts` (`/hr/staff-accounts`, L194), `hrEmployeesMergeDuplicates` (`/hr/employees/merge-duplicates`, L199), `guardStatus` (`/guard/status`, L231), `guardPickupOtp` (`/guard/pickup-otp`, L244), `guardPickupOtpVerify` (`/guard/pickup-otp/:id/verify`, L245).

### L.2. Các hợp đồng Backend hiện CHƯA tồn tại (`BLOCKED_EXTERNAL` — Mobile không dựng giả)
| Nhóm tính năng | Mã Issue | Hiện trạng Backend (`assembleSaasApp.js`) | Yêu cầu trước khi Mobile tích hợp |
|---|---|---|---|
| **Chat UGC Report & Block** | `HN-009` | Chưa có endpoint báo cáo tin nhắn/người dùng, chặn/bỏ chặn người dùng và hàng đợi kiểm duyệt moderator. | Bàn giao contract report/block/moderation queue (không làm gián đoạn cảnh báo khẩn của trường) — hoặc tắt module chat trước khi submit store. |
| **Session Refresh Token** | `HN-028` | Chỉ có JWT đơn (`POST /auth/login`, `POST /auth/logout` thu hồi `jti`); chưa có `POST /auth/refresh`. | Hợp đồng rotating refresh token & revocation policy. |
| **Push Notifications (FCM/APNS)** | `HN-028` | Chưa có endpoint đăng ký/thu hồi device push token. | Hợp đồng register/revoke token & generic lock-screen payload (không lộ PII trẻ). |
| **Realtime WebSocket / Socket.IO** | `HN-028` | Chưa có WebSocket gateway; chat dùng polling 10s–60s trung thực. | Hợp đồng auth WebSocket, reconnect & backpressure (nếu nâng cấp). |
| **Upload Ảnh Tổng quát** | `HN-028` | Chưa có endpoint tải ảnh kèm kiểm duyệt/lưu trữ cho mobile. | Hợp đồng signed upload, giới hạn kích thước/MIME, quét nội dung & chính sách lưu giữ. |
