# FINAL UI/UX REPORT — Hoa Nắng Sunny Garden (`v1.0.0`)

- **Ngày báo cáo:** 01/12/2026
- **Nhánh:** `feature/khoa-mobile-complete`
- **Baseline trước triển khai Manifesto:** `8368f7a` (nhánh `Khoa` gốc giữ nguyên `74ca36e`, không sửa `backend/`)
- **Chuẩn tham chiếu:** [`design-system/HOA_NANG_UI_UX_MANIFESTO.md`](../../design-system/HOA_NANG_UI_UX_MANIFESTO.md) · [`design-system/tokens.json`](../../design-system/tokens.json)
- **Kết luận phát hành (Release Verdict):**
  - **Internal QA / Staging / Demo nội bộ:** **`GO`** (0 lỗi P0 mở trong phạm vi Parent/Teacher, `446/446` Flutter tests + `27/27` Python pipeline tests PASS, `39/39` cặp màu contrast WCAG 2.2 AA PASS).
  - **Store Production Release:** **`NO-GO` (chờ xử lý External Blockers)** — cụ thể: khóa ký phát hành `android/key.properties` & Apple Distribution cert (`UI-T28`), đo `--profile` & TalkBack/VoiceOver trên thiết bị vật lý tầm trung (`UI-T27`), duyệt thương hiệu/logo chính thức của trường và usability study người dùng đại diện (`UI-T29`).

---

## 1. Tóm Tắt Thay Đổi Đã Triển Khai

1. **Sunny Garden Design System & Tokens (`1.0.0`):**
   - Áp dụng toàn bộ bảng màu semantic Light (`#FFFAF2` nền kem, `#FFFFFF` bề mặt, `#28382F` chữ 11.91:1, `#B54D28` cam đất Phụ huynh 5.18:1, `#32654A` xanh lá Giáo viên 6.78:1) và Dark (`#202A23` nền vườn đêm, `#303D34` bề mặt, `#FFF8EB` chữ 14.03:1, `#F7B66F` CTA 8.64:1, `#B2DCAC` xanh lá 9.69:1) trong `app_colors.dart`, `activity_colors.dart`, `app_theme.dart`.
   - Bổ sung `ActivityColors` (`ThemeExtension`) cho đủ 6 nhóm hoạt động (`meal`, `sleep`, `care`, `learning`, `attendance`, `emotion`) kèm `copyWith`/`lerp`.
   - Nâng cấp viền ô nhập liệu dùng `outlineInteractive` (`#8A9283`/`#9DAE98`, contrast ≥ 3.1:1) và viền focus `focusRing` (`#2B607D`/`#AAD8FF`, 2dp).
   - Thiết lập nguồn token chuẩn `design-system/tokens.json` đồng bộ 1:1 với Dart tokens (được kiểm tra tự động qua test).
2. **Font Thương Hiệu Nunito Bundle Nội Bộ (Offline-safe):**
   - Bundle 5 tệp TTF tĩnh **Nunito v32** (`400`, `500`, `600`, `700`, `800`) + giấy phép **SIL Open Font License 1.1** (`assets/fonts/OFL.txt`) tại `assets/fonts/` và khai báo trong `pubspec.yaml`.
   - Đã kiểm chứng đủ glyph tiếng Việt (`ĂÂĐÊÔƠƯắằẳẵặềểễệữự`) và ký hiệu `₫`, không phụ thuộc mạng khi mở app.
3. **Component Library & An Toàn Trải Nghiệm (UX-05, UX-06, UX-07, §11, §12):**
   - Bổ sung `AppNoticeBanner`, `AppFilterEmptyState`, `AppConflictState`, `AppUnknownWriteState`, `AppSuccessState` (`lib/core/widgets/app_feedback_states.dart`).
   - Sửa **UX-05 / UX-06** trên `ParentTodayRibbonSection`: tuyệt đối không hiển thị dấu kiểm xanh lá khi chưa có bản ghi điểm danh (`attData == null` hiển thị biểu tượng đồng hồ trung tính + "Chưa có").
   - Bật `showCheckmark: true` trên `AppFilterChip` (**UX-07**: không dùng màu làm tín hiệu duy nhất).
   - Chuẩn hóa motion `AppPressScale` (`100ms`, `0.98`, tôn trọng `disableAnimationsOf`), `AppSkeleton` (`excludeSemantics: true`), và chuyển `ProfileRequestFormFields` sang `SingleChildScrollView` + `maxFormWidth` (`560dp`) tránh mất trạng thái trường form khi cuộn.
4. **Hồ Sơ Bàn Giao Đủ 7 Deliverables (§19.1):**
   - `design-system/HOA_NANG_UI_UX_MANIFESTO.md`, `design-system/tokens.json`, `design-system/CHANGELOG.md`
   - `docs/ui-ux/SCREEN_MATRIX.md` (`60 VERIFIED` / `8 BLOCKED_EXTERNAL (Guard)` / `1 NOT_APPLICABLE (P18)`)
   - `docs/ui-ux/COMPONENT_CATALOG.md`, `docs/ui-ux/ASSET_MANIFEST.md`, `docs/ui-ux/USER_FLOWS.md`, `docs/ui-ux/QA_MATRIX.md`, `docs/ui-ux/FINAL_UI_UX_REPORT.md`

---

## 2. Bằng Chứng Kiểm Chứng Thực Tế

| Cổng kiểm tra | Lệnh thực thi | Kết quả |
|---|---|---|
| Dart format (120 cols) | `dart format --output=none --set-exit-if-changed lib test integration_test test_driver tools` | **PASS** (`551` file, `0` đổi) |
| Static analysis | `flutter analyze --fatal-infos --fatal-warnings` | **PASS** (`No issues found!`) |
| Architecture, file length & 0 Cubits | `bash tools/check_file_length.sh` | **PASS** (`443` file viết tay, `0` vi phạm, `0` cycle, `0` Cubit) |
| Python Asset Pipeline Tests | `tools/asset_pipeline/.venv/bin/pytest tools/asset_pipeline/tests -q` | **PASS** (`27 / 27`) |
| Asset Security & Strict Registry | `cli.py validate --all` & `cli.py registry --check --strict-unused` | **PASS** (`24 / 24` asset, `0` unused, `0` duplicate) |
| Full Flutter Test Suite | `flutter test -r compact` | **PASS** (`446 / 446`, gồm `39/39` WCAG contrast + `tokens.json` sync + `4/4` Nunito Goldens) |

### Bằng Chứng Trực Quan (Golden PNG Đã Kiểm Định Bằng Mắt)
- [login_light.png](../../test/app/goldens/login_light.png) — Đăng nhập Sunny Garden Light (`390×844`, font Nunito thật, nền kem `#FFFAF2`, nút cam đất `#B54D28`).
- [login_dark.png](../../test/app/goldens/login_dark.png) — Đăng nhập Sunny Garden Dark (`390×844`, nền vườn đêm `#202A23`, nút `#F7B66F`).
- [components_teacher.png](../../test/app/goldens/components_teacher.png) — Hệ thống component vai trò Giáo viên (xanh lá `#32654A`, 6 chip semantic, `StatTile`, `AppNoticeBanner` cảnh báo dị ứng).
- [sunny_garden_gallery_dark.png](../../test/app/goldens/sunny_garden_gallery_dark.png) — Bộ sưu tập Dark Mode với đủ 6 nhóm `ActivityColors`, banner xác nhận và nút chuẩn.
- [contact_sheet_qa.png](../assets/contact_sheet_qa.png) — Contact sheet 24 tài nguyên SVG/WebP trên nền Sáng & Tối.

---

## 3. Chấm Điểm Có Trọng Số (Thang 100 Điểm — Manifesto §17.2)

| Hạng mục | Tối đa | Điểm đạt | Căn cứ & lý do trừ điểm trung thực |
|---|---:|---:|---|
| 1. Tính phù hợp trường mầm non / brand | 12 | **11,0** | Hệ màu Sunny Garden + Nunito + 24 asset sạch; trừ `1,0` vì logo pháp lý chính thức của trường chưa được chủ dự án phê duyệt thay cho mascot đề xuất. |
| 2. Information architecture / role UX | 12 | **10,5** | Parent/Teacher rõ ràng, context switcher + hủy request cũ; trừ `1,5` vì vai trò Bảo vệ (`G01–G08`) đang `BLOCKED_EXTERNAL` do backend `Khoa` chưa hỗ trợ. |
| 3. Visual hierarchy / typography / color | 12 | **12,0** | `39/39` cặp contrast WCAG 2.2 AA PASS, Nunito bundle offline đủ dấu tiếng Việt, `tokens.json` khớp 1:1. |
| 4. Components / design-system consistency | 10 | **9,5** | Bộ component dùng chung đầy đủ & đồng bộ; trừ `0,5` vì chưa cập nhật trực tiếp file Figma do thiếu Figma MCP connector. |
| 5. Business correctness & child safety | 18 | **18,0** | Không demo sandbox, không default present, bàn giao kiểm tra độc lập + OTP, `sessionGeneration` chặn 401 trễ, parse học phí nghiêm ngặt, UX-05/06 không fake tick xanh. |
| 6. Accessibility & inclusive design | 12 | **11,0** | Automated tap targets, semantics, 100%–200% font, Reduced Motion, `showCheckmark: true` đều PASS; trừ `1,0` vì chưa kiểm thử TalkBack/VoiceOver trên thiết bị vật lý. |
| 7. UI state & recovery | 8 | **8,0** | Đủ 15 trạng thái §11 (`AppSkeleton`, `AppEmptyState`, `AppFilterEmptyState`, `AppErrorState`, `AppOfflineBanner`, `AppConflictState`, `AppUnknownWriteState`, `AppSuccessState`, `FormGuardScope`). |
| 8. Performance & responsive | 6 | **5,0** | Responsive `320×568`–`1024×768` + landscape PASS, iOS Simulator `uiP95 = 4,98–7,62 ms`; trừ `1,0` vì chưa đo AOT `--profile` trên máy Android/iOS vật lý tầm trung (`UI-T27`). |
| 9. Privacy & localization | 5 | **5,0** | `PrivacyMask`, `_PrivacyShieldOverlay`, 0 PII, 915/915 khóa `vi`/`en` ARB đồng bộ. |
| 10. Verification & handoff | 5 | **4,5** | Đủ 7 deliverables §19.1, `446/446` Flutter tests + `27/27` pytest + CI workflow; trừ `0,5` vì chưa chạy usability study người dùng thật (`UI-T29`). |
| **TỔNG ĐIỂM UI/UX** | **100** | **94,5 / 100** | **Đạt ngưỡng kỹ thuật ≥ 90/100; chờ External Blockers để `GO` Store Production** |

---

## 4. Danh Sách External Blockers (Ghi Nhận Trung Thực)

1. **`BLOCKED_EXTERNAL: GUARD_BACKEND_CONTRACT`:** Backend nhánh `Khoa` chưa hỗ trợ vai trò `guard` và các endpoint cổng/khách (`G01–G08`).
2. **`BLOCKED_EXTERNAL: FIGMA_MCP_NOT_CONNECTED`:** Phiên hiện tại không có Figma MCP connector để chỉnh trực tiếp 69 frame trên file `cj1rfyFMwpJ1auxl0vSZbf`; toàn bộ token & mapping đã xuất sẵn ở `design-system/tokens.json` và `docs/ui-ux/SCREEN_MATRIX.md`.
3. **`BLOCKED_EXTERNAL: PHYSICAL_DEVICE_AND_USABILITY`:** Chưa có thiết bị Android/iOS vật lý để đo `--profile` AOT (`UI-T27`), kiểm thử TalkBack/VoiceOver thực (`UI-T05`) và tổ chức usability study (`UI-T29`).
4. **`BLOCKED_EXTERNAL: RELEASE_SIGNING_AND_BRAND_APPROVAL`:** Chờ `android/key.properties` / Apple Distribution cert (`UI-T28`) và xác nhận logo/nhận diện Sunny Garden chính thức từ nhà trường.
