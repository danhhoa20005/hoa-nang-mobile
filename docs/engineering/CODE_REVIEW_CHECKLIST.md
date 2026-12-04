# Code Review Checklist — School Mobile (Flutter & Full BLoC)

> **Ghi chú nguồn gốc & giấy phép:** Phần chuẩn phê duyệt, quy trình duyệt 3 bước, quy chuẩn nhãn mức độ, tách nhỏ PR và quy trình khẩn cấp được chuyển thể và điều chỉnh cho Flutter/Full BLoC tiếng Việt từ *Google Engineering Practices* (`google/eng-practices`, giấy phép **CC-BY 3.0 Unported** — đã biên tập lại ngôn ngữ, bối cảnh và bổ sung hạng mục bảo mật/BLoC/trợ năng của dự án).

## 1. Tiêu chuẩn quyết định cốt lõi

- **Phê duyệt (Approve):** Khi thay đổi **cải thiện rõ rệt sức khỏe tổng thể của mã nguồn**, kể cả khi chưa hoàn hảo tuyệt đối.
- **Từ chối (Request Changes):** Khi thay đổi làm suy giảm chất lượng mã nguồn (lỗi logic, lỗ hổng bảo mật, vi phạm Clean Architecture / Zero-Cubit, thiếu test cốt lõi, đưa thêm overengineering hoặc độ phức tạp không cần thiết).
- **Hệ phân cấp tranh luận kỹ thuật:** Sự thật & dữ liệu thực đo > Nguyên tắc kỹ thuật > Thống nhất phong cách dự án > Sở thích cá nhân. **Thiết kế phần mềm không bao giờ là sở thích cá nhân.**
- **Không chấp nhận "để PR sau dọn" cho độ phức tạp mới:** Nợ kỹ thuật có sẵn ngoài phạm vi ghi ticket `TODO(<ticket>):`; độ phức tạp *mới thêm* phải xử lý xong trước khi merge.

## 2. Lộ trình duyệt 3 bước

1. **Bước 1 — Đọc mô tả & phạm vi PR:** Mô tả có nêu rõ *What* (làm gì) và *Why* (tại sao) không? Nếu hướng đi sai, phản hồi sớm kèm phương án thay thế trước khi đọc chi tiết.
2. **Bước 2 — Đọc tệp lõi & hợp đồng trước:** Kiểm tra `domain/`, `*_bloc.dart`, `api_endpoints.dart`, `app_paths.dart`, `*_module.dart`. Góp ý thiết kế lớn ngay lập tức.
3. **Bước 3 — Đọc từng dòng mã người viết & bài test:** Mở rộng ngữ cảnh toàn tệp xung quanh (ví dụ 4 dòng thêm vào một hàm đã 45 dòng). Bỏ qua tệp sinh tự động (`lib/l10n/gen/**`, `*.g.dart`). Nêu rõ các file liên quan đã truy vết khi review.

## 3. Thang phân loại góp ý (Severity Labels)

| Nhãn | Ý nghĩa | Chặn merge? |
|---|---|---|
| **`[Blocking]`** (hoặc không nhãn) | Lỗi đúng đắn, bảo mật, vi phạm kiến trúc/Zero-Cubit, thiếu test cốt lõi, độ phức tạp mới | **Có** |
| **`[Nit]`** | Trau chuốt nhỏ (tên biến, độ rõ câu chữ, sắp xếp phụ) — đáng sửa nhưng nhỏ | Không |
| **`[Optional]` / `[Consider]`** | Ý tưởng cải thiện tốt, tác giả tự cân nhắc | Không |
| **`[FYI]`** | Thông tin tham khảo cho các thay đổi về sau | Không |

- Nhận xét **mã nguồn**, không nhận xét **con người**; luôn giải thích *tại sao*.
- Nếu người duyệt khó hiểu đoạn mã, ưu tiên **đơn giản hóa mã** rồi mới thêm comment *WHY* trong mã — không chỉ giải thích ở bình luận PR.
- Ghi nhận rõ những điểm làm tốt để củng cố thói quen kỹ thuật đúng.

## 4. Danh mục kiểm tra 10 hạng mục

### A. Cổng tự động (Chạy trước khi review tay)
- [ ] `bash tools/run_quality_gates.sh --full` trả về exit `0`.
- [ ] Không có `// ignore:`, `// ignore_for_file:`, `skip: true`, `print(`, `debugPrint(`, hay nới trần `quality_baseline.json` để làm xanh code mới.

### B. Thiết kế & Chống Overengineering
- [ ] Có giải pháp đơn giản hơn ở đúng điểm gốc thay vì thêm lớp/abstraction mới không? (Pelloux Rule 3)
- [ ] Không có 14 mẫu cấm: wrapper vô nghĩa, UseCase 1-1 pass-through rỗng, interface dư thừa cho 1 triển khai nội bộ, pattern không giải quyết bài toán thật, cấu hình/flag suy đoán, tách file/hàm máy móc theo số dòng, God Class / God Service. Luồng xử lý đọc được tuyến tính từ trên xuống dưới theo trách nhiệm gắn kết (CODE-01).
- [ ] Không thêm dependency mới trong `pubspec.yaml` khi SDK chuẩn hoặc gói hiện có đã đủ.

### C. Kiến trúc Clean Architecture & Full BLoC
- [ ] `domain/` thuần Dart (0 Flutter, 0 Dio, 0 `flutter_bloc`). `presentation/` không import `data/` hay `ApiClient`. 0 phụ thuộc vòng tròn.
- [ ] **0 Cubit**. BLoC tuân thủ `x_bloc.dart` + `x_event.dart` (`sealed`) + `x_state.dart` (`Equatable`, bất biến).
- [ ] Không có `BuildContext`, `TextEditingController`, `FocusNode`, `ScrollController`, `AnimationController`, navigation hay SnackBar trong BLoC.
- [ ] Không có public field hay public method ngoài API `Bloc`; không import BLoC của feature khác vào BLoC.
- [ ] `copyWith` xóa được trường nullable (ví dụ `Failure?` về `null`); tập hợp trong State là bản sao mới/bất biến.
- [ ] Concurrency đúng bản chất: `restartable()` cho tải/đổi scope (không nhầm là debounce), `droppable()` cho submit/mutation, `sequential()` cho ghi tuần tự; luôn hủy `Cancellation` khi đổi scope và trong `close()`.
- [ ] `get_it`: `registerFactory` cho BLoC màn hình, `registerLazySingleton` cho repository/dịch vụ stateless; constructor injection tường minh (không `late final` inject).

### D. Tính đúng đắn & Trường hợp biên
- [ ] Xử lý đủ 4 trạng thái UI (`loading`, `empty`, `error`, `success`); không quy lỗi API thành `empty`.
- [ ] Refresh lỗi khi đã có dữ liệu giữ nguyên dữ liệu đang hiển thị và phát thông báo lỗi qua `BlocListener`.
- [ ] Không dùng Dart map pattern `{'key': String? v}` cho key JSON có thể vắng mặt; phòng thủ `null`, sai kiểu và enum lạ từ backend.
- [ ] Không sửa trái hợp đồng API, phân quyền 7 vai trò hoặc mở đường vào cho `admin`/`superadmin`.

### E. Bảo mật & An toàn trẻ em
- [ ] Không lưu dữ liệu trẻ/sức khỏe/tài chính/lương/PII xuống đĩa; token chỉ trong `TokenStorage`.
- [ ] Dữ liệu nhạy cảm che mặc định bằng `PrivacyMask` (`***`).
- [ ] Không retry `POST`/`PUT`/`PATCH`/`DELETE`; timeout mutation hiển thị trạng thái chưa rõ và cho tải lại xác minh.
- [ ] Không optimistic update cho đón trả trẻ, điểm danh, xác nhận suất ăn, tài chính; bàn giao trẻ bắt buộc đối chiếu danh tính.
- [ ] Không log token/mật khẩu/PII; không bypass TLS (`badCertificateCallback`) hay hardcode IP LAN/secret.

### F. Hiệu năng & Vòng đời UI
- [ ] Mọi `Controller`, `FocusNode`, `ScrollController`, `StreamSubscription`, `Timer`, `Cancellation` đều được giải phóng ở `dispose()`/`close()`.
- [ ] Dùng `BlocSelector`/`buildWhen` và `listenWhen` để tránh rebuild hoặc bắn hiệu ứng lặp.
- [ ] Khối UI con tách thành `const StatelessWidget` thay vì hàm `_buildX()`; danh sách dài dùng builder lười và `ValueKey` ổn định.

### G. Trợ năng & Giao diện đáp ứng
- [ ] Đo không gian bằng `MediaQuery.sizeOf` / `LayoutBuilder` (không đoán thiết bị bằng `OrientationBuilder`).
- [ ] Vùng chạm ≥ `48dp`; đủ `Semantics`; trạng thái không chỉ phân biệt bằng màu.
- [ ] Sạch lỗi tràn khung ở `320dp + 200%` phóng chữ và đảm bảo tương phản Light/Dark Mode.
- [ ] Dùng token `lib/core/theme/` và chuỗi `context.l10n` (không hardcode màu/chuỗi).

### H. Kiểm thử (Falsifiability)
- [ ] Bài test nằm cùng PR với mã sản xuất.
- [ ] Mỗi test thực sự **FAIL** được nếu phá hỏng logic sản xuất (không phải tautology mock).
- [ ] Không mock chính đối tượng đang kiểm thử; `mocktail` dùng `thenAnswer` cho `Future`/`Stream`.
- [ ] Phủ nhánh lỗi, empty, refresh failure, double submit, stale scope và `320dp + 200%` cho màn hình mới.

### I. Kích thước PR & Tách nhỏ
- [ ] 1 PR = 1 mục tiêu độc lập (mục tiêu ≤ 400–600 dòng mã viết tay; nếu lớn hơn phải tách theo 1 trong 5 chiến lược: xếp chồng PR, theo sở hữu tệp, lát ngang theo hợp đồng, lát dọc theo feature nhỏ, hoặc lưới ngang×dọc).
- [ ] Tách riêng PR tái cấu trúc cấu trúc khỏi PR thêm tính năng/sửa lỗi và khỏi PR format hàng loạt.

### J. Tài liệu & Ghi chú
- [ ] Định danh tiếng Anh; DartDoc `///` tiếng Việt giải thích *WHY*/invariant cho public API và nghiệp vụ quan trọng (không dùng `@param`/`@return`, không comment lặp code).
- [ ] Cập nhật tài liệu liên quan (`AGENTS.md`, hợp đồng, hướng dẫn) nếu thay đổi lệnh build/test/hành vi.

## 5. Quy trình Khẩn cấp (Emergency Protocol)

- **Chỉ áp dụng khẩn cấp khi:** Sửa sự cố production ảnh hưởng nghiêm trọng đến người dùng, vá lỗ hổng bảo mật khẩn hoặc yêu cầu pháp lý cấp bách. **Không áp dụng** cho deadline mềm, cuối ngày thứ Sáu hay vỡ build có thể `git revert`.
- **Thực thi:** Ưu tiên tốc độ và tính đúng đắn tối thiểu để khôi phục dịch vụ, sau đó **bắt buộc** thực hiện một vòng review kỹ lưỡng hậu khẩn cấp và hoàn thiện test/dọn dẹp ngay trong đợt kế tiếp.
