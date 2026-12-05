# Phase 1 REST API & Role-Boundary Contracts

Base URL: `${API_BASE_URL}` (staging/live: `https://chaosin3d.io.vn/api/v1`) · Auth: `Authorization: Bearer <accessToken>` + server-enforced `tenantId` & `TenantModules`.

## 1. Shared Auth & Student Contracts
- `POST /auth/login` — `{ username, password, schoolCode? }`; handles `SCHOOL_CODE_REQUIRED`, `ACCOUNT_LOCKED`, `TENANT_SUSPENDED`.
- `GET /students` — Parent: linked children; Teacher: paginated class students (`classroomId`, `search`, `page`, `limit`).
- `POST /students` — `admin`, `principal`, `teacher` (`TEACHER_CREATE_FIELDS` + `classroomId`: `fullName`, `birthDate`, `gender`, optional `studentCode`, `healthInsuranceCode`, `bloodType`, `address`, `nationality`, `ethnicity`, `birthPlace`, `notes`, `parents`).
- `GET /students/:id` — Detailed profile, emergency contact, authorized pickers, allergies, growth & vaccination records (`parents` populated on staff scope; Parent profile falls back to authenticated parent when `parents` is omitted; `403/404` out of scope).
- `PUT /students/:id` — Teacher mutable subset (`TEACHER_MUTABLE`: `healthInsuranceCode`, `bloodType`, `notes`, `avatar`).
- `GET /students/:id/transfer-history` — Chronological classroom transfer records.
- `POST /students/:id/growth` & `DELETE /students/:id/growth/:recordId` — Teacher monthly height/weight upsert & delete.
- `POST /students/:id/vaccinations` & `DELETE /students/:id/vaccinations/:recordId` — Teacher vaccination add & delete.
- `GET/POST /student-profile-requests` & `PATCH /student-profile-requests/:id/cancel` — Parent reviewed profile change requests (`PARENT_CHANGE_FIELDS`).

## 2. Attendance, Leave, Care, Pickup, Nutrition & Tuition Contracts
- `GET /attendance/student/:id` · `GET /attendance/class/:id` · `POST /attendance/bulk` · `PUT /attendance/:id`
- `GET/POST /attendance/leave-requests` · `PATCH /attendance/leave-requests/:id/cancel` *(Parent cancel pending leave; mobile gracefully handles `404/405/501` until route is enabled on SaaS router, and refreshes list on `409`)*.
- `GET/PUT /class-communication/care-reports` · `GET/PUT /students/:id/daily-reports`
- `GET/POST /pickups` · `PATCH /pickups/:id/cancel` · `GET /pickups/class/:id` · `PATCH /pickups/:id/confirm` · `POST /pickups/teacher-handover` · `PATCH /pickups/:id/undo-confirm` · `POST /pickups/pickup-otp` · `POST /pickups/pickup-otp/:id/verify`
- `GET /nutrition/menus` · `GET /nutrition/servings/classroom/:id/dietary-alerts` · `GET /nutrition/servings/daily` · `GET /nutrition/servings/operations` · `PUT /nutrition/servings/operations/:classroomId/received`
- `GET /finance/tuition/student/:id` · `GET /finance/payment/invoice/:id` · `GET /finance/tuition/:id/adjustments` · `GET /finance/receipt/:paymentId` *(Parent strictly read-only)*.

## 3. Communication, Workforce & Version Check Contracts
- `GET/POST /class-communication/announcements` · `GET/POST /parent-feedback`
- `GET /notifications` · `PATCH /notifications/:id/read` · `PATCH /notifications/read-all`
- `GET/POST /chat/conversations` · `GET /chat/contacts` · `GET/POST/PATCH/DELETE /chat/conversations/:id/messages` · `PATCH /chat/conversations/:id/archive`
- `GET /timekeeping/my` · `POST /timekeeping/corrections` · `GET/POST /timekeeping/adjustments` · `PATCH /timekeeping/adjustments/:id` · `POST /timekeeping/adjustments/:id/submit` · `POST /timekeeping/adjustments/:id/cancel`
- `GET /timekeeping/staffing/my` · `GET /hr/internal/my-timesheets` · `PATCH /hr/internal/my-timesheets/:id/respond` · `GET /hr/internal/my-announcements` · `GET /hr/my-payroll` · `GET /hr/my-leave-requests` · `POST /hr/leave-requests` · `GET /reports/principal-tasks/mine` · `PATCH /reports/principal-tasks/:id/status`
- `GET https://api.github.com/repos/danhhoa20005/hoa-nang-mobile/releases/latest` — Public HTTPS release metadata check (Store-compliant link notification only; zero APK sideloading).
