# Known Issues & Backend Contract Gaps

## 1. Lỗi backend đã phát hiện và sửa trên nhánh riêng

| # | Mô tả | Trạng thái |
|---|---|---|
| B01 | `PUT /class-communication/care-reports` luôn trả **500** (`MongoServerError: Updating the path 'tenantId' would create a conflict at 'tenantId'`) do `classroomCommunicationController.js:132-135` đặt `tenantId` vào cả `$set` và `$setOnInsert`. | **Đã sửa** trên nhánh `fix/class-care-report-upsert` (commit `c53182e`) và merge vào `feature/flutter-mobile`. **Lưu ý**: Server LAN `192.168.1.150:5001` vẫn sẽ lỗi 500 cho đến khi deploy bản sửa này; mobile hiển thị lỗi rõ ràng và giữ bản nháp. |

## 2. Giới hạn & sai lệch hợp đồng backend (cần bổ sung nếu lên P2)

| # | Hạng mục | Ảnh hưởng trên mobile | Khuyến nghị backend |
|---|---|---|---|
| G01 | Chưa có endpoint **refresh token** (`JWT_EXPIRES_IN=8h`) | Hết phiên phải đăng nhập lại | Bổ sung refresh token rotation + revoke |
| G02 | Chưa có **Push Notification** (FCM/APNs + device token registration) | Thông báo chỉ xem trong app | Bổ sung đăng ký thiết bị, không lộ tên/tình trạng trẻ trên lock screen |
| G03 | Chưa có **Realtime Chat** (WebSocket/SSE chat) | Mobile dùng polling foreground 10s có backoff, dừng khi background | Bổ sung WebSocket/SSE có kiểm tra tenant & conversation scope |
| G04 | Chưa có hợp đồng **upload/truy cập ảnh an toàn** cho sổ chăm sóc mobile | Mobile không hiển thị/tải ảnh | Bổ sung signed URL có TTL ngắn + kiểm quyền theo tenant |
| G05 | `GET /api/v1/health` trả tĩnh `mode: "saas_phase1a"` dù server chạy `phase1e` | Mobile không suy luận module từ `/health` mà dựa `tenant.enabledModules` + HTTP 403/404/501 | Trả `req.app.get('saasMode')` thật |
| G06 | OpenAPI `/api-docs.json` chỉ có 64 path, thiếu nhiều route mobile đang dùng | Đã đối chiếu trực tiếp router/controller + kiểm chứng local | Cập nhật swagger docs khớp router |
| G07 | `GET /attendance/leave-requests` (parent) lọc theo `requesterId`, không lọc theo `parentInfo.studentIds` hiện tại | Phụ huynh bị gỡ liên kết vẫn thấy đơn cũ; dữ liệu seed có đơn gán sai `requesterId` | Lọc thêm `studentId: { $in: linkedIds }` |
| G08 | `GET /pickups` không truyền `pickupDate` mặc định chỉ trả ngày hôm nay | Mobile thêm bộ chọn ngày nhanh (Hôm nay / Ngày mai / Chọn ngày) | Cho phép lọc khoảng ngày `startDate`/`endDate` cho lịch sử |
| G09 | `tests/parentStudentScope.test.js` (backend) có 1 test sẵn lỗi ở dòng 546 trên nhánh `Khoa` gốc (trước mọi thay đổi mobile) | Không do mobile gây ra | Nhóm backend kiểm tra fixture/test này |

## 3. Hạng mục chưa kiểm chứng trên môi trường dùng chung

- **Server LAN `http://192.168.1.150:5001`**: Đã kiểm chứng kết nối `/api/v1/health` (200) và `/api-docs.json` (200), nhưng **chưa có tài khoản test** được cấp nên chưa chạy endpoint có xác thực và tuyệt đối không ghi dữ liệu lên server LAN. Toàn bộ hợp đồng đã được kiểm chứng thực tế trên máy chủ backend cục bộ cô lập cùng mã nguồn nhánh `Khoa` (dữ liệu giả `seedDemoFull.js`).
- **iOS ký phát hành (Archive/IPA)** và **Android release keystore**: Chưa cấp chứng chỉ ký/provisioning profile production; chỉ kiểm tra build debug / release không ký (xem `RELEASE_GUIDE.md`).

## 4. Ngoại lệ chất lượng mã (đã rà soát)

- Không có file nào vượt ngưỡng cứng 350 dòng (`check_file_length.sh` exit 0). Có 15 file nằm trong khoảng cảnh báo 252–349 dòng (chủ yếu các trang form/chi tiết nhiều section hoặc `chat_thread_bloc.dart` 349 dòng) — có thể tách nhỏ thêm ở vòng tối ưu tiếp theo nếu mở rộng tính năng.
