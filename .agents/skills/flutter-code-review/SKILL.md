---
name: flutter-code-review
description: >-
  Use when reviewing a pull request, auditing uncommitted diffs, or self-reviewing changes
  in mobile/ against Google Engineering Practices, Clean Architecture, Full BLoC (zero Cubit),
  security, accessibility, and anti-overengineering criteria.
---

# Quy trình Code Review Chuẩn Kỹ thuật (Google Eng Practices + Flutter/BLoC)

Quy trình review nghiêm túc, phản biện thẳng thắn (không khen xã giao), ưu tiên thiết kế, tính đúng đắn, bảo mật và chống overengineering. Đọc thêm `docs/engineering/CODE_REVIEW_CHECKLIST.md` (`mobile/docs/engineering/CODE_REVIEW_CHECKLIST.md` ở monorepo) khi cần chi tiết từng hạng mục.

## Nguyên tắc quyết định

- **Phê duyệt (Approve)** khi thay đổi **cải thiện rõ rệt sức khỏe tổng thể của codebase**, ngay cả khi chưa hoàn hảo tuyệt đối.
- **Từ chối (Request Changes)** nếu có lỗi đúng đắn, lỗ hổng bảo mật, vi phạm ranh giới Clean Architecture / Zero-Cubit, thiếu test cốt lõi hoặc đưa độ phức tạp/overengineering mới vào hệ thống.
- **Không chấp nhận "để PR sau dọn"** cho độ phức tạp mới phát sinh trong PR hiện tại.

## Các bước thực hiện

1. **Chạy cổng tự động trước (Đừng lãng phí thời gian người duyệt vào việc máy kiểm được)**
   ```bash
   cd mobile && bash tools/run_quality_gates.sh --fast
   ```
   Nếu cổng tĩnh chưa xanh, dừng ngay và yêu cầu sửa trước khi review sâu.

2. **Duyệt theo lộ trình 3 bước (`google/eng-practices`)**
   - **Bước 1 — Mục tiêu & Phạm vi:** Kiểm tra mô tả PR và `git diff --stat`. PR có giải quyết 1 mục tiêu mạch lạc không? Refactor cấu trúc có bị trộn lẫn với tính năng/format hàng loạt không?
   - **Bước 2 — Tệp lõi & Hợp đồng trước:** Mở các file `domain/`, `*_bloc.dart`, `api_endpoints.dart`, `app_paths.dart` trước. Nếu hướng thiết kế sai hoặc overengineered, phản hồi ngay trước khi đọc chi tiết UI.
   - **Bước 3 — Tệp còn lại & Test:** Đọc mọi dòng mã người viết (bỏ qua file sinh `lib/l10n/gen/**`), đối chiếu ngữ cảnh cả file xung quanh thay vì chỉ nhìn diff hẹp. Nêu rõ các file/luồng liên quan đã truy vết.

3. **Rà soát theo 8 nhóm trọng tâm**
   - **Thiết kế & Chống Overengineering:** Có wrapper nông, UseCase 1-1 rỗng, interface dư thừa, pattern không cần thiết hay config suy đoán không? Có tách hàm máy móc hay tạo God Class không?
   - **Kiến trúc & Full BLoC:** 0 Cubit; `domain/` thuần Dart; `presentation/` không import `data/`; không có `TextEditingController`/`BuildContext` trong BLoC; `copyWith` xóa được `null`; `restartable()` không bị nhầm là debounce; `droppable()` cho mutation.
   - **Bảo mật & Nghiệp vụ:** Không rò PII/token/log; giữ nguyên RBAC & multi-tenant; không optimistic update cho đón trả/điểm danh/tài chính; không retry mutation; che trường nhạy cảm bằng `PrivacyMask`.
   - **Hiệu năng & Vòng đời:** Có `dispose()` controller/subscription/cancellation; dùng `BlocSelector`/`buildWhen`; tách `const StatelessWidget` thay `_buildX()`; không tạo object/allocation nặng trong `build()`.
   - **Trợ năng & Đáp ứng:** Vùng chạm ≥ `48dp`, `Semantics`, không chỉ dựa vào màu, sạch lỗi ở `320dp + 200%` và Light/Dark Mode.
   - **Kiểm thử (Falsifiability):** Test có thực sự FAIL khi phá mã sản xuất không? Có mock nhầm chính SUT không? Có đủ nhánh lỗi, refresh failure, double submit, stale scope không?
   - **Ghi chú & Khả năng đọc:** Nếu người review phải hỏi "đoạn này làm gì?", yêu cầu đơn giản hóa mã trước rồi mới bổ sung comment *WHY* trong mã (không chỉ giải thích trong comment PR).

4. **Phân loại phát hiện tường minh**
   - **`[Blocking]`**: Phải sửa trước khi merge (nêu file, dòng, nguyên nhân, cách sửa đề xuất).
   - **`[Nit]`**: Trau chuốt nhỏ, nên sửa nhưng không chặn merge.
   - **`[Optional]`**: Gợi ý cải tiến, tác giả tự quyết.
   - **`[FYI]`**: Ghi chú tham khảo cho tương lai.
   - Kết luận rõ ràng: `APPROVE` / `APPROVE WITH NITS` / `REQUEST CHANGES`, kèm danh sách những gì **đã** kiểm chứng và những gì **chưa** kiểm chứng.
