# UI/UX Guideline

Tài liệu thiết kế trải nghiệm dựa trên Material Design 3, Apple HIG và prototype tham chiếu (`school_mobile_prototype.html`).

## 1. Kiến trúc thông tin (Information Architecture)

### Phụ huynh (`ParentShell`, màu chủ đạo `#087E71`)
1. **Trang chủ**: Lời chào + tên phụ huynh + chuông thông báo → Hero bé đang chọn (`ChildSwitcher`) → Trạng thái điểm danh hôm nay → Sổ chăm sóc hôm nay → Thực đơn hôm nay → Học phí cần đóng → Thông báo lớp → Truy cập nhanh (Xin nghỉ, Điểm danh, Thực đơn, Học phí, Sức khỏe, Góp ý).
2. **Sổ bé**: Timeline sổ lớp + nhật ký riêng theo ngày, lọc ngày, hiển thị rõ lưu ý riêng của bé.
3. **Đón trẻ**: Danh sách người được ủy quyền đón, lịch đón sắp tới/hôm nay (hủy được khi `scheduled`), lịch sử đón trả, nút đăng ký người đón.
4. **Tin nhắn**: Hội thoại 1-1 với giáo viên của bé, mở hội thoại mới từ danh bạ được phép, chat thread phân trang.
5. **Tài khoản**: Hồ sơ phụ huynh, lối vào Hồ sơ bé / Sức khỏe / Yêu cầu đổi hồ sơ / Góp ý / Học phí / Thông báo, Đổi mật khẩu, Cài đặt (Sáng/Tối/Hệ thống, Tiếng Việt/English, Rung phản hồi), Quyền riêng tư, Liên hệ nhà trường, Đăng xuất.

### Giáo viên (`TeacherShell`, màu chủ đạo `#345BC5`)
1. **Hôm nay**: Lời chào + tên giáo viên + `ClassSwitcher` + chuông → Tổng quan điểm danh lớp → Tóm tắt đón trả hôm nay → Đơn nghỉ chờ duyệt (chỉ xem) → Cảnh báo dị ứng → Việc cần làm (`operationalAlerts`) → Truy cập nhanh (Điểm danh, Sổ chăm sóc, Đón trả, Thông báo lớp, Thực đơn).
2. **Lớp học**: Danh sách trẻ lớp đang chọn (tìm kiếm, lọc trạng thái điểm danh hôm nay, phân trang) → Hồ sơ trẻ (thông tin, cảnh báo sức khỏe nổi bật, liên hệ được phép, lịch sử điểm danh 30 ngày).
3. **Chăm sóc**: Form sổ chăm sóc lớp theo ngày + lưu ý riêng từng bé (giữ bản nháp trong bộ nhớ), xem trước + xác nhận gửi, nhật ký riêng từng bé, lịch sử sổ.
4. **Tin nhắn**: Hội thoại 1-1 với phụ huynh các bé trong lớp được phân công.
5. **Cá nhân**: Chấm công cá nhân, Lịch làm việc, Bảng công cần xác nhận, Phiếu lương, Đơn nghỉ cá nhân, Thông báo nội bộ, Thông báo, Đổi mật khẩu, Cài đặt, Quyền riêng tư, Liên hệ nhà trường, Đăng xuất.

## 2. Hành vi bắt buộc trên mọi màn hình

- **Đủ 4 trạng thái**: Loading (`AppSkeleton`), Empty (`AppEmptyState`), Error (`AppErrorState`, phân biệt mạng/quyền/module — không bao giờ quy lỗi thành rỗng), Success + Pull-to-refresh.
- **Độ mới dữ liệu**: Hiển thị `LastUpdatedLabel` ("Cập nhật lúc HH:mm") trên các màn số liệu/trạng thái; khi offline hiện `AppOfflineBanner`.
- **Chống mất dữ liệu**: Form có thay đổi chưa lưu (`Attendance`, `TeacherCare`) hỏi xác nhận trước khi thoát hoặc đổi lớp/ngày.
- **An toàn trẻ em**: Bàn giao đón trả yêu cầu tích xác nhận đã đối chiếu danh tính, không optimistic update, hoàn tác bắt buộc nhập lý do.
- **Tiếp cận (Accessibility)**:
  - Touch target ≥ 48×48dp (`AppSizes.minTouch`).
  - Không dùng màu sắc là tín hiệu duy nhất (`AppStatusChip` luôn kèm icon + nhãn chữ).
  - Hỗ trợ text scale tới 200%, độ rộng nhỏ từ 320dp, bàn phím không che nút gửi (`viewInsets`, cuộn được).
  - Tôn trọng `MediaQuery.disableAnimations` (Reduced Motion).
  - Hỗ trợ Light Mode & Dark Mode (đối chiếu độ tương phản WCAG AA).
- **Không sao chép dashboard web**: Chỉ đưa nghiệp vụ cốt lõi của phụ huynh & giáo viên, không đưa quản trị/kế toán/bảo vệ.
