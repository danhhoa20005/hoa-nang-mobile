# 05 — Task Checklist (theo Milestone M0–M8)

Trạng thái cập nhật ngày 30/11/2026 trên nhánh `feature/flutter-mobile`.

## M0 — Research & Contract Verification
- [x] Phân tích kiến trúc backend Express 5, MongoDB models, middlewares, `saasMode`, `studentAccessService`, `schoolDataAccessService`
- [x] Phân tích frontend React hiện hữu (`frontend/src/api`, `pages`) & prototype `school_mobile_prototype.html`
- [x] Khởi chạy backend cục bộ cô lập (`SAAS_MODE=phase1e`, MongoDB riêng, dữ liệu giả 2 tenant `KINDEXA-A` / `KINDEXA-B`) và kiểm chứng toàn bộ endpoint mobile
- [x] Phát hiện & sửa lỗi backend `PUT /class-communication/care-reports` (500 `ConflictingUpdateOperators`) trên nhánh riêng `fix/class-care-report-upsert` (`c53182e`)
- [x] Lập `01_PROJECT_ANALYSIS.md`, `02_API_CONTRACT.md`, `03_ROLE_PERMISSION_MATRIX.md`, `04_IMPLEMENTATION_PLAN.md`
- [ ] Gọi endpoint có xác thực lên server LAN `192.168.1.150:5001` — **BLOCKED** (chưa được cấp tài khoản test LAN; đã xác minh health/OpenAPI 200 và không ghi lên server dùng chung)

## M1 — Foundation
- [x] Khởi tạo Flutter project `mobile/` (Android + iOS), khóa phiên bản package trong `pubspec.lock`
- [x] Clean Architecture feature-first + `AGENTS.md` + `analysis_options.yaml` nghiêm ngặt + `tools/check_file_length.sh`
- [x] Networking layer (`ApiClient`, `ApiEndpoints`, `AuthInterceptor`, `RetryPolicyInterceptor` chỉ GET, `RedactedLogInterceptor`, `failure_mapper`, `NetworkInfo`)
- [x] `AppConfig` (`--dart-define`, HTTPS bắt buộc cho staging/prod), `SecureTokenStorage`, `PreferencesStorage`, `SessionEvents`
- [x] DI (`get_it`) + `GoRouter` + route guard chặn trái vai trò & deep link
- [x] Đa ngôn ngữ `vi`/`en` với `tools/merge_arb.dart` (802 khóa, 20 fragment)

## M2 — Authentication & Session
- [x] Splash + khôi phục phiên (`GET /auth/me`), giữ token khi mất mạng, đăng xuất khi 401
- [x] Login + xử lý `SCHOOL_CODE_REQUIRED`, `ACCOUNT_LOCKED`, `TENANT_SUSPENDED`, không đăng ký tự do, không quên mật khẩu giả
- [x] Màn vai trò chưa hỗ trợ (`/unsupported`)
- [x] Đổi mật khẩu (`POST /auth/me/password`, buộc đăng nhập lại sau khi đổi)
- [x] Đăng xuất (best-effort server revoke + luôn xóa token/cache/hủy request + reset `SessionScope`)
- [x] Hết phiên single-flight (401 trên endpoint bảo vệ)

## M3 — Design System & Shells
- [x] Theme Material 3 hai vai trò (`#087E71` Parent / `#345BC5` Teacher) + Light/Dark Mode + `SemanticColors`
- [x] Component Library dùng chung (`lib/core/widgets/**`)
- [x] `ParentShell` (5 tab) & `TeacherShell` (5 tab), tự chuyển `NavigationRail` khi màn ≥ 840dp
- [x] `ChildSwitcher` & `ClassSwitcher` dùng chung
- [x] Golden tests + responsive/a11y/dark/200% font/reduced motion tests

## M4 — Parent App
- [x] `parent_home` (6 khối độc lập, đổi con hủy request cũ, không nút thanh toán)
- [x] `daily_care` — Sổ bé (timeline 2 nguồn sổ lớp + nhật ký riêng, lưu ý riêng đúng con)
- [x] `attendance` — Điểm danh tháng (lịch + tổng hợp + chi tiết + lối vào xin nghỉ)
- [x] `leave_requests` — Xem & gửi đơn nghỉ (`droppable`, xử lý 409)
- [x] `pickups` — Người được ủy quyền, lịch đón, đăng ký, hủy có lý do (KHÔNG QR/OTP)
- [x] `tuition` — Hóa đơn, điều chỉnh, thanh toán, biên lai (chỉ đọc, KHÔNG nút thanh toán)
- [x] `health` — Tăng trưởng (`CustomPainter` + Semantics), dị ứng, tiêm chủng, hồ sơ trẻ (memory-only, không chẩn đoán)
- [x] `nutrition` — Thực đơn tuần
- [x] `feedback` — Góp ý & theo dõi phản hồi
- [x] `profile_requests` — Yêu cầu cập nhật hồ sơ theo whitelist backend

## M5 — Teacher App
- [x] `teacher_home` (6 khối độc lập, việc cần làm, không nút duyệt đơn)
- [x] `classrooms` — Danh sách trẻ (search debounce + filter điểm danh + phân trang) & Hồ sơ trẻ + lịch sử 30 ngày
- [x] `attendance` — Điểm danh lớp (diff bulk tạo mới vs PUT cập nhật tuần tự, partial failure từng dòng, cảnh báo dirty, không optimistic)
- [x] `daily_care` — Sổ chăm sóc lớp + lưu ý riêng đúng `studentId` + preview xác nhận + nhật ký riêng + lịch sử
- [x] `pickups` — Roster đón trả + xác nhận đối chiếu danh tính bắt buộc + 409 trẻ vắng cần xác nhận ngoại lệ + hoàn tác bắt buộc lý do (không optimistic)
- [x] `leave_requests` — Xem đơn nghỉ của lớp (KHÔNG có nút duyệt/từ chối)
- [x] `nutrition` — Thực đơn & cảnh báo dị ứng lớp
- [x] `staff_timekeeping` — Chấm công, gửi điều chỉnh công, lịch làm việc, bảng công (kèm `__v`), thông báo nội bộ
- [x] `staff_payroll` — Phiếu lương cá nhân (memory-only), đơn nghỉ nhân sự (kèm `employeeId`)

## M6 — Shared Features
- [x] `chat` — Hội thoại phân trang, danh bạ, thread cursor `before`, gửi không tự retry, sửa/xóa tin, polling foreground dừng khi background/close
- [x] `notifications` — Phân trang, lọc chưa đọc, đánh dấu đọc sau khi server OK, allowlist link nội bộ
- [x] `announcements` — Xem & đăng thông báo lớp (có xác nhận)
- [x] `settings` — Tài khoản hai vai trò, theme/ngôn ngữ/haptic, quyền riêng tư, hỗ trợ liên hệ trường, đăng xuất

## M7–M8 — Optimization, Testing & Release
- [x] Kiểm tra kiến trúc, bảo mật tĩnh, kích thước file, không Cubit, không `print`
- [x] 336 unit/BLoC/widget/golden/DI/router tests pass 100%, business-logic coverage **81.7%** (> 80%)
- [x] Kiểm thử hợp đồng API thật qua toàn bộ repository Dart trên backend cục bộ (cả cross-tenant 404 & 403)
- [x] Build Android Debug APK (`163 MB`) & Release APK (`63.3 MB`, HTTPS prod) thành công
- [x] Chạy `integration_test/app_test.dart` trên iPhone 17 iOS Simulator (cả mock lẫn live Express + MongoDB: pass 100%)
- [ ] Ký phát hành store (Android keystore / iOS Provisioning Profile) — **BLOCKED** (chưa cấp chứng chỉ ký)
