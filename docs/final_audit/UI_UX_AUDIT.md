# Báo Cáo Kiểm Toán Giao Diện & Trải Nghiệm Người Dùng (UI_UX_AUDIT)

- **Ngày cập nhật:** 30/11/2026 (đợt nâng cấp giao diện nhận diện Hoa Nắng Storybook)
- **Nhánh:** `feature/khoa-mobile-complete`
- **Bằng chứng trực quan:** 15 ảnh chụp màn hình thật trên **iPhone 17 Simulator** (kết nối backend `Khoa` cô lập), lưu tại `mobile/docs/final_audit/evidence/screenshots/ios_khoa_*.png`, kết hợp kiểm thử tự động `parent_home_page_test.dart` (320dp + Dark Mode + 200% font), `login_page_test.dart`, `golden_screens_test.dart`, `phase2_responsive_and_guard_test.dart`, `teacher_pickup_page_test.dart`, `account_page_test.dart` và `personal_profile_test.dart`.

---

## 1. Hệ Thống Thiết Kế & Token Thống Nhất (Nhận Diện Hoa Nắng Storybook)

- **Minh họa thương hiệu riêng (`mobile/assets/images/`, tổng dung lượng chỉ `180,5 KB`):**
  - `hoa_nang_sun.png` (256×256 RGBA alpha trong suốt): linh vật mặt trời mỉm cười Hoa Nắng dùng ở `BrandMark`, `LoginPage`, `ParentHomePage`, `TeacherHomePage`.
  - `hero_school_scene.webp` (1080×602): cảnh bầu trời xanh – mây trắng – đồng cỏ – ngôi trường mầm non vàng mái san hô đặt bên phải hero, có lớp scrim bảo toàn tương phản chữ cả Sáng & Tối.
  - `child_day_mascot.webp` (256×256): biểu tượng minh họa bé mầm non cười tươi trên thẻ `Hôm nay của bé` (100% minh họa, không dùng ảnh thật trẻ em).
  - `explore_banner_bg.webp` (1080×507): banner đồng cỏ hai bé mầm non cuối trang chủ kèm dòng chữ tiếng Việt dựng bằng code (`Cùng bé khám phá mỗi ngày tại Hoa Nắng ♥`).
- **Role-differentiated Color System & Pastel Grid (`lib/core/theme/app_colors.dart` & `app_tokens.dart`):**
  - **Phụ huynh (Parent):** Tông xanh ngọc Emerald (`#0E9476`), nền trời nhạt thoáng mắt (`#F3F8FC`), hero sky-meadow xanh trời, 8 ô truy cập nhanh pastel squircle (`QuickTileTone`: mint/peach/lavender/rose/sky/aqua/pink/periwinkle) chồng mềm lên đồi cỏ, thanh `Hôm nay của bé` màu kem nắng ấm.
  - **Giáo viên (Teacher):** Tông xanh chàm Indigo (`#355FD0`), hero sky-periwinkle đồng bộ ngôn ngữ hình ảnh Hoa Nắng, pill chọn lớp nổi, 6 ô truy cập nhanh pastel squircle.
  - **Zero hardcode color:** 100% màu Sáng/Tối, gradient hero, tông pastel và bóng mềm khai báo tập trung trong `AppPalette` (`0` lệnh `Color(0x...)` ngoài `lib/core/theme/`).
- **Bottom Navigation Dock (`RoleShellScaffold`):** Đế trắng/tối nổi nhẹ với viền mảnh và bóng đổ trên mượt mà, tab đang chọn sáng màu chủ đạo theo vai trò.

---

## 2. Kiểm Tra Trực Quan 15 Màn Hình Thật (iPhone 17 Simulator)

Toàn bộ 15 ảnh chụp thật đã được mở kiểm tra từng màn hình — **0 lỗi tràn khung (`RenderFlex overflow`), 0 vùng mất tương phản**:

| # | Ảnh chụp thật (`evidence/screenshots/`) | Nội dung đã xác minh trực quan | Kết quả |
|---:|---|---|---|
| 1 | `ios_khoa_01_login_light.png` | Header bầu trời – ngôi trường Hoa Nắng + linh vật mặt trời `BrandMark` + `Hoa Nắng School`, tiêu đề `Đăng nhập` thoáng sạch không đè hình trường, form đăng nhập gọn gàng. | **PASS** |
| 2 | `ios_khoa_02_parent_home_light.png` | Bầu trời – ngôi trường Hoa Nắng nổi trọn phía trên thẻ trắng 8 ô pastel đều hàng (`Điểm danh`, `Sổ chăm sóc`, `Đón trẻ`, `Thực đơn`, `Học phí`, `Sức khỏe`, `Xin nghỉ`, `Góp ý`), pill `ChildSwitcher` nổi, nút Chuông (`9`) + Tin nhắn tròn nổi, thanh kem `Hôm nay của bé` (`Đến trường 18:24`, `Ăn uống`, `Giấc ngủ`, `Hoạt động`, `Có mặt`). | **PASS** |
| 3 | `ios_khoa_02b_parent_home_bottom_light.png` | Phần dưới trang chủ phụ huynh: `Lưu ý riêng cho bé`, `Thông báo lớp mới`, `Thực đơn hôm nay`, `Học phí cần đóng` (chỉ đọc) và banner đồng cỏ `Cùng bé khám phá mỗi ngày tại Hoa Nắng ♥`. | **PASS** |
| 3 | `ios_khoa_03_parent_care_light.png` | Sổ bé với bộ lọc `Tất cả / Chọn ngày / Hôm nay / Hôm qua`, thẻ `Sổ chung của lớp` rõ 4 mục Hoạt động/Ăn uống/Giấc ngủ/Sức khỏe, hộp nổi bật `Lưu ý riêng cho bé`, người ghi & giờ gửi. | **PASS** |
| 4 | `ios_khoa_04_parent_pickup_light.png` | Thẻ `Người được phép đón`, CTA `Yêu cầu đổi danh sách đón`, bộ lọc `Hôm nay / Sắp tới`, lịch đón hộ đã đăng ký (`Chú Hùng Đón Hộ`) kèm badge `Đã đăng ký` và FAB `Đăng ký người đón`. | **PASS** |
| 5 | `ios_khoa_05_parent_tuition_light.png` | Thẻ tổng số tiền còn phải đóng `2.300.000 đ`, thông báo **chỉ để theo dõi** (không có nút thanh toán online), hóa đơn `Kỳ 10-2026` có đủ 2 badge `Thanh toán một phần` + `Quá hạn`. | **PASS** |
| 6 | `ios_khoa_05b_parent_personal_profile_light.png` | Màn Hồ sơ cá nhân Phụ huynh mới: SĐT che mặc định `090****567`, Email che mặc định `ng***@hoanang.test`, nút mắt top-right, danh sách 2 con đang học, CTA `Chỉnh sửa hồ sơ` & `Đổi mật khẩu`. | **PASS** |
| 7 | `ios_khoa_06_parent_home_dark.png` | Dark Mode của Parent Home mới: bầu trời chiều tối dịu mắt, 8 ô pastel tông ngọc tối rõ chữ, thanh `Hôm nay của bé` tương phản chuẩn, dock đáy sạch không chói. | **PASS** |
| 8 | `ios_khoa_07_teacher_home_light.png` | Tông Indigo-sky Hoa Nắng giáo viên: ngôi trường + linh vật mặt trời, pill `Lớp Mầm 1` nổi, 6 ô pastel đều hàng (`Điểm danh`, `Sổ chăm sóc`, `Đón trả`, `Thông báo lớp`, `Thực đơn`, `Chấm công`), `Tổng quan lớp` (`Sĩ số: 2`, `1 Có mặt`). | **PASS** |
| 9 | `ios_khoa_08_teacher_class_light.png` | `Danh sách lớp` (`Lớp Mầm 1`), ô tìm kiếm tên/mã, chip lọc trạng thái có bộ đếm, danh sách học sinh với avatar chữ cái và badge trạng thái. | **PASS** |
| 10 | `ios_khoa_09_teacher_attendance_light.png` | `Điểm danh lớp` với thanh đổi ngày, bộ đếm 5 trạng thái, nút `Có mặt tất cả`, mỗi học sinh có 4 chip trạng thái bọc gọn không tràn, nút ghi chú riêng và CTA lưu dưới đáy tự khóa khi chưa thay đổi. | **PASS** |
| 11 | `ios_khoa_10_teacher_menu_serving_light.png` | `Thực đơn tuần` giáo viên: thẻ `Nhận suất ăn của lớp` (`Đã xác nhận nhận suất`, 4 chip số suất), thẻ `Cảnh báo dị ứng của lớp` (`Đậu phộng (Nặng) — Sốc phản vệ nặng`), thực đơn tuần theo ngày. | **PASS** |
| 12 | `ios_khoa_11_teacher_pickups_light.png` | `Bàn giao trẻ` giáo viên: 4 ô thống kê (`Sĩ số lớp`, `Có mặt`, `Đang chờ`, `Đã về`), bộ lọc trạng thái, ô tìm kiếm, danh sách học sinh + nút `Bàn giao`, nút OTP `123` (`Icons.pin_outlined`) và `ClassSwitcher` ở AppBar. | **PASS** |
| 13 | `ios_khoa_11b_teacher_pickup_otp_sheet_light.png` | Modal bottom sheet **Đón hộ qua mã OTP** mới từ `Khoa`: mô tả rõ ràng, ô tìm kiếm `Tìm tên hoặc mã học sinh`, danh sách học sinh thật tải từ `GET /pickups/students-search`. | **PASS** |
| 14 | `ios_khoa_12_teacher_personal_profile_light.png` | Màn Hồ sơ cá nhân Giáo viên mới: SĐT `090****766`, Email `gv***@hoanang.edu.vn`, khối `Công tác & hợp đồng` (`GV001`, `Tổ Mẫu giáo (3 – 6 tuổi)`, `Cơ sở A`), khối `Tài khoản ngân hàng & lương` che mặc định `***.***.*** đ`. | **PASS** |

---

## 3. Khả Năng Đáp Ứng (Responsive), Trợ Năng (Accessibility) & Bảo Vệ Hành Vi

1. **Màn hình nhỏ 320dp & Phóng chữ 200% (`TextScaler.linear(2.0)`):**
   - Kiểm chứng tự động bằng `phase2_responsive_and_guard_test.dart` và `teacher_pickup_page_test.dart` — **0 lỗi `RenderFlex overflow`** trên `StudentCard`, `AppCardHeader`, `AttendanceCalendar`, `TeacherPickupPage`, `NotificationsPage`.
2. **Bảo vệ dữ liệu đang nhập (`FormGuardScope`):**
   - Tích hợp trên 7 biểu mẫu quan trọng (`ProfileRequestFormPage`, `LeaveRequestFormPage`, `CreatePickupPage`, `FeedbackFormPage`, `AnnouncementFormPage`, `StaffLeaveFormPage`, `PersonalProfileEditPage`): hiển thị hộp thoại xác nhận khi người dùng quay lại trong lúc có thay đổi chưa lưu.
3. **Che thông tin nhạy cảm (`PrivacyMask` + `PrivacyRevealButton` + `_PrivacyShieldOverlay`):**
   - `PayrollPage`, `AccountProfileCard`, `PersonalProfilePage` và `StudentProfilePage` che mặc định tiền lương, SĐT, email, mã BHYT, CCCD/BHXH/MST/STK; có `Semantics` đầy đủ cho nút hiện/ẩn.
   - `_PrivacyShieldOverlay` che toàn bộ màn hình ứng dụng ngay khi chuyển sang chế độ đa nhiệm (`AppLifecycleState.inactive / paused`).
4. **Banner bảo trì hệ thống (`_MaintenanceOverlayBanner`):**
   - Khi backend `Khoa` trả `503 MAINTENANCE_MODE`, hiển thị banner cảnh báo rõ ràng phía trên toàn ứng dụng và cho phép thử lại sạch khi bảo trì kết thúc.
5. **Trạng thái rỗng, lỗi, skeleton & phản hồi xúc giác:**
   - Toàn bộ danh sách có trạng thái loading (shimmer/skeleton), empty state thân thiện bằng tiếng Việt, error view có nút `Thử lại`, SnackBar thông báo khi kéo làm mới gặp lỗi, và `HapticFeedback` nhẹ ở các thao tác hoàn tất quan trọng.

**Kết luận kiểm toán UI/UX:** **ĐẠT TOÀN DIỆN (14/14 ảnh thực tế PASS, 0 lỗi tràn 320dp/200%, Dark Mode + Privacy Mask + Pickup OTP Sheet + Accessibility chuẩn xác).**
