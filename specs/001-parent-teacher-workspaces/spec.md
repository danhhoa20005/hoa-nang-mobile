# Feature Specification: Hoa Nắng Parent & Teacher Mobile Workspaces

**Feature Branch**: `001-parent-teacher-workspaces`

**Created**: 2026-12-05

**Status**: Approved

**Input**: User description: "Hoàn thiện toàn diện không gian ứng dụng di động Phụ huynh và Giáo viên trường Mầm non Hoa Nắng theo lộ trình 13 phần (116 đầu mục): xác thực & đổi tài khoản an toàn, trang chủ theo từng bé/lớp, hồ sơ & chuyển lớp, điểm danh, đơn xin nghỉ, sổ chăm sóc & sức khỏe/dị ứng, đón trả trẻ an toàn, học phí chỉ đọc, thực đơn & nhận suất ăn, chấm công/điều chỉnh công/lịch tuần/lương/nhiệm vụ của giáo viên, thông báo lớp & tin nhắn hai chiều."

## Clarifications

### Session 2026-12-05

- Q: How should the app behave when a parent attempts to cancel their own pending leave request on a school environment that has not enabled direct cancellation yet? → A: Require explicit confirmation showing child name, date range, and reason; if the school service reports the action is not enabled yet, keep the request unchanged and display a clear instruction to contact the class teacher, while refreshing immediately on conflict if already reviewed.
- Q: What authority do teachers and parents have over sensitive approvals, tuition payments, and official student identity fields? → A: Parents view official records and tuition invoices/receipts in strictly read-only mode (submitting profile edits or new pickers as formal review requests); teachers view student leave requests and personal payslips in strictly read-only mode (only school leadership approves leaves, and teachers edit only permitted non-civil-registry student fields).
- Q: How must personal student notes and multi-child/multi-classroom switching behave under slow or concurrent network conditions? → A: Switching the active child or classroom immediately cancels in-flight loads so previous child/class data never appears under the newly selected scope, and private care notes are strictly visible only to the linked parent of that exact child.
- Q: How must high-consequence school actions (child handover, undo handover, class attendance, daily care, health measurements, meal receipt) protect against accidental taps or dropped connections? → A: Every high-consequence write requires a human review/confirmation step before submission, never marks completion optimistically before school confirmation, and displays an explicit "outcome uncertain — reload to verify" notice if the connection times out mid-submission.
- Q: How are physical-device-only checks (screen-reader audio walkthroughs and live cellular/thermal frame profiling) recorded when automated verification runs without a USB-attached handset? → A: All layout, touch-target, contrast, localization, and functional checks run automatically on every build, while physical handset checks are tracked transparently as `DEVICE_ONLY` in the release handoff checklist rather than marked passed without hardware evidence.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Safe Daily Attendance, Leave & Child Pickup Handover (Priority: P1)

Parents of enrolled preschoolers track daily arrival/departure, submit or cancel pending leave requests, manage verified pickup contacts, and schedule daily pickups; classroom teachers record bulk/individual class attendance with preview, cross-check student leave requests, verify pickup identity (including 6-digit OTP or photo/ID check), record handovers, and undo mistaken handovers with a mandatory reason.

**Why this priority**: Physical child safety, accurate headcount, and verified guardian handover are the highest-consequence daily operations of a preschool.

**Independent Test**: Sign in as a multi-child parent (`0912000001`) to schedule a pickup and submit a leave request, then sign in as the homeroom teacher (`gv.hoanang`) to record attendance, verify the leave cross-check, and complete/undo a verified child handover.

**Acceptance Scenarios**:

1. **Given** a parent with two enrolled children, **When** the parent switches from Child A to Child B and schedules a pickup with an authorized picker, **Then** a confirmation summary naming Child B, the picker, date, and time is shown before submission, and the scheduled pickup appears in both the parent's schedule and Child B's classroom pickup roster.
2. **Given** a pending leave request created by the current parent, **When** the parent confirms cancellation, **Then** the request transitions to cancelled when supported by the school environment (or displays a clear contact-teacher notice if not yet enabled, and refreshes state if already reviewed).
3. **Given** a classroom teacher viewing today's pickup roster, **When** the teacher hands over a child via scheduled picker or 6-digit OTP, **Then** completion is blocked until identity verification is checked, past-date rosters remain strictly read-only, and undoing a completed handover requires a non-empty reason in a separate confirmation dialog.
4. **Given** a classroom teacher taking daily attendance, **When** the teacher marks all present, adjusts individual statuses/notes, and reviews the preview summary, **Then** unsaved changes warn before exit and any row-level error or timeout is surfaced without silently losing the draft.

---

### User Story 2 - Daily Care Book, Allergy Safety, Growth & Vaccination Tracking (Priority: P1)

Teachers see prominent student allergy/medical alerts before recording meals or daily care, submit class care reports and private per-student notes with preview, and record/delete monthly height-weight measurements and vaccination doses; parents read daily care timelines, private notes for their own child only, growth charts, and vaccination statuses.

**Why this priority**: Food-allergy awareness and transparent daily care communication directly protect child health and parent trust.

**Independent Test**: Sign in as `gv.hoanang` (`MGB3C`), verify crustacean-allergy warnings for `Nguyễn Minh Anh`, record a class care report plus two distinct private student notes and a growth/vaccination entry, then sign in as two different parents (`0912000001` and `0912000002`) to verify strict private-note isolation and updated health records.

**Acceptance Scenarios**:

1. **Given** a child with recorded food allergies (`Nguyễn Minh Anh` — crustaceans), **When** the teacher views Home, Class Roster, Care Book, or Class Menu, **Then** non-color-only warning badges (icon + text) highlight the allergy before care or meal confirmation.
2. **Given** a class care report containing private notes for Child 1 and Child 3, **When** Parent 1 views Child 1's Care Book, **Then** Parent 1 sees the shared class activities/meals/sleep/health summary and Child 1's private note, and never sees Child 3's private note.
3. **Given** a teacher entering monthly weight/height or a vaccination dose, **When** biologically implausible BMI (`< 5` or `> 80`), out-of-range dose (`< 1` or `> 20`), or vaccination date prior to birth date is entered, **Then** submission is blocked with clear validation feedback, and valid entries display a preview step before saving.

---

### User Story 3 - Published Menus, Class Meal Receipts & Read-Only Tuition Transparency (Priority: P2)

Parents inspect weekly/daily published menus with automatic dish-level allergy warnings for the selected child and review tuition invoices, period/status filters, fee breakdowns, adjustments, and payment receipts in read-only mode; teachers inspect daily class meal details (dishes, calories, allergic students, planned/delivered/received servings) and confirm meal-serving receipts with history.

**Why this priority**: Meal transparency and clear fee reconciliation eliminate daily parent-school misunderstandings while preserving strict financial and dietary controls.

**Independent Test**: Check parent menu for an unpublished week vs an empty day vs a published day containing shrimp for an allergic child; filter parent tuition by period and status confirming zero payment buttons; confirm class meal servings as teacher with preview.

**Acceptance Scenarios**:

1. **Given** a weekly menu still in draft or pending approval, **When** a parent opens Home or Weekly Menu, **Then** unapproved menu content is never exposed and the screen distinguishes between "menu not yet published" and "published day with no dishes".
2. **Given** a parent viewing Tuition, **When** filtering by billing period and payment status, **Then** total billed, paid, and remaining amounts update accurately, itemized receipts open cleanly, foreign invoices/receipts are rejected, and no payment or amount-edit action exists anywhere.
3. **Given** a teacher on Class Menu, **When** opening class day meal details or confirming meal receipt, **Then** affected allergic children are listed alongside dishes, meal-serving history is viewable by date, and receipt confirmation includes a review step and timeout recovery guidance.

---

### User Story 4 - Student Profiles, Transfer History & Reviewed Profile Change Requests (Priority: P2)

Parents view complete child profiles (school-verified enrollment, linked parent and emergency contacts, masked insurance code, health summary, and classroom transfer history) and submit/track profile change requests with `Old -> Proposed` field comparison and preview; teachers search class rosters, view parent contacts and monthly individual attendance, and add or update permitted student fields within their assigned classroom.

**Why this priority**: Keeps emergency contacts, medical notes, and enrollment records accurate without allowing unverified direct overwrites of official school registries.

**Independent Test**: Open Parent Student Profile to verify all 5 profile sections and submit a previewed profile change request; open Teacher Class Roster and Student Detail to verify masked health insurance reveal, monthly attendance sheet, and permission-gated student create/edit sheets.

**Acceptance Scenarios**:

1. **Given** a parent viewing their child's profile, **When** inspecting enrollment and submitting a change request, **Then** transfer history is shown chronologically, official fields cannot be overwritten directly, and the change-request list and form display `Old -> Proposed` values with a pre-submit preview.
2. **Given** a teacher viewing an assigned classroom, **When** adding a new student or editing permitted student fields, **Then** inputs are validated with a preview step before saving, and the add-student action is automatically hidden if the school disables the students module or denies create permission.

---

### User Story 5 - Class Announcements, Two-Way Messaging & Unified Notifications (Priority: P2)

Teachers compose previewed class announcements and message parents filtered or grouped by classroom; parents filter announcements by their selected child's class, jump directly to the same-day Care Book entry when available, chat two-way with teachers (including editing/deleting own messages and managing archived threads), and track synchronized unread notification counts.

**Why this priority**: Timely, organized communication prevents missed school notices and keeps parent-teacher conversations tied to the right child and class context.

**Independent Test**: Publish a class announcement on a date that also has a care report, verify the parent's same-day Care Book shortcut and class filter, send/edit/archive/unarchive chat messages from both roles, and verify unread badge synchronization.

**Acceptance Scenarios**:

1. **Given** a parent viewing Class Announcements, **When** an announcement falls on a date that has a recorded Care Book report for the selected child, **Then** the card offers direct actions to open that day's Care Book and to message the teacher.
2. **Given** a teacher or parent in Messages, **When** switching between Inbox and Archived views or filtering by child/class, **Then** archived threads can be restored to Inbox, own messages can be edited or deleted, and app-resume refreshes unread state cleanly.

---

### User Story 6 - Teacher Personal Workforce Operations & Role-Scoped Account Settings (Priority: P3)

Teachers manage their own daily timekeeping log, inspect single-day attendance discrepancies with a one-tap explanation shortcut, create/edit/submit/cancel timekeeping adjustment requests (`Old recorded time -> Proposed time`), navigate weekly schedules distinguishing primary teaching vs substitute shifts alongside school internal notices, respond to monthly timesheets, view masked payslips, submit personal leave, filter assigned tasks by status/priority, and customize theme/language/text size across grouped menu shortcuts.

**Why this priority**: Consolidates a teacher's daily administrative duties into the same mobile workspace without exposing management-only HR or payroll approval actions.

**Independent Test**: Sign in as `gv.hoanang`, open Menu (verifying 3 titled shortcut groups when expanded), inspect a timekeeping day detail, create/submit/cancel a draft adjustment, navigate weekly schedule shifts, filter tasks by urgent priority, and switch accounts to verify zero residual session state.

**Acceptance Scenarios**:

1. **Given** a teacher viewing Timekeeping, **When** tapping an incomplete workday or managing adjustment requests, **Then** the day-detail sheet offers a pre-filled explanation shortcut, draft/pending adjustments support edit/submit/cancel with version tracking, and approved/rejected adjustments hide mutation buttons.
2. **Given** a user signing out or switching from Parent 1 to Teacher to Parent 2, **When** the new session opens, **Then** all prior child selections, classroom selections, and unread counters from the previous account are completely wiped.

---

### Edge Cases

- **Rapid Multi-Child / Multi-Class Switching (`A -> B -> C -> A`)**: Slow network responses for Child B or Class B arriving after the user returns to A MUST be cancelled/ignored so stale data never overwrites active scope.
- **Zero Linked Children or Unassigned Teacher (`0` classrooms)**: Screens MUST render an explicit, friendly empty state explaining that no child or classroom is assigned yet, without firing malformed empty-ID requests.
- **Disabled School Feature Modules**: When a school disables a module (e.g., nutrition, finance, chat, students), corresponding navigation/home sections MUST hide or display a clear module-unavailable notice rather than crashing or looping on `403` errors.
- **Unsupported Administrative Roles on Mobile**: Signing in with a school admin or superadmin account MUST route immediately to `/unsupported` with guidance to use the web portal.
- **Mid-Write Timeout / Dropped Connectivity**: Submitting attendance, care reports, pickups, meal receipts, or profile requests during a connection drop MUST keep user-entered drafts intact, block duplicate double-tap writes, and surface a reload-to-verify prompt on timeout.
- **Small Screens & Extreme Font Scaling (`320dp` width + `200%` text scale + Dark Mode)**: Long Vietnamese names, badges, and filter bars MUST wrap or scroll cleanly with zero clipped text, zero `...` truncation on primary information, and `>= 48dp` tap targets.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST authenticate users with school-code support (auto-expanding the school-code input whenever a saved or required school code is present), password visibility toggle, and automatic session restoration, while routing unsupported admin roles to a dedicated notice screen.
- **FR-002**: System MUST isolate and wipe all in-memory child, classroom, and unread-badge state whenever a user logs out, expires, or switches accounts.
- **FR-003**: Parent workspace MUST provide a persistent child switcher (when `>= 2` children are linked) and an independent 6-section Home dashboard (unread notifications, today's attendance, today's care, today's published menu, tuition summary, recent announcements) where failure in one section never blocks the others.
- **FR-004**: Parent Student Profile MUST display 5 structured sections (basic identity with photo, school-verified enrollment details, linked parent and emergency contacts, health/allergy/vaccination summary, and classroom transfer history) alongside a workflow to submit and track profile change requests showing `Old -> Proposed` values and a pre-submit preview.
- **FR-005**: Parent Attendance & Leave MUST display monthly attendance calendars with status breakdowns and day details, allow submitting leave requests without duplicate submission, filter leave requests by status (including `Cancelled`) and month, and support confirmed cancellation of own `Pending` leave requests.
- **FR-006**: Parent Care Book & Health MUST display daily class care reports merged with the selected child's personal care report, strictly isolating private student notes to the owning child, and render growth charts, allergy alerts, and vaccination records (including dose, status, and facility).
- **FR-007**: Parent Pickups MUST list authorized pickers with school-verification badges and photos, guide parents to formal profile requests when adding a new unverified picker, confirm child identity/picker/time in a preview before scheduling a pickup, and allow cancelling only `Scheduled` pickups.
- **FR-008**: Parent Tuition MUST filter invoices by billing period and payment status, display total billed, paid, and remaining amounts, show fee breakdowns, adjustments, and payment receipts, reject unauthorized invoice/receipt access, and expose zero payment or edit actions.
- **FR-009**: Parent Weekly Menu MUST display only `Published` menus, clearly distinguish an unpublished week from a published day with no dishes, support weekday selection, and highlight dishes matching the selected child's recorded allergies using both icon and text.
- **FR-010**: Parent Announcements, Feedback, Notifications & Chat MUST filter announcements by the selected child's class (with pagination and a direct link to the same-day Care Book when present), allow submitting/tracking school feedback, synchronize unread notification badges, and support two-way teacher messaging with child filtering, own-message edit/delete, and Inbox/Archived restoration.
- **FR-011**: Teacher workspace MUST provide a persistent classroom switcher, a 3-group categorized Menu (`Classroom Work`, `Care & Meals`, `Personal Work & Profile` including Care History), an unassigned-teacher empty state when `0` classrooms are assigned, and a 6-slice Home dashboard with pinned allergy alerts.
- **FR-012**: Teacher Classroom Roster & Student Detail MUST support search, pagination, attendance status filters, per-student allergy/medical badges, masked health-insurance reveal, parent contact lookup, classroom transfer history, monthly individual attendance calendar, and permission-gated creation/editing of permitted student fields with preview.
- **FR-013**: Teacher Attendance MUST support date selection, one-tap mark-all-present, per-student status and note editing, unsaved-draft exit confirmation, pre-save summary preview, row-level partial error reporting, and read-only class leave cross-checking (`0` approve/reject controls).
- **FR-014**: Teacher Care Book & Health Recording MUST display class allergy alerts prior to care entry, require preview before saving class care reports or individual student notes, surface explicit unknown-outcome recovery on timeout, filter care history by date, and allow adding/deleting monthly height-weight records (validating BMI `5–80`) and vaccination doses (validating dose `1–20` and date `>= birthDate`) with preview and delete confirmation.
- **FR-015**: Teacher Pickup Handover MUST support date selection (enforcing read-only mode on past dates), 6-digit OTP issuance/verification preselected to the chosen student, mandatory identity/photo check before handover, absent-student conflict confirmation, and reason-required handover undo.
- **FR-016**: Teacher Class Menu & Meal Servings MUST display class dietary alerts first, weekday and serving-date selectors, a class day meal detail view (dishes, calories, affected allergic students, planned/delivered/received counts), previewed meal-receipt confirmation, and meal-serving history.
- **FR-017**: Teacher Class Announcements & Chat MUST provide announcement creation with preview and draft preservation on error, plus parent messaging with classroom filter/grouping, own-message edit/delete, and Inbox/Archived restoration.
- **FR-018**: Teacher Personal Workforce Operations MUST provide personal timekeeping logs with day-detail sheets and pre-filled explanation shortcuts, full timekeeping adjustment lifecycle (`Draft`, `Edit`, `Submit`, `Cancel` with old-vs-proposed time comparison), weekly schedules distinguishing primary vs substitute assignments alongside published internal notices, monthly timesheet confirmation/dispute, masked read-only payslips, previewed personal leave requests, and priority/status-filtered staff tasks.
- **FR-019**: Both workspaces MUST support bilingual Vietnamese/English switching, Light/Dark mode (defaulting to Light), adjustable text scaling, password change forcing re-authentication, and complete accessibility on `320dp` viewports at `200%` font scale with `>= 48dp` touch targets.
- **FR-020**: Mobile app MUST provide a Store-compliant new-version check and notification flow (throttled background check + manual check action in Account/Menu, semantic version comparison, non-blocking release-notes dialog with HTTPS release/store link, dismissible per version, and zero APK sideloading / `REQUEST_INSTALL_PACKAGES` permissions).

### Key Entities

- **Session & Tenant Scope**: Authenticated user identity, role, school tenant metadata, enabled module flags, and active child or classroom selection.
- **Student Profile & Health**: Student summary/detail, linked parents, emergency contact, authorized pickers, allergy items, growth measurements (`YYYY-MM`, weight, height, BMI), vaccination doses, and classroom transfer records.
- **Attendance & Leave Request**: Daily attendance status/times/notes per student, monthly summary counts, and student leave requests (`Pending`, `Approved`, `Rejected`, `Cancelled`) cross-referenced against daily attendance.
- **Daily Care & Nutrition**: Shared class care reports, isolated per-student private notes, weekly/daily menus (`Published` vs unapproved), class dietary alerts, and daily class meal-serving records.
- **Pickup & Tuition**: Scheduled/completed/cancelled pickup records, 6-digit OTP challenges, handover audit trail, and read-only student tuition invoices, fee line items, adjustments, payments, and receipts.
- **Teacher Workforce Records**: Daily clock-in/out records, versioned timekeeping adjustments (`Draft`, `Pending`, `Approved`, `Rejected`, `Cancelled`), weekly staffing/substitute shifts, monthly timesheets, masked payslips, personal leave requests, internal notices, and assigned tasks.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: `100%` of the 116 roadmap items across Parent and Teacher workspaces are implemented or explicitly documented under governed business/service boundaries with zero unaddressed specification gaps during convergence audit.
- **SC-002**: Switching between multiple children (`A -> B -> C -> A`) or classrooms (`Class A -> B -> A`) under simulated slow responses produces `0` instances of stale cross-child or cross-classroom data display, and account switching leaves `0` residual user records in memory.
- **SC-003**: `100%` of private student care notes, unauthorized invoice/receipt lookups, unapproved menus, and role-restricted actions (parent payment buttons, teacher student-leave approval buttons, school-admin mobile access) pass strict isolation checks with `0` data leaks or unauthorized controls.
- **SC-004**: `100%` of user-facing strings exist in synchronized Vietnamese and English localization catalogs (`0` hardcoded Vietnamese literals in production source), and `100%` of primary screens render without layout overflow at `320dp` width, Dark Mode, and `200%` text scale with `>= 48dp` interactive targets.
- **SC-005**: `100%` of automated verification suites (formatting, strict static analysis, architectural & security gates, structural metrics, unit/widget/linked-flow tests, `0.00%` diff visual golden baselines, and release package build) pass with `0` errors and `0` skipped tests.

## Assumptions

- Accounts for both parents and staff are provisioned by the school administration; self-registration on mobile is intentionally out of scope.
- Existing non-parent/non-teacher operational workspaces (`principal`, `accountant`, `hr`, `chef`, `guard`) remain intact and unaffected within the shared mobile application.
- School business dates operate in `Asia/Ho_Chi_Minh` (`UTC+7`) across all attendance, care, menu, pickup, and timekeeping workflows.
