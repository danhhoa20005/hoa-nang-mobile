# PHASE 2 — VẤN ĐỀ TỒN ĐỌNG & BLOCKER NGOÀI PHẠM VI (KNOWN ISSUES)

> Tài liệu ghi nhận trung thực toàn bộ lỗi phía backend có sẵn trước Phase 2, ràng buộc hạ tầng ngoài workspace và giới hạn kiểm chứng hiện tại. Không giấu lỗi, không tự nâng điểm.

---

## 1. Lỗi Phía Backend Nhánh `Khoa@e89df50` (`DEFERRED` — Chủ sở hữu: Backend Team)

> Theo nguyên tắc §01, nhánh `Khoa` không bị ghi đè. Các vấn đề dưới đây được phát hiện khi đối chiếu mã nguồn backend và giữ nguyên trong sổ theo dõi để Backend Team xử lý:

| ID | Mức độ | Vị trí Backend | Mô tả & Tác động | Cách tái hiện an toàn & Giảm thiểu hiện tại |
|---|---|---|---|---|
| **P2-28a** | P2 | `backend/src/controllers/classroomCommunicationController.js:107-111`, `backend/src/controllers/studentController.js:366-369` | Khi server Node.js chạy múi giờ UTC, các hàm kiểm tra "không ghi sổ tương lai" so sánh theo UTC khiến ngày hôm nay tại Việt Nam trong khung **00:00–06:59 giờ VN** bị từ chối với lỗi ngày tương lai. | Khởi chạy server với `TZ=UTC` lúc 01:00 giờ VN rồi gọi `PUT /class-communication/care-reports` cho ngày VN hiện tại. **Giảm thiểu Ops:** đặt `TZ=Asia/Ho_Chi_Minh` trên môi trường production/staging; phía mobile đã chuẩn hóa ngày VN (`P1-07`). |
| **P2-28b** | P2 (Bảo mật backend) | `backend/src/controllers/attendanceController.js` (`getLeaveRequests`), `parentFeedbackController.js` (`listFeedback`), `studentProfileChangeRequestController.js` (`listRequests`) | Với vai trò `parent`, 3 endpoint danh sách lọc theo `requesterId`/`parentId = req.user._id` mà chưa giao lại với `getLinkedStudentIds(req.user)`. Nếu quản trị viên gỡ liên kết phụ huynh khỏi trẻ sau khi phụ huynh đã gửi đơn/góp ý trước đó, lịch sử đơn cũ của chính họ vẫn có thể xuất hiện trong danh sách. | Tạo đơn nghỉ cho học sinh S1, sau đó gỡ liên kết S1 khỏi phụ huynh và gọi lại `GET /attendance/leave-requests`. **Đề xuất vá Backend:** bổ sung điều kiện `studentId: { $in: linkedStudentIds }` cho role `parent`. |
| **P2-28c** | P2 | `backend/src/controllers/pickupController.js:309` | Khi lớp chưa điểm danh ai có mặt (`presentCount === 0`), trường tổng hợp `summary.waitingCount` trả bằng `roster.length` thay vì `0`. | Gọi `GET /pickups/class-roster/:classroomId` vào đầu ngày trước khi điểm danh. Mobile hiển thị nguyên vẹn số liệu server (không tự sửa số liệu kế toán/vận hành) và hiển thị rõ từng dòng học sinh `chưa điểm danh`. |
| **BE-PRE-01** | Có sẵn trước baseline | `backend/tests/parentStudentScope.test.js:546` | 1/42 ca kiểm thử thất bại sẵn trên nhánh `Khoa@e89df50` nguyên bản (đã xác minh trước mọi chỉnh sửa của Phase 2). | Chạy `cd backend && npx jest tests/parentStudentScope.test.js` trực tiếp trên nhánh `Khoa@e89df50`. |

---

## 2. Blocker Môi Trường & Hạ Tầng Ngoài Workspace (`BLOCKED` — Chủ sở hữu: DevOps / Tech Lead)

| ID | Tiêu chí bị ảnh hưởng | Mô tả Blocker | Bằng chứng thay thế đã thực hiện (không dùng để gian lận điểm) | Hành động cần để gỡ |
|---|---|---|---|---|
| **P3-06a** | `J1` (`PARTIAL`, 1.0/2.0) | Chưa có khóa ký phát hành Android (`android/key.properties` / keystore) và chứng chỉ Apple Distribution / Provisioning Profile trong workspace. | Đã cấu hình sẵn `build.gradle.kts` đọc `key.properties`/env CI + R8; build thành công `app-release.apk` (65 MB), `app-release.aab` (55 MB), `ios --release --no-codesign` (21.9 MB) và quét `SEC-05` = 0 lỗi. | DevOps nạp keystore & provisioning profile vào CI/CD theo `RELEASE_CHECKLIST.md`. |
| **P3-06b** | `I3` / `C1` (Ghi chú minh bạch) | Không có thông tin tài khoản test được cấp quyền ghi trên máy chủ LAN `http://192.168.1.150:5001`. | Đã xác minh OpenAPI JSON của máy chủ LAN khớp 100% SHA-256 với nhánh `Khoa@e89df50`; chạy đầy đủ `7/7` kịch bản live API & security (`PAR-01..05`, `TCH-01..06`, `SEC-01..04`) và live UI E2E iOS + Android trên backend cục bộ cô lập dựng từ đúng commit `Khoa@e89df50`. | QA chạy 1 lượt smoke đọc/ghi bằng tài khoản staging khi được cấp credential. |
| **P3-06c** | `F4` (`PARTIAL`, 1.5/3.0), `H1` (`PARTIAL`, 1.0/2.0) | Không có thiết bị vật lý Android 60Hz và iPhone thật kết nối USB để duyệt TalkBack/VoiceOver thủ công và đo GPU raster vật lý (Android Emulator dùng GPU ảo nên `SurfaceView` present ghim ~17.3 ms dù Dart UI p95 chỉ 1.14–1.26 ms và offscreen raster p95 chỉ 1.80 ms). | Đã đo đủ 10 lần cold start `--profile` (median 1.14s), 3 trace UI/raster, 20 vòng RAM phẳng (`+0.47 MB`), 20 ảnh chụp thật Light/Dark trên iPhone 17 Simulator & Pixel 9 Emulator, widget test 320×640 @ 2.0x và Semantics tự động. | QA chạy duyệt TalkBack/VoiceOver và đo Flutter DevTools `--profile` trên 1 máy Android + 1 máy iPhone thật. |

---

## 3. Ghi Chú Kỹ Thuật Nhỏ (Không Ảnh Hưởng Chức Năng)

- **Cảnh báo CLI của Flutter khi chạy `flutter build appbundle --release`:** AGP 9 đóng gói sẵn tệp `.sym` vào `BUNDLE-METADATA/com.android.tools.build.debugsymbols/{arm64-v8a,armeabi-v7a,x86_64}/` (đã xác minh bằng `unzip -l`), nhưng công cụ CLI Flutter in thông báo `Release app bundle failed to strip debug symbols from native libraries` do thư viện `libdatastore_shared_counter.so` đi kèm `androidx.datastore`. Artefact `app-release.aab` (55 MB) và `app-release.apk` (65 MB, exit code 0) đều hoàn chỉnh và vượt qua `SEC-05`.
- **File dài trong khoảng cảnh báo 251–296 dòng (`WARN`, 0 `ERROR` > 350 dòng):** Còn 15 file nằm trong khoảng 252–296 dòng (lớn nhất `payroll_page.dart` 296 dòng, `chat_thread_bloc.dart` 295 dòng, `student_detail_sections.dart` 293 dòng) do cấu trúc bảng/mục nhiều trường nghiệp vụ; đều dưới trần 350 dòng và không có vòng phụ thuộc.
