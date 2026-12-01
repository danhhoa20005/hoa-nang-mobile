# 04 — Implementation Plan

## Quyết định kiến trúc (ADR tóm tắt)

| # | Quyết định | Lý do |
|---|---|---|
| ADR-01 | Feature-first Clean Architecture, BLoC (không Cubit) | Yêu cầu dự án; event/state tường minh, test bằng bloc_test |
| ADR-02 | `equatable` + mapper viết tay, **không** freezed/json_serializable/retrofit | Hợp đồng API không đồng nhất (envelope khác nhau, ID populate string/object); mapper phòng thủ dễ đọc, không cần build_runner; giảm dependency |
| ADR-03 | `Result<T>` sealed tự viết thay fpdart | Nhỏ, đủ dùng, exhaustive switch |
| ADR-04 | `Cancellation` thuần Dart ở domain, bridge sang Dio `CancelToken` ở data | Domain không phụ thuộc Dio; hủy request khi đổi trẻ/lớp/phiên |
| ADR-05 | `ApiClient.cancelAll()` + `SessionEvents.clearSessionCaches()` khi logout/expire; BLoC ngữ cảnh key theo `tenantId:userId` | Chống response phiên cũ ghi vào phiên mới, rò dữ liệu giữa tài khoản |
| ADR-06 | Route toàn màn hình đặt trên root navigator với tiền tố vai trò; tab giữ state bằng `StatefulShellRoute.indexedStack` | Guard deep link đơn giản; giữ vị trí cuộn từng tab |
| ADR-07 | ARB fragment theo feature + `tools/merge_arb.dart` | Nhiều developer thêm chuỗi song song không xung đột |
| ADR-08 | Không cache dữ liệu trẻ/sức khỏe/tài chính xuống đĩa (memory only) | Chưa có chính sách bảo mật offline; theo IMPLEMENTATION.md §07 |
| ADR-09 | Polling chat foreground có backoff, dừng khi background | Backend không có realtime/push |
| ADR-10 | Retry chỉ GET (≤2, jitter, Retry-After); không retry mutation | Backend chưa hỗ trợ Idempotency-Key cho endpoint mobile |
| ADR-11 | Sửa lỗi backend tối thiểu trên nhánh riêng `fix/class-care-report-upsert` | Không chỉnh nhánh `Khoa`; tách bạch thay đổi backend |

## Milestone & trạng thái

| Milestone | Nội dung | Trạng thái |
|---|---|---|
| M0 Research | Phân tích repo, backend local cô lập, probe toàn bộ endpoint mobile, ma trận quyền, gap | Hoàn thành |
| M1 Foundation | Flutter project, lint, DI, router + guard, Dio/ApiClient/interceptors, Failure, secure storage, theme M3 2 vai trò + dark, l10n vi/en | Hoàn thành |
| M2 Auth | Splash/khôi phục phiên, login + mã trường, unsupported role, đổi mật khẩu, logout, hết phiên single-flight | Hoàn thành |
| M3 Design system | Tokens, component library, Parent/Teacher shell, adaptive rail ≥840dp, offline banner | Hoàn thành (gallery = các màn thật + golden test) |
| M4 Parent | Home, sổ bé, điểm danh, đơn nghỉ, đón trẻ, học phí, sức khỏe, thực đơn, góp ý, yêu cầu hồ sơ | Song song (W1, W2, W4) |
| M5 Teacher | Home, lớp/hồ sơ trẻ, điểm danh bulk, sổ chăm sóc, đón trả roster/undo, đơn nghỉ xem, thực đơn & dị ứng | Song song (W2, W4, W1) |
| M6 Shared | Chat, thông báo, thông báo lớp, tài khoản/cài đặt, công việc cá nhân GV | Song song (W3) |
| M7 Optimization | Review, security audit, a11y, performance | Sau tích hợp |
| M8 Test & Release | Unit/BLoC/widget/golden/integration, APK debug/release, docs | Sau tích hợp |

## Phân công thực thi (DAG)

```mermaid
flowchart LR
  M0[M0 Research] --> F[M1-M3 Foundation - Lead]
  F --> W1[W1 Parent: home, leave, tuition, health, menu, feedback, profile req]
  F --> W2[W2 Teacher: home, class, attendance]
  F --> W3[W3 Shared: chat, notif, announcements, account, staff work]
  F --> W4[W4 Care book & pickups]
  W1 --> I[Integration - Lead]
  W2 --> I
  W3 --> I
  W4 --> I
  I --> Q[QA: analyze, tests, integration E2E, APK]
```

Mỗi worker chỉ ghi thư mục feature của mình; Lead sở hữu `core/`, `app/`, `pubspec.yaml`, ARB tổng hợp.
