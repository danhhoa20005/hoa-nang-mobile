---
name: flutter-safe-refactoring
description: >-
  Use when refactoring existing Flutter/Dart code in mobile/, reducing file size or
  complexity, shrinking quality_baseline.json debt, extracting widgets or decomposing
  large BLoCs/repositories without changing external behavior.
---

# Quy trình Tái cấu trúc An toàn (Fowler + Feathers + Ousterhout APoSD)

Quy trình tái cấu trúc không làm thay đổi hành vi, không tạo wrapper nông và luôn có lưới kiểm thử bảo vệ. Đọc thêm `docs/engineering/REFACTORING_GUIDELINES.md` (`mobile/docs/engineering/REFACTORING_GUIDELINES.md` ở monorepo).

## Quy tắc bất biến

- **Tách biệt cấu trúc và hành vi:** Không bao giờ trộn tái cấu trúc lớn vào cùng commit sửa tính năng hay sửa lỗi.
- **Mô-đun sâu (APoSD):** Chỉ tách hàm/lớp khi phần mới che giấu độ phức tạp thực sự hoặc tạo ranh giới ngữ nghĩa rõ. Cấm xé hàm một cách máy móc hay sinh hàm wrapper 1 dòng chỉ để qua giới hạn số dòng.
- **Quy tắc số 3 (Rule of Three):** Chỉ gom mã trùng lặp khi xuất hiện từ lần thứ 3 VÀ chia sẻ cùng lý do thay đổi (không gộp 2 luồng nghiệp vụ khác vai trò chỉ vì giống cú pháp).

## Các bước thực hiện

1. **Chốt hợp đồng hành vi cần bảo toàn**
   - Liệt kê ngắn gọn: hành vi **phải giữ nguyên** và điểm mùi mã (**smell**) thực sự cần gỡ (ví dụ: wrapper chồng chéo, trộn nhiều trách nhiệm, nesting > 4, God BLoC > 12 handler, coupling/cycle).
   - Đối chiếu 3 phương án (Pelloux Rule 3): (1) Gỡ trực tiếp tại điểm phức tạp, (2) Bao bọc cục bộ, (3) Đổi kiến trúc — chỉ chọn (3) khi (1) không giải quyết được.

2. **Dựng lưới kiểm thử đặc trưng (Characterization Tests — Feathers)**
   - Kiểm tra xem vùng sắp sửa đã có test khóa hành vi hiện tại chưa.
   - Nếu chưa có hoặc còn mỏng: viết test khóa hành vi hiện tại và chạy **PASS trước khi sửa 1 dòng mã sản xuất nào**.
   - Với khối phụ thuộc nặng I/O hoặc Flutter, tách phần tính toán thuần Dart ra trước để khóa test, chỉ tạo seam tối thiểu (constructor injection).

3. **Tái cấu trúc từng bước nhỏ có thể đảo ngược**
   - **Widget dài (`build()`):** Tách thành các `const StatelessWidget` theo vùng ngữ nghĩa (ví dụ `HeaderSection`, `SummaryStrip`, `ActionFooter`), không tách thành chuỗi `_buildPartA()`, `_buildPartB()` trong cùng `State`.
   - **Hàm logic sâu (nesting > 4):** Dùng guard clause (early return), `switch` expression trên `sealed class`, hoặc tách helper có tên nghiệp vụ rõ ràng (không đặt tên theo thứ tự máy móc `_step1`, `_process2`).
   - **File dài nhiều trách nhiệm (advisory > 250/350 dòng):** Chỉ tách khi thực sự chứa nhiều trách nhiệm/nhánh nghiệp vụ độc lập hoặc khó theo dõi — không tách máy móc vì số dòng; luôn kiểm tra không tạo chu trình import (`check_architecture.dart`).
   - **BLoC quá lớn (> 12 handler):** Tách thành 2 BLoC độc lập theo màn hình/tab hoặc rút pure helper/calculator không giữ state; tuyệt đối không chuyển sang Cubit hay cho BLoC gọi BLoC.
   - Chạy test mục tiêu sau mỗi bước nhỏ.

4. **Dừng đúng lúc & siết Baseline Ratchet**
   - Gỡ xong smell mục tiêu thì **dừng ngay** — không lan sang refactor code không liên quan.
   - Chạy cổng đầy đủ:
     ```bash
     cd mobile && bash tools/run_quality_gates.sh --full
     ```
   - Nếu `check_quality_metrics.dart` báo mục legacy trong `tools/quality_baseline.json` đã giảm xuống mức sạch hơn (`IMPROVED`), cập nhật baseline bằng `dart run tools/check_quality_metrics.dart --seed` trong một bước rõ ràng sau khi đã xác nhận không làm tăng bất kỳ chỉ số nào.

## Tiêu chí hoàn thành

- Test trước và sau refactor đều PASS 100% (không xóa hay làm yếu test nào).
- Không đổi API, phân quyền, hay hành vi người dùng ngoài phạm vi đã định.
- `run_quality_gates.sh --full` trả về exit `0`.
