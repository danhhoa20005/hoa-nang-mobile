# HỒ SƠ BÀN GIAO PHÁT HÀNH NỘI BỘ — HOA NẮNG MOBILE (`PHỤ HUYNH & GIÁO VIÊN`)

- **Lộ trình tham chiếu:** *Lộ trình công việc Mobile — Hoa Nắng (`06/12/2026 – 20/02/2027`)* — **13 Phần, 116 đầu việc chính (`01–116`), 464 đầu việc con**.
- **Kho mã nguồn phát hành:** `https://github.com/danhhoa20005/hoa-nang-mobile` (nhánh `main`).
- **Môi trường tích hợp thực tế:** `https://chaosin3d.io.vn` · `API_BASE_URL=https://chaosin3d.io.vn/api/v1` · Mã trường: **`HOANANG-A`**.
- **Tài liệu đi kèm trong `docs/handoff/`:**
  1. [SCREEN_STATUS_MATRIX.md](./SCREEN_STATUS_MATRIX.md) — Ma trận phân định chức năng **Đã mở hoàn chỉnh** vs **Chỉ xem / Chờ mở route Backend** (`STT 01, 116.2`).
  2. [USER_GUIDE_PARENT_TEACHER.md](./USER_GUIDE_PARENT_TEACHER.md) — Hướng dẫn sử dụng ngắn gọn cho **Phụ huynh** & **Giáo viên** (`STT 116.3`).
  3. [TEST_ACCOUNTS_TEMPLATE.example.md](./TEST_ACCOUNTS_TEMPLATE.example.md) — Mẫu khai báo tài khoản kiểm thử cục bộ không chứa mật khẩu thật (`OPS-01`).

---

## 1. Cấu hình môi trường & Lệnh dựng bản phát hành (`STT 115.1, 116.1`)

### 1.1. Đồng bộ phụ thuộc & L10n
```bash
cd mobile
flutter pub get
dart run tools/merge_arb.dart
flutter gen-l10n
```

### 1.2. Chạy trọn bộ cổng kiểm định chất lượng (5 Gates + Secret/Provenance/Supply-Chain + Golden 0.00%)
```bash
TZ=UTC bash tools/run_quality_gates.sh --full
TZ=UTC flutter test --tags=golden test/app/ -r compact
```
- **Gate `[0/5]` Secret, Provenance & Supply Chain:** `scan_secrets.py` (`0` credential/key lộ trong Git), `verify_version_provenance.py`, `verify_supply_chain.py`.
- **Gate `[1/5]` Format & `[1b]` L10n:** `dart format --set-exit-if-changed` + đồng bộ khóa `vi/en` (`0` chuỗi tiếng Việt hardcode trong `lib/`).
- **Gate `[2/5]` Static Analysis:** `flutter analyze --fatal-infos --fatal-warnings` (`0 issues`).
- **Gate `[3/5]` Architecture & Zero-Cubit & Security:** Clean Architecture 1 chiều, `100%` Full BLoC (`bloc_concurrency`, `0 Cubit`), `0` chu trình phụ thuộc, `0` log PII/token, `0 TextOverflow.ellipsis`, `100%` token khoảng cách `AppSpacing` 10 bậc (`4dp–64dp`).
- **Gate `[4/5]` Quality Metrics Ratchet:** Không vượt ngưỡng cấu trúc, `0 // ignore:`, `0 print()`, `0 skip: true`.
- **Gate `[5/5]` Automated Test Suite + Golden Suite:** Unit + BLoC + Widget + Accessibility (`320dp`, Dark Mode, `200%` font, vùng chạm `>= 48dp`) + Linked Flows + `14/14` ảnh chuẩn Golden (`0.00%` pixel diff).

### 1.3. Đóng gói bản cài đặt nội bộ (Android APK / App Bundle / iOS IPA)
```bash
# Bản APK Release thử nghiệm nội bộ kết nối môi trường HOANANG-A (kênh internal)
ORG_GRADLE_PROJECT_allowDebugReleaseSigning=true flutter build apk --release \
  --dart-define=APP_ENV=staging \
  --dart-define=APP_CHANNEL=internal \
  --dart-define=API_BASE_URL=https://chaosin3d.io.vn/api/v1

# Bản Android App Bundle (.aab) khi cấu hình upload keystore chính thức (kênh store)
flutter build appbundle --release \
  --dart-define=APP_ENV=prod \
  --dart-define=APP_CHANNEL=store \
  --dart-define=API_BASE_URL=https://chaosin3d.io.vn/api/v1

# Bản iOS Release (ký qua Xcode / chứng chỉ Apple Developer của trường)
flutter build ipa --release --no-codesign \
  --dart-define=APP_ENV=staging \
  --dart-define=APP_CHANNEL=store \
  --dart-define=API_BASE_URL=https://chaosin3d.io.vn/api/v1
```
- Đường dẫn file APK xuất ra: `build/app/outputs/flutter-apk/app-release.apk`.
- Cài trực tiếp lên điện thoại Android qua cáp USB:
  ```bash
  adb install -r build/app/outputs/flutter-apk/app-release.apk
  ```

---

## 2. Quản lý tài khoản kiểm thử nghiệm thu (`OPS-01 — Zero Tracked Credentials`)

> [!IMPORTANT]
> Theo chính sách bảo mật vận hành `OPS-01`, **tuyệt đối không lưu tài khoản hoặc mật khẩu kiểm thử dưới dạng văn bản thuần trong các tệp được Git theo dõi**.
> - Mọi thông tin đăng nhập kiểm thử đã từng xuất hiện ở các phiên bản trước phải được **Owner thu hồi phiên (`authVersion++`) và đổi mật khẩu** trên môi trường đích.
> - Tài khoản kiểm thử cục bộ chỉ được lưu tại tệp ngoài Git `.local/HOA_NANG_TEST_ACCOUNTS.local.md` (đã khóa bởi `.gitignore` và kiểm tra tự động qua `tools/scan_secrets.py`), khởi tạo từ mẫu [TEST_ACCOUNTS_TEMPLATE.example.md](./TEST_ACCOUNTS_TEMPLATE.example.md) hoặc trình quản lý bí mật nội bộ của tổ chức.

| Vai trò kiểm thử | Mã trường | Tài khoản | Mật khẩu | Nguồn cấp phát |
|---|---|---|---|---|
| **Phụ huynh (`parent`)** | `<SCHOOL_CODE>` | `<QA_PARENT_USERNAME>` | `<SECRET_IN_VAULT>` | Secret Manager / `.local/HOA_NANG_TEST_ACCOUNTS.local.md` |
| **Giáo viên (`teacher`)** | `<SCHOOL_CODE>` | `<QA_TEACHER_USERNAME>` | `<SECRET_IN_VAULT>` | Secret Manager / `.local/HOA_NANG_TEST_ACCOUNTS.local.md` |
| **Nhân sự vận hành (`principal` / `accountant` / `hr` / `chef` / `guard`)** | `<SCHOOL_CODE>` | `<QA_STAFF_USERNAME>` | `<SECRET_IN_VAULT>` | Secret Manager / `.local/HOA_NANG_TEST_ACCOUNTS.local.md` |

---

## 3. Tồn đọng kỹ thuật đã ghi nhận minh bạch (`STT 116.2, 116.4`)

1. **Phụ thuộc 1 route Backend cho thao tác Phụ huynh tự hủy đơn xin nghỉ học (`STT 23`):**
   - **Trạng thái Mobile:** Đã hoàn thiện đầy đủ nút *Hủy đơn nghỉ* cho đơn `pending` của chính phụ huynh, hộp thoại xác nhận hiển thị rõ *tên bé + khoảng ngày + lý do*, xử lý xung đột `409` khi đơn vừa được duyệt và thông báo lịch sự khi server trả `404/405/501`.
   - **Việc cần bật phía Backend (`backend/src/saas/routes/schoolAttendanceRoutes.js`):** Bổ sung route `PATCH /api/v1/attendance/leave-requests/:id/cancel` cho role `parent` kiểm tra `requesterId == req.user._id && status === 'pending'`, cập nhật `status = 'cancelled'` (schema `StudentLeaveRequest` đã có sẵn giá trị `'cancelled'`).
2. **Hạng mục đo đạc trực tiếp trên thiết bị vật lý (`STT 113 — DEVICE_ONLY`):**
   - Toàn bộ kiểm tra kích thước màn nhỏ `320dp`, Dark Mode, phóng chữ `200%`, vùng chạm `>= 48dp` và không tràn bố cục đã được kiểm chứng tự động trong `flutter test`.
   - Khi cắm điện thoại Android tầm trung và iPhone vật lý tại buổi nghiệm thu hiện trường, thực hiện thêm bước kiểm tra cảm nhận cuộn thực tế ở chế độ `--profile`, mạng 4G chập chờn và trình đọc màn hình gốc **TalkBack / VoiceOver** theo danh sách kiểm tra dưới đây:
     - [ ] Mở app lần đầu, đăng nhập bằng tài khoản kiểm thử `parent` & `teacher` từ kho bí mật nội bộ, cuộn danh sách lớp/sổ bé/chat mượt ở `--profile` (`60Hz`/`120Hz`).
     - [ ] Bật TalkBack (Android) / VoiceOver (iOS) đọc qua 5 tab chính, nút *Điểm danh*, *Bàn giao trả trẻ*, *Hủy đơn nghỉ*.
     - [ ] Chuyển mạng Wi-Fi sang Chế độ máy bay khi đang mở *Đăng ký người đón* / *Điểm danh lớp* để xác nhận giữ nguyên bản nháp trên máy thật.
