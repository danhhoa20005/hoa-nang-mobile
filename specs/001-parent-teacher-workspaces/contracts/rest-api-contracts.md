# Phase 1 REST API & Role-Boundary Contracts

Base URL: `${API_BASE_URL}` (staging/live: `https://chaosin3d.io.vn/api/v1`) · Auth: `Authorization: Bearer <accessToken>` + server-enforced `tenantId` & `TenantModules`.

## 1. Shared Auth & Student Contracts
- `POST /auth/login` — `{ username, password, schoolCode? }`; handles `SCHOOL_CODE_REQUIRED`, `ACCOUNT_LOCKED`, `TENANT_SUSPENDED`.
- `GET /students` — Parent: linked children; Teacher: paginated class students (`classroomId`, `search`, `page`, `limit`).
- `POST /students` — Teacher only (`TEACHER_CREATE_FIELDS`: `classroomId`, `fullName`, `birthDate`, `gender`, optional `address`, `notes`).
- `GET /students/:id` — Detailed profile, parents, emergency contact, authorized pickers, allergies, growth & vaccination records (`403/404` out of scope).
- `PUT /students/:id` — Teacher only (`TEACHER_MUTABLE`: `healthInsuranceCode`, `bloodType`, `notes`).
- `GET /students/:id/transfer-history` — Chronological classroom transfer records.
- `POST /students/:id/growth-records` & `DELETE /students/:id/growth-records/:recordId` — Teacher monthly height/weight upsert & delete.
- `POST /students/:id/vaccinations` & `DELETE /students/:id/vaccinations/:recordId` — Teacher vaccination add & delete.
- `GET/POST /student-profile-change-requests` — Parent reviewed profile change requests (`PARENT_CHANGE_FIELDS`).

## 2. Attendance, Leave, Care, Pickup, Nutrition & Tuition Contracts
- `GET /attendance/student/:id` · `GET /attendance/class/:id` · `POST /attendance/bulk` · `PUT /attendance/:id`
- `GET/POST /attendance/leave-requests` · `PATCH /attendance/leave-requests/:id/cancel` *(Parent cancel pending leave; mobile gracefully handles `404/405/501` until route is enabled on backend `schoolAttendanceRoutes.js`, and refreshes on `409`)*.
- `GET/PUT /class-communication/care-reports` · `GET/PUT /students/:id/daily-reports`
- `GET/POST /pickups` · `PATCH /pickups/:id/cancel` · `GET /pickups/class-roster/:id` · `PATCH /pickups/:id/confirm` · `POST /pickups/direct-handover` · `POST /pickups/:id/undo-handover` · `POST /pickups/pickup-otp` · `POST /pickups/pickup-otp/:id/verify`
- `GET /nutrition/menus` · `GET /nutrition/classrooms/:id/dietary-alerts` · `GET /nutrition/meal-servings` · `PATCH /nutrition/meal-servings/:id/confirm`
- `GET /finance/tuition/student/:id` · `GET /finance/payment/invoice/:id` · `GET /finance/adjustments/invoice/:id` · `GET /finance/receipt/:paymentId` *(Parent strictly read-only)*.

## 3. Communication & Teacher Workforce Contracts
- `GET/POST /class-communication/announcements` · `GET/POST /parent-feedback`
- `GET /notifications` · `PATCH /notifications/:id/read` · `PATCH /notifications/read-all`
- `GET/POST /chat/conversations` · `GET /chat/contacts` · `GET/POST/PATCH/DELETE /chat/conversations/:id/messages` · `PATCH /chat/conversations/:id/archive`
- `GET /timekeeping/me` · `POST /timekeeping/corrections` · `GET/POST /timekeeping/adjustments` · `PATCH /timekeeping/adjustments/:id` · `PATCH /timekeeping/adjustments/:id/submit` · `PATCH /timekeeping/adjustments/:id/cancel`
- `GET /hr/my-staffing` · `GET /hr/internal/my-timesheets` · `PATCH /hr/internal/my-timesheets/:id/respond` · `GET /hr/internal/my-announcements` · `GET /hr/my-payroll` · `GET /hr/my-leave-requests` · `POST /hr/leave-requests` · `GET /reports/principal-tasks` · `PATCH /reports/principal-tasks/:id/status`
