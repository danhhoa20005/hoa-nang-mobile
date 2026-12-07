---
trigger: always_on
description: "Bộ quy tắc kỹ thuật cốt lõi luôn bật: thứ tự ưu tiên, chống overengineering, kỷ luật sửa tối giản, phân xử APoSD vs Clean Code, danh mục 14 mẫu cấm và chuẩn kiểm chứng trung thực."
---

# Quy tắc Kỹ thuật Cốt lõi (Always-On)

> **Phạm vi:** Mọi tác vụ lập trình, sửa lỗi, review và tái cấu trúc trong toàn bộ dự án. Giữ ngắn gọn để bảo vệ ngân sách ngữ cảnh; chỉ mở các rule/skill chuyên sâu khi tác vụ chạm tới phạm vi tương ứng. *(Lưu ý bố cục: các đường dẫn `mobile/...` trong monorepo ánh xạ tương đương 1:1 về thư mục gốc `./...` trong repo độc lập `hoa-nang-mobile`.)*

## 1. Thứ tự ưu tiên bất biến

1. Bảo mật, tính chính xác và nghiệp vụ hiện tại (không tự ý đổi hợp đồng API/RBAC).
2. Tiêu chuẩn chính thức Flutter `3.44.4` & Dart `3.12.2` (hoặc Node/React ở `backend/`/`frontend/`).
3. Kiến trúc hiện tại của dự án.
4. Clean Architecture & Full BLoC (tuyệt đối không dùng Cubit trong `mobile/`).
5. Clean Code, KISS, YAGNI và khả năng bảo trì.
6. Quy tắc cộng đồng đã thẩm định.

## 2. Bốn trụ cột thực thi (Tổng hợp Karpathy + Pelloux Rule 0/3)

1. **Hiểu bài toán & nêu giả định trước khi sửa**
   - *Mục đích:* Ngăn sửa sai hướng và đoán ngầm nghiệp vụ.
   - *Quy tắc:* Đọc định nghĩa thật (không tin mù quáng comment/README). Với lỗi hoặc thay đổi phi tầm thường, đối chiếu 3 phương án: **(1) Sửa tại gốc lỗi**, **(2) Workaround ở chỗ khác**, **(3) Tạo abstraction/pipeline mới** — **mặc định chọn (1)**; chỉ chọn (2)/(3) khi chứng minh được (1) bất khả thi. Tự quyết chi tiết đảo ngược được trong phạm vi; chỉ dừng hỏi khi gặp mơ hồ nghiệp vụ, thay đổi hợp đồng hoặc thao tác không thể đảo ngược.
   - *Kiểm chứng:* Kế hoạch bước thực hiện đi kèm tiêu chí xác minh rõ ràng.

2. **Đơn giản tối đa trong đúng kiến trúc (Simplicity First)**
   - *Mục đích:* Loại bỏ mã suy đoán và trừu tượng hóa sớm.
   - *Quy tắc:* Chỉ viết lượng mã tối thiểu giải quyết đúng yêu cầu hiện tại trong ranh giới kiến trúc dự án. Không thêm cờ cấu hình, điểm mở rộng hay lớp trừu tượng cho kịch bản giả định tương lai. Áp dụng **Quy tắc số 3 (Rule of Three)** trước khi gom mã trùng lặp thành hàm/lớp dùng chung.
   - *Kiểm chứng:* Tự rà soát diff: *"Một kỹ sư senior có gọi đoạn mã này là phức tạp quá mức không?"*

3. **Phân xử tách mô-đun (Ousterhout APoSD vs Clean Code)**
   - *Mục đích:* Giải quyết mâu thuẫn giữa "hàm thật ngắn" và "mô-đun sâu dễ đọc".
   - *Quy tắc:* **APoSD thắng ở ranh giới kiến trúc & tách hàm/lớp** — mỗi lớp/hàm mới phải che giấu nhiều độ phức tạp hơn chi phí nhảy đọc nó tạo ra; cấm tạo wrapper nông hay tách hàm máy móc chỉ để chiều số dòng. **Clean Code thắng ở chất lượng cục bộ** — đặt tên rõ nghĩa nghiệp vụ, tách truy vấn khỏi thay đổi trạng thái (CQS), không dùng cờ boolean đổi hành vi hàm, giữ luồng chính phẳng bằng guard clause (early return).
   - *Kiểm chứng:* `dart run tools/check_quality_metrics.dart` + mục Thiết kế trong `CODE_REVIEW_CHECKLIST.md`.

4. **Sửa phẫu thuật & Kiểm chứng bằng chứng thật (Surgical & Goal-Driven)**
   - *Mục đích:* Tránh diff phình to gây lỗi hồi quy và báo cáo hoàn thành ảo.
   - *Quy tắc:* Mọi dòng trong diff phải truy ngược về yêu cầu hiện tại. Không sửa/format code lân cận không liên quan; dọn sạch biến/import thừa do chính mình tạo ra; dead code có sẵn chỉ ghi chú, không tự ý xóa. Sửa lỗi bắt buộc tái hiện bằng test fail trước khi sửa (trừ thay đổi giao diện thuần). Chỉ kết luận đạt khi lệnh thực chạy trả về exit `0`; nêu trung thực phần chưa chạy.
   - *Kiểm chứng:* `git diff --stat` + kết quả chạy thực `bash mobile/tools/run_quality_gates.sh`.

## 3. Danh mục 14 hành vi NGHIÊM CẤM

| # | Mẫu cấm | Cách kiểm chứng tự động / Review |
|---|---|---|
| 1 | **Overengineering** (mô hình hóa quá mức cho bài toán đơn giản) | Review mục Độ phức tạp + câu hỏi "có đơn giản hơn không?" |
| 2 | **Hàm gọi chồng chéo không cần thiết** (chuỗi pass-through A→B→C) | Review call graph; mỗi tầng phải thêm giá trị biến đổi/chính sách thật |
| 3 | **Phụ thuộc vòng tròn** (file cycle & feature cycle) | `dart run tools/check_architecture.dart` (`FILE_CYCLE`, `FEAT_CYCLE`) |
| 4 | **Hàm wrapper vô nghĩa** (bọc 1 dòng không thêm invariant/logging/policy) | Review diff; từ chối `UseCase`/`Helper` chỉ forward tham số |
| 5 | **Callback Hell** (lồng callback/điều kiện sâu > 4 tầng) | `dart run tools/check_quality_metrics.dart` (`logic-nesting-depth`) + dùng `async`/`await` |
| 6 | **God Class** (class ôm nhiều trách nhiệm, > 18 method hoặc BLoC > 12 handler) | `dart run tools/check_quality_metrics.dart` (`god-class-methods`, `bloc-handler-count`) |
| 7 | **God Service** (service gom mọi nghiệp vụ thay vì chia theo feature) | Review kiến trúc feature-first & độ gắn kết trách nhiệm (không phán đoán chỉ từ số dòng file) |
| 8 | **Logic nghiệp vụ trong UI** (lọc/sắp xếp/tính toán/gọi API trong Widget) | `check_architecture.dart` (`UI_TO_DATA`) + review `build()` |
| 9 | **Abstract class & interface dư thừa** (chỉ 1 triển khai nội bộ không cần thay thế/mock biên) | Review kiến trúc; giữ interface ở ranh giới Repository/Gateway, không bọc mọi helper |
| 10 | **Chia nhỏ hàm máy móc** (xé hàm ngắn tự nhiên thành `_step1`/`_step2` hoặc `_buildTitle`) | Review APoSD; với Flutter UI tách thành `const StatelessWidget` thay vì `_buildX()` |
| 11 | **Design pattern không giải quyết vấn đề thực tế** (Strategy/Factory cho 1–2 nhánh cố định) | Review mục Thiết kế; ưu tiên `switch` tường minh trên `sealed class` |
| 12 | **Thêm dependency không cần thiết** | Review `pubspec.yaml`; ưu tiên SDK chuẩn + gói đã có, mọi gói mới phải có lý do viết rõ |
| 13 | **Tạo cấu hình / điểm mở rộng chưa được yêu cầu** | Review diff theo YAGNI; không thêm flag/config/hook dự phòng |
| 14 | **Che giấu lỗi bằng tắt lint hoặc skip/xóa test** | `check_architecture.dart` (`LINT_IGNORE`, `EMPTY_CATCH`, `SKIPPED_TEST`) + `flutter analyze --fatal-infos --fatal-warnings` |

## 4. Quy tắc Hoàn thành theo Chu trình 9 Lệnh Spec Kit (`v1.4.8`)

Mọi tính năng/lộ trình SDD phải đi qua và khóa nghiệm thu theo đúng **9 lệnh chính thức** của `github/spec-kit` (`--integration agy`, skill trong `.agents/skills/speckit-*`):

1. **`/speckit-constitution`** — Thiết lập/đồng bộ nguyên tắc bất biến trong `.specify/memory/constitution.md` (không sửa code ở bước này).
2. **`/speckit-specify`** — Đặc tả nghiệp vụ **What & Why** (`specs/<feature>/spec.md`: User Stories `P1..Pn`, `FR-###`, `SC-###`, Edge Cases) + `checklists/requirements.md`.
3. **`/speckit-clarify`** — Khử mơ hồ phân quyền/trạng thái biên (tối đa 5 câu trọng tâm khi không thể suy diễn an toàn), cập nhật thẳng vào `spec.md`.
4. **`/speckit-plan`** — Lập thiết kế kỹ thuật **How** (`plan.md`, `research.md`, `data-model.md`, `contracts/`, `quickstart.md`), vượt qua `Constitution Check`.
5. **`/speckit-checklist`** — Sinh checklist kiểm định chất lượng yêu cầu theo miền rủi ro (`checklists/*.md`); không tự tick `[x]` khống.
6. **`/speckit-tasks`** — Phân rã tác vụ khả thi theo pha (`Setup → Foundational → User Stories → Polish`), mã `T001...`, đường dẫn file rõ ràng và cờ `[P]` song song.
7. **`/speckit-analyze`** — Phân tích đối chiếu chéo **chỉ đọc** giữa `constitution.md`, `spec.md`, `plan.md`, `tasks.md` đạt `0` xung đột `CRITICAL`/`HIGH` trước khi code.
8. **`/speckit-implement`** — Kiểm tra cổng `checklists/` (chỉ đọc), thực thi theo pha & cờ `[P]`, chạy test thật đạt rồi mới đánh dấu `[X]` trong `tasks.md`.
9. **`/speckit-converge`** — Đối soát độc lập mã nguồn thực tế với `constitution.md`, `spec.md`, `plan.md`, `tasks.md` (**append-only**): nếu còn bất kỳ gap `missing`/`partial`/`contradicts`/`unrequested` nào phải nối `## Phase N: Convergence` vào `tasks.md` và lặp lại lệnh 8 → 9. **Chỉ báo HOÀN THÀNH (`CONVERGED & VERIFIED`) khi `converge` đạt `0` gap VÀ toàn bộ cổng chất lượng tự động trả `exit 0`.**
