---
name: flutter-testing-verification
description: >-
  Use when writing, repairing, or auditing unit tests, BLoC tests (bloc_test + mocktail),
  widget tests (320dp + 200% text scaling, Light/Dark, Semantics), golden tests, or
  collecting code coverage in mobile/test/.
---

# Quy trình Kiểm thử & Xác minh (`mobile/test/`)

Quy trình chuẩn cho toàn bộ tầng kiểm thử trong `test/` (`mobile/test/` ở monorepo), tuân thủ nguyên tắc **Falsifiability** (test phải fail được khi mã thật hỏng) và **không mock chính đối tượng đang kiểm thử**. Chi tiết xem `docs/engineering/TESTING_GUIDELINES.md` (`mobile/docs/engineering/TESTING_GUIDELINES.md` ở monorepo).

## Nguyên tắc nền tảng

- Công cụ chuẩn của dự án: `flutter_test`, `bloc_test`, `mocktail` (KHÔNG dùng `mockito`/`build_runner`).
- Cấu trúc `test/` phản chiếu đúng `lib/` (`lib/features/x/.../foo.dart` → `test/features/x/.../foo_test.dart`).
- Không dùng dữ liệu thật của học sinh/phụ huynh/nhân sự; mọi fixture là dữ liệu giả lập rõ ràng.
- Cấm `skip: true`, cấm xóa test hay hạ lỏng assertion để ép xanh build.

## Các bước thực hiện

1. **Chọn đúng tầng kiểm thử**
   - **Unit Test (Mapper / UseCase / Validator / Pure Helper):** Test đủ null, rỗng, thiếu key, sai kiểu, enum lạ từ backend, biên giá trị ngày/tiền/quyền.
   - **Repository Test:** Mock `ApiClient` bằng `mocktail` (dùng `thenAnswer((_) async => ...)` cho mọi `Future`/`Stream`, không dùng `thenReturn`). Kiểm tra mapping lỗi HTTP (`401`, `403`, `409`, `503`, timeout) và chuyển tiếp `Cancellation`.
   - **BLoC Test (`blocTest<XBloc, XState>`):** Bắt buộc phủ đủ:
     1. Trạng thái khởi tạo (`initial`).
     2. `loading → success` và `loading → empty` (phân biệt rõ với `failure`).
     3. `failure` khi tải lần đầu và **refresh failure giữ nguyên dữ liệu cũ** + đặt `failure`.
     4. Chống bấm đúp (`droppable()` gọi repository đúng 1 lần khi bắn 2 event liên tiếp).
     5. Stale scope (`restartable()` + `Cancellation`: đổi học sinh/lớp khi request cũ chưa về không được ghi đè state mới).
     6. Đóng BLoC giữa tác vụ bất đồng bộ không ném `StateError`.
   - **Widget Test:** Bọc bằng `MaterialApp` + `AppLocalizations` + `AppTheme.build(...)`. Kiểm tra tương tác người dùng thật (`tap`, `enterText`, `scrollUntilVisible` + `ensureVisible`), kiểm tra **Dark Mode + `320dp` + `textScale: 2.0`** không ném exception tràn khung (`tester.takeException() == null`), vùng chạm ≥ `48dp` và `Semantics`.
   - **Golden Test:** Chỉ cập nhật bằng `--update-goldens` khi chủ đích thay đổi UI; **bắt buộc mở và kiểm tra trực quan từng file PNG** đã tạo/cập nhật trước khi nghiệm thu.

2. **Tái hiện lỗi trước khi sửa (Bug Fix)**
   - Viết test mô phỏng chính xác bug → chạy `flutter test <file_test.dart>` → xác nhận test **FAIL đúng lý do** → sửa mã nguồn → chạy lại xác nhận **PASS**.

3. **Kiểm định tính có thể bác bỏ (Falsifiability Check)**
   - Rà soát từng test mới: nếu đảo điều kiện logic hoặc bỏ dòng xử lý chính trong mã sản xuất, test này có fail không?
   - Đảm bảo `setUpAll` đã `registerFallbackValue(...)` cho kiểu tùy chỉnh; `setUp`/`tearDown` đã gọi `await sl.reset()` khi dùng `get_it`.

4. **Chạy kiểm thử & Thu thập Coverage**
   ```bash
   # Chạy nhanh bộ test liên quan
   cd mobile && flutter test test/features/<feature>/ -r expanded

   # Chạy toàn bộ test suite kèm coverage (tạo coverage/lcov.info, không cần gói coverage rời)
   cd mobile && flutter test --coverage -r compact
   ```

## Tiêu chí hoàn thành

- 100% bài test đạt, 0 test bị skip, 0 cảnh báo `pumpAndSettle` timeout hay hit-test warning.
- Khi báo cáo, ghi rõ chính xác lệnh đã chạy, số test pass/fail và phần nào (ví dụ `integration_test` trên thiết bị thật) chưa chạy nếu thiếu thiết bị.
