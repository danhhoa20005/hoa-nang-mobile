# Test Plan — School Mobile

Ánh xạ 30 kịch bản kiểm thử bắt buộc vào các lớp kiểm thử tự động và kiểm chứng thủ công/integration.

| # | Kịch bản | Mức kiểm thử | Vị trí / Ghi chú |
|---|---|---|---|
| 1 | Đăng nhập đúng và sai | Unit + BLoC + Integration | `auth_bloc_test.dart`, `auth_repository_impl_test.dart`, `integration_test/` |
| 2 | Tài khoản bị khóa (`ACCOUNT_LOCKED`) | Unit + Widget | `failure_mapper_test.dart`, `login_page_test.dart` |
| 3 | Phiên hết hạn (401 single-flight) | Unit + BLoC | `api_client_test.dart`, `auth_bloc_test.dart` |
| 4 | Tài khoản trùng nhiều trường (`SCHOOL_CODE_REQUIRED`) | BLoC + Widget | `auth_bloc_test.dart`, `login_page_test.dart` |
| 5 | Phụ huynh có nhiều con | BLoC | `child_selector_bloc_test.dart`, `parent_home` tests |
| 6 | Giáo viên có nhiều lớp | BLoC | `class_selector_bloc_test.dart`, `teacher_home` tests |
| 7 | Đổi con hoặc lớp khi request đang chạy | Unit + BLoC | `api_client_test.dart` (Cancellation), `attendance`/`daily_care`/`parent_home` bloc tests |
| 8 | Truy cập ID học sinh không thuộc quyền | BLoC + Backend probe | `child_selector_bloc_test.dart`, `probe_write.py` (403/404) |
| 9 | Truy cập dữ liệu tenant khác | Backend probe + Error mapping | `probe_write.py` (tenant B → tenant A = 404) |
| 10 | Module bị vô hiệu hóa (`MODULE_DISABLED_BY_SUPERADMIN` / 501) | Unit + Widget | `failure_mapper_test.dart`, `auth_repository_impl_test.dart` |
| 11 | Mất kết nối mạng | Unit + BLoC | `failure_mapper_test.dart`, `auth_bloc_test.dart`, feature tests |
| 12 | Server timeout (phân biệt GET vs mutation) | Unit | `failure_mapper_test.dart`, `pickups`/`attendance` tests |
| 13 | Dữ liệu rỗng | BLoC + Widget | Tất cả feature bloc & widget tests |
| 14 | Response sai cấu trúc | Unit | `core_utils_test.dart`, `auth_repository_impl_test.dart`, mapper tests |
| 15 | Điểm danh hàng loạt + cập nhật từng dòng + partial failure | BLoC | `teacher_attendance_bloc_test.dart` |
| 16 | Gửi đơn nghỉ nhiều lần (double submit / 409) | BLoC | `leave_requests` bloc tests |
| 17 | Bàn giao trẻ thất bại (không optimistic) | BLoC | `pickups` bloc tests |
| 18 | Hoàn tác bàn giao (bắt buộc lý do) | BLoC | `pickups` bloc tests |
| 19 | Gửi tin nhắn thất bại (không tự gửi lại) | BLoC | `chat` bloc tests |
| 20 | Phân trang (page/limit & before cursor) | BLoC + Repo | `classrooms`, `chat`, `notifications` tests |
| 21 | Đăng xuất và đăng nhập tài khoản khác (xóa token/cache/request) | Unit + BLoC | `auth_repository_impl_test.dart`, `SessionScope` key theo `tenantId:userId` |
| 22 | Dark Mode | Widget | `login_page_test.dart`, golden/responsive tests |
| 23 | Thiết bị màn hình nhỏ (320dp) | Widget | `login_page_test.dart`, responsive test suite |
| 24 | Font chữ lớn (200% text scale) | Widget | `login_page_test.dart`, responsive test suite |
| 25 | Keyboard overflow | Widget | `login_page_test.dart`, form widget tests |
| 26 | App background và resume (chat polling dừng/chạy lại) | BLoC | `chat_thread_bloc_test.dart` |
| 27 | Cache sai phạm vi người dùng | Unit + Architecture | Không cache nhạy cảm xuống đĩa; `SessionEvents.clearSessionCaches()` |
| 28 | Rò rỉ token hoặc dữ liệu nhạy cảm | Unit + Static check | `api_client_test.dart` (host check), `RedactedLogInterceptor`, `check_file_length.sh` |
| 29 | Double submit (`droppable()`) | BLoC | `auth`, `leave_requests`, `attendance`, `pickups`, `chat` bloc tests |
| 30 | Điều hướng trái quyền qua deep link | Unit | `route_guard_test.dart` |

## Lệnh chạy kiểm thử

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test tools
flutter analyze
./tools/check_file_length.sh
flutter test --coverage
flutter build apk --debug --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=http://10.0.2.2:5001/api/v1
```
