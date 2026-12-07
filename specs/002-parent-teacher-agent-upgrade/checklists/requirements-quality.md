# Requirements Quality Checklist: Parent & Teacher Upgrade (`002-parent-teacher-agent-upgrade`)

**Purpose**: Reviewer-owned requirements-quality validation ("unit tests for requirements") covering data attribution, child safety, role boundaries, UX hierarchy, and accessibility before `/speckit-implement`.
**Created**: 2026-12-06
**Feature**: [spec.md](../spec.md) · [plan.md](../plan.md)

## Data Attribution & False-Safe Prevention

- [x] CHK001 - Are the display rules when personal care logs are absent vs when class care reports exist explicitly specified across all 10 `P01-A..P01-J` combinations? [Completeness, Spec §FR-002]
- [x] CHK002 - Does the specification explicitly forbid substituting `"No allergies"`, `"Unmarked"`, or `0` servings when student-detail, attendance, or daily-serving lookups fail? [Clarity, Spec §FR-007, §FR-015, §FR-017, §FR-020]
- [x] CHK003 - Are the exact preconditions for marking Teacher Home Care and Pickup checklist items complete quantified without relying on time-of-day or partial headcounts? [Measurability, Spec §FR-012]
- [x] CHK004 - Is the rule for advancing dashboard `lastUpdated` timestamps defined when partial section refreshes fail? [Consistency, Spec §FR-023]

## Role Boundaries, Capabilities & Privacy

- [x] CHK005 - Are all 4 `(attendance, reports)` module combinations (`ON/ON`, `ON/OFF`, `OFF/ON`, `OFF/OFF`) defined with explicit API and navigation boundaries? [Coverage, Spec §FR-013]
- [x] CHK006 - Is the client behavior specified when `PATCH /attendance/leave-requests/:id/cancel` or chat moderation routes are absent on the server? [Edge Case, Spec §FR-005, §FR-024]
- [x] CHK007 - Are masking requirements consistent for health-insurance identifiers across both Student Profile and Profile Change Request history/diff screens? [Consistency, Spec §FR-009]
- [x] CHK008 - Are OTP display, non-persistence, and log-redaction constraints explicitly bounded for Parent pickup notifications? [Completeness, Spec §FR-006]

## UX Hierarchy, Performance & Accessibility

- [x] CHK009 - Are the target group counts and non-duplication rules specified for Parent Home quick access (`4–6`), Parent Menu (`5` groups), Teacher Home quick actions (`<= 6`), and Teacher Menu (`4` groups)? [Clarity, Spec §FR-003, §FR-011, §FR-014, §FR-021]
- [x] CHK010 - Are list-virtualization, item-keying, and rebuild-isolation requirements specified for `35`-student classrooms and `60`-day care histories? [Measurability, Spec §FR-004, §FR-016, §FR-022, §SC-003]
- [x] CHK011 - Are WCAG AA contrast thresholds (`>= 4.5:1` normal text, `>= 3.0:1` large text), `>= 48dp` touch targets, and `320dp + 200%` soft-keyboard scroll behaviors quantified? [Measurability, Spec §FR-022, §SC-004]
- [x] CHK012 - Are all `12` cross-role linked scenarios (`E2E-01..E2E-12`) and before/after visual evidence deliverables traceable to measurable success criteria? [Traceability, Spec §FR-023, §FR-024, §SC-005, §SC-006]

## Notes

- Reviewed and verified `12/12` `[x]` against `spec.md`, `plan.md`, `data-model.md`, and `contracts/rest-api-and-capability-matrix.md`. `/speckit-implement` treats this file as a read-only gate.
