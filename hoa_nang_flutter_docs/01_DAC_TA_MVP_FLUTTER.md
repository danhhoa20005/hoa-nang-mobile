# ĐẶC TẢ SẢN PHẨM MVP — HOA NẮNG MOBILE

> Phiên bản tài liệu: 1.1 — 29/10/2026  
> Nền tảng: Flutter (Android, iOS)  
> Mã nguồn máy chủ tham chiếu: `Loc5783/school-management-api`, nhánh `feature/teacher-student-import`, bản ghi `d8ad4b4` (28/10/2026).  
> Trạng thái: Đã đối chiếu trực tiếp với route, controller và model của nhánh `feature/teacher-student-import`.  
> Ngôn ngữ giao diện & chú thích: Tiếng Việt.

## 1. Mục đích và nguyên tắc sản phẩm

Xây dựng **một ứng dụng Flutter quy mô lớn, dễ mở rộng** cho trường mầm non Hoa Nắng, dùng chung máy chủ Node.js + Express và MongoDB với website React. Ứng dụng ưu tiên thao tác hằng ngày của phụ huynh và giáo viên trên điện thoại. Website giữ các nghiệp vụ cấu hình, nhập liệu Excel hàng loạt, quản trị và tài chính phức tạp.

**Quy tắc sản phẩm bất biến**:
1. Flutter không truy cập MongoDB trực tiếp; mọi dữ liệu đi qua API đã xác thực.
2. Không xây lại nghiệp vụ đã có ở máy chủ; không tính tiền, quyết định quyền hoặc xác thực người đón chỉ ở điện thoại.
3. Quyền phía giao diện chỉ phục vụ trải nghiệm; máy chủ phải tiếp tục kiểm tra vai trò **và** phạm vi từng bản ghi (`studentId`, `classroomId`).
4. Giao diện không cho phép thao tác nguy hiểm khi không có mạng hoặc kết quả xác minh từ máy chủ.
5. MVP dùng **Clean Architecture chuẩn app lớn theo từng tính năng (`presentation → domain ← data`) + Full `Bloc<Event, State>`**, **tuyệt đối không dùng `Cubit`** và không dùng thư viện quản lý trạng thái khác.
6. Mọi màn hình bắt buộc tách **`Page` (`pages/*_page.dart`)** + **`Form` (`forms/*_form.dart`)** + **`Widgets` (`widgets/*.dart`)**; mọi `Event`/`State`/`Bloc` phải có chú thích `///` tiếng Việt rõ ràng; không để bất kỳ file nào đảm nhiệm quá nhiều dòng (tuân thủ giới hạn dòng ở `02_RULE_CLEAN_ARCHITECTURE_FULL_BLOC.md`).
7. Không thêm “ghost package”: không dùng thư viện không khai báo, không dùng phụ thuộc không cần thiết, không thêm thư viện chỉ để giải quyết tác vụ nhỏ đã có sẵn trong Flutter/Dart. Không dùng `go_router`, `get_it`, `freezed`, `build_runner` hoặc bộ sinh mã trong MVP.

### 1.1. Người dùng chính

- **Phụ huynh (`parent`)**: theo dõi con đã liên kết, hồ sơ sức khỏe/người đón, lịch sử điểm danh, đơn xin nghỉ, sổ chăm sóc, lịch đón trẻ, học phí và thông báo.
- **Giáo viên (`teacher`)**: quản lý lớp được phân công, danh sách học sinh, điểm danh hằng ngày, sổ chăm sóc cá nhân/lớp, thông báo lớp và xác nhận bàn giao đón trẻ trong phạm vi quyền.
- **Vai trò sau MVP**: `guard`, `hr`, `principal`, `accountant`, `chef`, `admin`. Nếu đăng nhập bằng vai trò chưa được hỗ trợ trong MVP, ứng dụng hiển thị màn hình `UnsupportedRolePage` rõ ràng và không cấp một trang của vai trò khác.

### 1.2. Không thuộc MVP

- Nhận diện khuôn mặt trên điện thoại; tự mở cổng; tự xác nhận bàn giao trẻ dựa trên camera.
- Thanh toán trực tuyến, đối soát ngân hàng trực tiếp, tự động tạo hóa đơn, nhập Excel hàng loạt trên điện thoại.
- Lập bảng lương, quản trị tài khoản, phân quyền, điều chỉnh khoản thu/chi, quản trị kho bếp.
- Hoạt động hoàn toàn ngoại tuyến đối với điểm danh, xin nghỉ, đón trẻ hoặc các thao tác ghi khác.

## 2. Kiến trúc hệ thống và phạm vi trách nhiệm

```text
Phụ huynh / Giáo viên
        ↓
Hoa Nắng Mobile — Flutter (Clean Architecture + Full Bloc)
  Page (BlocProvider)
    → Form (BlocListener / BlocBuilder / BlocSelector)
      → Widgets con
        → Event (ghi chú /// rõ ràng)
          → Bloc<Event, State>
            → UseCase (1 file / 1 tác vụ)
              → Repository (abstract contract)
                → RepositoryImpl
                  → RemoteDataSource (ApiClient / Dio)
                        ↓ HTTPS (Bearer JWT + Idempotency-Key khi cần)
                Node.js / Express / JWT (feature/teacher-student-import)
                        ↓
                     MongoDB
```

- Flutter chịu trách nhiệm hiển thị, kiểm tra đầu vào phục vụ trải nghiệm, quản lý phiên, nạp dữ liệu, xử lý trạng thái tải/lỗi và điều hướng.
- API là nguồn sự thật cuối cùng đối với quyền truy cập, quan hệ phụ huynh–học sinh (`parentInfo.studentIds`), lớp giáo viên (`Classroom.teachers` / `homeroomTeacherId`), học phí, điểm danh và sự kiện đón trẻ.
- Bắt buộc cấu hình biến môi trường `API_BASE_URL`, không ghi cố định địa chỉ `localhost` trong mã sản phẩm.
- Chỉ kết nối HTTPS trong môi trường thật. Trong môi trường phát triển có thể cho phép HTTP bằng cấu hình riêng.

## 3. Danh mục chức năng MVP và tiêu chí nghiệm thu

Quy ước: **P0** = bắt buộc phát hành MVP; **P1** = tăng giá trị, triển khai sau khi P0 ổn; **P2** = giai đoạn tiếp theo.

### 3.1. Nền tảng dùng chung — P0

| Mã | Hạng mục | Yêu cầu và kết quả nghiệm thu |
|---|---|---|
| CORE-01 | Khởi tạo ứng dụng | Chạy Android/iOS; cấu trúc `app/core/shared/features`; không chứa thông tin bí mật trong mã. |
| CORE-02 | Hệ thống giao diện | Màu sắc, chữ, khoảng cách, trạng thái rỗng, đang tải, mất kết nối, lỗi và xác nhận hành động thống nhất. |
| AUTH-01 | Đăng nhập | `LoginPage` + `LoginForm` + `LoginBloc`; xử lý mã `403 PARENT_STUDENT_NOT_LINKED`; chặn bấm liên tục; không lưu mật khẩu. |
| AUTH-02 | Khôi phục phiên | Khi mở app, gọi `GET /api/auth/me` để xác minh lại; mã hết hạn/chặn tài khoản → xóa phiên và về đăng nhập. |
| AUTH-03 | Đăng xuất & Đổi mật khẩu | Xóa phiên an toàn, xóa dữ liệu cá nhân trong bộ nhớ; đổi mật khẩu qua `POST /api/auth/me/password` (tăng `authVersion`) xong bắt buộc đăng nhập lại. |
| AUTH-04 | Điều hướng theo vai trò | `parent` vào giao diện phụ huynh, `teacher` vào giao diện giáo viên; vai trò chưa hỗ trợ nhận `UnsupportedRolePage`. |
| CORE-03 | Xử lý lỗi API | Phân biệt 400/401/403/404/409/422/429/5xx, mất mạng và hết thời gian kết nối; không hiển thị lỗi kỹ thuật thô. |
| CORE-04 | Kết nối an toàn | HTTPS môi trường thật, mã đăng nhập trong `flutter_secure_storage`, tự gắn Bearer token. |

### 3.2. Phụ huynh — P0

| Mã | Màn hình/chức năng | Tiêu chí nghiệm thu |
|---|---|---|
| PAR-01 | Trang chủ phụ huynh | Hiện danh sách con đã liên kết (`StudentSummary`), lớp, trạng thái hiện tại; một phụ huynh nhiều con có thể đổi con đang xem qua `ChildSelectorBar`. |
| PAR-02 | Hồ sơ con | Gọi `GET /api/students/:id` (`StudentDetail`) hiển thị thông tin cơ bản, dị ứng (`allergies`), bệnh lý (`disease`), liên hệ khẩn cấp (`emergencyContact`), người được đón (`authorizedPickers`) và lịch sử chuyển lớp (`GET /api/students/:id/transfer-history`). |
| PAR-03 | Lịch sử điểm danh | Xem theo khoảng ngày (`startDate`, `endDate`), trạng thái rõ ràng (`present`, `late`, `absent`, `absent_permission`); đổi con không lẫn dữ liệu. |
| PAR-04 | Đơn xin nghỉ | Tạo và xem đơn theo con đã liên kết (`POST/GET /api/attendance/leave-requests`); kiểm tra lý do 5–1000 ký tự, ít nhất 1 ngày T2–T6; hiển thị `pending`, `approved`, `rejected`. |
| PAR-05 | Học phí chỉ đọc | Xem khoản phải đóng (`totalAmount`), đã đóng (`paidAmount`), còn nợ (`max(0, totalAmount - paidAmount)`), lịch sử thanh toán và điều chỉnh theo kỳ `MM-YYYY`. |
| PAR-06 | Lịch đón trẻ | Xem/tạo/hủy lịch đón (`GET/POST /api/pickups`, `PATCH /api/pickups/:id/cancel`); chọn `pickerId` từ `authorizedPickers`; hiển thị mã `pickupQrPayload` hỗ trợ đối chiếu. |
| PAR-07 | Sổ chăm sóc & Thông báo lớp | Xem sổ chăm sóc cá nhân (`GET /api/students/:id/daily-reports`), sổ chăm sóc lớp (`GET /api/class-communication/care-reports`) và thông báo lớp (`GET /api/class-communication/announcements`). |
| PAR-08 | Thông báo & Tài khoản | Danh sách thông báo (`GET /api/notifications`), đánh dấu đã đọc (`PATCH /:id/read`, `PATCH /read-all`); thông tin cá nhân, đổi mật khẩu, đăng xuất. |

### 3.3. Giáo viên — P0

| Mã | Màn hình/chức năng | Tiêu chí nghiệm thu |
|---|---|---|
| TEA-01 | Trang chủ giáo viên | Hiển thị lớp được phân công (`GET /api/classrooms`), sĩ số (`statistics.currentStudents` / `maxSize`), thông báo và lối tắt điểm danh. |
| TEA-02 | Danh sách lớp và học sinh | Chỉ xem lớp được giao; tìm kiếm theo tên/mã `HS-YYYY-XXXXXX`, phân trang; xem hồ sơ chi tiết và cập nhật ghi chú học sinh (`PUT /api/students/:id` với `notes`, `avatar`). |
| TEA-03 | Điểm danh hằng ngày | Xem điểm danh lớp theo ngày (`GET /api/attendance/class/:classroomId?date=YYYY-MM-DD`), ghi điểm danh hàng loạt (`POST /api/attendance/bulk`) và cập nhật từng học sinh (`PUT /api/attendance/:id`). |
| TEA-04 | Báo cáo chăm sóc | Ghi/xem sổ chăm sóc cá nhân (`PUT /api/students/:id/daily-reports`) và sổ chăm sóc lớp kèm lưu ý riêng từng trẻ (`PUT /api/class-communication/care-reports`). |
| TEA-05 | Thông báo lớp & Đón trẻ | Xem/soạn thông báo lớp (`GET/POST /api/class-communication/announcements`); xem danh sách đón trẻ của lớp và xác nhận bàn giao (`PATCH /api/pickups/:id/confirm`). |
| TEA-06 | Tài khoản | Hiển thị thông tin cá nhân, đổi mật khẩu, đăng xuất và xử lý phiên hết hạn. |

### 3.4. Các chức năng P1 và P2

| Mã | Ưu tiên | Chức năng | Tuyến API đã có trên nhánh `feature/teacher-student-import` |
|---|---|---|---|
| P1-01 | P1 | Nhắn tin phụ huynh–giáo viên | `/api/chat/contacts`, `/api/chat/conversations`, `/api/chat/conversations/:id/messages` |
| P1-02 | P1 | Yêu cầu chỉnh sửa hồ sơ con | `POST / GET /api/student-profile-change-requests` |
| P1-03 | P1 | Phụ huynh gửi phản hồi & đánh giá giáo viên | `/api/parent-feedback` & `/api/parent-teacher-evaluations` |
| P1-04 | P1 | Thông báo đẩy (Push Notifications) | Cần bổ sung dịch vụ FCM/APNs phía máy chủ |
| P2-01 | P2 | Giao diện bảo vệ trực cổng | `/api/guard/*` (dashboard, visitors, incidents, handovers, emergency-mode, devices) |
| P2-02 | P2 | Chấm công & Nhân sự nội bộ | `/api/timekeeping/*` & `/api/hr/*` |

## 4. Hợp đồng API đã xác minh từ nhánh `feature/teacher-student-import`

Bảng dưới đây đối chiếu trực tiếp từ `backend/app.js`, `backend/src/routes/*.js` và `backend/src/controllers/*.js` (bản ghi `d8ad4b4`):

| Phân hệ | Phương thức | Đường dẫn thực tế | Quyền truy cập (`roleCheck` + Scope) | Ghi chú hợp đồng dữ liệu quan trọng |
|---|---|---|---|---|
| **Xác thực** | `POST` | `/api/auth/login` | Công khai (Rate limit 10 lần/15p) | Body: `{ username, password }`. Trả `{ message, user, token }`. Nếu parent chưa gắn con → `403` (`code: 'PARENT_STUDENT_NOT_LINKED'`). |
| **Xác thực** | `GET` | `/api/auth/me` | Đã đăng nhập (`auth`) | Trả object `User` (đã bỏ `passwordHash`) + mảng chuỗi `permissions`. |
| **Xác thực** | `POST` | `/api/auth/me/password` | Đã đăng nhập (`auth`) | Body: `{ currentPassword, newPassword }` (8–72 ký tự). Tăng `authVersion` → buộc đăng nhập lại. |
| **Lớp học** | `GET` | `/api/classrooms` | `teacher`, `admin`, `principal`, `hr` | Giáo viên chỉ nhận các lớp được phân công. |
| **Lớp học** | `GET` | `/api/classrooms/:id` | `teacher` (trong scope), `admin`, `principal`, `hr` | Trả chi tiết lớp, `maxSize`, `statistics.currentStudents`, `teachers`. |
| **Học sinh** | `GET` | `/api/students` | `parent` (con liên kết), `teacher` (lớp phụ trách) | Query: `classroomId`, `status`, `schoolYear`, `search`, `sortBy`, `sortOrder`, `page`, `limit`. Trả `StudentSummary` (`mode = 'list'`) + `pagination`. |
| **Học sinh** | `GET` | `/api/students/:id` | `parent` (con liên kết), `teacher` (lớp phụ trách) | Trả `StudentDetail` (`mode = 'detail'`): có `allergies`, `disease`, `emergencyContact`, `authorizedPickers`, `notes`. |
| **Học sinh** | `PUT` | `/api/students/:id` | `teacher` (chỉ sửa `avatar`, `notes`), `admin` | Nếu `parent` gọi sẽ bị trả `403` (bắt buộc qua yêu cầu duyệt hồ sơ). |
| **Học sinh** | `GET` | `/api/students/:id/transfer-history` | `parent`, `teacher`, `hr`, `principal`, `admin` | Lịch sử chuyển lớp của học sinh (với `parent` đã ẩn thông tin nội bộ). |
| **Chăm sóc** | `GET/PUT` | `/api/students/:id/daily-reports` | Đọc: `parent`, `teacher`; Ghi: `teacher`, `admin` | Body `PUT`: `{ reportDate, activities, meals, sleep, health }` (không ghi ngày tương lai). |
| **Chăm sóc lớp** | `GET/PUT` | `/api/class-communication/care-reports` | Đọc: `parent`, `teacher`; Ghi: `teacher`, `admin`, `principal` | Body `PUT`: `{ classroomId, reportDate, activities, meals, sleep, health, studentNotes: [{ studentId, note }] }`. |
| **Thông báo lớp** | `GET/POST` | `/api/class-communication/announcements` | Đọc: `parent`, `teacher`; Ghi: `teacher`, `admin`, `principal` | Body `POST`: `{ classroomId, title, content }` (`title` ≤ 160, `content` ≤ 2000). |
| **Điểm danh** | `GET` | `/api/attendance/student/:studentId` | `parent` (con liên kết), `teacher` (lớp phụ trách) | Query: `startDate`, `endDate` (`YYYY-MM-DD`). Tối đa 100 bản ghi gần nhất. |
| **Điểm danh** | `GET` | `/api/attendance/class/:classroomId` | `teacher` (lớp phụ trách), `admin`, `principal` | Query: `date` (`YYYY-MM-DD`). Phụ huynh gọi sẽ nhận `403`. |
| **Điểm danh** | `POST` | `/api/attendance` | `teacher`, `admin` | Điểm danh lẻ 1 học sinh hôm nay. Đã có bản ghi trong ngày → `409`. |
| **Điểm danh** | `POST` | `/api/attendance/bulk` | `teacher`, `admin` | Body: `{ classroomId, attendDate, records: [{ studentId, status, checkInTime, note }] }`. |
| **Điểm danh** | `PUT` | `/api/attendance/:id` | `teacher` (lớp phụ trách), `admin` | Cập nhật `status`, `checkInTime`, `checkOutTime`, `pickerName`, `note`. |
| **Đơn xin nghỉ** | `POST/GET` | `/api/attendance/leave-requests` | `POST`: `parent`; `GET`: `parent`, `teacher`, `admin`, `principal` | Body `POST`: `{ studentId, startDate, endDate, reason }` (`reason` 5–1000 ký tự). Trùng đơn `pending`/`approved` → `409`. |
| **Đón trẻ** | `GET/POST` | `/api/pickups` | `GET`: `parent`, `teacher`, `admin`, `principal`; `POST`: `parent` | Query `GET`: `pickupDate`, `studentId`, `classroomId`. Body `POST`: `{ studentId, pickerId, pickupDate, expectedPickupTime, note }`. |
| **Đón trẻ** | `PATCH` | `/api/pickups/:id/cancel` | `parent` (sở hữu lịch) | Body: `{ reason }`. Chỉ hủy được khi `status === 'scheduled'`. |
| **Đón trẻ** | `PATCH` | `/api/pickups/:id/confirm` | `teacher`, `admin` | Body: `{ confirmationNote, photoCompared, vehicleCompared }`. |
| **Học phí** | `GET` | `/api/finance/tuition/student/:studentId` | `parent` (con liên kết), `accountant`, `principal`, `admin` | Danh sách hóa đơn theo học sinh, sắp xếp `period` giảm dần. |
| **Học phí** | `GET` | `/api/finance/payment/invoice/:invoiceId` | `parent` (con liên kết), `accountant`, `principal`, `admin` | Lịch sử các lần đóng tiền của một hóa đơn. |
| **Học phí** | `GET` | `/api/finance/tuition/:id/adjustments` | `parent` (con liên kết), `accountant`, `principal`, `admin` | Lịch sử điều chỉnh khoản thu của hóa đơn. |
| **Học phí** | `GET` | `/api/finance/receipt/:paymentId` | `parent` (con liên kết), `accountant`, `principal`, `admin` | Chi tiết biên lai thanh toán. |
| **Thông báo** | `GET` | `/api/notifications` | Đã đăng nhập (`auth`) | Query: `page`, `limit` (tối đa 50), `unread` (`true`/`false`). Trả `{ success, data, unread, pagination }`. |
| **Thông báo** | `PATCH` | `/api/notifications/:id/read` & `/read-all` | Đã đăng nhập (`auth`) | Đánh dấu 1 thông báo hoặc toàn bộ thông báo là đã đọc. |
