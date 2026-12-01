# BASELINE REPORT — Hoa Nắng School Mobile (`feature/khoa-mobile-complete`)

- **Ngày lập:** 30/11/2026
- **Repository:** `https://github.com/Loc5783/school-management-api.git` (bản clone cục bộ `/Users/MAC/Developer/school-management-mobile`)
- **Nhánh làm việc:** `feature/khoa-mobile-complete`
- **Nhánh Backend/Web chuẩn:** `origin/Khoa` commit `74ca36ebdce44b9a408d4ad21798831de6135d7c` (2026-11-30 17:01:32 +0700 — `Fix giao diện`)
- **Nhánh Flutter tham khảo khôi phục:** `origin/feature/flutter-mobile` commit `45541013cb9b6d79fd57c9ea0a3a06c321c2fed4` (2026-11-30 12:13:53 +0700 — `Đồng bộ định dạng test core và cấu hình CocoaPods iOS`)
- **Merge-base giữa `Khoa` và `feature/flutter-mobile`:** `e89df50c996319571bfa2a039e96d1d949ffc178`
- **Commit baseline khôi phục `mobile/`:** `c88a96d`

---

## 1. Biến động nhánh `Khoa` so với `merge-base` (`e89df50..74ca36e`)

3 commit mới trên `origin/Khoa` (`011f72c`, `0d45b0d`, `74ca36e`) thay đổi **45 file backend (+5.335 / -369 dòng)** và **75 file frontend**:

1. **Hồ sơ cá nhân mới:** `GET /api/v1/auth/me/profile`, `PUT /api/v1/auth/me/profile`, `POST /api/v1/auth/me/password` (`personalProfileController.js`, `personalProfileService.js`).
2. **Đón trả trẻ & OTP mới:** `GET /api/v1/pickups/students-search?search=&page=`, `POST /api/v1/pickups/pickup-otp`, `POST /api/v1/pickups/pickup-otp/:id/verify` (bổ sung cùng `class-roster`, `direct-handover`, `undo-handover`).
3. **Phân hệ & Cổng bảo vệ SuperAdmin (`schoolAuthMiddleware.js`):** Tách `/class-communication/care-reports` sang khóa `'daily_care'` và thêm luật `{ anyOf: [...] }` cho `announcements`, `hr/internal/*`, `student-profile-change-requests`; thêm kiểm tra `503 MAINTENANCE_MODE`, `403 MODULE_DISABLED_BY_SUPERADMIN`, `401 AUTH_VERSION_MISMATCH`.
4. **Che thông tin nhạy cảm (`0d45b0d`):** Cơ chế che mặc định (`***`) + bật mắt cho lương, SĐT, email, CCCD/BHXH/MST/STK ngân hàng (`frontend/src/utils/privacyMask.js`).
5. **Chuẩn hóa danh mục mầm non (`preschoolEnums.js`):** 481 dòng enum chuẩn (chức danh, dân tộc, nhóm máu, ngân hàng, quan hệ gia đình/người đón, phương tiện, bằng cấp, nơi cấp CCCD).
6. **Phát hiện lỗi Backend P0 chưa được đưa lên `Khoa`:** Nhánh `origin/feature/flutter-mobile` có 1 bản sửa backend duy nhất tại `backend/src/controllers/classroomCommunicationController.js:132` (xóa `if (tenantId) setPayload.tenantId = tenantId;` để tránh lỗi MongoDB Error 40 `ConflictingUpdateOperators` khi `$set` và `$setOnInsert` cùng chứa `tenantId` làm `PUT /class-communication/care-reports` trả 500 ở chế độ SaaS). Lỗi này **vẫn tồn tại trên `origin/Khoa 74ca36e`** và đã được vá trên nhánh `feature/khoa-mobile-complete`.
7. **Chênh lệch môi trường Dev LAN (`192.168.1.150:5001`) so với `origin/Khoa 74ca36e`:** Kiểm tra live `http://192.168.1.150:5001/api-docs.json` cho thấy máy chủ LAN đang chạy bản `011f72c` (có `/auth/me/profile` và `/pickups/pickup-otp`, nhưng chưa có trường `avatarUrl`/`mediaAttachments` của `0d45b0d` và `74ca36e`). Do đó, kiểm thử tích hợp end-to-end được chạy trên thực thể backend `Khoa 74ca36e` cô lập hoàn toàn bằng MongoDB Replica Set trong bộ nhớ (không chạm dữ liệu production/LAN).

---

## 2. Chỉ số Baseline của `mobile/` (`c88a96d` = `4554101` trên nền `Khoa 74ca36e`)

| Hạng mục | Kết quả Baseline (`4554101`) |
|---|---|
| Số file Dart viết tay | `391` file (`0` file > 350 dòng, `15` file trong vùng cảnh báo `252–349` dòng) |
| Cubit trong `lib/` | `0` |
| `flutter analyze` | `0` issues |
| Vi phạm kiến trúc (`check_architecture.dart`) | **23 vi phạm**: `13` `CORE_UPWARD` (`core/widgets → app/theme`), `9` `FILE_CYCLE` (`*_routes ↔ *_page`), `1` `FEAT_CYCLE` (`classrooms ↔ attendance`) |
| Màu hardcode ngoài `theme/` | `7` vị trí (`app_card.dart`, `brand_mark.dart`, `attendance_calendar.dart`) |
| Unit & Widget Tests | `336 / 336` PASS (`0` live multi-tenant Khoa tests, `0` Personal Profile tests, `0` Pickup OTP tests) |
| Đồng bộ hợp đồng `Khoa 74ca36e` | Thiếu hoàn toàn `GET/PUT /auth/me/profile`, thiếu 3 endpoint Pickup OTP (`students-search`, `pickup-otp`, `pickup-otp/:id/verify`), sai 4 luật `TenantModules` (`daily_care` + `anyOf`), thiếu `MealServing` nhận suất ăn giáo viên, thiếu `emergencyContact.relationship` trong `ProfileChangeDiff`, thiếu che thông tin nhạy cảm (`***`), thiếu `MAINTENANCE_MODE` overlay & `MODULE_DISABLED` auto-resync, lỗi `kReleaseMode` mặc định `dev` cho phép HTTP. |

---

## 3. Điểm Baseline trước khi sửa (Thang 100 điểm — Mục 14)

| Nhóm tiêu chí | Trọng số | Điểm Baseline | Lý do chấm điểm trung thực |
|---|---:|---:|---|
| 1. Clean Architecture & Clean Code | 10 | **6.0** | 23 lỗi kiến trúc/chu trình (`CORE_UPWARD`, `FILE_CYCLE`, `FEAT_CYCLE`), 15 file > 250 dòng (tới 349), 7 màu hardcode, 6 hằng endpoint thừa. |
| 2. BLoC Event/State | 10 | **6.0** | 0 Cubit nhưng có 30 `stream.firstWhere` dễ crash khi đóng BLoC, race condition đổi lớp/trẻ/phân trang, lỗi múi giờ `+7h` kép ở 8 BLoC, rò rỉ dữ liệu form khi đổi con. |
| 3. API & Authentication | 12 | **6.0** | Thiếu `/auth/me/profile`, thiếu 3 API Pickup OTP, sai 4 khóa `TenantModules` (`daily_care`/`anyOf`), thiếu `emergencyContact.relationship`, lỗi deadlock 403 trên Splash, chưa xử lý `MAINTENANCE_MODE` & `403 MODULE_DISABLED` resync, lỗi P0 MongoDB 500 trên `care-reports`. |
| 4. Nghiệp vụ Phụ huynh | 11 | **6.0** | Thiếu Hồ sơ cá nhân, thiếu lối vào `/parent/leave-requests`, form cập nhật hồ sơ làm mất `allergy.severity`, `picker._id/photoURL/vehicle`, `disease` và `emergencyContact.relationship`, thiếu badge hóa đơn quá hạn. |
| 5. Nghiệp vụ Giáo viên | 12 | **6.5** | Thiếu Hồ sơ cá nhân, thiếu OTP đón hộ + tìm học sinh, thiếu xác nhận nhận suất ăn, `PickupMapper` xóa `photoURL` nhưng vẫn ép tích đối chiếu ảnh, lỗi 500 khi lưu sổ chăm sóc. |
| 6. UI/UX | 12 | **7.0** | Double `SafeArea`, tràn viền 320dp/200%, thiếu `FormGuardScope`, thiếu che thông tin nhạy cảm `***`, màu hardcode, cần tinh chỉnh Dark Mode & Semantics. |
| 7. Security & Privacy | 14 | **7.0** | `kReleaseMode` mặc định `dev` cho phép cleartext HTTP & HTTP logger, thiếu Android backup/network config/R8, thiếu thu hồi phiên 403, thiếu revalidation 30s khi resume, thiếu Recents privacy shield, thiếu che lương/SĐT/CCCD. |
| 8. Performance | 6 | **3.5** | Chưa có số liệu đo frame/RAM/request thực tế, thiếu hủy request đồng bộ ở nhiều BLoC. |
| 9. Testing | 8 | **4.5** | 336 test cơ bản nhưng chưa có kiểm thử tích hợp đa tenant trên `Khoa`, chưa có kiểm thử OTP đón trả thực tế, chưa có E2E thiết bị thật. |
| 10. Build & Documentation | 5 | **2.5** | `mobile/AGENTS.md` lỗi thời (cấm OTP đón trẻ), `AGENTS.md` gốc thiếu mục Mobile, 4 tài liệu trùng lặp, chưa build release Android/iOS kiểm chứng. |
| **TỔNG CỘNG BASELINE** | **100** | **55.0 / 100** | **KHÔNG ĐẠT** (dưới ngưỡng 90/100; còn nhiều lỗi P0/P1 mở). |
