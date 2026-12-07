# HOA NẮNG MOBILE — MA TRẬN MÀN HÌNH & TRẠNG THÁI 116 ĐẦU VIỆC (PHỤ HUYNH & GIÁO VIÊN)

- **Phạm vi:** Ứng dụng Phụ huynh & Giáo viên — Lộ trình `06/12/2026 – 20/02/2027` (`116` đầu việc chính, `464` việc nhỏ).
- **Nguồn màn hình:** `github.com/danhhoa20005/hoa-nang-mobile` (`main`).
- **Kiến trúc:** Clean Architecture + 100% Full BLoC (`bloc_concurrency`, không Cubit), phân quyền server-authoritative + `TenantModules`.

---

## 1. Phân định rõ: Màn hình / Chức năng ĐÃ HOÀN THIỆN vs CHỈ XEM / CHƯA MỞ (Mục `01` & `116.2`)

### A. Nhóm chức năng ĐÃ HOÀN THIỆN & MỞ THAO TÁC ĐẦY ĐỦ trên Mobile

| Phân hệ | Phụ huynh (`parent`) | Giáo viên (`teacher` / `head_teacher` / `assistant_teacher`) |
|---|---|---|
| **Mở app, Đăng nhập & Phiên (`01–08`)** | Splash, Onboarding (Bỏ qua/Tiếp tục), Đăng nhập (tự mở Mã trường khi có sẵn, ẩn/hiện mật khẩu), Khôi phục phiên, Xóa sạch dữ liệu khi đổi tài khoản | Dùng chung hạ tầng xác thực, định tuyến thẳng vào `TeacherShell` theo vai trò, hủy mọi request in-flight khi đổi lớp/tài khoản |
| **Trang chủ & Điều hướng (`09–15, 45–48, 53–54`)** | 5 tab (`Trang chủ`, `Sổ bé`, `Đón trẻ`, `Tin nhắn`, `Menu` chia **5 nhóm**: Thông tin bé / Sinh hoạt & học tập / Tài chính / Trao đổi & hỗ trợ / Tài khoản), `ChildSwitcher` + chạm mở hồ sơ bé, tách riêng báo cáo cá nhân & báo cáo lớp (`P-01`), phân biệt đến trường vs đã đón về (`P-02`), 6 khối độc lập + `LastUpdatedLabel` trung thực (`PT-04`), ẩn module trường tắt | 5 tab (`Hôm nay`, `Lớp học`, `Chăm sóc`, `Tin nhắn`, `Menu` chia **4 nhóm** ưu tiên nghiệp vụ lớp lên đầu: Công việc lớp / Chăm sóc & dinh dưỡng / Công việc cá nhân / Tài khoản), `ClassSwitcher`, checklist chăm sóc & bàn giao thực tế (`T-01`), độc lập `attendance` với `reports` (`T-02`) & cảnh báo dị ứng đầu trang |
| **Hồ sơ học sinh & Chuyển lớp (`16–19, 49–52`)** | Xem hồ sơ bé, liên hệ phụ huynh & khẩn cấp, dữ liệu trường xác nhận, **lịch sử chuyển lớp**, tóm tắt sức khỏe/tiêm chủng; **Gửi & theo dõi yêu cầu sửa hồ sơ** (đối chiếu `Cũ → Đề nghị sửa` + xem trước trước khi gửi) | Danh sách lớp kèm tìm kiếm, trạng thái đi học & chip dị ứng từng bé; Hồ sơ chi tiết (phụ huynh liên hệ, BHYT che mặc định, lịch sử chuyển lớp, lịch điểm danh tháng, mở Sổ chăm sóc); **Thêm & Sửa học sinh trong lớp phụ trách** (`TEACHER_CREATE_FIELDS` / `TEACHER_MUTABLE` có xem trước) |
| **Điểm danh & Đơn xin nghỉ (`20–22, 55–59`)** | Lịch điểm danh tháng (tách có mặt/đi muộn/có phép/không phép/chưa ghi), chi tiết ngày, danh sách đơn nghỉ (lọc trạng thái + `Đã hủy` + tháng), tạo đơn nghỉ chống gửi trùng | Điểm danh lớp theo ngày (chọn nhanh cả lớp, sửa từng bé + ghi chú, giữ nháp + cảnh báo thoát, **bảng xem trước**, lưu diff báo lỗi từng dòng, xử lý unknown-write); Xem đơn nghỉ lớp kèm đối chiếu điểm danh trong ngày |
| **Sổ chăm sóc & Sức khỏe (`24–26, 60–66`)** | Sổ bé theo ngày (Ăn, Ngủ, Sức khỏe, Hoạt động, ghi chú riêng của bé — không lộ bé khác); Sức khỏe, biểu đồ tăng trưởng, dị ứng & lịch sử mũi tiêm (trạng thái + cơ sở tiêm) | Nhập báo cáo chăm sóc lớp (cảnh báo dị ứng trước khi ghi, xem trước trước khi lưu), ghi chú riêng gửi phụ huynh (có xem trước + cảnh báo thoát), lịch sử chăm sóc chọn ngày, **Ghi/Xóa cân nặng – chiều cao theo tháng** & **Thêm/Xóa mũi tiêm chủng** |
| **Đón trả trẻ (`27–29, 33, 67–70, 75`)** | Danh sách người đón (trạng thái trường xác minh, phương tiện), lịch đón, đăng ký đón (xem lại xác nhận rõ tên bé trước khi gửi, chống gửi lặp), hủy lịch đón `scheduled` | Danh sách đón trả theo lớp & chọn ngày, phát/xác minh **mã OTP 6 số** (gắn sẵn bé từ dòng danh sách), bàn giao trực tiếp đối chiếu danh tính, **hoàn tác có lý do** (tách xa nút xác nhận) |
| **Học phí & Thực đơn (`30–32, 34, 71–72, 74`)** | Học phí lọc theo **kỳ** & trạng thái, hiện đủ `Phải đóng / Đã đóng / Còn thiếu`, chi tiết khoản thu/miễn giảm/biên lai; Thực đơn chọn tuần/ngày, **cảnh báo dị ứng thực tế của bé** (chữ + icon), tách rõ *chưa công bố* vs *ngày không có món* | Thực đơn lớp chọn tuần/ngày, **Chi tiết bữa ăn lớp** (món dị ứng + danh sách bé liên quan + suất dự kiến/đã giao/đã nhận + xem ngày trước), **Xác nhận nhận suất ăn** (có bước xem lại) & **Lịch sử giao nhận suất** |
| **Công việc cá nhân Giáo viên (`76–85`)** | *(Không áp dụng)* | Nhật ký chấm công, **Chi tiết một ngày công** + lối tắt giải trình, **Đơn điều chỉnh/bù công** (`Lưu nháp / Sửa / Gửi duyệt / Hủy` + đối chiếu giờ cũ vs giờ đề nghị), **Lịch tuần** (phân biệt `Dạy chính` vs `Dạy thay` + chi tiết ca + thông báo nội bộ), **Xác nhận/Phản hồi bảng công tháng**, **Phiếu lương** (che số tiền nhạy cảm), **Xin nghỉ cá nhân** (có xem lại), **Nhiệm vụ** (lọc trạng thái & mức ưu tiên) |
| **Hoạt động, Thông báo & Trao đổi (`35–44, 73, 86–90`)** | Hoạt động trường/lớp lọc theo lớp của bé + tải thêm + **nút mở Sổ bé cùng ngày**; Chuông thông báo đồng bộ chưa đọc; Góp ý nhà trường; Chat 2 chiều với GV (tải thêm, gửi/sửa/xóa tin của mình, lọc theo bé, xem & khôi phục **Đã lưu trữ**); Hồ sơ cá nhân, Đổi mật khẩu, Ngôn ngữ VI/EN, Sáng/Tối, Cỡ chữ | Đăng thông báo lớp (có **Xem trước** + giữ nháp khi lỗi); Chat với phụ huynh (**lọc theo lớp**, gửi/sửa/xóa tin của mình, xem & khôi phục **Đã lưu trữ**); Chuông thông báo công việc/lớp; Hồ sơ nhân sự, Đổi mật khẩu, Ngôn ngữ VI/EN, Sáng/Tối, Cỡ chữ |

---

### B. Nhóm chức năng CHỈ XEM theo nghiệp vụ hoặc CHƯA MỞ trên Backend (`116.2`)

| STT | Chức năng / Giới hạn | Hiện trạng trên Mobile | Lý do nghiệp vụ / Phụ thuộc Backend |
|---:|---|---|---|
| **08.4** | Tự đăng ký tài khoản mới trên app | **Không mở (Theo thiết kế)** — hiển thị hướng dẫn liên hệ nhà trường cấp tài khoản | Quy định bảo mật trường học: tài khoản Phụ huynh & Giáo viên do nhà trường khởi tạo và liên kết hồ sơ trẻ |
| **17.3** | Phụ huynh sửa trực tiếp hồ sơ gốc của trẻ / xem số CCCD định danh thô | **Chỉ xem + Che định danh** — sửa qua luồng gửi *Yêu cầu chỉnh sửa hồ sơ* (`19`) | Dữ liệu hộ tịch/sức khỏe gốc của trẻ cần nhà trường đối chiếu duyệt trước khi ghi đè |
| **23** | **Phụ huynh hủy trực tiếp đơn xin nghỉ học đang chờ (`pending`)** | **Đã hoàn thiện logic + hộp xác nhận & khóa sau cờ capability `canCancelPendingLeave = false`** (`P-06`): ẩn nút hủy chưa chạy được trên backend hiện hành, không tự gọi `PATCH` gây lỗi `501`, và hiển thị hướng dẫn liên hệ giáo viên lớp / văn phòng nhà trường | **Chờ mở route Backend (`BLOCKED_EXTERNAL`):** Model `StudentLeaveRequest` đã có trạng thái `'cancelled'`, cần bổ sung route `PATCH /api/v1/attendance/leave-requests/:id/cancel` cho role `parent` (`requesterId == req.user._id && status == 'pending'`) trong `schoolAttendanceRoutes.js` để bật `canCancelPendingLeave = true` |
| **29.1** | Nhập tay người lạ chưa xác minh trực tiếp vào lệnh đón trẻ trong ngày | **Không cho gửi trực tiếp vào `POST /pickups`** — điều hướng rõ sang *Gửi yêu cầu đăng ký người đón mới* (`/parent/profile-requests/new`) | Quy tắc an toàn đón trẻ: `pickupController.js` bắt buộc `pickerId` nằm trong `authorizedPickers` đã được nhà trường duyệt ảnh/giấy tờ |
| **31.4** | Phụ huynh thanh toán trực tuyến / sửa số tiền học phí trên app | **Chỉ xem (`Read-only` 100%)** | Đúng yêu cầu mục `31.4` & `96.4`: Phụ huynh chỉ đối chiếu hóa đơn, lịch sử đóng và biên lai |
| **51.1** | Giáo viên sửa các trường hộ tịch nhạy cảm hoặc dị ứng gốc khi `PUT /students/:id` | Form sửa của Giáo viên chỉ mở đúng `TEACHER_MUTABLE` (`healthInsuranceCode`, `bloodType`, `notes`) | Backend `assertTeacherAllowedFields` khóa chặt các trường ngoài danh mục để bảo vệ dữ liệu chuẩn của trường |
| **59.4** | Giáo viên duyệt hoặc từ chối đơn xin nghỉ của học sinh | **Chỉ theo dõi & đối chiếu điểm danh (`0` nút duyệt/từ chối)** | Đúng yêu cầu mục `59.4`: thẩm quyền duyệt đơn nghỉ thuộc Ban Giám hiệu |
| **83.4** | Giáo viên chỉnh sửa phiếu lương | **Chỉ xem + Che mặc định (`***`)** | Đúng yêu cầu mục `83.4` |
| **85.2** | Giáo viên giao/tạo nhiệm vụ mới cho nhân sự khác | **Chỉ xem nhiệm vụ được giao & cập nhật tiến độ của mình** | Đúng yêu cầu mục `85.2`: quyền giao việc thuộc Ban Giám hiệu |

---

## 2. Đối chiếu nhanh toàn bộ 13 Phần (`01` → `116`)

| Phần | STT | Nhóm công việc | Trạng thái Mobile |
|---:|---|---|---|
| 1 | `01–08` | Nhận diện và nền tảng mobile dùng chung | **HOÀN THÀNH (`8/8`)** |
| 2 | `09–15` | Phụ huynh — Thiết kế riêng và trang chủ | **HOÀN THÀNH (`7/7`)** |
| 3 | `16–26` | Phụ huynh — Hồ sơ, điểm danh, xin nghỉ và chăm sóc | **HOÀN THÀNH MOBILE (`11/11`)** *(mục `23` chờ mở 1 route hủy đơn trên Backend)* |
| 4 | `27–34` | Phụ huynh — Đón trẻ, học phí và thực đơn | **HOÀN THÀNH (`8/8`)** |
| 5 | `35–44` | Phụ huynh — Hoạt động, trao đổi và tài khoản | **HOÀN THÀNH (`10/10`)** |
| 6 | `45–54` | Giáo viên — Thiết kế riêng, trang chủ và lớp học | **HOÀN THÀNH (`10/10`)** |
| 7 | `55–66` | Giáo viên — Điểm danh, chăm sóc và sức khỏe | **HOÀN THÀNH (`12/12`)** |
| 8 | `67–75` | Giáo viên — Đón trả, bữa ăn và thông báo lớp | **HOÀN THÀNH (`9/9`)** |
| 9 | `76–85` | Giáo viên — Chấm công, lịch, lương và công việc cá nhân | **HOÀN THÀNH (`10/10`)** |
| 10 | `86–90` | Giáo viên — Trao đổi và tài khoản | **HOÀN THÀNH (`5/5`)** |
| 11 | `91–98` | Kiểm thử riêng phần Phụ huynh | **ĐÃ CÓ AUTOMATED SUITE ĐẦY ĐỦ (`8/8`)** |
| 12 | `99–108` | Kiểm thử riêng phần Giáo viên | **ĐÃ CÓ AUTOMATED SUITE ĐẦY ĐỦ (`10/10`)** |
| 13 | `109–116` | Kiểm thử liên kết, sửa lỗi và bàn giao | **AUTOMATED + BÀN GIAO HOÀN TẤT** *(mục `113` đo hiệu năng/TalkBack/VoiceOver vật lý thực hiện khi cắm máy thật)* |
