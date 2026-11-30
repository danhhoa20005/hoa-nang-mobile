# 01 — Project Analysis

Ngày: 30/11/2026 · Repo `Loc5783/school-management-api` · nhánh nghiên cứu `Khoa` @ `e89df50` · nhánh làm việc `feature/flutter-mobile`.

## 1. Cấu trúc repository

| Thư mục | Nội dung |
|---|---|
| `backend/` | Express 5 + Mongoose (MongoDB), Jest tests. Entry `server.js` → `assembleSaasApp` (SaaS multi-tenant) hoặc legacy `app.js` khi `USE_LEGACY_APP=true`. |
| `backend/src/saas/` | App SaaS: `assembleSaasApp.js` (mount `/api/v1` + alias `/api`), routes `school*Routes.js`, middleware `schoolAuthMiddleware`, `rateLimiter`, `tenantFeatureGate`, `utils/saasMode.js`. |
| `backend/src/controllers`, `services`, `models/zone1..7` | Logic nghiệp vụ dùng chung giữa legacy và SaaS; model phân vùng (system/HR/school/finance/nutrition/procurement/reporting). |
| `frontend/` | React 19 + Vite; `src/api/*.js` (axios), `src/pages/*` (ParentPortal, DailyCare, PickupManagement, Messages…). |
| `local-lan-connector/` | Tiện ích kết nối thiết bị LAN (Hikvision). Mobile không dùng. |
| `mobile/` (mới) | Ứng dụng Flutter cho Phụ huynh & Giáo viên. |

## 2. Backend

- **Xác thực**: JWT HS256 (`saasJwt.js`), purpose `SCHOOL_USER_ACCESS`, payload `sub, role, tenantId, schoolCode, authVersion, tenantAuthVersion, jti`. `schoolAuthMiddleware` kiểm tra token, phiên bị thu hồi (logout ghi revoke theo `jti`), `authVersion` (đổi mật khẩu ⇒ token cũ vô hiệu), tenant tồn tại/active, chế độ bảo trì, module gate theo tenant (`MODULE_DISABLED_BY_SUPERADMIN`).
- **Đăng nhập**: `POST /auth/login {username,password,schoolCode?}`. Không có mã trường: tìm username toàn hệ thống; trùng ở nhiều trường ⇒ `401 SCHOOL_CODE_REQUIRED`. Có khóa tài khoản sau nhiều lần sai (`ACCOUNT_LOCKED`), tenant tạm ngưng (`TENANT_SUSPENDED`). Rate-limit `authLimiter`. Đăng ký công khai trả 403.
- **Vai trò**: `admin, principal, teacher, accountant, chef, guard, hr, parent` (+ platform admin). Kiểm tra bằng `roleCheck([...])` ở router.
- **Multi-tenant**: mọi truy vấn lọc `tenantId` lấy từ token (`tenantFilterService.buildTenantFilter`). Đọc chéo tenant ⇒ 404 (đã kiểm chứng).
- **Phạm vi dữ liệu**: `studentAccessService.canAccessStudent` (parent ⇒ `parentInfo.studentIds`; teacher ⇒ lớp được giao), `schoolDataAccessService.getTeacherClassroomIds` (homeroom, `teachers.teacherId`, phân công staffing). Admin/principal đọc toàn trường.
- **SAAS_MODE** (`saasMode.js`): phase1b (đọc lớp/học sinh) → 1c (điểm danh) → 1d (HR, chấm công) → 1e (tài chính, dinh dưỡng, thông báo, chat, đón trả, góp ý, ghi học sinh). Module ngoài mode ⇒ router `next('router')` ⇒ 404. `server.js` và `createProductionSaasApp` mặc định phase1e. `/health` trả chuỗi tĩnh `saas_phase1a` — không dùng để suy luận.
- **Thông báo**: bảng `Notification` (in-app), tạo khi đón trẻ được xác nhận/hoàn tác, care report gửi, announcement… Không có push/FCM, không có device registration. SSE chỉ cho sự kiện chấm công (`/timekeeping/live-stream`), không cho chat.
- **Chat**: hội thoại 1-1 parent–teacher theo `studentId`; chỉ mở được khi hai bên liên quan tới học sinh. REST + cursor `before`. Không realtime.
- **Bảo mật dữ liệu học sinh**: thông tin sức khỏe trả theo quyền; care report của lớp lọc `studentNotes` chỉ con của phụ huynh; tài chính parent chỉ đọc; ghi nhận thanh toán chỉ admin/accountant.

## 3. Frontend React (tham chiếu nghiệp vụ)

`ParentPortal.jsx`, `ParentCare.jsx`, `DailyCare.jsx`, `PickupManagement.jsx`, `AttendanceClassList.jsx`, `Messages.jsx`, `MyPayroll.jsx`, `MyStaffing.jsx`, `InternalNotices.jsx` xác nhận các luồng mobile tương ứng. `frontend/src/api/*.js` dùng cùng endpoint `/api/...` (alias), xác nhận payload.

## 4. Kiểm thử backend

Jest: `backend/tests/*.test.js` và `tests/saas/**` (chatScope, parentStudentScope, studentCore, nutrition…). Không có test cho `PUT /class-communication/care-reports` — đây là nơi phát hiện lỗi 500 (Gap #1).

## 5. Môi trường & kiểm chứng

- LAN `http://192.168.1.150:5001`: health 200, OpenAPI 200 (64 path, thiếu nhiều route). Không có tài khoản test được cấp ⇒ chưa gọi endpoint xác thực trên LAN; không ghi dữ liệu lên server dùng chung.
- Backend cục bộ cô lập: MongoDB riêng (`127.0.0.1:27091`, thư mục dữ liệu tạm), `SAAS_MODE=phase1e`, port 5055, dữ liệu **giả** từ `seedDemoFull.js` (2 tenant HOANANG-A/B, parent có 2 con ở 2 lớp, teacher/teacher2). Toàn bộ hợp đồng mobile được gọi thật trên môi trường này (xem `02_API_CONTRACT.md`).

## 6. Phát hiện chính

1. **Lỗi backend** `PUT /class-communication/care-reports` luôn 500 trong SaaS (tenantId ở cả `$set` và `$setOnInsert`). Đã sửa trên nhánh `fix/class-care-report-upsert` (commit `c53182e`), đã merge vào `feature/flutter-mobile`, đã kiểm chứng 200 + lọc note theo phụ huynh.
2. `POST /attendance/bulk` chỉ tạo bản ghi mới; cập nhật phải dùng `PUT /attendance/:id` ⇒ mobile tách diff và tổng hợp kết quả từng dòng.
3. `POST /hr/leave-requests` yêu cầu `employeeId` (lấy từ `/hr/my-leave-requests`).
4. Không có refresh token / push / realtime / upload media mobile ⇒ đăng nhập lại khi hết hạn, polling chat foreground, không hiển thị ảnh.
5. Phụ huynh xem đơn nghỉ theo `requesterId`, không theo liên kết hiện tại (mức thấp).
