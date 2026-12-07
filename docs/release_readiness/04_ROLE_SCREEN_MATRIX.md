# 04 — MA TRẬN VAI TRÒ, MÀN HÌNH & BOTTOM SHEET (`68` PAGES + `109` SHEETS)

**Ngày kiểm kê:** `2026-12-07` (`v0.2.0+2`)  
**Phạm vi:** Toàn bộ `68` tệp `*_page.dart` (`69` lớp Widget trang, do `nutrition_menu_page.dart` chứa cả `ParentMenuPage` và `TeacherMenuPage`), **`109` tệp Bottom Sheet** (`lib/features/*/presentation/widgets/*sheet*.dart` + khung lõi `lucian_bottom_sheet.dart`) và **`6` tệp Dialog** (`app_dialogs.dart`, `lucian_confirm_dialog.dart`, `chat_safety_dialog.dart`, `app_update_dialog.dart`, v.v.) trên **`28` feature modules** và **`83` BLoCs (`0` Cubits)**.  
**Nguồn sự thật điều hướng & cổng phân hệ:** `lib/app/navigation/role_nav_registry.dart` (`RoleNavRegistry`), `lib/app/router/route_guard.dart`, `lib/app/router/app_router.dart`, `lib/app/router/feature_routes.dart` và `lib/features/settings/presentation/widgets/facebook_menu_catalog.dart`.

---

## 1. Tổng quan Kiến trúc Shell & Phân quyền Điều hướng (`HN-019`)

| Vai trò (`UserRole`) | Prefix | Số tab gốc (`RoleNavRegistry`) | Quy tắc ẩn tab theo `enabledModules` & Fallback | Cách ly đặc biệt |
|---|---|---|---|---|
| **Phụ huynh (`parent`)** | `/parent` | 5 (`Home`, `Sổ bé`, `Đón trẻ`, `Tin nhắn`, `Menu`) | Ẩn `Sổ bé` (`daily_care`), `Đón trẻ` (`pickups`), `Tin nhắn` (`chat`); luôn giữ `Menu` làm fallback cuối | `UnreadBadgesBloc` gắn chuông thông báo + badge tab `Tin nhắn` |
| **Giáo viên (`teacher`)** | `/teacher` | 5 (`Hôm nay`, `Lớp học`, `Chăm sóc`, `Tin nhắn`, `Menu`) | Ẩn `Lớp học` (`students`), `Chăm sóc` (`daily_care`), `Tin nhắn` (`chat`); luôn giữ `Menu` | `UnreadBadgesBloc` gắn chuông + badge `Tin nhắn`; chặn gọi học phí phụ huynh |
| **Hiệu trưởng / Phó HT (`principal`)** | `/principal` | 5 (`Tổng quan`, `Phê duyệt`, `Điều hành`, `Báo cáo`, `Menu`) | Mỗi tab gắn nhóm `anyOf` tương ứng (`principalApprovalsModules`, `principalOperationsModules`, `principalReportsModules`) | `vice_principal` bị ẩn `finance`/`payroll` từ server; ẩn tạo đơn nghỉ cá nhân (`canSubmitStaffLeave=false`) |
| **Kế toán (`accountant`)** | `/accountant` | 5 (`Tổng quan`, `Học phí`, `Thu chi`, `Sổ quỹ`, `Menu`) | `Home`/`Học phí`/`Sổ quỹ` cần `finance`; `Thu chi` cần `anyOf(finance, hr)` | Toàn bộ 6 tác vụ chi/thu tiền ghim `Idempotency-Key` theo phiên modal |
| **Bếp / Dinh dưỡng (`chef`)** | `/chef` | 5 (`Hôm nay`, `Thực đơn`, `An toàn bếp`, `Nhiệm vụ`, `Menu`) | `Hôm nay`/`Thực đơn` cần `nutrition`; `An toàn bếp` cần `anyOf(nutrition, procurement)`; `Nhiệm vụ` cần `reports` | `/chef/tasks` là tab gốc thứ 4 (không đăng ký trùng ở root navigator) |
| **Nhân sự (`hr`)** | `/hr` | 5 (`Nhân sự`, `Phân công`, `Chấm công`, `Lương & NB`, `Menu`) | `Home` (`hr\|accounts`), `Phân công` (`hr\|classrooms\|students`), `Chấm công` (`timekeeping\|hr`), **`Lương & NB` (`[hr]` — sửa `HN-027-M3`)** | Phiếu lương cá nhân đặt tại `/hr/my-payroll` để tránh trùng tab `/hr/payroll` |
| **Bảo vệ cổng (`guard` — Security)** | `/guard` | 5 (`Trực cổng`, `Đón trả`, `Khách`, `An ninh`, `Menu`) | `Home`/`Khách`/`An ninh` cần `guard`; `Đón trả` cần `anyOf(guard, pickups)` | Chặn gửi giải trình bù công (`canSubmitTimekeepingCorrection=false`) |
| **Nhân viên Hỗ trợ (`guard` + `isNonSecuritySupportStaff`)** | `/guard` | **2 (`Không gian`, `Menu`)** | Ẩn hoàn toàn 3 tab an ninh (`Đón trả`, `Khách`, `An ninh`) ở `RoleNavRegistry`, `route_guard` và `FacebookQuickRailCatalog` | `GuardHomePage` dựng `GuardSupportHomeView`; deep link vào `/guard/gate`, `/guard/logs`, `/guard/safety` bị redirect về `/guard/home` |

*(Ghi chú thêm: Hệ thống có 2 màn hình bảo vệ cấp router không thuộc `*_page.dart` là `ModuleUnavailableView` tại `/module-unavailable` và `GoRouter.errorBuilder` cho tuyến không tồn tại.)*

---

## 2. Nhóm A — Xác thực, Pháp lý Công khai & Dùng chung (`18` tệp Page)

| # | Tệp Page & Lớp Widget | Route(s) | Vai trò | Cổng Module (`RoleNavRegistry` / `route_guard`) | Sheet chính | Trạng thái hỗ trợ | Độ phủ Test tiêu biểu |
|---|---|---|---|---|---|---|---|
| 1 | `auth/.../splash_page.dart` (`SplashPage`) | `/` | Public / Auth unknown | Không | — | Loading, restore error + retry, bỏ delay giả 450ms | `di_and_router_test.dart`, `golden_screens_test.dart` |
| 2 | `auth/.../onboarding_page.dart` (`OnboardingPage`) | `/onboarding` | Public (lần đầu) & Menu xem lại | Không | — | 3 bước, reduced motion, skip/complete | `onboarding_and_login_validation_test.dart`, `golden_onboarding_test.dart` |
| 3 | `auth/.../login_page.dart` (`LoginPage`) | `/login` | Public | Không | Hộp thoại hỗ trợ (`LoginLegalFooter`) | Form validation, show/hide password, autofill, haptic, pre-login Privacy/Terms/Support | `login_page_test.dart`, `privacy_legal_ux_test.dart`, `golden_screens_test.dart` |
| 4 | `auth/.../unsupported_role_page.dart` (`UnsupportedRolePage`) | `/unsupported` | Vai trò không hỗ trợ (vd. `superadmin`) | Không | — | Thông báo dùng bản Web, nút đăng xuất an toàn | `route_guard_test.dart`, `auth_bloc_test.dart` |
| 5 | `auth/.../change_password_page.dart` (`ChangePasswordPage`) | `/account/password` | Tất cả 7 vai trò | Không | — | Validation mật khẩu, submitting, success/error | `change_password_bloc_test.dart` |
| 6 | `settings/.../privacy_page.dart` (`PrivacyPage`) | `/privacy`, `/<role>/privacy` | **Public (trước login) + 7 vai trò** | Không | — | 5 mục quyền riêng tư/dữ liệu/xóa TK + thẻ URL HTTPS chính thức (`LucianCopyButton`) | `privacy_legal_ux_test.dart`, `route_guard_test.dart` |
| 7 | `settings/.../terms_page.dart` (`TermsPage`) *(Mới Wave 1)* | `/terms`, `/<role>/terms` | **Public (trước login) + 7 vai trò** | Không | — | Điều khoản TK trường cấp, quy tắc chat, **miễn trừ y tế (`GPL-06`)**, hỗ trợ | `privacy_legal_ux_test.dart`, `route_guard_test.dart` |
| 8 | `settings/.../account_page.dart` (`AccountPage`) | `/<role>/account` (Tab Menu) | Tất cả 7 vai trò + Support | Luôn hiển thị (`isMenuFallback: true`) | — | Facebook Menu (tìm kiếm lối tắt, quick rail lọc theo `RoleNavRegistry`, theme, ngôn ngữ vi/en, haptic, Privacy/Terms, logout) | `account_page_test.dart`, `golden_menu_screen_test.dart` |
| 9 | `settings/.../brand_kit_page.dart` (`BrandKitPage`) | `/brand-kit` (`kDebugMode` only) | Chỉ chế độ Debug | Không (bị chặn trên Release) | — | Gallery token & mascot Green & Sunshine | `golden_screens_test.dart`, `route_guard_test.dart` |
| 10 | `personal_profile/.../personal_profile_page.dart` (`PersonalProfilePage`) | `/account/profile` | Tất cả 7 vai trò | Không | — | Loading, error, hiển thị hồ sơ cá nhân/gia đình/nhân sự/con liên kết (`HN-027-M2`) | `personal_profile_test.dart`, `personal_profile_role_school_test.dart` |
| 11 | `personal_profile/.../personal_profile_edit_page.dart` (`PersonalProfileEditPage`) | `/account/profile/edit` | Tất cả 7 vai trò | Không | — | Chỉnh sửa trường cho phép, chặn sửa trường pháp lý HR khi không có quyền, unsaved guard | `personal_profile_test.dart`, `personal_profile_mapper_contract_test.dart` |
| 12 | `notifications/.../notifications_page.dart` (`NotificationsPage`) | `/<role>/notifications` (7 tuyến) | Tất cả 7 vai trò | `notifications` | — | Loading, empty, phân nhóm ngày, đọc 1/đọc tất cả, đồng bộ `UnreadBadgesBloc` | `notifications_page_test.dart`, `notifications_bloc_test.dart`, `notifications_date_grouping_test.dart` |
| 13 | `announcements/.../announcements_page.dart` (`AnnouncementsPage`) | `/parent/announcements`, `/teacher/announcements`, `/principal/announcements` | Parent, Teacher, Principal | `anyOf(daily_care, chat, notifications)` | — | Loading, empty, filter theo lớp, refresh | `announcements_pages_test.dart`, `announcements_bloc_test.dart` |
| 14 | `announcements/.../announcement_form_page.dart` (`AnnouncementFormPage`) | `/teacher/announcements/new`, `/principal/announcements/new` | Teacher, Principal | `anyOf(daily_care, chat, notifications)` | `announcement_preview_sheet.dart` | Soạn thông báo, xem trước trước khi gửi, submitting, error | `announcements_preview_and_principal_test.dart`, `announcements_pages_test.dart` |
| 15 | `chat/.../conversations_page.dart` (`ConversationsPage`) | `/parent/messages`, `/teacher/messages` | Parent, Teacher | `chat` | `chat_safety_dialog.dart` | Loading, empty, tìm kiếm, lưu trữ hội thoại thật (`PATCH .../archive`), đồng bộ `UnreadBadgesBloc` | `chat_pages_test.dart`, `conversations_bloc_test.dart` |
| 16 | `chat/.../chat_contacts_page.dart` (`ChatContactsPage`) | `/parent/contacts`, `/teacher/contacts` | Parent, Teacher | `chat` | — | Tìm kiếm liên hệ server-side, mở/tạo hội thoại | `chat_pages_test.dart`, `chat_repository_impl_test.dart` |
| 17 | `chat/.../chat_thread_page.dart` (`ChatThreadPage`) | `/parent/messages/:conversationId`, `/teacher/messages/:conversationId` | Parent, Teacher | `chat` | `chat_safety_dialog.dart` | Phân tách ngày, polling 10s–60s, gửi/sửa/xóa tin nhắn của mình, đánh dấu đã đọc, lưu trữ & hướng dẫn an toàn | `chat_thread_bloc_test.dart`, `chat_date_separator_test.dart`, `chat_pages_test.dart` |
| 18 | `nutrition/.../nutrition_menu_page.dart` (`ParentMenuPage`, `TeacherMenuPage`) | `/parent/menu`, `/teacher/menu` | Parent, Teacher | `nutrition` | `meal_receipt_sheet.dart` (GV xác nhận nhận suất ăn) | Thực đơn tuần, cảnh báo dị ứng lớp/bé, lịch sử & nhận suất ăn | `nutrition_menu_page_test.dart`, `nutrition_allergy_safety_test.dart`, `nutrition_bloc_test.dart` |

---

## 3. Nhóm B — Màn hình riêng của Phụ huynh (`15` tệp Page)

| # | Tệp Page & Lớp Widget | Route(s) | Vai trò | Cổng Module | Sheet chính | Trạng thái hỗ trợ | Độ phủ Test tiêu biểu |
|---|---|---|---|---|---|---|---|
| 19 | `parent_home/.../parent_home_page.dart` (`ParentHomePage`) | `/parent/home` | Parent | Không (Home gốc) | — | Chọn bé (`ChildSelector`), trạng thái điểm danh khớp chặt ngày hôm nay (`HN-024`), nhật ký, học phí, thực đơn, thông báo, `LastUpdatedLabel` | `parent_home_page_test.dart`, `parent_home_unverified_state_test.dart`, `parent_home_mapper_safety_test.dart`, `golden_home_screens_test.dart` |
| 20 | `daily_care/.../parent_care_book_page.dart` (`ParentCareBookPage`) | `/parent/care` | Parent | `daily_care` | — | Timeline chăm sóc ngày (ăn/ngủ/sức khỏe/hoạt động), đổi bé hủy request cũ, empty/stale | `parent_care_book_page_test.dart`, `parent_care_bloc_test.dart` |
| 21 | `pickups/.../parent_pickup_page.dart` (`ParentPickupPage`) | `/parent/pickup` | Parent | `pickups` | — | Danh sách yêu cầu đón, trạng thái xác minh, hủy đón theo quyền, empty/error | `parent_pickup_page_test.dart`, `parent_pickup_bloc_test.dart` |
| 22 | `pickups/.../create_pickup_page.dart` (`CreatePickupPage`) | `/parent/pickups/new` | Parent | `pickups` | `pickup_review_sheet.dart` | Chọn người đón ủy quyền/nhập mới, review xác nhận trước gửi, anti-double-submit | `create_pickup_review_test.dart`, `create_pickup_bloc_test.dart` |
| 23 | `attendance/.../parent_attendance_page.dart` (`ParentAttendancePage`) | `/parent/attendance` | Parent | `attendance` | — | Lịch sử điểm danh theo tháng, tổng hợp đi học/nghỉ có phép/không phép, nút xin nghỉ | `attendance_pages_widget_test.dart`, `parent_attendance_bloc_test.dart`, `parent_attendance_upgrades_test.dart` |
| 24 | `leave_requests/.../parent_leave_requests_page.dart` (`ParentLeaveRequestsPage`) | `/parent/leave-requests` | Parent | `attendance` | — | Danh sách đơn xin nghỉ của bé, bộ lọc trạng thái, empty/error | `leave_requests_pages_test.dart`, `parent_leave_filter_test.dart`, `leave_requests_bloc_test.dart` |
| 25 | `leave_requests/.../leave_request_form_page.dart` (`LeaveRequestFormPage`) | `/parent/leave-requests/new` | Parent | `attendance` | — | Chọn ngày từ–đến, lý do, validation, submitting | `leave_requests_pages_test.dart`, `leave_requests_bloc_test.dart` |
| 26 | `health/.../student_health_page.dart` (`StudentHealthPage`) | `/parent/health` | Parent | `students` | — | Biểu đồ tăng trưởng cân nặng/chiều cao, dị ứng, lịch sử đo mới nhất | `student_health_page_test.dart`, `growth_chart_card_test.dart`, `health_latest_date_test.dart` |
| 27 | `health/.../student_profile_page.dart` (`StudentProfilePage`) | `/parent/profile` | Parent | `students` | — | Hồ sơ chi tiết của bé, danh sách người đón đăng ký (ẩn CCCD phía server), lối tắt gửi yêu cầu sửa hồ sơ | `student_health_page_test.dart`, `student_data_test.dart` |
| 28 | `tuition/.../tuition_list_page.dart` (`TuitionListPage`) | `/parent/tuition` | Parent | `finance` | — | Danh sách hóa đơn học phí theo kỳ (chỉ đọc), lọc trạng thái nợ/đã đóng | `tuition_pages_test.dart`, `tuition_filter_test.dart`, `tuition_bloc_test.dart` |
| 29 | `tuition/.../tuition_detail_page.dart` (`TuitionDetailPage`) | `/parent/tuition/:invoiceId` | Parent | `finance` | `tuition/widgets/tuition_receipt_sheet.dart` | Chi tiết khoản thu, lịch sử miễn giảm/phụ thu, xem biên lai thanh toán (chỉ đọc) | `tuition_pages_test.dart`, `tuition_bloc_test.dart`, `tuition_data_test.dart` |
| 30 | `feedback/.../feedback_list_page.dart` (`FeedbackListPage`) | `/parent/feedback` | Parent | `feedback` | — | Danh sách góp ý đã gửi và phản hồi từ Ban Giám hiệu | `feedback_pages_test.dart`, `feedback_bloc_test.dart` |
| 31 | `feedback/.../feedback_form_page.dart` (`FeedbackFormPage`) | `/parent/feedback/new` | Parent | `feedback` | — | Gửi góp ý mới theo danh mục, validation, submitting | `feedback_pages_test.dart`, `feedback_bloc_test.dart` |
| 32 | `profile_requests/.../profile_requests_page.dart` (`ProfileRequestsPage`) | `/parent/profile-requests` | Parent | `anyOf(feedback, pickups)` | — | Lịch sử yêu cầu cập nhật thông tin trẻ & diff so sánh trường thay đổi | `profile_requests_page_test.dart`, `profile_change_diff_khoa_test.dart` |
| 33 | `profile_requests/.../profile_request_form_page.dart` (`ProfileRequestFormPage`) | `/parent/profile-requests/new` | Parent | `anyOf(feedback, pickups)` | — | Biểu mẫu đề nghị cập nhật thông tin (chỉ các trường whitelist) | `profile_request_form_page_test.dart`, `profile_requests_bloc_test.dart` |

---

## 4. Nhóm C — Màn hình riêng của Giáo viên (`8` tệp Page)

| # | Tệp Page & Lớp Widget | Route(s) | Vai trò | Cổng Module | Sheet chính | Trạng thái hỗ trợ | Độ phủ Test tiêu biểu |
|---|---|---|---|---|---|---|---|
| 34 | `teacher_home/.../teacher_home_page.dart` (`TeacherHomePage`) | `/teacher/home` | Teacher | Không (Home gốc; lưu ý `RISK-M6` nếu tắt `reports`) | — | Chọn lớp, cảnh báo dị ứng đặt ưu tiên đầu, sĩ số, checklist tiến độ, trạng thái lớp trống/chưa có thực đơn trung thực (`HN-024`), `LastUpdatedLabel` | `teacher_home_page_widget_test.dart`, `teacher_home_bloc_test.dart`, `golden_home_screens_test.dart` |
| 35 | `classrooms/.../class_students_page.dart` (`ClassStudentsPage`) | `/teacher/class` | Teacher | `students` | — | Danh sách học sinh lớp chủ nhiệm, tìm kiếm, huy hiệu dị ứng, lối tắt điểm danh & chi tiết | `classrooms_pages_widget_test.dart`, `class_students_bloc_test.dart` |
| 36 | `classrooms/.../student_detail_page.dart` (`StudentDetailPage`) | `/teacher/students/:studentId` | Teacher | `students` | `student_daily_report_sheet.dart` | Chi tiết học sinh, dị ứng, người đón, mở sổ chăm sóc cá nhân | `classrooms_pages_widget_test.dart`, `student_detail_bloc_test.dart` |
| 37 | `attendance/.../teacher_attendance_page.dart` (`TeacherAttendancePage`) | `/teacher/attendance` | Teacher | `attendance` | `attendance_review_sheet.dart`, `teacher_attendance_note_sheet.dart` | Điểm danh hàng loạt theo lớp, ghi chú ngoại lệ, review trước khi lưu server | `attendance_pages_widget_test.dart`, `teacher_attendance_bloc_test.dart`, `save_class_attendance_test.dart` |
| 38 | `daily_care/.../teacher_care_page.dart` (`TeacherCarePage`) | `/teacher/care` | Teacher | `daily_care` | `care_preview_sheet.dart`, `student_note_sheet.dart`, `student_daily_report_sheet.dart` | Ghi nhật ký ăn/ngủ/sức khỏe/hoạt động, cảnh báo dị ứng & mất bản nháp chưa lưu | `teacher_care_page_test.dart`, `teacher_care_bloc_test.dart`, `teacher_care_allergy_and_sleep_test.dart` |
| 39 | `daily_care/.../teacher_care_history_page.dart` (`TeacherCareHistoryPage`) | `/teacher/care/history` | Teacher | `daily_care` | — | Lịch sử sổ chăm sóc theo ngày/lớp, lọc & xem lại | `teacher_care_page_test.dart`, `daily_care_repository_impl_test.dart` |
| 40 | `pickups/.../teacher_pickup_page.dart` (`TeacherPickupPage`) | `/teacher/pickups` | Teacher | `pickups` | `handover_verification_sheet.dart`, `teacher_pickup_otp_sheet.dart` | Danh sách đón trả của lớp, kiểm tra ảnh HTTPS-only (`HN-027-M8`), xác minh OTP/trực tiếp, hoàn tác bàn giao | `teacher_pickup_page_test.dart`, `teacher_pickup_bloc_test.dart`, `pickup_otp_test.dart` |
| 41 | `leave_requests/.../teacher_leave_requests_page.dart` (`TeacherLeaveRequestsPage`) | `/teacher/leave-requests` | Teacher | `attendance` | — | Theo dõi đơn xin nghỉ phụ huynh gửi cho lớp chủ nhiệm | `leave_requests_pages_test.dart`, `leave_requests_bloc_test.dart` |

---

## 5. Nhóm D — Màn hình Nhân sự Dùng chung (6 Vai trò Nhân sự) (`8` tệp Page)

*Áp dụng cho: `teacher`, `principal`, `chef`, `accountant`, `hr`, `guard` (cả Support).*

| # | Tệp Page & Lớp Widget | Route(s) | Vai trò | Cổng Module | Sheet chính | Trạng thái hỗ trợ | Độ phủ Test tiêu biểu |
|---|---|---|---|---|---|---|---|
| 42 | `staff_timekeeping/.../timekeeping_page.dart` (`TimekeepingPage`) | `/<staff>/timekeeping` (6 tuyến) | 6 vai trò nhân sự | `timekeeping` | `correction_request_sheet.dart` (ẩn với `guard`) | Nhật ký chấm công cá nhân 31 ngày, gửi giải trình bù công, chống race condition | `staff_timekeeping_pages_test.dart`, `phase2_timekeeping_race_test.dart`, `staff_timekeeping_upgrades_test.dart` |
| 43 | `staff_timekeeping/.../schedule_page.dart` (`SchedulePage`) | `/<staff>/schedule` (6 tuyến) | 6 vai trò nhân sự | `hr` | — | Lịch trực/phân công cá nhân theo tuần | `staff_timekeeping_pages_test.dart`, `staff_timekeeping_blocs_test.dart` |
| 44 | `staff_timekeeping/.../timesheets_page.dart` (`TimesheetsPage`) | `/<staff>/timesheets` (6 tuyến) | 6 vai trò nhân sự | `hr` | — | Bảng công tháng cá nhân, xác nhận hoặc khiếu nại bảng công | `timesheets_and_home_repo_test.dart`, `staff_timekeeping_pages_test.dart` |
| 45 | `staff_timekeeping/.../internal_notices_page.dart` (`InternalNoticesPage`) | `/<staff>/internal-notices` (6 tuyến) | 6 vai trò nhân sự | `hr` | — | Thông báo nội bộ từ HR/Ban Giám hiệu, phân trang | `staff_timekeeping_pages_test.dart`, `staff_timekeeping_blocs_test.dart` |
| 46 | `staff_payroll/.../payroll_page.dart` (`PayrollPage`) | `/<staff>/payroll` (`hr` dùng `/hr/my-payroll`) | 6 vai trò nhân sự | `hr` | — | Phiếu lương cá nhân (`confirmed`/`paid`), che số nhạy cảm (`PrivacyMask`) | `staff_payroll_pages_test.dart`, `staff_payroll_blocs_test.dart`, `privacy_mask_and_khoa_sync_test.dart` |
| 47 | `staff_payroll/.../staff_leave_list_page.dart` (`StaffLeaveListPage`) | `/<staff>/staff-leave` (6 tuyến) | 6 vai trò nhân sự | `hr` | — | Lịch sử đơn xin nghỉ cá nhân (50 đơn gần nhất) | `staff_payroll_pages_test.dart`, `staff_leave_review_test.dart` |
| 48 | `staff_payroll/.../staff_leave_form_page.dart` (`StaffLeaveFormPage`) | `/<staff>/staff-leave/new` (**5 tuyến — loại trừ `principal`**) | Teacher, Chef, Accountant, HR, Guard | `hr` *(khớp `hrController.js:1250`)* | — | Tạo đơn xin nghỉ phép cá nhân, review trước khi gửi | `staff_leave_review_test.dart`, `staff_payroll_pages_test.dart` |
| 49 | `staff_tasks/.../staff_tasks_page.dart` (`StaffTasksPage`) | `/chef/tasks` (tab) + `/<other-staff>/tasks` (5 tuyến) | 6 vai trò nhân sự | `reports` | `create_task_sheet.dart` (BGH), `staff_task_detail_sheet.dart` | Danh sách nhiệm vụ, lọc trạng thái/ưu tiên, cập nhật tiến độ, hủy request khi `close()` | `staff_tasks_test.dart`, `staff_tasks_detail_and_filter_test.dart`, `ops_bloc_cancellation_test.dart` |

---

## 6. Nhóm E — Ban Giám hiệu (`principal_ops` — `4` tệp Page)

| # | Tệp Page & Lớp Widget | Route(s) | Vai trò | Cổng Module | Sheet chính | Trạng thái hỗ trợ | Độ phủ Test tiêu biểu |
|---|---|---|---|---|---|---|---|
| 50 | `principal_ops/.../principal_home_page.dart` (`PrincipalHomePage`) | `/principal/home` | Principal / Vice Principal | Không (Home gốc) | `principal_alerts_sheet.dart`, `internal_directive_sheet.dart`, `principal_decision_history_sheet.dart`, `principal_attendance_drilldown_sheet.dart`, `principal_finance_drilldown_sheet.dart`, `principal_hr_drilldown_sheet.dart`, `principal_kitchen_drilldown_sheet.dart` | KPI điều hành (ẩn tài chính/lương cho `vice_principal`), cảnh báo khẩn, chế độ khẩn cấp, `LastUpdatedLabel`, chuông thông báo | `principal_home_page_test.dart`, `principal_dashboard_bloc_test.dart`, `principal_ux_upgrades_test.dart`, `principal_midflight_close_test.dart` |
| 51 | `principal_ops/.../principal_approvals_page.dart` (`PrincipalApprovalsPage`) | `/principal/approvals` | Principal / Vice Principal | `anyOf(finance, hr, timekeeping, nutrition, procurement, attendance, feedback, pickups)` | `principal_approval_detail_sheet.dart`, `principal_menu_detail_sheet.dart`, `principal_decision_history_sheet.dart` | Hàng đợi duyệt hợp nhất (thực đơn, nghỉ phép, bù công, chi vận hành, hoàn phí, lương, mua sắm, yêu cầu bếp) | `principal_approvals_bloc_test.dart`, `principal_pr_sheets_test.dart`, `principal_drilldown_blocs_test.dart` |
| 52 | `principal_ops/.../principal_operations_page.dart` (`PrincipalOperationsPage`) | `/principal/operations` | Principal / Vice Principal | `anyOf(classrooms, students, attendance, feedback, pickups, guard)` | `ops_classroom_sheets.dart`, `ops_student_sheets.dart` (ghim `Idempotency-Key`), `principal_incident_detail_sheet.dart` | Quản lý lớp/chủ nhiệm, chuyển lớp/trạng thái học sinh, xử lý góp ý/sửa hồ sơ/sự cố cổng | `principal_pr_sheets_test.dart`, `idempotency_pinning_test.dart`, `ops_bloc_cancellation_test.dart` |
| 53 | `principal_ops/.../principal_reports_page.dart` (`PrincipalReportsPage`) | `/principal/reports` | Principal / Vice Principal | `anyOf(reports, finance, attendance, nutrition, guard)` | `principal_report_detail_sheet.dart` | Báo cáo chất lượng lớp, tài chính, vắng mặt, bếp, bảo vệ, nhật ký kiểm toán | `principal_reports_bloc_test.dart`, `principal_ops_mapper_test.dart` |

---

## 7. Nhóm F — Kế toán (`accounting_ops` — `4` tệp Page)

| # | Tệp Page & Lớp Widget | Route(s) | Vai trò | Cổng Module | Sheet chính | Trạng thái hỗ trợ | Độ phủ Test tiêu biểu |
|---|---|---|---|---|---|---|---|
| 54 | `accounting_ops/.../accountant_home_page.dart` (`AccountantHomePage`) | `/accountant/home` | Accountant | `finance` | `accountant_alerts_sheet.dart`, `accountant_pending_tx_sheet.dart`, `accountant_quick_report_sheet.dart` | Tổng quan kỳ kế toán, thu/chi, công nợ, cảnh báo kỳ mở/đóng, `LastUpdatedLabel`, chuông | `accountant_home_page_test.dart`, `accountant_blocs_test.dart`, `accountant_midflight_close_test.dart` |
| 55 | `accounting_ops/.../accountant_tuition_page.dart` (`AccountantTuitionPage`) | `/accountant/tuition` | Accountant | `finance` | `accountant_invoice_detail_sheet.dart`, `accountant_student_tuition_sheet.dart`, `tuition_fee_schedule_sheet.dart`, `tuition_bulk_sheet.dart`, `tuition_payment_sheets.dart` *(Idempotency)*, `tuition_receipt_sheet.dart`, `tuition_refund_sheets.dart` *(Idempotency)* | Biểu phí, tạo học phí hàng loạt (preview trước), thu tiền, điều chỉnh, nhắc nợ, hoàn phí | `accountant_tuition_bloc_test.dart`, `accountant_sheets_widget_test.dart`, `idempotency_pinning_test.dart` |
| 56 | `accounting_ops/.../accountant_expenses_payroll_page.dart` (`AccountantExpensesPayrollPage`) | `/accountant/expenses` | Accountant | `anyOf(finance, hr)` | `accountant_expense_detail_sheet.dart`, `accountant_payroll_detail_sheet.dart`, `purchase_expense_sheet.dart` *(Idempotency)*, `operating_expense_sheets.dart` *(Idempotency)*, `accounting_disburse_sheets.dart`, `payroll_action_sheets.dart` | Chi đơn mua sắm, đề xuất & giải ngân chi vận hành, rà soát/chi trả bảng lương | `accountant_blocs_test.dart`, `accountant_sheets_widget_test.dart`, `idempotency_pinning_test.dart` |
| 57 | `accounting_ops/.../accountant_cashbook_page.dart` (`AccountantCashbookPage`) | `/accountant/cashbook` | Accountant | `finance` | `accountant_tx_detail_sheet.dart`, `reconciliation_sheet.dart`, `reconciliation_history_sheet.dart` | Sổ quỹ tiền mặt/ngân hàng, đối soát cuối ngày, xem nhật ký kiểm toán | `accountant_blocs_test.dart`, `accounting_ops_repository_test.dart`, `ops_bloc_cancellation_test.dart` |

---

## 8. Nhóm G — Bếp & Dinh dưỡng (`kitchen_ops` — `3` tệp Page)

*(Tab thứ 4 của Chef là `StaffTasksPage` tại `/chef/tasks`, đã liệt kê ở mục #49.)*

| # | Tệp Page & Lớp Widget | Route(s) | Vai trò | Cổng Module | Sheet chính | Trạng thái hỗ trợ | Độ phủ Test tiêu biểu |
|---|---|---|---|---|---|---|---|
| 58 | `kitchen_ops/.../chef_home_page.dart` (`ChefHomePage`) | `/chef/home` | Chef | `nutrition` | `chef_serving_action_sheets.dart`, `chef_servings_breakdown_sheet.dart`, `chef_allergy_directory_sheet.dart`, `chef_meal_dish_detail_sheet.dart`, `chef_kitchen_history_sheet.dart` | Suất ăn theo lớp hôm nay, dị ứng nổi bật, ghi nhận nấu/giao/chốt đối soát cuối ngày, `LastUpdatedLabel` | `chef_home_page_test.dart`, `chef_daily_bloc_test.dart`, `kitchen_midflight_and_scroll_test.dart` |
| 59 | `kitchen_ops/.../chef_menus_page.dart` (`ChefMenusPage`) | `/chef/menus` | Chef | `nutrition` | `chef_menu_editor_sheet.dart`, `chef_menu_clone_sheet.dart`, `chef_dish_detail_sheet.dart`, `chef_dish_editor_sheet.dart` | Thực đơn tuần, kiểm tra dị ứng dry-run, nhân bản thực đơn, trình BGH duyệt, kho món ăn | `chef_menus_and_history_bloc_test.dart`, `chef_screens_widget_test.dart`, `kitchen_ops_mapper_test.dart` |
| 60 | `kitchen_ops/.../chef_inventory_safety_page.dart` (`ChefInventorySafetyPage`) | `/chef/inventory` | Chef | `anyOf(nutrition, procurement)` | `chef_safety_step_sheet.dart`, `chef_food_sample_sheets.dart`, `chef_ingredient_sheet.dart`, `chef_ingredient_detail_sheet.dart`, `chef_inventory_import_export_sheets.dart`, `chef_inventory_return_dispose_sheets.dart`, `chef_requests_sheets.dart`, `chef_supplier_equipment_sheets.dart` | Kiểm thực 3 bước, lưu mẫu 24h (`2–8°C`), kho FEFO nhập/xuất/trả/hủy, đề xuất mua sắm, NCC & thiết bị bếp | `chef_safety_inventory_bloc_test.dart`, `chef_screens_widget_test.dart`, `ops_bloc_cancellation_test.dart` |

---

## 9. Nhóm H — Nhân sự (`hr_ops` — `4` tệp Page)

| # | Tệp Page & Lớp Widget | Route(s) | Vai trò | Cổng Module | Sheet chính | Trạng thái hỗ trợ | Độ phủ Test tiêu biểu |
|---|---|---|---|---|---|---|---|
| 61 | `hr_ops/.../hr_home_page.dart` (`HrHomePage`) | `/hr/home` | HR | `anyOf(hr, accounts)` | `hr_employee_form_sheet.dart`, `hr_employee_profile_sheet.dart`, `hr_employee_history_sheet.dart`, `hr_account_form_sheet.dart` | Danh bạ nhân sự, tài khoản nội bộ, đồng bộ nhân sự–tài khoản, lịch sử thay đổi, `LastUpdatedLabel` | `hr_home_page_test.dart`, `hr_directory_bloc_test.dart`, `hr_midflight_close_test.dart` |
| 62 | `hr_ops/.../hr_staffing_page.dart` (`HrStaffingPage`) | `/hr/staffing` | HR | `anyOf(hr, classrooms, students)` | `hr_classroom_assign_sheets.dart`, `hr_shift_replacement_sheets.dart`, `hr_shortage_sheet.dart`, `hr_timetable_sheet.dart` (+ modal chuyển lớp `hr_student_transfer_tab.dart` ghim `Idempotency-Key`) | Phân công giáo viên lớp, ca trực, giáo viên thay thế, chuyển lớp học sinh | `hr_drilldown_sheets_test.dart`, `hr_drilldown_blocs_test.dart`, `idempotency_pinning_test.dart` |
| 63 | `hr_ops/.../hr_attendance_biometrics_page.dart` (`HrAttendanceBiometricsPage`) | `/hr/attendance` | HR | `anyOf(timekeeping, hr)` | `hr_attendance_detail_sheet.dart`, `hr_leave_correction_sheets.dart`, `hr_device_mappings_sheet.dart` | Chấm công toàn trường theo ngày, đơn nghỉ/bù công, quản lý ánh xạ thiết bị chấm công cổng | `hr_drilldown_sheets_test.dart`, `hr_ops_repository_test.dart`, `hr_ops_mapper_test.dart` |
| 64 | `hr_ops/.../hr_payroll_comms_page.dart` (`HrPayrollCommsPage`) | `/hr/payroll` | HR | **`[hr]`** *(sửa `HN-027-M3`)* | `hr_payroll_detail_sheet.dart`, `hr_internal_sheets.dart`, `hr_audit_detail_sheet.dart` | Tạo bảng lương tháng, thông báo nội bộ, phát hành bảng công, tra cứu audit | `hr_drilldown_sheets_test.dart`, `role_nav_registry_and_badges_test.dart`, `ops_bloc_cancellation_test.dart` |

---

## 10. Nhóm I — Bảo vệ Cổng & Nhân viên Hỗ trợ (`guard_ops` — `4` tệp Page)

| # | Tệp Page & Lớp Widget | Route(s) | Vai trò | Cổng Module | Sheet chính | Trạng thái hỗ trợ | Độ phủ Test tiêu biểu |
|---|---|---|---|---|---|---|---|
| 65 | `guard_ops/.../guard_home_page.dart` (`GuardHomePage` / `GuardSupportHomeView`) | `/guard/home` | Guard (Security) & Support Staff | Security: `guard`; Support: không cổng (dùng `GuardSupportHomeView`) | `guard_quick_search_sheet.dart`, `guard_verification_queue_sheet.dart`, `guard_gate_log_sheet.dart` | Bảo vệ: tổng quan trực cổng, live events, tìm nhanh học sinh; Support: không gian công việc tách biệt hoàn toàn khỏi an ninh cổng (`HN-019`) | `guard_home_page_test.dart`, `guard_shell_and_core_states_test.dart`, `guard_g01_g12_widgets_test.dart` |
| 66 | `guard_ops/.../guard_gate_pickup_page.dart` (`GuardGatePickupPage`) | `/guard/gate` | **Chỉ Guard Security** *(ẩn/chặn Support)* | `anyOf(guard, pickups)` | `guard_confirm_pickup_sheet.dart`, `guard_direct_handover_sheet.dart`, `guard_pickup_detail_sheet.dart`, `guard_pickup_sheets.dart`, `guard_gate_log_sheet.dart` | Xác nhận đón trẻ, quét QR, OTP đón, ảnh người đón HTTPS-only (`HN-027-M8`), hoàn tác bàn giao | `guard_gate_pickup_bloc_test.dart`, `guard_g01_g12_bloc_test.dart`, `guard_midflight_and_scroll_test.dart` |
| 67 | `guard_ops/.../guard_visitors_deliveries_page.dart` (`GuardVisitorsDeliveriesPage`) | `/guard/logs` | **Chỉ Guard Security** *(ẩn/chặn Support)* | `guard` | `guard_visitor_sheet.dart`, `guard_delivery_sheet.dart`, `guard_visitor_delivery_detail_sheet.dart`, `guard_logs_sheets.dart` | Sổ khách ra/vào, giao hàng nhà cung cấp khớp đơn mua sắm, check-out idempotent | `guard_g01_g12_bloc_test.dart`, `guard_ops_repository_test.dart`, `ops_bloc_cancellation_test.dart` |
| 68 | `guard_ops/.../guard_incidents_handover_page.dart` (`GuardIncidentsHandoverPage`) | `/guard/safety` | **Chỉ Guard Security** *(ẩn/chặn Support)* | `guard` | `guard_incident_sheet.dart`, `guard_incident_detail_sheet.dart`, `guard_handover_emergency_sheets.dart`, `guard_safety_sheets.dart` | Sự cố an ninh, bàn giao ca trực, kích hoạt chế độ khẩn cấp | `guard_safety_bloc_test.dart`, `guard_safety_ux_test.dart`, `ops_bloc_cancellation_test.dart` |

---

## 11. Phụ lục — Danh mục đầy đủ `92` Tệp Bottom Sheet Nghiệp vụ

*(Tổng cộng `93` tệp khớp `lib/features/*/presentation/widgets/*sheet*.dart`, gồm `92` tệp sheet + `1` tệp phân đoạn phụ trợ `principal_alerts_sheet_sections.dart`; sử dụng chung khung `lib/core/widgets/lucian_bottom_sheet.dart`.)*

| Feature | Số lượng | Danh sách tệp (`lib/features/<feature>/presentation/widgets/...`) |
|---|---:|---|
| **`accounting_ops`** | `19` | `accountant_alerts_sheet.dart`, `accountant_expense_detail_sheet.dart`, `accountant_invoice_detail_sheet.dart`, `accountant_payroll_detail_sheet.dart`, `accountant_pending_tx_sheet.dart`, `accountant_quick_report_sheet.dart`, `accountant_student_tuition_sheet.dart`, `accountant_tx_detail_sheet.dart`, `accounting_disburse_sheets.dart`, `operating_expense_sheets.dart`, `payroll_action_sheets.dart`, `purchase_expense_sheet.dart`, `reconciliation_history_sheet.dart`, `reconciliation_sheet.dart`, `tuition_bulk_sheet.dart`, `tuition_fee_schedule_sheet.dart`, `tuition_payment_sheets.dart`, `tuition_receipt_sheet.dart`, `tuition_refund_sheets.dart` |
| **`kitchen_ops`** | `17` | `chef_allergy_directory_sheet.dart`, `chef_dish_detail_sheet.dart`, `chef_dish_editor_sheet.dart`, `chef_food_sample_sheets.dart`, `chef_ingredient_detail_sheet.dart`, `chef_ingredient_sheet.dart`, `chef_inventory_import_export_sheets.dart`, `chef_inventory_return_dispose_sheets.dart`, `chef_kitchen_history_sheet.dart`, `chef_meal_dish_detail_sheet.dart`, `chef_menu_clone_sheet.dart`, `chef_menu_editor_sheet.dart`, `chef_requests_sheets.dart`, `chef_safety_step_sheet.dart`, `chef_serving_action_sheets.dart`, `chef_servings_breakdown_sheet.dart`, `chef_supplier_equipment_sheets.dart` |
| **`guard_ops`** | `15` | `guard_confirm_pickup_sheet.dart`, `guard_delivery_sheet.dart`, `guard_direct_handover_sheet.dart`, `guard_gate_log_sheet.dart`, `guard_handover_emergency_sheets.dart`, `guard_incident_detail_sheet.dart`, `guard_incident_sheet.dart`, `guard_logs_sheets.dart`, `guard_pickup_detail_sheet.dart`, `guard_pickup_sheets.dart`, `guard_quick_search_sheet.dart`, `guard_safety_sheets.dart`, `guard_verification_queue_sheet.dart`, `guard_visitor_delivery_detail_sheet.dart`, `guard_visitor_sheet.dart` |
| **`hr_ops`** | `14` | `hr_account_form_sheet.dart`, `hr_attendance_detail_sheet.dart`, `hr_audit_detail_sheet.dart`, `hr_classroom_assign_sheets.dart`, `hr_device_mappings_sheet.dart`, `hr_employee_form_sheet.dart`, `hr_employee_history_sheet.dart`, `hr_employee_profile_sheet.dart`, `hr_internal_sheets.dart`, `hr_leave_correction_sheets.dart`, `hr_payroll_detail_sheet.dart`, `hr_shift_replacement_sheets.dart`, `hr_shortage_sheet.dart`, `hr_timetable_sheet.dart` |
| **`principal_ops`** | `13` *(+1 helper)* | `internal_directive_sheet.dart`, `ops_classroom_sheets.dart`, `ops_student_sheets.dart`, `principal_alerts_sheet.dart` *(kèm helper `principal_alerts_sheet_sections.dart`)*, `principal_approval_detail_sheet.dart`, `principal_attendance_drilldown_sheet.dart`, `principal_decision_history_sheet.dart`, `principal_finance_drilldown_sheet.dart`, `principal_hr_drilldown_sheet.dart`, `principal_incident_detail_sheet.dart`, `principal_kitchen_drilldown_sheet.dart`, `principal_menu_detail_sheet.dart`, `principal_report_detail_sheet.dart` |
| **`daily_care`** | `3` | `care_preview_sheet.dart`, `student_daily_report_sheet.dart`, `student_note_sheet.dart` |
| **`pickups`** | `3` | `handover_verification_sheet.dart`, `pickup_review_sheet.dart`, `teacher_pickup_otp_sheet.dart` |
| **`attendance`** | `2` | `attendance_review_sheet.dart`, `teacher_attendance_note_sheet.dart` |
| **`staff_tasks`** | `2` | `create_task_sheet.dart`, `staff_task_detail_sheet.dart` |
| **`announcements`** | `1` | `announcement_preview_sheet.dart` |
| **`nutrition`** | `1` | `meal_receipt_sheet.dart` |
| **`staff_timekeeping`** | `1` | `correction_request_sheet.dart` |
| **`tuition`** | `1` | `tuition_receipt_sheet.dart` |
| **Tổng cộng (Wave 1 gốc + mở rộng `v0.2.0+2`)** | **`109`** *(gồm 92 sheet gốc + 17 sheet nâng cấp mới: `student_growth_sheet.dart`, `student_vaccination_sheet.dart`, `schedule_shift_detail_sheet.dart`, `attendance_day_detail_sheet.dart`, `meal_day_detail_sheet.dart`, `leave_detail_sheet.dart`, `pickup_detail_sheet.dart`, `care_report_detail_sheet.dart`, `chat_message_actions.dart`, v.v. + `lucian_bottom_sheet.dart`)* | Khớp 100% cây mã nguồn ngày `2026-12-07` (`v0.2.0+2`). |
