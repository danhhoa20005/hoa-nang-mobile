# REST API & External Capability Matrix (`002-parent-teacher-agent-upgrade`)

Base URL: `${API_BASE_URL}` (`https://chaosin3d.io.vn/api/v1`) · Read-only backend governance (`0` backend modifications).

## 1. Authorized Endpoints Used by Upgraded Parent & Teacher Flows

| Feature Slice | Endpoint & Method | Module Gate | Usage in Upgrade |
|---|---|---|---|
| `P-01`, `P-04`, `P-08` | `GET /students/:id/daily-reports` | `students` | Personal daily care log (`meals`, `sleep`, `activities`, `health`, `sentAt`, `recordedByName`) for `ParentHome`, `ParentCareBookPage`, and `StudentHealthPage` today's health card |
| `P-01`, `P-04`, `T-01`, `T-07` | `GET /class-communication/care-reports?classroomId=:id` | `daily_care` | Shared classroom care report + child-filtered `studentNotes` (`ParentHome`, `ParentCareBookPage`) and verified `hasSentClassReport` (`TeacherHome`) |
| `P-02`, `P-07`, `T-01`, `T-09` | `GET /pickups?studentId=:id&pickupDate=:date` · `GET /pickups/class/:id?pickupDate=:date` | `pickups` | `ParentHome` confirmed handover status (`TodayPickupStatus`), `ParentPickupPage` recent multi-day history, and `TeacherHome` roster-partitioned `PickupOverview` |
| `T-02` | `GET /attendance/class/:id?date=:date` + `GET /students?classroomId=:id&page=1&limit=1` | `attendance` (+ `students` optional) | `TeacherHome` attendance headcount & checklist when `attendance=ON, reports=OFF` (zero calls to `/reports/*`) |
| `P-08`, `T-03`, `T-04`, `T-10` | `GET /students/:id` · `GET /nutrition/servings/classroom/:id/dietary-alerts` | `students` / `nutrition` | Explicit allergy verification; failures surface `childAllergiesFailure` / `dietaryFailure` / `dietaryAlertsFailure` |
| `T-10` | `GET /nutrition/servings/daily?classroomId=:id&date=:date` · `PUT /nutrition/servings/operations/:id/received` | `nutrition` | Nullable `plannedAtCook`/`cookedCount`/`recommendedServings` (`—` when null) and `TimeoutFailure \|\| NetworkFailure` unknown-write safety |

## 2. Verified `BLOCKED_EXTERNAL` Capabilities at HEAD (`PT-07`, `P-06`, `T-11`)

| Capability | Backend Status at `9a56586` | Mobile Behavior Enforced | Owner & Exit Criteria |
|---|---|---|---|
| **Cancel Pending Student Leave** (`PATCH /attendance/leave-requests/:id/cancel`) | Route absent in `schoolAttendanceRoutes.js` (`501`/`404`) | `canCancelPendingLeave = false` hides Cancel CTA on `ParentLeaveRequestsPage` and shows teacher/school contact guidance (`0` unsupported `PATCH` calls) | Backend: mount `PATCH /leave-requests/:id/cancel` for `parent` (`requesterId == req.user._id && status === 'pending'`) |
| **Push Notifications (FCM / APNs)** | `0` push token routes/SDKs | In-app `NotificationsBloc` + `UnreadBadgesBloc` refresh on resume; zero mock push code | Backend + DevOps (`HN-028`): token register/revoke + PII-redacted lock-screen payload |
| **Chat Report / Block / Moderation** | `0` report/block routes in `schoolChatRoutes.js` | Honest `ChatSafetyDialog` + `Archive`; zero fake moderation buttons | Backend + Product/Legal (`HN-009`): UGC moderation queue + block API or v1 scope decision |
| **Auth Refresh Token & Chat/Care/Pickup Realtime** | `0` refresh-token routes; SSE limited to staff Hikvision timekeeping | Bearer token + `401` revocation + pull-to-refresh/resume sync; zero artificial `Future.delayed` sync | Backend (`HN-028`): OpenAPI contract + staging rollout |
| **Child Photo / Media Upload & Student Event Calendar** | `0` care/chat media upload or student calendar routes | Text-only notice (`dailyCareMediaNotice`); teacher shift schedule strictly separated from student calendar | Product + Backend + DPO (`HN-028` / `HN-017`) |
