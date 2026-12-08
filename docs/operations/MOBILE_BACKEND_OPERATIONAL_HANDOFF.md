# HOA NẮNG MOBILE — GÓI BÀN GIAO VẬN HÀNH & HỢP ĐỒNG KỸ THUẬT CHO BACKEND / INFRA (`OPS-03`, `OPS-06`, `OPS-07`, `OPS-11`)

- **Phạm vi cam kết:** Trong toàn bộ đợt gia cố `OPS-01..OPS-12`, phía Mobile giữ **`BACKEND_EDITS = 0`** và **`0` endpoint giả**. Tài liệu này tổng hợp đầy đủ các đầu việc, hợp đồng header/mã lỗi và danh sách kiểm thử staging cần đội Backend & DevOps phối hợp hoàn tất trước khi quyết định phát hành Production (`GO`).

---

## 1. Hành động Bảo mật Khẩn cấp (`OPS-01` — P0)

1. **Thu hồi phiên & Đổi mật khẩu tài khoản kiểm thử môi trường `HOANANG-A` (`chaosin3d.io.vn`):**
   - Đổi mật khẩu toàn bộ bộ tài khoản nghiệm thu từng được bàn giao trong tài liệu cũ (commit `b661a45` / `ec1f37c5afe4f0537c2947aa7c19bb6262bae9c3`).
   - Tăng `authVersion` trên các tài khoản đó để hủy hiệu lực mọi JWT cũ.
   - Cấp phát mật khẩu mới qua trình quản lý bí mật nội bộ của tổ chức (QA lưu cục bộ vào `.local/HOA_NANG_TEST_ACCOUNTS.local.md`, tuyệt đối không đưa vào Git).
   - **Điều kiện đóng (`Exit Criteria`):** Owner gửi xác nhận đã hoàn tất xoay vòng mật khẩu và thu hồi phiên.

---

## 2. Hợp đồng Mã Tương quan Chẩn đoán An toàn (`x-request-id` — `OPS-06` & `OPS-11`)

Mobile `0.2.4+6` đã hỗ trợ tự động trích xuất và hiển thị mã tương quan trong bảng **Thông tin chẩn đoán an toàn (`SafeDiagnosticsSheet`)** để đội vận hành tra cứu log server nhanh mà không cần hỏi thông tin cá nhân của phụ huynh/trẻ em.

- **Khuyến nghị cấu hình phía Backend / API Gateway (Nginx / Express middleware):**
  1. Gắn header phản hồi `X-Request-Id` (hoặc `X-Correlation-Id`, hoặc trường `requestId` trong body lỗi JSON) cho mọi response `4xx`/`5xx`.
  2. Định dạng tuân thủ biểu thức `^[A-Za-z0-9._:-]{4,64}$` (ví dụ UUIDv4 hoặc `req-20261208-9f8e7d6c`).
  3. **Tuyệt đối không** nhúng SĐT, email, `studentId` hay đoạn đầu JWT vào chuỗi `X-Request-Id` (Mobile `Failure.sanitizeRequestId` sẽ tự động từ chối mọi mã chứa mẫu giống JWT, email, SĐT Việt Nam hoặc CCCD).

---

## 3. Hợp đồng Quản lý Tương thích Phiên bản & Đề xuất Capabilities (`OPS-06`)

Mobile **không** tự chế endpoint kiểm tra phiên bản khi Backend chưa cung cấp. Hiện tại Mobile `0.2.4+6` đã sẵn sàng nhận diện các tín hiệu chuẩn sau từ Backend:

1. **Từ chối phiên bản Mobile cũ không còn tương thích:**
   - Khi Backend cần chặn một bản Mobile quá cũ không tương thích schema trọng yếu, trả **`HTTP 426 Upgrade Required`** (hoặc mã lỗi JSON `{"code": "CLIENT_UPDATE_REQUIRED", "message": "..."}` / `"API_VERSION_UNSUPPORTED"`).
   - Mobile sẽ dừng retry ngay lập tức, ánh xạ sang `VersionIncompatibleFailure` và hiển thị thông báo song ngữ VI/EN hướng dẫn người dùng cập nhật ứng dụng mới nhất.
2. **Bật/Tắt phân hệ theo trường (`TenantModules`):**
   - Giữ nguyên hợp đồng `tenant.enabledModules` + `tenant.moduleGateConfigured` trong `/auth/login` & `/auth/me`, kết hợp trả `403 {"code": "MODULE_DISABLED_BY_SUPERADMIN"}` khi phân hệ vừa bị thu hồi — Mobile tự động gọi lại `/auth/me` (tiết lưu 5 giây) để ẩn menu và chuyển hướng về `/module-unavailable`.
3. **Chế độ bảo trì toàn hệ thống:**
   - Trả `503 {"code": "MAINTENANCE_MODE", "message": "..."}` — Mobile dừng retry và bật banner bảo trì toàn cục.
4. **Đề xuất mở rộng tùy chọn cho giai đoạn mở rộng quy mô đa trường (không bắt buộc cho bản đầu):**
   - Bổ sung trường `minSupportedMobileVersion` (ví dụ `"0.2.4"`) trong phản hồi `GET /auth/me` hoặc endpoint công khai nhẹ để chủ động nhắc nâng cấp mềm trước khi cắt `HTTP 426`.

---

## 4. Các Khoảng trống Schema / Endpoint Nghiệp vụ Cần Backend Đồng bộ (`OPS-03` & `OPS-06`)

| Mã Hạng mục | Endpoint / Trường dữ liệu | Hiện trạng trên Mobile `0.2.4+6` | Đề xuất Xử lý phía Backend |
|---|---|---|---|
| **GAP-BE-01** (`STT 23`) | `PATCH /api/v1/attendance/leave-requests/:id/cancel` | Mobile đã có nút *Hủy đơn nghỉ* cho đơn `pending` của phụ huynh, xử lý êm `404`/`405`/`501` & xung đột `409`. | Mở route cho role `parent`, kiểm tra `requesterId == req.user._id && status === 'pending'`, cập nhật `status = 'cancelled'`. |
| **GAP-BE-02** (`HN-009` Store UGC) | Báo cáo / Chặn người dùng lạm dụng trong Chat 1:1 (`POST /chat/reports`, `POST /chat/blocks`) | Mobile đã nối lưu trữ thật `PATCH /chat/conversations/:id/archive` và hộp thoại an toàn `ChatSafetyDialog` (không dựng nút giả). | Triển khai API Report + Block + Moderation Queue theo Apple Guideline `1.2` & Google Play UGC Policy, **HOẶC** tắt module `chat` ở đợt duyệt Store đầu tiên. |
| **GAP-BE-03** (`OPS-03` Data Integrity) | Các trường tiền tệ VND (`/tuition/*`, `/accounting/*`, `/hr/payrolls/*`) và mảng `allergies[]`, `authorizedPickers[]` (`/students/:id`) | Mobile đã khóa fail-closed `MalformedResponseFailure`: từ chối tiền lẻ thập phân/tràn `> 10^15` và từ chối mảng chứa phần tử `null`/sai kiểu để không báo thiếu dị ứng hay sai công nợ. | Đảm bảo serializer Mongoose/Controller luôn chuẩn hóa số tiền thành số nguyên VND (`Math.round` có kiểm soát ở tầng tính toán server) và lọc bỏ phần tử `null` rác trước khi ghi DB. |
| **GAP-BE-04** (`M3` FCM Push) | Đăng ký/Hủy token thiết bị & gửi Push ẩn PII màn hình khóa | Mobile giữ mặc định `FCM_ENABLED=false` cho tới khi hạ tầng Firebase `M2` và Backend Push `M3` hoàn tất. | Xem đặc tả tích hợp FCM hiện hành: payload thông báo đẩy ra ngoài màn hình **không được chứa** mã đón trả OTP 6 số, chẩn đoán y tế chi tiết hoặc số tiền lương/học phí. |

---

## 5. Kịch bản Kiểm thử Bảo mật Đa Trường & Tính Nguyên tử trên Staging (`OPS-07` — `BLOCKED_EXTERNAL`)

Trước khi mở sử dụng thương mại cho nhiều trường trên môi trường thật, đội Backend & QA cần chạy nghiệm thu trên **Staging kết nối MongoDB Replica Set** cho 6 kịch bản server-side sau (Mobile không thể tự chứng minh thay quyền kiểm tra của Server):

1. **`BTEST-01` (Cross-Tenant BOLA):** Dùng JWT hợp lệ của `Parent/Teacher` thuộc `Tenant A` gọi trực tiếp `GET/PUT/POST` tới `studentId`, `classroomId`, `invoiceId`, `conversationId` của `Tenant B` → bắt buộc trả `403` hoặc `404` (`0` rò rỉ tồn tại bản ghi).
2. **`BTEST-02` (Intra-Tenant Sibling & Class Isolation):** `Parent 1` gọi `GET /students/:childOfParent2` hoặc đọc `care-reports` cùng lớp → chỉ nhận `studentNotes` của chính con mình (`0` lộ lưu ý riêng của bé khác cùng lớp).
3. **`BTEST-03` (Atomic Bulk Attendance & Idempotency):** Hai giáo viên cùng lớp gửi `POST /attendance/bulk` đồng thời hoặc client gửi lại cùng `Idempotency-Key` sau khi mạng chập chờn → dữ liệu nhất quán nguyên tử, không nhân bản bản ghi điểm danh hay phiếu thu.
4. **`BTEST-04` (Mid-Year Student Class Transfer & Withdrawal):** Chuyển bé từ `Lớp Chồi 1` sang `Lớp Chồi 2` hoặc chuyển trạng thái `withdrawn` khi phụ huynh và giáo viên lớp cũ đang mở ứng dụng → giáo viên lớp cũ lập tức mất quyền ghi điểm danh/nhận xét cho bé đó; Mobile `ChildScope` cập nhật đúng lớp/trạng thái mới sau refresh.
5. **`BTEST-05` (School-Year Rollover `schoolYear`):** Chuyển năm học mới trên tenant staging → kiểm chứng danh sách lớp, sổ điểm danh và công nợ lọc đúng niên khóa hiệu lực, tài khoản lịch sử không còn quyền ghi vào lớp đã đóng niên khóa.
6. **`BTEST-06` (Live Account Lock & Module Revocation):** Khóa tài khoản nhân sự (`status = inactive`) và thu hồi một module trong `tenant.enabledModules` khi ứng dụng đang mở → request kế tiếp trả `401 USER_INACTIVE` / `403 MODULE_DISABLED_BY_SUPERADMIN`, đưa Mobile thoát phiên hoặc khóa `/module-unavailable` tức thì.
