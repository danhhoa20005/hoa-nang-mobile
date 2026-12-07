# Feature Specification: Parent & Teacher Comprehensive Audit, Bugfix & UX Upgrade (32 Items)

**Feature Branch**: `002-parent-teacher-agent-upgrade`

**Created**: 2026-12-06

**Status**: Approved for Planning

**Input**: Comprehensive 32-item Parent & Teacher upgrade specification (`HOA_NANG_PARENT_TEACHER_AGENT_UPGRADE_SPEC.md`: `PT-01..PT-08`, `P-01..P-12`, `T-01..T-12`) audited against baseline `9a56586` (`main` `77a1b7d`).

## Clarifications

### Session 2026-12-06

- Q: When only a shared class care report exists for today and no personal care log has been recorded for the selected child, how should Parent Home display the four care categories? (`P-01`) → A: Personal slots MUST display an explicit "not yet recorded for this child" state without copying class-wide text into personal slots; class-wide content renders in a separate section explicitly labeled as shared class information, while any private note for the selected child appears prominently above the summary grid.
- Q: How should the Parent Leave Requests screen handle cancelling a pending leave request when the school server has not yet exposed a student-leave cancellation endpoint? (`P-06`, `PT-07`) → A: Gate the cancel button behind an explicit server-capability flag (disabled by default until the server route exists), hide non-working cancel buttons so no unsupported request is sent, display clear guidance to contact the homeroom teacher or school office, and document the server route under external dependencies.
- Q: How should Teacher Home determine Care checklist completion, Pickup checklist completion, and Attendance progress when the optional `reports` module is turned off? (`T-01`, `T-02`) → A: Mark the Care checklist item done only when a server-confirmed class care report exists for today's school date (labeling it specifically as class-report submission rather than claiming all individual children are done); mark Pickup done only when class size > 0, unmarked attendance is 0, at least 1 child attended, and 0 children remain waiting; and compute Attendance headcount/progress directly from authorized attendance and student-list records whenever `attendance` is enabled, even if `reports` is disabled.
- Q: How should the app behave when an allergy, attendance, or meal-count lookup fails or when only a subset of dashboard sections refreshes successfully? (`P-08`, `T-03`, `T-04`, `T-10`, `PT-04`) → A: Never display "No allergies", "Not yet marked", or `0` servings when the underlying lookup failed or its module is disabled—surface an unverified/error warning with a retry action instead; advance the dashboard's global last-updated timestamp only when all enabled sections succeed, and surface inline stale/retry notices on any section whose refresh failed.
- Q: How should unbuilt server capabilities (push notifications, chat report/block moderation, auth refresh tokens, chat/care realtime sockets, child photo uploads, and dedicated student event calendars) be handled? (`T-11`, `PT-07`) → A: Do not build mock controls, simulated delays, or unsupported client requests; preserve existing verified behaviors and document each external dependency with its owner and exit criteria (`BLOCKED_EXTERNAL`).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Verified Care Attribution, Honest Teacher Checklist & Independent Attendance Progress (Priority: P1) 🎯 MVP

Parents viewing Home and Care Book see a strict distinction between their own child's personal daily care log and shared class-wide care notes (`P-01`), while Teachers viewing Home see a verified class-care checklist status, accurate pickup completion that accounts for unmarked students (`T-01`), and live attendance headcount progress even when the school disables the separate reporting module (`T-02`, `PT-04`).

**Why this priority**: Eliminates the three highest-risk static business-logic defects (`P-01`, `T-01`, `T-02`) and prevents parents or teachers from acting on fabricated or misattributed child-care, attendance, or handover states.

**Independent Test**: Simulate all 10 `P-01` data/error/switch combinations (`P01-A..P01-J`), Teacher Home care/pickup checklist states, and all 4 `(attendance, reports)` module combinations (`ON/ON`, `ON/OFF`, `OFF/ON`, `OFF/OFF`).

**Acceptance Scenarios**:

1. **Given** a class care report says the class ate well while the selected child's personal care log says the child skipped lunch (`P01-A`), **When** the parent opens Home, **Then** the child's personal meal slot shows "skipped lunch", the private note (if any) appears above the grid, and the class-wide meal note appears separately under an explicit shared-class label.
2. **Given** only a shared class care report exists (`P01-B`) or one of the two care sources fails (`P01-D`, `P01-E`), **When** the parent views Home or switches rapidly from Child A to Child B (`P01-F`), **Then** personal slots never borrow class text, the failing source shows an independent unverified/retry notice without hiding the healthy source, and zero frames show Child A's data under Child B.
3. **Given** a teacher opens Home before vs after submitting today's class care report, or when 1 student has departed while 24 students remain unmarked (`T-01`), **When** viewing the daily checklist or returning to Home from Care/Attendance/Pickup, **Then** the care item updates to reflect the server-saved class report, pickup is not marked complete while students remain unmarked, and failed/loading slices show "unverified" rather than false completion counts.
4. **Given** a school enables `attendance` while disabling `reports` (`T-02`), **When** the teacher opens Home, **Then** attendance headcount and checklist progress load from authorized attendance/student sources without calling forbidden reporting endpoints; conversely, when `attendance` is disabled and `reports` is enabled, the overview remains read-only without linking to a blocked attendance screen.

---

### User Story 2 - Streamlined Parent Home, Accurate Care Timeline, Monthly Attendance & Capability-Aware Leave (Priority: P1)

Parents experience a compact, action-prioritized Home screen that distinguishes school arrival from confirmed pickup departure (`P-02`, `P-03`), a Care Book with date-accurate progress headers and personal-first ordering (`P-04`), a clear monthly attendance calendar linked to same-day Care Book entries (`P-05`), and a reviewed leave-request flow that respects real server capabilities (`P-06`).

**Why this priority**: Directly upgrades the primary daily parent workflows, reduces unnecessary scrolling, and eliminates misleading progress labels and unsupported leave-cancellation requests.

**Independent Test**: Exercise Parent Home layout & child/profile navigation with 1 and 2+ children, Care Book date filters (`Today`, `Yesterday`, `Pick date`, `History`, `?date=`), monthly attendance day-detail sheets, and leave creation/capability-gated list views.

**Acceptance Scenarios**:

1. **Given** a parent with one or multiple children opens Home (`P-02`, `P-03`), **When** viewing the top fold on a standard phone (`360–430dp`), **Then** the compact child header shows child, class, and campus with both child-switching and profile-opening access, the status hero distinguishes "arrived at school" from server-confirmed "picked up", the 4 care slots render in a responsive `2x2` grid (collapsing to 1 column at large text scales), overdue tuition surfaces higher only when payment is due, and quick access is curated to 4–6 non-duplicate items.
2. **Given** a parent opens Care Book when today has no entry or selects a historical date (`P-04`), **When** viewing the timeline, **Then** today defaults to an honest empty state with a one-tap history toggle (never labeling yesterday's entry as today), progress headers name the exact date being viewed and count personal vs class records accurately, personal logs/notes appear above shared class reports, and `?date=` filters persist cleanly across child switches.
3. **Given** a parent inspects the monthly attendance calendar (`P-05`) or submits/views student leave requests (`P-06`), **When** tapping future/weekend cells or submitting a leave form, **Then** future/weekend dates are distinguished from unmarked school days, past/today cells offer a direct link to that day's Care Book, leave submission shows a confirmation preview before sending, and pending requests show school-contact cancellation guidance unless server cancel capability is enabled.

---

### User Story 3 - Allergy-Safe Parent Pickup, Menu, Health, Tuition, Profile, Comms & 5-Group Menu (Priority: P1)

Parents manage child pickups and view OTP notifications safely (`P-07`), check daily/weekly menus and health charts that never mask failed allergy lookups as "safe" (`P-08`), review period-prioritized read-only tuition (`P-09`), submit masked profile change requests (`P-10`), read class-scoped announcements/messages without disabled-module leaks (`P-11`), and browse a clean 5-group Parent Menu (`P-12`).

**Why this priority**: Protects child allergy and handover safety (`P0`) while unifying navigation, privacy masking, and read-only financial clarity across all remaining Parent screens.

**Independent Test**: Test pickup history & OTP notification detail sheet, simulated student-allergy fetch failure on Weekly Menu, health daily summary + month-fallback growth labels, strict non-negative tuition validation, masked health-insurance diffs, notification child-scope switching, and the 5-group Parent Menu.

**Acceptance Scenarios**:

1. **Given** a parent opens Pickups or taps an incoming OTP pickup notification (`P-07`), **When** viewing the screen, **Then** today's pickup schedule/handover status and scheduling CTA appear ahead of recent handover history and verified pickers, completed handovers display server-confirmed time, picker, verifier, and confirmation note, and tapping an active OTP notification opens its detail sheet for the right child rather than losing the code.
2. **Given** a parent opens Weekly Menu when the child's allergy profile fails to load or the student module is disabled (`P-08`), **When** viewing dishes, **Then** the screen displays a non-dismissible unverified-allergy warning with retry (never claiming "no allergies"), defaults to today's weekday when covered, and on Student Health separates today's health note, growth (with `YYYY-MM` fallback labels), vaccinations, and allergies.
3. **Given** a parent views Tuition (`P-09`), Profile & Change Requests (`P-10`), Announcements/Chat/Notifications (`P-11`), or Menu (`P-12`), **When** navigating across modules, **Then** malformed/negative tuition numbers are rejected rather than coerced to `0`, health insurance numbers remain masked in change-request history, disabled `chat`/`daily_care`/`profile_requests` modules never leak buttons or background calls, tapping a child-specific notification switches to that child, and Parent Menu renders 5 structured non-empty groups without duplicating bottom tabs in the quick rail.

---

### User Story 4 - Action-First Teacher Home, Safe Roster, Fast 35-Student Attendance & Leave Cross-Check (Priority: P1)

Teachers open a flat, task-prioritized Home screen with pinned unverified-aware allergy alerts and unified headcount metrics (`T-03`), filter class rosters with separate error banners (`T-04`), mark attendance for 25–35 students quickly with search, unmarked filtering, and persistent bulk-draft undo (`T-05`), and cross-check approved student leaves against daily attendance without unauthorized approval buttons (`T-06`).

**Why this priority**: Directly accelerates daily classroom safety and attendance workflows for homeroom and assistant teachers while preserving strict role boundaries.

**Independent Test**: Verify Teacher Home refresh-failure allergy banner & curated 6-item class quick actions, roster `dietaryFailure` vs `attendanceFailure` separation, 35-student attendance search/filter/bulk-undo/save completeness, and approved-leave attendance mismatch callouts.

**Acceptance Scenarios**:

1. **Given** a teacher opens Home (`T-03`) or Class Roster (`T-04`), **When** the allergy refresh fails or `attendance` is disabled, **Then** a prominent allergy load/stale warning appears (never a green "0 allergies" banner), Home combines arrived/late/absent/unmarked headcount with a separate departed badge and max 6 class quick actions, Roster prioritizes Class Attendance over Add Student, and Student Detail surfaces safety alerts, emergency contacts, and recent attendance ahead of secondary metadata.
2. **Given** a teacher marks attendance for a 35-student class (`T-05`), **When** filtering by "Unmarked" or searching a student, applying bulk mark-present, undoing bulk draft, or scrolling before saving, **Then** compact `>= 48dp` row cards rebuild individually by student key, bulk mark-present shows exact affected unmarked count `(N)` with an inline Undo Draft control, and saving submits all 35 students' changes without dropping offscreen rows.
3. **Given** a principal has approved a student's leave covering today while daily attendance is still unmarked or mismatched (`T-06`), **When** the teacher opens Student Leave Requests, **Then** the card highlights the attendance cross-check discrepancy with a shortcut to Class Attendance (refreshing upon return), distinguishes attendance-load errors from unmarked state, and exposes zero approve/reject buttons.

---

### User Story 5 - Quick-Template Care, Direct Student Logs, Clear Pickup Counts, Safe Meal Counts & 4-Group Teacher Menu (Priority: P1)

Teachers enter class and individual care notes faster using optional bilingual quick-insert chips without fake defaults (`T-07`), jump straight from Student Detail into that child's personal daily log with full identity and allergy context (`T-08`), verify pickup counts and full guardian identities cleanly on narrow screens (`T-09`), inspect meal servings without masking missing counts or allergy errors (`T-10`), see explicit announcement audience & message delivery states (`T-11`), and navigate a 4-group Teacher Menu that prioritizes classroom work (`T-12`).

**Why this priority**: Eliminates P0/P1 safety blind spots in Teacher Care, Pickup Handover, and Meal Servings while fixing the Teacher Menu ordering defect.

**Independent Test**: Test quick-chip insertion/editing (`0` default "Normal" text), deep-linking `/teacher/care?studentId=` from Student Detail, Teacher Pickup stat-strip vs filter-chip parity and separated Undo layout, null meal-count & allergy-error handling on `ClassDayMealDetailSheet`, announcement audience preview, and 4-group Teacher Menu ordering.

**Acceptance Scenarios**:

1. **Given** a teacher opens Class Care (`T-07`) or jumps from Student Detail to a child's personal care log (`T-08`), **When** tapping quick-insert chips or viewing an unverified allergy source, **Then** fields start empty (never defaulting to "Normal"), tapped chips append editable text within the 1,000-char limit, disabled/unverified allergy sources show a neutral manual-check reminder, and the personal log sheet opens directly for the targeted student displaying name, student code, class, date, child-specific allergies, and server saved timestamp/author.
2. **Given** a teacher opens Pickup Handover (`T-09`) or Class Menu & Meal Detail (`T-10`), **When** unmarked students exist or allergy/meal-count lookups fail/return null, **Then** Pickup stat-strip labels and counts align transparently with filter chips, full guardian name + relationship render without truncation, Undo is visually separated from primary Handover, and `ClassDayMealDetailSheet` surfaces allergy load errors and unknown/`—` meal counts instead of `0`.
3. **Given** a teacher posts a class announcement (`T-11`) or opens Teacher Menu (`T-12`), **When** viewing the form or Menu tab, **Then** the announcement form states the target class and parent audience before preview/send, chat threads distinguish sending/sent/unknown/failed states honestly, and Teacher Menu presents classroom and care shortcuts first across 4 clear groups (`Classroom Work`, `Care & Nutrition`, `Personal Work`, `Account`) with unambiguous student-vs-staff labels.

---

### User Story 6 - Cross-Cutting Scope Guards, WCAG AA Contrast, Sliver Virtualization, 12 Linked E2E Flows & Handoff Evidence (Priority: P2)

Both workspaces enforce consistent scope/module guards on deep links and Menu search (`PT-02`), meet `>= 4.5:1` WCAG AA text contrast and keyboard-safe bottom-sheet scrolling (`PT-03`), virtualize long care/student lists (`PT-06`), pass all 12 cross-role linked scenarios (`E2E-01..E2E-12`, `PT-05`), and ship with complete before/after visual evidence and transparent external-blocker documentation (`PT-01`, `PT-07`, `PT-08`).

**Why this priority**: Locks in end-to-end reliability, accessibility, performance on 35-student / 60-day lists, and verifiable release documentation.

**Independent Test**: Run WCAG contrast assertions, keyboard-inset bottom-sheet tests at `320dp + 200%` text scale, 60-day / 35-student sliver scroll tests, all 12 `E2E-01..E2E-12` linked tests, full 5-gate + golden suite, and inspect before/after screenshots + `PARENT_TEACHER_UPGRADE_REPORT.md`.

**Acceptance Scenarios**:

1. **Given** cold deep links to `/parent/menu`, `/teacher/menu`, or `/parent/pickups/new` while child/classroom selectors are loading, empty, or disabled (`PT-02`), **When** the route builds or the user searches in Menu, **Then** scope wrappers render proper loading/empty/retry states without firing unscoped queries, module gates match route guards `1:1`, and Menu search finds shell-tab destinations (`Care Book`, `Pickup`, `Messages`).
2. **Given** Light/Dark themes and `320dp` viewports at `200%` font scale with an open soft keyboard (`PT-03`, `PT-06`), **When** measuring contrast and opening note sheets or scrolling 60 care days / 35 students, **Then** floating input labels and navigation badges meet `>= 4.5:1` contrast, note sheets scroll without bottom overflow, long care/student lists build lazily with stable item keys and student-named screen-reader labels, and typing in class care fields does not rebuild all 35 student rows.
3. **Given** the complete Parent ↔ Teacher workflow matrix (`PT-05`, `PT-08`), **When** running automated verification, **Then** all 12 linked scenarios (`E2E-01..E2E-12`), all 5 quality gates, and updated golden/before-after screenshots pass with zero errors, and `docs/handoff/PARENT_TEACHER_UPGRADE_REPORT.md` records honest statuses (`VERIFIED_FIXED`, `ALREADY_FIXED`, `BLOCKED_EXTERNAL`, `DEVICE_ONLY`).

---

### Edge Cases

- Parent linked to a child not yet assigned to any classroom (`classroomId` empty) still receives personal daily care reports on Home and Care Book without triggering `400` class-report errors (`P01-C`).
- Records saved near midnight `00:00–06:59` `Asia/Ho_Chi_Minh` (`UTC+7`) resolve to the exact school calendar day rather than drifting to the previous UTC date (`P-01`, `P-04`, `T-01`).
- Partial dashboard refresh failure keeps prior same-scope section content visible with an inline stale/retry notice while withholding advancement of the global `lastUpdated` label (`PT-04`).
- Multi-child notification tap (`metadata.studentId`) switches active child context before opening the destination screen (`P-11`, `P-07`).
- Class with `0` enrolled students, `100%` absent students, or remaining unmarked students never reports Pickup Handover as "Done" (`T-01`).
- Typing in any of the 4 class care text fields on a 35-student class does not trigger widget rebuilds across the 35 student rows below (`PT-06`).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001 (`PT-01`)**: Baseline commit, clean working tree, existing specifications, module/route matrices, and before-upgrade visual snapshots MUST be recorded prior to code modifications without destructive git operations.
- **FR-002 (`P-01`)**: Parent Home MUST fetch and model personal student daily care reports and shared classroom care reports independently, prioritize personal logs per category without filling missing personal categories from class reports, surface child-specific private notes above the summary grid, label shared class content explicitly, and isolate per-source loading/error/retry states across all `P01-A..P01-J` cases.
- **FR-003 (`P-02`, `P-03`)**: Parent Home MUST present a compact child/class/campus selector (supporting both child switching and profile access for `1` or `>= 2` children), distinguish arrival at school from server-confirmed pickup departure, display a responsive `2x2`-to-`1-col` care grid, elevate due tuition only when actionable, and curate quick access to `4–6` non-duplicate items.
- **FR-004 (`P-04`)**: Parent Care Book MUST default to today's view with `Today / Yesterday / Pick Date / History` filters, display date-accurate progress labels separating personal vs class entries, render personal notes/reports above shared class reports, preserve valid `?date=` filters across child switches, and virtualize day items lazily.
- **FR-005 (`P-05`, `P-06`)**: Parent Attendance MUST distinguish future and Sunday cells from unmarked past/today school days and provide a same-day Care Book shortcut; Parent Leave Requests MUST require a pre-submit review sheet, preserve session drafts on error, and gate pending-leave cancellation behind an explicit server capability flag (`false` while backend route is absent, showing school-contact guidance instead of firing unsupported `PATCH` calls).
- **FR-006 (`P-07`)**: Parent Pickups MUST order Today's Schedule/Handover Status and Schedule-Pickup CTA ahead of recent multi-day Handover History and Verified Pickers, display server-confirmed handover time/picker/verifier/note, gate profile-request navigation by module availability, and open OTP notification details cleanly without logging or persisting OTP codes.
- **FR-007 (`P-08`)**: Parent Weekly Menu MUST track child-allergy load state explicitly—rendering a non-dismissible unverified-allergy warning with retry whenever student-detail lookup fails or is module-disabled—and default to today's weekday when covered; Student Health MUST surface today's health log independently and fall back to `YYYY-MM` period labels on growth points lacking exact dates.
- **FR-008 (`P-09`)**: Parent Tuition MUST reject negative or malformed monetary fields with explicit unverified/error states (`TuitionReceipt` nullable totals preserved rather than coerced to `0`), guard against rapid child-switch races with generation counters, format billing-period chips cleanly, default to the most relevant active/due period, and remain strictly read-only.
- **FR-009 (`P-10`)**: Parent Student Profile & Change Requests MUST mask health insurance numbers consistently across history/diff views, gate change-request entry points by module availability, and provide status filtering plus reviewer/timestamp metadata on submitted requests.
- **FR-010 (`P-11`)**: Parent Announcements, Notifications & Chat MUST gate background care-date lookups and teacher-chat CTAs by `daily_care` and `chat` module flags, group announcements clearly, synchronize selected child on child-scoped notification taps, and prioritize unread/active-child conversations.
- **FR-011 (`P-12`)**: Parent Menu MUST organize shortcuts into 5 non-empty domain groups (`Child Information`, `Daily Life & Learning`, `Finance`, `Communication & Support`, `Account`) without duplicating bottom-navigation tabs in the quick rail.
- **FR-012 (`T-01`)**: Teacher Home Checklist MUST compute Care completion from server-confirmed today's class care report (labeled as class report submission), compute Pickup completion from roster-verified counts requiring `unmarkedCount == 0` and `presentCount > 0`, treat loading/failed slices as unverified rather than done/todo, and auto-refresh upon returning to Home from child routes or sibling tabs.
- **FR-013 (`T-02`)**: Teacher Home Attendance overview and checklist MUST operate independently when `attendance` is enabled and `reports` is disabled by reading authorized attendance and student-count endpoints without calling `/reports/*`, and MUST render read-only without attendance navigation when `attendance` is disabled and `reports` is enabled.
- **FR-014 (`T-03`)**: Teacher Home MUST use a compact, flat task-oriented header, keep dietary alerts pinned directly below class selection (surfacing stale/load failures even when prior count was `0`), combine arrived/late/absent/unmarked headcount with a separate departed indicator, curate quick actions to at most `6` classroom workflows, and label pending student leaves as attendance cross-check items rather than teacher approvals.
- **FR-015 (`T-04`)**: Teacher Class Roster & Student Detail MUST track `dietaryFailure` and `attendanceFailure` independently, hide attendance stat counts when `attendance` is disabled, style Class Attendance as primary and Add Student as secondary, and order Student Detail with safety alerts, emergency contacts, and recent attendance ahead of secondary profile/growth sections.
- **FR-016 (`T-05`)**: Teacher Attendance MUST provide student name/code search and status filters (including `Unmarked`), compact `>= 48dp` student row cards with individual per-student rebuild scoping and `ValueKey(studentId)`, bulk mark-present displaying affected unmarked count `(N)` with persistent inline Undo Draft, and full-class save integrity regardless of active search/filter or scroll offset.
- **FR-017 (`T-06`)**: Teacher Student Leave Requests MUST surface attendance-load errors honestly (never reporting failed attendance lookup as "Unmarked"), highlight approved leaves covering today whose attendance is unmarked or mismatched with a direct Class Attendance shortcut, provide month filtering, and expose zero approve/reject controls.
- **FR-018 (`T-07`, `T-08`)**: Teacher Care & Personal Student Logs MUST provide optional bilingual quick-insert chips (separate class vs personal phrasing, zero default "Normal" values), display neutral manual-verification reminders when allergy module/data is unavailable, support direct `/teacher/care?studentId=` deep-linking from Student Detail into that child's personal log sheet (showing name, code, class, date, child allergies, and server saved metadata), and refresh Teacher Home upon return.
- **FR-019 (`T-09`)**: Teacher Pickup Handover MUST align top stat-strip labels/counts with roster filter chips (surfacing `Unmarked` count when `> 0`), display full scheduled picker name and relationship without ambiguous truncation, visually separate Undo from primary Handover actions, and prevent narrow-screen header clipping.
- **FR-020 (`T-10`)**: Teacher Nutrition & Meal Detail MUST surface `dietaryAlertsFailure` prominently inside `ClassDayMealDetailSheet`, preserve nullable/unverified planned/cooked/recommended serving counts (`int?` rendered as `'—'` rather than `0`) alongside explicit daily-detail error banners, and treat `NetworkFailure` identically to `TimeoutFailure` for unknown meal-receipt writes.
- **FR-021 (`T-11`, `T-12`)**: Teacher Announcement Form MUST state target classroom and parent audience prior to preview/submission; Chat threads MUST distinguish sending, sent, unknown, and failed states without fake moderation controls; and Teacher Menu MUST display 4 structured groups (`Classroom Work`, `Care & Nutrition`, `Personal Work`, `Account`) immediately by default with unambiguous student-vs-staff labels.
- **FR-022 (`PT-02`, `PT-03`, `PT-06`)**: Shared navigation and UI MUST wrap `ParentMenuPage`/`TeacherMenuPage`/`CreatePickupPage` in proper child/class scopes, include shell-tab destinations in Menu search, align quick-action module gates `1:1` with `RouteGuard`, upgrade Light floating-label and nav-badge colors to `>= 4.5:1` WCAG AA contrast, make note bottom sheets scroll safely above soft keyboards, virtualize `TeacherCareStudentsSection` with `SliverList.builder` + `ValueKey(student.id)` + rebuild isolation, and include student names in per-row action semantics.
- **FR-023 (`PT-04`, `PT-05`)**: Dashboard `lastUpdated` timestamps MUST advance only when all enabled slices succeed (retaining per-slice failure/stale notices on partial failure), and automated linked-flow tests MUST deterministically verify all 12 cross-role scenarios (`E2E-01..E2E-12`).
- **FR-024 (`PT-07`, `PT-08`)**: External blockers (`FCM/APNs`, `Chat moderation`, `Leave cancel route`, `Refresh token / Chat realtime`, `Child media upload`, `Student academic calendar`) MUST be verified against HEAD and documented without mock production code, alongside updated golden/before-after screenshots and `docs/handoff/PARENT_TEACHER_UPGRADE_REPORT.md`.

### Key Entities

- **Personal vs Class Care Summary (`TodayPersonalCare`, `TodayClassCare`)**: Distinct daily care records per school `dateKey` separating child-specific structured entries (`meals`, `sleep`, `activities`, `health`, `recordedByName`, `sentAt`) from shared classroom entries and child-isolated `privateNote`.
- **Today Pickup & Attendance Status (`TodayPickupStatus`, `TodayCareOverview`, `ClassOverview`)**: Verified daily arrival, handover confirmation (`confirmedAt`, `pickerName`, `confirmedByName`), class care submission status (`hasSentClassReport`), and module-aware attendance headcount (`hasExactHeadcount`, `unmarkedCount`).
- **Allergy & Serving Verification State**: Explicit load/failure tracking (`childAllergiesStatus`, `childAllergiesFailure`, `dietaryFailure`, nullable serving counts) distinguishing "verified empty" from "failed/unverified".

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: `100%` of the 32 specification items (`PT-01..PT-08`, `P-01..P-12`, `T-01..T-12`) reach an honest, evidence-backed terminal status (`VERIFIED_FIXED`, `ALREADY_FIXED`, or `BLOCKED_EXTERNAL` with zero unresolved mobile defects) verified by `/speckit-converge`.
- **SC-002**: `0` instances of false-safe state fabrication occur across Parent and Teacher screens—specifically `0` class care values shown as personal child values (`P01-A..P01-J`), `0` failed allergy lookups shown as "no allergies", `0` failed/null meal counts shown as `0`, `0` unmarked rosters shown as pickup-complete, and `0` partial refresh failures advancing global `lastUpdated`.
- **SC-003**: Primary daily workflows require at most `1–2` taps from Home to reach Attendance, Care Book, or Pickup, Home quick-access grids contain at most `6` non-duplicate actions, and marking attendance or care for a `35`-student class / `60`-day care history scrolls lazily with per-item keys and zero offscreen data loss.
- **SC-004**: `100%` of foreground/background text and badge pairs in Light and Dark themes meet WCAG AA contrast (`>= 4.5:1` normal text, `>= 3.0:1` large text), `100%` of interactive targets measure `>= 48dp`, and `0` layout/keyboard overflows occur at `320dp` width and `200%` text scaling across synchronized Vietnamese and English catalogs.
- **SC-005**: All `12` cross-role linked flows (`E2E-01..E2E-12`) and `100%` of repository quality gates (formatting, L10n parity, strict static analysis, Clean Architecture & Zero-Cubit check, structural quality ratchet, unit/widget/linked tests, and intentionally reviewed golden baselines) exit `0`.
- **SC-006**: Complete before-and-after UI screenshots for upgraded Parent and Teacher screens and a comprehensive `docs/handoff/PARENT_TEACHER_UPGRADE_REPORT.md` are produced using synthetic test fixtures only (`0` PII).

## Assumptions

- Backend files under `backend/` remain read-only per repository governance (`HOA_NANG_PARENT_TEACHER_AGENT_UPGRADE_SPEC.md` §1.3 #4); all server-missing routes are handled gracefully via capability flags and documented under `BLOCKED_EXTERNAL`.
- Existing 5-tab bottom navigation structure (`RoleNavRegistry`) and the other 5 operational staff roles (`principal`, `accountant`, `hr`, `chef`, `guard`) remain unchanged and regression-free.
