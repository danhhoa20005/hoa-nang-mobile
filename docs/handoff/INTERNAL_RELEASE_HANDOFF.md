# HỒ SƠ BÀN GIAO PHÁT HÀNH NỘI BỘ — HOA NẮNG MOBILE (`PHỤ HUYNH & GIÁO VIÊN`)

- **Lộ trình tham chiếu:** *Lộ trình công việc Mobile — Hoa Nắng (`06/12/2026 – 20/02/2027`)* — **13 Phần, 116 đầu việc chính (`01–116`), 464 đầu việc con**.
- **Kho mã nguồn phát hành:** `https://github.com/danhhoa20005/hoa-nang-mobile` (nhánh `main`).
- **Môi trường tích hợp thực tế:** `https://chaosin3d.io.vn` · `API_BASE_URL=https://chaosin3d.io.vn/api/v1` · Mã trường: **`HOANANG-A`**.
- **Tài liệu đi kèm trong `docs/handoff/`:**
  1. [SCREEN_STATUS_MATRIX.md](./SCREEN_STATUS_MATRIX.md) — Ma trận phân định chức năng **Đã mở hoàn chỉnh** vs **Chỉ xem / Chờ mở route Backend** (`STT 01, 116.2`).
  2. [USER_GUIDE_PARENT_TEACHER.md](./USER_GUIDE_PARENT_TEACHER.md) — Hướng dẫn sử dụng ngắn gọn cho **Phụ huynh** & **Giáo viên** (`STT 116.3`).

---

## 1. Cấu hình môi trường & Lệnh dựng bản phát hành (`STT 115.1, 116.1`)

### 1.1. Đồng bộ phụ thuộc & L10n
```bash
cd mobile
flutter pub get
dart run tools/merge_arb.dart
flutter gen-l10n
```

### 1.2. Chạy trọn bộ cổng kiểm định chất lượng (5 Gates + Golden 0.00%)
```bash
TZ=UTC bash tools/run_quality_gates.sh --full
TZ=UTC flutter test --tags=golden test/app/ -r compact
```
- **Gate `[1/5]` Format & `[1b]` L10n:** `dart format --set-exit-if-changed` + đồng bộ `4.424` khóa `vi/en` (`0` chuỗi tiếng Việt hardcode trong `lib/`).
- **Gate `[2/5]` Static Analysis:** `flutter analyze --fatal-infos --fatal-warnings` (`0 issues`).
- **Gate `[3/5]` Architecture & Zero-Cubit & Security:** Clean Architecture 1 chiều, `100%` Full BLoC (`bloc_concurrency`, `0 Cubit`), `0` chu trình phụ thuộc, `0` log PII/token, `0 TextOverflow.ellipsis`, `100%` token khoảng cách `AppSpacing` 10 bậc (`4dp–64dp`).
- **Gate `[4/5]` Quality Metrics Ratchet:** Không vượt ngưỡng LOC file/hàm, `0 // ignore:`, `0 print()`, `0 skip: true`.
- **Gate `[5/5]` Automated Test Suite + Golden Suite:** Unit + BLoC + Widget + Accessibility (`320dp`, Dark Mode, `200%` font, vùng chạm `>= 48dp`) + Linked Flows + `14/14` ảnh chuẩn Golden (`0.00%` pixel diff).

### 1.3. Đóng gói bản cài đặt nội bộ (Android APK / App Bundle / iOS IPA)
```bash
# Bản APK Release thử nghiệm nội bộ kết nối môi trường HOANANG-A
ORG_GRADLE_PROJECT_allowDebugReleaseSigning=true flutter build apk --release \
  --dart-define=APP_ENV=staging \
  --dart-define=API_BASE_URL=https://chaosin3d.io.vn/api/v1

# Bản Android App Bundle (.aab) khi cấu hình upload keystore chính thức
flutter build appbundle --release \
  --dart-define=APP_ENV=prod \
  --dart-define=API_BASE_URL=https://chaosin3d.io.vn/api/v1

# Bản iOS Release (ký qua Xcode / chứng chỉ Apple Developer của trường)
flutter build ipa --release --no-codesign \
  --dart-define=APP_ENV=staging \
  --dart-define=API_BASE_URL=https://chaosin3d.io.vn/api/v1
```
- Đường dẫn file APK xuất ra: `build/app/outputs/flutter-apk/app-release.apk` (`89.2 MB`, SHA-256: `ae5f7211fbe6fd7d69700f95f83cd513882be2b17ad547cbe7c24982f69208e2`).
- Bằng chứng kiểm định tự động trước bàn giao: `5/5` Quality Gates PASS, `1.098/1.098` test cases PASS, `14/14` Golden screens `0.00%` diff, `4.424` khóa L10n `vi/en`.
- Cài trực tiếp lên điện thoại Android qua cáp USB:
  ```bash
  adb install -r build/app/outputs/flutter-apk/app-release.apk
  ```

---

## 2. Bộ tài khoản kiểm thử nghiệm thu (`HOANANG-A`)

| Vai trò | Tên đăng nhập | Mật khẩu | Kịch bản kiểm thử trọng tâm |
|---|---|---|---|
| **Phụ huynh (2 bé)** | `0912000001` | `123456` | Chuyển đổi 2 bé (`Nguyễn Minh Anh` — **dị ứng tôm/cua** & `Nguyễn Gia Bảo`), Sổ bé ghi chú riêng, Thực đơn cảnh báo món dị ứng, Đón trả, Học phí theo kỳ, Hủy đơn nghỉ chờ duyệt, Sửa hồ sơ |
| **Phụ huynh (1 bé)** | `0912000002` | `123456` | Xem 1 bé (`Trần Bảo An`), kiểm tra cô lập tuyệt đối không thấy ghi chú riêng/biên lai của bé nhà `0912000001` |
| **Giáo viên chủ nhiệm** | `gv.hoanang` | `HoaNang@123` | Lớp `MGB3C`: Điểm danh nhanh + xem trước, Sổ chăm sóc + cảnh báo dị ứng, Cân đo/Tiêm chủng, Thêm/Sửa HS trong lớp, Đón trả OTP/Bàn giao/Hoàn tác, Thực đơn & Nhận suất, Chấm công & Điều chỉnh công, Lịch tuần dạy chính/dạy thay, Chat lọc theo lớp |
| **Giáo viên phụ lớp** | `bm.hoanang` | `HoaNang@123` | Phối hợp lớp `MGB3C`: Điểm danh, Sổ chăm sóc, Dị ứng, Đón trả |
| **Tổng phụ trách CM** | `ttcm.hoanang` | `HoaNang@123` | Điều phối chuyên môn nhiều lớp, chuyển đổi nhanh `ClassSwitcher` |
| **Admin trường (chặn Mobile)** | `dovankhoa091` | `123456` | Kiểm tra màn chặn vai trò `/unsupported` an toàn, không lộ dữ liệu |

---

## 3. Tồn đọng kỹ thuật đã ghi nhận minh bạch (`STT 116.2, 116.4`)

1. **Phụ thuộc 1 route Backend cho thao tác Phụ huynh tự hủy đơn xin nghỉ học (`STT 23`):**
   - **Trạng thái Mobile:** Đã hoàn thiện đầy đủ nút *Hủy đơn nghỉ* cho đơn `pending` của chính phụ huynh, hộp thoại xác nhận hiển thị rõ *tên bé + khoảng ngày + lý do*, xử lý xung đột `409` khi đơn vừa được duyệt và thông báo lịch sự khi server trả `404/405/501`.
   - **Việc cần bật phía Backend (`backend/src/saas/routes/schoolAttendanceRoutes.js`):** Bổ sung route `PATCH /api/v1/attendance/leave-requests/:id/cancel` cho role `parent` kiểm tra `requesterId == req.user._id && status === 'pending'`, cập nhật `status = 'cancelled'` (schema `StudentLeaveRequest` đã có sẵn giá trị `'cancelled'`).
2. **Hạng mục đo đạc trực tiếp trên thiết bị vật lý (`STT 113 — DEVICE_ONLY`):**
   - Toàn bộ kiểm tra kích thước màn nhỏ `320dp`, Dark Mode, phóng chữ `200%`, vùng chạm `>= 48dp` và không tràn bố cục đã được kiểm chứng tự động trong `flutter test`.
   - Khi cắm điện thoại Android tầm trung và iPhone vật lý tại buổi nghiệm thu hiện trường, thực hiện thêm bước kiểm tra cảm nhận cuộn thực tế ở chế độ `--profile`, mạng 4G chập chờn và trình đọc màn hình gốc **TalkBack / VoiceOver** theo danh sách kiểm tra dưới đây:
     - [ ] Mở app lần đầu, đăng nhập `0912000001` & `gv.hoanang`, cuộn danh sách lớp/sổ bé/chat mượt ở `--profile` (`60Hz`).
     - [ ] Bật TalkBack (Android) / VoiceOver (iOS) đọc qua 5 tab chính, nút *Điểm danh*, *Bàn giao trả trẻ*, *Hủy đơn nghỉ*.
     - [ ] Chuyển mạng Wi-Fi sang Chế độ máy bay khi đang mở *Đăng ký người đón* / *Điểm danh lớp* để xác nhận giữ nguyên bản nháp trên máy thật.
