# 05 — Báo cáo Hiệu năng & Quản lý Tài nguyên (Performance Report)

## 1. Kiểm toán tài nguyên tĩnh & vòng đời (Đã xác minh)

| Hạng mục | Kết quả kiểm toán | Bằng chứng |
|---|---|---|
| **Hủy Timer & StreamSubscription** | Mọi `Timer` (`TeacherPickupOtpVerifyStep._ticker`, `PrivacyRevealButton._autoHideTimer`, `ChatThreadBloc._pollTimer`) và `AppLifecycleListener` / `StreamSubscription` đều được hủy tường minh trong `dispose()` / `close()`. | `chat_thread_bloc_test.dart`, `pickup_otp_test.dart`, `native_privacy_shield_test.dart` (`0` pending timer leaked) |
| **Chặn rò rỉ yêu cầu mạng nền** | `ApiClient` theo dõi `_inflight` và hủy hàng loạt qua `cancelAll()` khi đăng xuất/đổi phiên; `RetryPolicyInterceptor._waitCancellable` thoát backoff ngay lập tức khi `CancelToken` bị hủy (đo `< 1500ms` cho backoff `10s`). `ChatThreadBloc` dừng polling khi vào nền (`_visible == false`) và chỉ chạy tối đa 1 timer. | `api_client_test.dart`, `retry_policy_test.dart` (`T-R10-02`), `chat_thread_bloc_test.dart` |
| **Cache token trong RAM** | `SecureTokenStorage` cache token trong RAM sau lần đọc Keychain/Keystore đầu tiên, tránh gọi platform I/O lặp lại trên mỗi HTTP request, đồng thời bảo đảm an toàn qua `_serialize` + `_generation`. | `token_storage.dart`, `token_storage_test.dart` |
| **Giới hạn kích thước tài nguyên đóng gói** | Toàn bộ `24` tài sản đồ họa phê duyệt (`21` SVG thuần + `3` WebP đa mật độ) có tổng dung lượng `244.5 KiB`; `21/21` SVG biên dịch sạch qua `vector_graphics_compiler` (`.vec`). | `cli.py validate --all --with-flutter-compiler` (`24/24 PASS`) |
| **Rebuild tối thiểu trên UI** | Dùng `BlocSelector`, `context.select`, `buildWhen`/`listenWhen`, `ListView.builder` cho luồng chat dài và danh sách lớp, không phát side effect trong `build()`. | `flutter analyze --fatal-infos --fatal-warnings`: `0` issues |

## 2. Đo lường hiệu năng runtime trên thiết bị thật

| Chỉ số | Trạng thái | Ghi chú trung thực |
|---|---|---|
| Cold start time (Android mid-range / iOS physical) | **BLOCKED_EXTERNAL** | Máy kiểm thử không gắn thiết bị Android/iOS vật lý (`flutter devices` chỉ có `macos`, `chrome`). |
| Frame build/raster time p50 / p95 / p99 (Profile mode 60Hz/120Hz) | **BLOCKED_EXTERNAL** | Cần đo thực tế qua Flutter DevTools trên thiết bị vật lý (chế độ `--profile`) trước khi chuyển từ `STAGING_READY` sang `PILOT_READY`/`PRODUCTION_READY`. |
| Peak RSS memory khi chuyển 5 tab + cuộn danh sách dài | **BLOCKED_EXTERNAL** | Cần chạy trên thiết bị thật kèm bộ dữ liệu staging giả lập. |

> **Cam kết trung thực:** Không ước đoán hay bịa số liệu FPS/ms/RAM khi chưa đo trên thiết bị vật lý ở Profile mode.
