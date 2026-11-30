# Performance Report — School Mobile

Ngày đánh giá: 30/11/2026.

## 1. Kiến trúc tối ưu hiệu năng đã áp dụng trong mã nguồn

| Hạng mục | Giải pháp thực tế | Tệp đối chiếu |
|---|---|---|
| Giảm rebuild UI | `BlocSelector` và `buildWhen` ở các màn dashboard, danh sách, form (`AuthBloc`, `ParentHome`, `TeacherHome`, `Attendance`, `Chat`) | `lib/features/*/presentation/` |
| Chống rò rỉ tài nguyên & hủy request | `restartable()` + `Cancellation` (bridge sang Dio `CancelToken`) cho mọi luồng tải/tìm kiếm/đổi trẻ/đổi lớp; `ApiClient.cancelAll()` khi đổi phiên; hủy `Timer` polling chat khi background hoặc `close()` | `core/network/api_client.dart`, `features/chat/presentation/bloc/chat_thread_bloc.dart` |
| Giữ state & vị trí cuộn giữa các tab | `StatefulShellRoute.indexedStack` cho 5 tab Parent & 5 tab Teacher | `app/shell/parent_shell.dart`, `teacher_shell.dart` |
| Phân trang & danh sách lớn | `ListView.builder` / `SliverList`, tải trang theo `page/limit` (`students`, `notifications`, `timesheets`, `internal-notices`, `conversations`) và cursor `before` (`chat messages`) — không tải tràn toàn bộ bảng | `features/classrooms/`, `features/chat/`, `features/notifications/` |
| Đọc Keychain không gây nghẽn | `SecureTokenStorage` cache token trong bộ nhớ tiến trình (xóa ngay khi `clear()`) để `AuthInterceptor` không phải gọi Keychain/Keystore trên từng HTTP request | `core/storage/token_storage.dart` |
| Giảm hao pin & motion an toàn | Không chạy timer polling nền khi app background (`AppLifecycleListener`); `AppSkeleton` dùng một `AnimationController` và dừng khi hệ điều hành bật `disableAnimations` (Reduced Motion) | `core/widgets/app_skeleton.dart`, `features/chat/presentation/pages/chat_thread_page.dart` |
| Kích thước đóng gói & mạng | Không kéo thư viện nặng không cần thiết (không freezed/retrofit/webviews/analytics SDK); không tự tải ảnh trẻ khi chưa có chính sách cache an toàn | `pubspec.yaml` |

## 2. Số liệu đo đạc thực tế trên môi trường hiện có

- **Phân tích tĩnh & định dạng**: `flutter analyze` hoàn tất trong **~2.4s** (0 issue trên 482 file); `dart format` **0.74s**.
- **Bộ 336 test (unit/BLoC/widget/golden)**: hoàn tất trong **~33s** trên macOS arm64.
- **Kích thước APK**: sẽ ghi chính xác ở mục Build trong `TEST_REPORT.md` sau khi hoàn tất cả bản debug và release.

## 3. Hạng mục chưa đo được trên thiết bị thật (cần kiểm chứng khi có máy vật lý)

> [!NOTE]
> Theo quy tắc trung thực bằng chứng, các chỉ số runtime dưới đây **chưa được đo** do môi trường hiện tại chỉ có macOS + iOS Simulator, không có máy Android tầm trung vật lý:
> - Cold start p95 (mục tiêu ≤ 3s không gồm mạng) trên máy Android tầm trung.
> - Frame time p50/p95/p99 (ngân sách 16.7ms @ 60Hz) và jank rate qua Flutter DevTools khi cuộn danh sách ≥ 100 phần tử ở chế độ `--profile`/`--release`.
> - RAM/VRAM peak trong phiên kéo dài.

Hướng dẫn đo khi có thiết bị thật:
```bash
flutter run --profile --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=http://<LAN_IP>:5001/api/v1
# Mở DevTools -> Performance -> Record trong lúc cuộn danh sách học sinh, chuyển tab, mở chat và đổi lớp.
```
