# Testing Guidelines — Chuẩn Kiểm thử Tự động School Mobile

Tài liệu quy định kiến trúc kiểm thử, tiêu chuẩn chống test ảo (falsifiability), chuẩn `bloc_test` + `mocktail`, kiểm thử đáp ứng/trợ năng và chính sách độ phủ cho `mobile/`.

---

## 1. Ba nguyên tắc bất biến

1. **Tính có thể bác bỏ (Falsifiability):** Trước khi chấp nhận bất kỳ test nào, tự hỏi: *"Nếu xóa hoặc đảo ngược logic sản xuất tương ứng, test này có chắc chắn FAIL không?"* Từ chối mọi test chỉ xác minh lại dữ liệu mock do chính nó stub.
2. **Không mock chính tính năng đang kiểm thử (Pelloux Rule 6):** Chỉ mock các ranh giới bên ngoài (`ApiClient`, `TokenStorage`, `SharedPreferences`, đồng hồ, kết nối mạng) bằng **`mocktail`** (KHÔNG thêm `mockito`/`build_runner`).
3. **Tái hiện lỗi trước khi sửa:** Với mọi lỗi logic/trạng thái, viết test tái hiện lỗi và chạy thấy **FAIL** trước khi sửa mã nguồn. Cấm `skip: true`, cấm xóa test hoặc nới lỏng assertion để làm xanh CI.

---

## 2. Tháp kiểm thử & Phạm vi bắt buộc

| Tầng | Vị trí (`mobile/test/` phản chiếu `lib/`) | Công cụ | Kịch bản bắt buộc |
|---|---|---|---|
| **Unit — Domain & Mapper** | `test/features/<f>/domain/`, `data/` | `flutter_test`, `mocktail` | Dữ liệu hợp lệ, `null`, thiếu key JSON, sai kiểu, enum lạ từ server, giá trị biên (0, âm, chuỗi rỗng, tiền/ngày). |
| **Unit — Repository** | `test/features/<f>/data/` | `flutter_test`, `mocktail` | Mock `ApiClient` bằng `thenAnswer((_) async => ...)`; kiểm tra `Result.ok` vs `Result.err`, mã lỗi `401`/`403`/`409`/`503`/timeout, truyền và hủy `Cancellation`. |
| **BLoC Test** | `test/features/<f>/presentation/` | `bloc_test`, `mocktail` | Đủ 7 kịch bản chuẩn ở Mục 3 bên dưới. |
| **Widget & Responsive** | `test/features/<f>/presentation/`, `test/core/widgets/` | `flutter_test` | Tương tác thật (`tap`, `enterText`, `scrollUntilVisible` + `ensureVisible`), Light + Dark Mode, **`320dp + textScale: 2.0`**, vùng chạm ≥ `48dp`, `Semantics`, không tràn bàn phím. |
| **Golden Visual QA** | `test/app/golden_*_test.dart` | `matchesGoldenFile` | Tải font `Nunito` bundle + `precacheImage`; chỉ `--update-goldens` khi có chủ đích đổi UI và **bắt buộc xem ảnh PNG kết quả** bằng mắt. |
| **Integration** | `integration_test/` | `integration_test` | Luồng đăng nhập → điều hướng vai trò → thao tác chính trên thiết bị/emulator thật (ghi rõ `NOT RUN` nếu không có thiết bị gắn kèm). |

---

## 3. Bộ 7 kịch bản bắt buộc cho mọi BLoC (`bloc_test`)

1. **Initial state:** Kiểm tra trạng thái khởi tạo mặc định (`LoadStatus.initial`, không có `Failure`).
2. **Success & Empty tách biệt:** Danh sách có phần tử → `LoadStatus.success`; danh sách rỗng hợp lệ → `LoadStatus.empty`.
3. **Failure lần đầu:** Lỗi mạng/server → `LoadStatus.failure` kèm `Failure` rõ loại (không bao giờ biến lỗi thành `empty`).
4. **Refresh Failure bảo toàn dữ liệu:** Khi đã có `data` (`LoadStatus.success`) mà refresh lỗi → **giữ nguyên `data`**, giữ `LoadStatus.success` và đặt `failure` mới để `BlocListener` hiện SnackBar.
5. **Chống bấm đúp (`droppable()`):** Gửi 2 event submit liên tiếp trong lúc request đang chờ → xác minh repository chỉ bị gọi **đúng 1 lần** (`verify(...).called(1)`).
6. **Chống dữ liệu cũ (`restartable()` + `Cancellation`):** Đổi học sinh/lớp/ngày khi request cũ chưa xong → request cũ bị hủy và kết quả cũ không bao giờ ghi đè state mới.
7. **An toàn khi `close()`:** Đóng BLoC trong lúc `Completer` của repository chưa hoàn tất, sau đó complete → không ném `StateError` và hủy `_inflight`.

---

## 4. Kỹ thuật `mocktail` & `flutter_test` chuẩn (Chống lỗi thường gặp)

- **Luôn dùng `thenAnswer` cho async:** `when(() => repo.load()).thenAnswer((_) async => const Ok(...));` — không dùng `thenReturn` cho `Future`/`Stream`.
- **Fallback & DI sạch giữa các test:**
  - Gọi `registerFallbackValue(...)` trong `setUpAll` cho mọi kiểu tham số dùng với `any()`/`captureAny()`.
  - Gọi `await sl.reset()` trong `setUp` và `tearDown` cho mọi test đụng `get_it`.
- **Tránh lỗi `scrollUntilVisible` / hit-test:** Khi nút nằm sẵn trong cache extent của `ListView`, gọi `await tester.ensureVisible(finder); await tester.pumpAndSettle();` trước `tester.tap(finder)`. Không lồng 2 `Scrollable` cùng trục không cần thiết.
- **Tránh `pumpAndSettle` treo vô hạn:** Không đặt animation `.repeat()` vô hạn trên widget cần test mà không dừng theo `MediaQuery.disableAnimationsOf(context)` hoặc trạng thái rõ ràng; dùng `pump(duration)` khi kiểm tra frame giữa chừng.
- **Fixture tối giản & giả lập 100%:** Không dùng tên, SĐT, email hay token thật; giảm phụ thuộc widget thừa trong test đơn vị.

---

## 5. Đối chiếu 30 kịch bản nghiệm thu & Coverage

Toàn bộ 30 kịch bản nghiệm thu cốt lõi của dự án (đăng nhập, `ACCOUNT_LOCKED`, `401` single-flight, `SCHOOL_CODE_REQUIRED`, nhiều con/lớp, đổi scope, 403/404, `MODULE_DISABLED_BY_SUPERADMIN`, offline, timeout GET vs mutation, điểm danh, double submit, bàn giao không optimistic, hoàn tác có lý do, Dark Mode, `320dp`, `200%` text scale, keyboard overflow, chat background/resume, deep link trái quyền...) được theo dõi tại [../TEST_PLAN.md](../TEST_PLAN.md).

### Lệnh thu thập Coverage & Chạy kiểm thử
```bash
# Chạy toàn bộ bộ test nhanh
cd mobile && flutter test -r compact

# Chạy kèm độ phủ (xuất coverage/lcov.info bằng công cụ tích hợp sẵn của Flutter, không thêm gói ngoài)
cd mobile && flutter test --coverage -r compact

# Kiểm tra riêng 1 tính năng với đầu ra chi tiết
cd mobile && flutter test test/features/<feature>/ -r expanded
```

- Không áp mục tiêu 100% coverage máy móc cho code boilerplate; ưu tiên độ phủ cao ở tầng `domain/`, `data/mappers/`, `presentation/bloc/`, `core/network/` và luồng bảo mật/an toàn trẻ em.
- Chỉ dùng `// coverage:ignore-line` hoặc `// coverage:ignore-file` cho mã unreachable thực sự và phải có lý do rõ.
