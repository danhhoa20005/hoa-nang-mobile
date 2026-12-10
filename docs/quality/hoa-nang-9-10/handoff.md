> Cập nhật phạm vi09/12/2026: đợt hiện tại chỉ hoàn thiện mobile theo API hiện có. Các kết quả/điểm và yêu cầu full-stack bên dưới thuộc hồ sơ lịch sử; xem [hồ sơ mobile hiện hành](../mobile-remediation-2026-12-09/README.md) để biết thay đổi và bằng chứng của nhánh remediation.

# Kindexa (Hoa Nắng Mobile) — Hồ sơ Bàn giao Nghiệm thu (`handoff.md`)

## 1. Tóm tắt Trạng thái Bàn giao Cuối cùng

- **Trạng thái Spec Kit (`specs/006-hoa-nang-9-10-upgrade`)**: **`✅ Converged`** (`9/9` lệnh GitHub Spec Kit `v1.4.8` hoàn tất; **`63/63` Spec Kit tasks `[X]`** qua `14` phase; phủ `100%` `48/48` hạng mục backlog báo cáo `T01–T48`, `20/20` phát hiện `HN9-001..HN9-020`, `25/25` yêu cầu chức năng `FR-001..FR-025` và `8/8` tiêu chí thành công `SC-001..SC-008`).
- **Điểm số Nghiệm thu Rubric `C01–C20`**: Tăng từ **`7.0 / 10.0` (`6.955`)** tại baseline `c5e61418` lên **`9.3 / 10.0` (`9.295`, tức `93.0 / 100`)** — **toàn bộ `20/20` hạng mục đạt `>= 9.0/10`** (`C07 = 10.0`, `C08 = 10.0`; `C03, C05, C06, C11, C13, C14, C16 = 9.5`; `11` hạng mục còn lại `= 9.0`), đã qua vòng **kiểm toán đối kháng độc lập (`Reviewer Subagent 0bac2bd1`)**.
- **Trạng thái Chương trình Tổng thể (Mục 8)**: **`PARTIALLY_VERIFIED`**
  - **Trong phạm vi Full-Stack Monorepo & Runtime Máy ảo/Giả lập (`100% CONVERGED & VERIFIED`, `exit 0`)**:
    - `TZ=UTC bash tools/run_quality_gates.sh --full`: **`exit 0`** (`1,592` non-golden + `14` Golden `0.00%` diff + `10` Multi-Timezone lượt chạy `PASS`, `0` skip, `0` lỗi tĩnh, `0` vi phạm kiến trúc, `0` bí mật lộ lọt trên `2,012` tệp).
    - Nợ cấu trúc `tools/quality_baseline.json`: **`29 → 0` khoản nợ** (khóa trần `MAX_QUALITY_BASELINE_ENTRIES = 0`).
    - Độ phủ LCOV 4 tầng + 28 phân hệ: `total = 80.12%`, `handwritten = 85.26%`, `domain_data_bloc = 87.34%`, `critical_paths = 90.21%`, **toàn bộ `28/28` phân hệ `>= 80.13%` (`80.13% – 92.06%`)**.
    - Kiểm thử Fuzz & Đột biến chốt chặn: `600` mẫu seeded contract fuzz (`0` lọt trạng thái an toàn giả) + **`8/8` safety mutants bị tiêu diệt** (`tools/verify_guard_mutations.py`).
    - Hợp đồng Full-Stack Backend (`backend/`): `7/7` bộ nghiệm thu tích hợp Multi-Tenant SaaS (`151/151` tests) + `seedTwoTenantQaAcceptance.js --verify` **`PASS` (`exit 0`)**.
    - E2E Thực tế Kết nối Máy chủ 2 Trường (`KINDEXA-QA-A`, `KINDEXA-QA-B`): Chạy `integration_test/app_test.dart` đạt **`PASS` (`exit 0`)** trên cả **`iPhone 17 Pro` (`iOS 26.5` Simulator)** và **`Pixel_9` (`PAGE_SIZE=16384` Android ARM64 Emulator)** qua đủ 7 vai trò + chặn `admin_web` tại `UnsupportedRolePage`.
  - **Ngoài phạm vi kho mã (`BLOCKED_EXTERNAL` / `DEVICE_ONLY`)**: Còn `4` nhóm phụ thuộc chủ sở hữu/phần cứng (`BLK-EXT-01`, `BLK-EXT-04`, `BLK-EXT-05`, `BLK-DEV-01`) tại [blockers.md](blockers.md).

---

## 2. Các Nhóm Thay đổi Kỹ thuật Trọng tâm & Hành vi Sau Nâng cấp

1. **Bảo mật Nền tảng, Lưu trữ Phiên, URL Pháp lý Native & Chẩn đoán Release (`HN9-001`, `HN9-008`, `HN9-014`, `HN9-018`, `HN9-019`)**:
   - Nâng cấp SDK cục bộ và cả 3 workflow CI lên **`Flutter 3.47.9 / Dart 3.13.7`** (vá `GHSA-frr6-h895-5pxp`) kèm cổng chặn hạ cấp trong `tools/verify_version_provenance.py`.
   - Bổ sung `ExternalLinkLauncher` (`MethodChannel('vn.kindexa.app/external_links')` trên `MainActivity.kt` & `AppDelegate.swift`) mở trực tiếp URL `https://` công khai hợp lệ kèm sao chép dự phòng; làm rõ song ngữ Việt/Anh sự khác biệt giữa **Tạm khóa tài khoản**, **Xóa dữ liệu tài khoản cá nhân** và **Lưu giữ hồ sơ học vụ theo luật**.
   - Bổ sung `RedactedErrorReporter` (bộ đệm vòng RAM tối đa `20` bản ghi không PII, hoạt động cả ở `kReleaseMode`, xóa sạch ngay khi đăng xuất/thu hồi phiên) nối với `SafeDiagnosticsSheet`.
   - Bổ sung job `verify-ios-release-archive` (`macos-26`, `iOS 15.0`, chặn Personal Team `8PH76Z79P7`) vào `.github/workflows/mobile-release.yml`.

2. **An toàn Trẻ em, Khóa `Unknown-Write`, Full-Stack `Idempotency-Key`, Qua Nửa đêm `UTC+7` & Parser Dị ứng Fail-Closed (`HN9-002`..`HN9-007`, `FR-021`)**:
   - **Đón trả trẻ (`TeacherPickupBloc` / `PickupMapper`)**: Khóa cứng `canMutate == false` khi gặp `TimeoutFailure`/`NetworkFailure` hoặc khi danh sách giữ qua nửa đêm `00:00 UTC+7` (`isStaleRosterDate`, giữ nguyên nhãn ngày thực của danh sách cũ); bắt buộc khớp `classroomId`, `pickupDate`, `studentId` duy nhất và liên kết đón hợp lệ.
   - **Tạo & Sửa Hồ sơ Học sinh (`TeacherStudentFormBloc` + `StudentRepositoryImpl` + `backend/src/services/mutationIdempotencyService.js`)**: Ghim `Idempotency-Key` theo từng bản nháp trên Mobile và khử trùng nguyên tử theo `(tenantId, actorUserId, endpoint, key)` kèm đối chiếu SHA-256 payload trên `POST /api/v1/students` phía Backend (`409 IDEMPOTENCY_PAYLOAD_MISMATCH` nếu đổi payload), kết hợp đối soát `GET` thật và xác nhận thủ công danh sách học sinh trùng họ tên/ngày sinh.
   - **Cảnh báo Dị ứng & Sức khỏe (`AllergySafetyParser` + `StudentDetailBloc`)**: Chuẩn hóa parser fail-closed trên cả 6 mapper (`classrooms`, `students`, `teacher_home`, `nutrition`, `kitchen_ops`, `principal_ops`), kiểm chứng bằng `600` mẫu seeded fuzz; kiểm tra khớp `detail.summary.id == targetStudentId` sau cả 5 mutation sức khỏe/hồ sơ.

3. **Full-Stack Thông báo đẩy Chế độ `FID` & Kiểm duyệt Chat UGC (`HN9-012`, `HN9-013`, `FR-022`, `FR-023`)**:
   - **Push FID & Outbox Không PII (`backend/src/services/pushOutboxService.js` + `HttpPushDeviceBindingGateway`)**: Triển khai `PUT /api/v1/push/devices/current` (chuyển chủ sở hữu FID nguyên tử, mã hóa AES-256-GCM + HMAC-SHA256 khóa `>= 16` ký tự), `DELETE /api/v1/push/devices/:bindingId`, tự thu hồi khi logout/đổi mật khẩu/khóa tài khoản/đổi vai trò, và `PushOutboxEvent` không chứa PII (`11` mã chuẩn `v="1"` gồm `notification.refresh`, đính kèm `expiresAt`, hậu kiểm trạng thái trường/user/module/`ChatBlock`/TTL lúc phát, cô lập lỗi `UNREGISTERED` theo từng thiết bị).
   - **Kiểm duyệt Chat UGC (`chatModerationController.js` + `ChatRepositoryImpl` / `ChatThreadBloc` / `ChatSafetyDialog`)**: Triển khai `POST /api/v1/chat/reports` (lưu `messageSnapshot` bất biến + `AuditLog`), `GET/POST/DELETE /api/v1/chat/blocks*` (chặn người bị chặn tự gỡ ngược, chặn nhắn tin 1:1 với `403 CHAT_CONVERSATION_BLOCKED` và tắt push `chat.*` nhưng bảo toàn `100%` thông báo điểm danh/đón trả/sức khỏe của trẻ + báo BGH) và `GET/PATCH /api/v1/principal/chat-reports*` cho Hiệu trưởng, đồng thời giữ cờ khóa `CHAT_ENABLED`.

4. **Phân hệ Động BGH, Trợ năng `SemanticsAction.tap`, Phóng chữ `200%` Thật, `0` Nợ Cấu trúc & Độ phủ `28/28 >= 80%` (`HN9-009`..`HN9-011`, `HN9-015`..`HN9-020`, `FR-024`, `FR-025`)**:
   - Lọc động `Principal` vs `Vice-Principal` × `TenantModules` với thanh phân mục nằm ngoài vùng lỗi; gắn `SemanticsAction.tap` (`1x` khi bật, `0x` khi tắt) cho cả 5 họ widget gộp ngữ nghĩa; bỏ phép chia `1 / textScaler` giữ nguyên phóng chữ hệ điều hành `200%` trên khung `320dp` (`0` `TextOverflow.ellipsis` toàn `lib/`).
   - Tái cấu trúc gọn 7 BLoC lớn (`<= 12` handlers), 3 lớp dữ liệu lớn (`<= 18` methods) và toàn bộ helper nhiều tham số vị trí, kéo **`tools/quality_baseline.json` từ `29` về `0` khoản nợ**.
   - Nâng độ phủ LCOV của **toàn bộ `28/28` phân hệ vượt `>= 80.13%`** (`handwritten 85.26%`, `critical_paths 90.21%`) và bổ sung cổng tự hủy chốt chặn `tools/verify_guard_mutations.py` (`8/8` mutants killed).

---

## 3. Kỷ luật Git & Bước Mở Chặn Tiếp theo Cho Chủ Sở Hữu

1. **Kỷ luật Git (Chưa tự ý commit/push theo đúng quy tắc)**:
   - Toàn bộ thay đổi đang nằm nguyên vẹn trên nhánh `developer` (gốc `b94da6b079f0673501cc3c430c0b73aa878a3e49`) tại `/Users/MAC/Developer/school-management-mobile`.
   - Khi duyệt bàn giao, chủ sở hữu có thể kiểm tra `git status` / `git diff`, commit bằng thông điệp tiếng Việt có dấu (ví dụ: `Hoàn thiện nâng cấp full-stack Kindexa đạt chuẩn 9-10/10 theo GitHub Spec Kit`), đẩy lên nhánh `developer` (`https://github.com/danhhoa20005/kindexa`) và kích hoạt `workflow_dispatch` (`export_linux_goldens=true`) trên `mobile-quality-gates.yml` để cập nhật bộ ảnh Golden Linux FreeType canonical.
2. **Đóng 4 phụ thuộc ngoài kho mã & phần cứng vật lý trước khi phát hành Store**:
   - Thực hiện theo bảng chủ sở hữu và bước mở chặn tối thiểu tại [blockers.md](blockers.md) (`BLK-EXT-01` Firebase/APNs Cloud, `BLK-EXT-04` URL pháp lý sản xuất & DPIA, `BLK-EXT-05` chứng chỉ ký Apple/Google Tổ chức & Branch Protection, `BLK-DEV-01` đo hiệu năng/TalkBack/VoiceOver & UAT trên điện thoại vật lý).
