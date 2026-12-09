---
trigger: model_decision
description: "Quy chuẩn kiểm thử (Unit, BLoC, Widget, Golden), Code Review theo Google Engineering Practices và vận hành cổng chất lượng tự động. Nạp khi viết test, review PR hoặc chạy quality gates."
---

# Quy chuẩn Kiểm thử, Code Review & Cổng Chất lượng

> **Phạm vi:** Viết/sửa test trong `test/` (`mobile/test/` ở monorepo), review mã nguồn/PR và chạy kiểm định trước khi bàn giao. Chi tiết xem `docs/engineering/TESTING_GUIDELINES.md` và `docs/engineering/CODE_REVIEW_CHECKLIST.md` (hoặc dưới tiền tố `mobile/` trong monorepo).

## 1. Nguyên tắc Kiểm thử (Falsifiability & Không giả lập sai)

- **Kiểm tra tính có thể bác bỏ (Falsifiability):** Mỗi test phải trả lời được câu hỏi: *"Nếu mã sản xuất bị phá hỏng, test này có thực sự FAIL không?"* Cấm viết test tautology chỉ xác minh lại mock đã tự stub.
- **Không mock chính tính năng đang kiểm thử (Pelloux Rule 6):** Chỉ mock ranh giới ngoại vi (`ApiClient`, `TokenStorage`, đồng hồ, mạng) bằng `mocktail`. Không mock BLoC/UseCase khi đang viết unit test cho chính BLoC/UseCase đó.
- **Tái hiện trước khi sửa lỗi:** Với mọi bug logic, viết test tái hiện lỗi (chứng kiến FAIL) trước khi sửa mã để đảm bảo test thực sự khóa được nguyên nhân gốc.
- **Bao phủ bắt buộc cho mỗi BLoC (`bloc_test`):** Trạng thái ban đầu, `success`, `empty`, `failure`, refresh lỗi vẫn giữ dữ liệu cũ, chống double submit (`droppable()` gọi repo đúng 1 lần), hủy/bỏ response cũ khi đổi scope (`restartable()` + `Cancellation`), đóng BLoC giữa tác vụ bất đồng bộ không ném `StateError`.
- **Kỹ thuật `mocktail` chuẩn:** Dùng `thenAnswer((_) async => ...)` cho mọi hàm trả về `Future`/`Stream` (không dùng `thenReturn`). Đăng ký `registerFallbackValue` trong `setUpAll`, reset `sl.reset()` trong `setUp`/`tearDown`.
- **Widget & Trợ năng:** Kiểm thử giao diện Sáng đang phát hành; kiểm tra Dark ở cấp component khi phù hợp, màn hình nhỏ `320dp` kết hợp phóng chữ `200%` (`textScale: 2.0`) không overflow, kiểm tra nhãn `Semantics` và vùng chạm ≥ `48dp`. Không dùng dữ liệu thật của học sinh/nhân sự trong fixture test.
- **Cấm làm xanh giả:** Cấm `skip: true`, xóa test, nới lỏng assertion vô căn cứ hay thêm `// ignore:` để vượt qua CI.

## 2. Chuẩn Code Review (Chuyển thể từ Google Engineering Practices, CC-BY 3.0)

- **Tiêu chuẩn phê duyệt cốt lõi:** Phê duyệt thay đổi khi nó **cải thiện rõ rệt sức khỏe tổng thể của codebase**, ngay cả khi chưa hoàn hảo tuyệt đối — nhưng **không bao giờ** phê duyệt thay đổi làm suy giảm chất lượng tổng thể (trừ tình huống khẩn cấp có quy trình hậu kiểm bắt buộc).
- **Quy trình duyệt 3 bước:** (1) Đọc mô tả & mục tiêu thay đổi (phản biện sớm nếu sai hướng), (2) Đọc tệp lõi/hợp đồng chính trước, (3) Duyệt các tệp còn lại và bài test theo thứ tự logic.
- **Gắn nhãn mức độ góp ý tường minh:**
  - *(Không nhãn / `Blocking:`)* Bắt buộc sửa trước khi gộp (lỗi đúng đắn, bảo mật, vi phạm kiến trúc/Zero-Cubit, thiếu test cốt lõi, độ phức tạp mới).
  - **`Nit:`** Trau chuốt nhỏ, nên sửa nhưng không chặn merge.
  - **`Optional:` / `Consider:`** Gợi ý tốt, tác giả tự quyết.
  - **`FYI:`** Thông tin tham khảo cho lần sau, không yêu cầu sửa trong PR này.
- **Không "để sau dọn" cho độ phức tạp mới:** Nợ kỹ thuật sẵn có ngoài phạm vi ghi ticket theo dõi; độ phức tạp *mới phát sinh* trong PR phải giải quyết ngay trước khi merge. Nếu người review khó hiểu mã, ưu tiên đơn giản hóa mã rồi mới bổ sung comment giải thích — không chỉ giải thích trong bình luận PR.
- **Tách nhỏ PR:** Một PR giải quyết một mục tiêu độc lập (tách riêng refactor cấu trúc khỏi thay đổi hành vi/tính năng và tách riêng format hàng loạt).

## 3. Nghiệm thu Cổng Tự động & Hội tụ 9 Lệnh Spec Kit

Trước khi báo hoàn thành (`CONVERGED & VERIFIED`), mọi thay đổi trong `mobile/` phải đồng thời vượt qua:

### 3.1. Chuỗi 5 Cổng Kỹ thuật Tự động (`exit 0`)
1. `dart format -l 120 --output=none --set-exit-if-changed lib test integration_test test_driver tools`
2. `flutter analyze --fatal-infos --fatal-warnings`
3. `dart run tools/check_architecture.dart` (Clean Arch, `0` Cubit, `0` cycle, BLoC & Security rules)
4. `dart run tools/check_quality_metrics.dart` (Structural Metrics Ratchet)
5. `TZ=UTC flutter test -r compact` + `TZ=UTC flutter test --tags=golden test/app/ -r compact` (hoặc trọn gói `TZ=UTC bash tools/run_quality_gates.sh --full`)

### 3.2. Cổng Hội tụ Đặc tả 9 Lệnh (`GitHub Spec Kit v1.4.8`)
- Với mọi tính năng/lộ trình có đặc tả trong `mobile/specs/<feature>/`, kiểm tra khép kín đủ 9 lệnh:
  `1. constitution → 2. specify → 3. clarify → 4. plan → 5. checklist → 6. tasks → 7. analyze → 8. implement → 9. converge`.
- Không coi dấu `[X]` trong `tasks.md` là bằng chứng hoàn thành: lệnh 9 (`speckit-converge`) phải đối chiếu trực tiếp mã nguồn với `.specify/memory/constitution.md`, `spec.md`, `plan.md`, `tasks.md` và xác nhận **`Converged`** (`0` lỗ hổng `missing`, `partial`, `contradicts`, `unrequested`). Nếu phát hiện gap, bắt buộc nối `## Phase N: Convergence` vào cuối `tasks.md`, hoàn thiện bằng `speckit-implement` và chạy lại `speckit-converge` cho tới khi sạch 100%.
