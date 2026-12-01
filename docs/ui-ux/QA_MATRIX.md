# QA MATRIX — Ma Trận Kiểm Thử UI/UX (`UI-T01` – `UI-T29`)

- **Ngày chạy kiểm chứng:** 01/12/2026
- **Môi trường chạy:** macOS · Flutter `3.44.4` / Dart `3.12.2` · Python `3.11.15` · Node `v22.16.0` · Zero PII (100% synthetic fixtures).

| Test ID | Hạng mục (Manifesto §17.1) | Kết quả | Bằng chứng thực tế |
|---|---|---|---|
| **UI-T01** | 60 màn triển khai ở 390×844 | **PASS** *(8 Guard `BLOCKED_EXTERNAL`, 1 `N/A`)* | `docs/ui-ux/SCREEN_MATRIX.md`, `flutter test`, iPhone 17 Simulator E2E |
| **UI-T02** | Responsive `320×568`, `360×640`, `390×844`, `430×932`, landscape `844×390`, tablet `768×1024`, wide `≥840dp` | **PASS** | `test/core/widgets/manifesto_ui_states_test.dart`, `test/core/assets/asset_responsive_a11y_test.dart` |
| **UI-T03** | Text scale `1.0 / 1.3 / 1.5 / 2.0` & dấu tiếng Việt dài | **PASS** | `manifesto_ui_states_test.dart`, `asset_responsive_a11y_test.dart`, kiểm tra glyph tiếng Việt + `₫` trong Nunito v32 |
| **UI-T04** | Light/Dark/System & kiểm chứng 39/39 cặp contrast WCAG 2.2 AA | **PASS** | `test/core/theme/sunny_garden_tokens_test.dart` (`39/39` PASS + `tokens.json` sync), `golden_screens_test.dart` |
| **UI-T05** | Semantics / TalkBack / VoiceOver guidelines | **PASS** *(Automated; chưa test thiết bị vật lý)* | `labeledTapTargetGuideline` PASS trong `manifesto_ui_states_test.dart`, `AppSkeleton` `excludeSemantics: true`, `AppNoticeBanner` `liveRegion` |
| **UI-T06** | Touch target `≥ 48dp` & form/keyboard safety | **PASS** | `androidTapTargetGuideline` PASS trong `manifesto_ui_states_test.dart`, `asset_responsive_a11y_test.dart` |
| **UI-T07** | Đủ trạng thái Loading / True empty / Filter empty / Error / Conflict / Unknown / Success | **PASS** | `manifesto_ui_states_test.dart`, `app_assets_and_svg_test.dart` |
| **UI-T08** | Offline & hủy request / chặn 401 trễ sau logout (HN-008) | **PASS** | `test/core/network/api_client_test.dart` (`sessionGeneration` test PASS) |
| **UI-T09** | Đổi 2 bé liên tục hủy request cũ | **PASS** | `test/features/pickups/presentation/bloc/parent_pickup_bloc_test.dart`, `test/features/parent_home/` |
| **UI-T10** | Đổi lớp/ngày trong lúc điểm danh/lưu | **PASS** | `test/features/attendance/`, `test/features/pickups/` |
| **UI-T11** | Roster nhiều trang & không mặc định `present` (HN-003) | **PASS** | `test/features/attendance/` |
| **UI-T12** | Điểm danh partial success / timeout `RowSaveStatus.unknown` | **PASS** | `test/features/attendance/domain/save_class_attendance_test.dart` |
| **UI-T13** | Đón trẻ chưa kiểm tra / sai trạng thái khóa CTA (HN-002) | **PASS** | `test/features/pickups/` |
| **UI-T14** | Đón trẻ kiểm tra độc lập từng mục + xác nhận server | **PASS** | `test/features/pickups/` |
| **UI-T15** | Bàn giao timeout / double-tap `droppable()` / không optimistic update | **PASS** | `test/features/pickups/` |
| **UI-T16** | Dị ứng null / lỗi parse không biến thành "không có dị ứng" | **PASS** | `test/features/nutrition/`, `test/features/teacher_home/` |
| **UI-T17** | Học phí thiếu số / sai kiểu báo `MalformedResponseFailure` thay vì `0` (HN-014) | **PASS** | `test/features/tuition/data/tuition_data_test.dart` |
| **UI-T18** | Chat gửi thất bại giữ draft + retry/discard đúng room | **PASS** | `test/features/chat/` |
| **UI-T19** | Notifications phân trang & mark-read idempotent | **PASS** | `test/features/notifications/` |
| **UI-T20** | Deep link trái quyền / module bị tắt / phiên hết hạn | **PASS** | `test/app/router_guard_test.dart`, `test/app/tenant_module_gate_test.dart`, `6/6` live Khoa security suite |
| **UI-T21** | Permission không ép buộc | **PASS** | Không hỏi quyền camera/thông báo khi mở splash |
| **UI-T22** | Reduced Motion (`disableAnimations: true`) & không ticker thừa | **PASS** | `app_assets_and_svg_test.dart`, `asset_responsive_a11y_test.dart`, `AppSkeleton` |
| **UI-T23** | Asset lỗi / mất avatar / fallback có kiểm soát | **PASS** | `app_assets_and_svg_test.dart` (`AppAvatar(name: '')` → `avatarPlaceholder`, `AppSvg.fallbackIcon`) |
| **UI-T24** | Bảo mật log / PrivacyMask / không Demo Sandbox | **PASS** | `0` `DemoSandboxInterceptor`, `PrivacyMask` tests PASS, `0` secrets trong `tokens.json` & `asset_manifest.json` |
| **UI-T25** | Back khi form dirty (`FormGuardScope`) | **PASS** | `test/core/widgets/phase2_responsive_and_guard_test.dart` |
| **UI-T26** | Golden với font Nunito bundle thật + visual review | **PASS** | `test/app/golden_screens_test.dart` (`4/4` PASS — đã kiểm tra trực quan `login_light.png`, `login_dark.png`, `components_teacher.png`, `sunny_garden_gallery_dark.png`) |
| **UI-T27** | Đo `--profile` trên thiết bị vật lý tầm trung | **BLOCKED_EXTERNAL** | Đã đo trên iPhone 17 Simulator (`uiP95 = 4,98–7,62 ms`, `rasterP95 = 1,91–2,00 ms`, `0` raster jank); chưa có thiết bị vật lý gắn máy host |
| **UI-T28** | Release signing thật trên Android AAB / iOS TestFlight | **BLOCKED_EXTERNAL** | `build.gradle.kts` đã fail-closed HN-005; chờ `android/key.properties` & chứng chỉ ký Apple Developer từ chủ dự án |
| **UI-T29** | Usability study với người dùng đại diện (3–5 người/vai trò) | **BLOCKED_EXTERNAL** | Yêu cầu tổ chức buổi thử nghiệm người dùng thật ngoài phạm vi automation |
