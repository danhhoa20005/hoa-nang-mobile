# PHASE 2 — BÁO CÁO KIỂM ĐỊNH MÀN HÌNH & UI/UX (SCREEN AUDIT)

> Đánh giá trên **cả 2 nền tảng thật**:
> - **iOS:** `iPhone 17` Simulator (`iOS 26.5`, 393×852pt, 3x) — 10 ảnh chụp thật tại `evidence/screenshots/ios_01..ios_10.png`.
> - **Android:** `Pixel_9` Emulator (`Android 17 / API 37`, arm64, 1080×2424px, `--profile`) — 10 ảnh chụp thật tại `evidence/screenshots/android_01..android_10.png`.
> - **Kiểm thử màn hình nhỏ & A11y:** Widget test 320×640dp @ `textScale = 2.0x` (`teacher_pickup_page_test`, `AppCardHeader`), Golden Light/Dark (`login_light.png`, `login_dark.png`), kiểm tra Reduced Motion (`disableAnimations`) & Semantics.

---

## 1. Ma Trận Màn Hình × Vai Trò × Trạng Thái × Bằng Chứng

| Nhóm | Route | Role | States (`Loading/Empty/Error/Offline/Gate`) | 320dp & 200% Font | Light & Dark | Ảnh Chụp / Test Chứng Minh |
|---|---|---|---|---|---|---|
| **Auth** | `/` (`SplashPage`) | Chung | Loading / 401-403 Switch Account (`P1-03`) | PASS | PASS | `auth_bloc_test` |
| **Auth** | `/login` (`LoginPage`) | Chung | Idle / Submitting / Error / SchoolCode | PASS | PASS | `ios_01_login_light.png`, `android_01_login_light.png`, `login_dark.png` golden |
| **Auth** | `/unsupported` (`UnsupportedRolePage`) | Khác | Thông báo rõ vai trò không hỗ trợ (`P2-10`) | PASS | PASS | `di_and_router_test` |
| **Auth** | `/account/password` (`ChangePasswordPage`) | Chung | `FormGuardScope`, lỗi từng trường (`P3-04`) | PASS | PASS | `change_password_page_test` |
| **Parent** | `/parent/home` (`ParentHomePage`) | Parent | 6 khối độc lập + Module Gate (`P1-05`) + Leave shortcut (`P1-13`) | PASS | PASS | `ios_02_parent_home_light.png`, `ios_06_parent_home_dark.png`, `android_02`, `android_06` |
| **Parent** | `/parent/care` (`ParentCarePage`) | Parent | Timeline sổ lớp + lưu ý riêng tách biệt (`TCH-03`), ngày gọn | PASS | PASS | `ios_03_parent_care_light.png`, `android_03_parent_care_light.png` |
| **Parent** | `/parent/pickup` (`ParentPickupPage`) | Parent | Hôm nay + ngày mai (`P2-12`), hủy lịch `scheduled`, 0 QR/OTP | PASS | PASS | `ios_04_parent_pickup_light.png`, `android_04_parent_pickup_light.png` |
| **Parent** | `/parent/pickups/new` (`CreatePickupPage`) | Parent | `FormGuardScope`, guard `studentId` sau await (`P1-11`) | PASS | PASS | `create_pickup_page_test` |
| **Parent** | `/parent/attendance` (`ParentAttendancePage`) | Parent | Lịch tháng `FittedBox` thứ & ngày (`P2-22`), nút xin nghỉ | PASS | PASS | `attendance_calendar_test` |
| **Parent** | `/parent/leave-requests`, `/new` | Parent | Lối vào Home & Account (`P1-13`), validation ≤60 ngày (`P2-16`) | PASS | PASS | `phase2_live_api_security_test` (`PAR-02`) |
| **Parent** | `/parent/tuition`, `/:invoiceId` | Parent | `paid`/`partial`/`unpaid` + chip `Quá hạn` (`P2-13`), biên lai, chỉ đọc | PASS | PASS | `ios_05_parent_tuition_light.png`, `android_05_parent_tuition_light.png` |
| **Parent** | `/parent/profile`, `/health` | Parent | Bảo toàn dị ứng `severe` (`P1-01`), biểu đồ tăng trưởng, tiêm chủng | PASS | PASS | `growth_chart_card_test`, `student_mapper_test` |
| **Parent** | `/parent/profile-requests`, `/new` | Parent | Xóa sạch state khi đổi con (`P1-11`), giữ `_id` người đón (`P1-01`) | PASS | PASS | `profile_request_form_page_test` |
| **Parent** | `/parent/feedback`, `/new` | Parent | Đọc/tạo góp ý, chống gửi trùng `droppable` | PASS | PASS | `feedback_bloc_test` |
| **Parent** | `/parent/menu` (`NutritionMenuPage`) | Parent | Thực đơn tuần (ẩn thẻ Nhận suất ăn giáo viên) | PASS | PASS | `nutrition_bloc_test` |
| **Teacher** | `/teacher/home` (`TeacherHomePage`) | Teacher | 6 khối độc lập, `ClassSwitcher` 2 lớp, Module Gate (`P1-05`) | PASS | PASS | `ios_07_teacher_home_light.png`, `android_07_teacher_home_light.png` |
| **Teacher** | `/teacher/class` (`ClassStudentsPage`) | Teacher | Tìm kiếm, lọc trạng thái, phân trang chống race (`P1-10`) | PASS | PASS | `ios_08_teacher_class_light.png`, `android_08_teacher_class_light.png` |
| **Teacher** | `/teacher/students/:id` (`StudentDetailPage`) | Teacher | Hồ sơ học sinh, cảnh báo dị ứng `severe`, nút liên hệ phụ huynh | PASS | PASS | `student_detail_bloc_test` |
| **Teacher** | `/teacher/attendance` (`TeacherAttendancePage`) | Teacher | Bulk + PUT, `PopScope` chưa lưu, `ClassScopeFallback` | PASS | PASS | `ios_09_teacher_attendance_light.png`, `android_09_teacher_attendance_light.png` |
| **Teacher** | `/teacher/care`, `/history` (`TeacherCarePage`) | Teacher | Soạn sổ chung + lưu ý riêng, hỏi xác nhận bỏ nháp (`P2-18`), SnackBar refresh (`P2-20`) | PASS | PASS | `teacher_care_page_test` |
| **Teacher** | `/teacher/pickups` (`TeacherPickupPage`) | Teacher | Ảnh người đón (`P1-02`), 409 auto-reload, xếp dọc 320dp/200% (`P1-15`), hoàn tác có lý do | PASS | PASS | `teacher_pickup_page_test` |
| **Teacher** | `/teacher/leave-requests` | Teacher | Chỉ xem danh sách đơn của lớp (không có nút duyệt `TCH-06`) | PASS | PASS | `leave_request_list_bloc_test` |
| **Teacher** | `/teacher/menu` (`NutritionMenuPage`) | Teacher | **Nhận suất ăn (`P1-06`)** + Cảnh báo dị ứng `severe` + Thực đơn tuần | PASS | PASS | `ios_10_teacher_menu_serving_light.png`, `android_10_teacher_menu_serving_light.png` |
| **Teacher** | `/teacher/timekeeping`, `/schedule`, `/timesheets`, `/payroll`, `/staff-leave`, `/internal-notices` | Teacher | Giữ form giải trình công khi lỗi + 24h (`P2-19`), `AppCardHeader`, format ngày (`P2-23`), phân trang chống race (`P1-10`) | PASS | PASS | `phase2_timekeeping_race_test`, `staff_payroll_bloc_test` |
| **Chung** | `/messages`, `/:id`, `/contacts` | Chung | Tìm kiếm danh bạ server (`P2-17`), polling có `Cancellation`, Semantics `MessageBubble` | PASS | PASS | `chat_thread_bloc_test`, `chat_contacts_bloc_test` |
| **Chung** | `/notifications`, `/announcements` | Chung | Chip lọc `Wrap` (`P2-22`), deep link đầy đủ (`P2-14`), Semantics chưa đọc | PASS | PASS | `notifications_page_test`, `notification_link_resolver_test` |
| **Chung** | `/account`, `/privacy` | Chung | Menu theo role + Module Gate (`P1-05`), đổi Dark/Light & Vi/En, Haptics (`P2-25`), đăng xuất xác nhận | PASS | PASS | `account_page_test`, `ios_06`/`android_06` |

---

## 2. Các Lỗi Trực Quan Phát Hiện & Sửa Nhờ Kiểm Tra Ảnh Thật (Before → After)

1. **Double `SafeArea` đầu màn hình (`P1-14`):** Trước sửa, mọi tab bị đẩy xuống gấp đôi chiều cao status bar. Sau sửa (`0982364`), khoảng cách đỉnh trên cả iOS & Android (`ios_02`, `android_02`, `ios_07`, `android_07`) cân đối hoàn toàn.
2. **Dark Mode tương phản (`P2-26`):** Nâng độ tương phản `BrandMark` (golden `login_dark.png`), `AppAvatar`, nút hủy destructive (`onError`) và kiểm tra thực tế trên `ios_06_parent_home_dark.png` & `android_06_parent_home_dark.png`.
3. **Cắt chữ chip `"Thanh toán một p..."` trên thẻ học phí (`Kỳ 10-2026`):** Phát hiện khi soi ảnh chụp iOS lần đầu (`16:14`). Đã chuyển `TuitionStatusChips` xuống ngay dưới tiêu đề kỳ học (`WrapAlignment.start`) → trên ảnh sau sửa (`ios_05_parent_tuition_light.png` 16:27 & `android_05_parent_tuition_light.png` 16:22), cả `"Thanh toán một phần"` và `"Quá hạn"` hiển thị trọn vẹn, 0 dấu `...`.
4. **Lặp ngày tháng trên đầu thẻ Sổ bé (`Thứ Hai, 30/11 (30/11/2026)`):** Phát hiện khi soi ảnh `ios_03_parent_care_light.png` lần đầu → đổi sang định dạng gọn `Thứ Hai, 30/11 · 2026` không lặp.

---

## 3. Checklist Accessibility & Khoảng Trống Trung Thực (`F4 = PARTIAL`)

- Touch target ≥ 48dp, không chỉ dùng màu cho trạng thái (mọi `AppStatusChip` & ô lịch đều kèm icon + văn bản), Semantics cho `NotificationTile`/`MessageBubble`/`AttendanceCalendar`, tôn trọng `disableAnimations`, kiểm thử widget 320×640dp @ 200% font scale: **PASS**.
- **Khoảng trống ghi nhận trung thực:** Chưa có thiết bị vật lý để duyệt thủ công bằng TalkBack (Android) và VoiceOver (iOS) theo §06 F4 → chấm `F4 = PARTIAL (1.5 / 3.0)`.
