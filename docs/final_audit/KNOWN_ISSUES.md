# Danh Sách Vấn Đề Tồn Đọng & Ghi Nhận Ngoài Phạm Vi (KNOWN_ISSUES)

- **Ngày cập nhật:** 30/11/2026
- **Lỗi P0 mở:** `0`
- **Lỗi P1 mở:** `0`
- **Lỗi P2 mở:** `0`
- **Ghi nhận P3 / Hạ tầng ngoài phạm vi:** `5` mục (minh bạch, không che giấu).

---

## 1. Ghi Nhận Về Môi Trường & Hạ Tầng Backend

| ID | Mức độ | Mô tả | Tác động & Hướng xử lý đề xuất |
|---|---|---|---|
| **KI-01** | Hạ tầng (External) | **Máy chủ Dev LAN `http://192.168.1.150:5001` đang chạy commit cũ `011f72c`** (thiếu các thay đổi HR media & giao diện của `0d45b0d` và `74ca36e`, đồng thời chưa có bản vá P0 `classroomCommunicationController.js:132`). | Không ảnh hưởng tới mã nguồn `mobile/`. Đã kiểm chứng đầy đủ bằng thực thể backend `Khoa 74ca36e` cô lập cục bộ. Đề xuất DevOps redeploy LAN lên `74ca36e` + bản vá `2754b1a`. |
| **KI-02** | Hạ tầng (Backend Docker) | **`docker-compose.yml` ở gốc repo đặt `TZ: Asia/Ho_Chi_Minh` cho container `mongodb` nhưng chưa đặt cho container `backend`.** | Có thể gây lệch mốc 00:00 khi triển khai Docker trên máy chủ UTC. Không tự ý sửa `docker-compose.yml` trên nhánh mobile; đề xuất đội Backend bổ sung `TZ: Asia/Ho_Chi_Minh` cho service `backend`. |
| **KI-03** | Phát hành (External) | **Ký bản phát hành store Android (`key.properties`) & iOS (`Signing Certificate`)** chưa thể tự động ký cục bộ vì khóa sản xuất nằm ngoài repository. | Đã xác minh build release Android (R8 + split ABI) và iOS (`--no-codesign`) sạch; đội Release chỉ cần gắn keystore/Apple Team theo `RELEASE_READINESS.md`. |

---

## 2. Ghi Nhận Tối Ưu Nhỏ (P3) Trên Mobile

| ID | Mức độ | Mô tả | Đánh giá |
|---|---|---|---|
| **KI-04** | P3 (UX nhỏ) | Trên màn hình hẹp (~390pt), tiêu đề AppBar `Bàn giao trẻ` trong `TeacherPickupPage` bị rút gọn `Bàn giao tr...` (`TextOverflow.ellipsis`) khi đặt đồng thời nút OTP `123` và chip `Lớp Mầm 1` trên cùng một hàng `actions` (quan sát trên `ios_khoa_11_teacher_pickups_light.png`). | Không gây lỗi tràn khung (`RenderFlex overflow`) và vẫn dễ hiểu; có thể rút ngắn tiêu đề thành `Đón trả` hoặc chuyển `ClassSwitcher` xuống thanh phụ dưới AppBar ở đợt tinh chỉnh kế tiếp. |
| **KI-05** | P3 (Đo đạc / Phạm vi) | (a) `18` file form/entity viết tay nằm trong dải cảnh báo `252–332` dòng (dưới trần cứng `350` dòng); (b) endpoint `GET /hr/employees/:id/media/:mediaId/file` (xem file đính kèm nhân sự trong `0d45b0d`) chưa dựng trình xem tệp riêng trên mobile để tránh mở rộng ngoài phạm vi cốt lõi; (c) chưa chạy được Android `--profile` trên máy thật/emulator `Pixel_9` do không có thiết bị vật lý và giới hạn dung lượng ổ đĩa host ở thời điểm khởi chạy AVD. | Không ảnh hưởng độ ổn định hay nghiệp vụ cốt lõi; số liệu hiệu năng thực tế trên iPhone 17 Simulator đã đạt rất tốt (`uiP95 = 8,04–8,66 ms`, `rasterP95 = 1,59–1,80 ms`, `0` rò rỉ bộ nhớ sau 20 vòng lặp). |
