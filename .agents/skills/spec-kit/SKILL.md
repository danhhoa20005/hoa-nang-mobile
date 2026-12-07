---
name: spec-kit
description: >-
  Điều phối quy trình Phát triển Hướng Đặc tả (Spec-Driven Development — GitHub Spec Kit v1.4.8)
  khép kín theo đúng 9 lệnh chuẩn trên Antigravity: constitution -> specify -> clarify -> plan ->
  checklist -> tasks -> analyze -> implement -> converge. Kích hoạt khi người dùng nhắc tới
  spec-kit, SDD, quy trình 9 lệnh, khởi tạo .specify/, hoặc yêu cầu hoàn thiện tính năng/dự án
  theo chuẩn đặc tả - kế hoạch - hội tụ mã nguồn.
---

# GitHub Spec Kit (`v1.4.8`) — Điều phối Chu trình 9 Lệnh trên Antigravity

Skill tổng này điều phối bộ **9 skill chính thức** của `github/spec-kit` (`--integration agy`) và CLI `specify` (`~/.local/bin/specify`). Khi thực thi từng bước cụ thể, luôn đọc `SKILL.md` tương ứng của lệnh đó (`speckit-<lệnh>`) để tuân thủ tuyệt đối hợp đồng script và ràng buộc đầu vào/đầu ra.

## 1. Khởi tạo hạ tầng `.specify/` cho dự án (nếu chưa có)

```bash
~/.local/bin/specify init --here --force --non-interactive --integration agy --script sh --ignore-agent-tools
```
- Lưu ý: các script trong `.specify/scripts/bash/` tự động dò ngược thư mục cha gần nhất có `.specify/` (hoặc nhận biến `SPECIFY_INIT_DIR=<path>` trong monorepo).

## 2. Thứ tự & Hợp đồng 9 Lệnh Hoàn thành (SDD Pipeline)

```text
1. /speckit-constitution -> 2. /speckit-specify -> 3. /speckit-clarify -> 4. /speckit-plan
   -> 5. /speckit-checklist -> 6. /speckit-tasks -> 7. /speckit-analyze
   -> 8. /speckit-implement <-> 9. /speckit-converge (lặp tới khi Converged)
```

| # | Lệnh / Skill | Trách nhiệm cốt lõi | Đầu ra & Ràng buộc bất biến |
|---:|---|---|---|
| 1 | `speckit-constitution` | Thiết lập/cập nhật nguyên tắc bất biến của dự án (kiến trúc, bảo mật, test, UI/UX) | `.specify/memory/constitution.md` — **không sửa code ứng dụng** |
| 2 | `speckit-specify` | Chuyển yêu cầu thành đặc tả nghiệp vụ (**What & Why**: User Stories `P1..Pn`, `FR-###`, `SC-###`, Edge Cases) | `specs/<feature>/spec.md` + `checklists/requirements.md` |
| 3 | `speckit-clarify` | Phát hiện điểm mơ hồ trong `spec.md`, hỏi tối đa 5 câu trọng tâm và ghi câu trả lời ngược vào đặc tả | Cập nhật `spec.md` & trạng thái `checklists/requirements.md` |
| 4 | `speckit-plan` | Thiết kế kỹ thuật (**How**), kiểm tra tuân thủ Constitution, nghiên cứu upstream, mô hình dữ liệu & hợp đồng | `plan.md`, `research.md`, `data-model.md`, `contracts/`, `quickstart.md` |
| 5 | `speckit-checklist` | Sinh danh mục kiểm định chất lượng yêu cầu theo miền rủi ro ("unit tests cho đặc tả") | `specs/<feature>/checklists/<domain>.md` (thuộc quyền người duyệt) |
| 6 | `speckit-tasks` | Phân rã thành tác vụ khả thi theo pha (`Setup → Foundational → User Stories → Polish`), gắn `[P]` song song | `specs/<feature>/tasks.md` với mã `T001...` và đường dẫn file rõ ràng |
| 7 | `speckit-analyze` | Phân tích đối chiếu chéo **chỉ đọc** giữa `constitution.md`, `spec.md`, `plan.md`, `tasks.md` | Báo cáo nhất quán (`0` ghi file; nếu có lỗi `CRITICAL`/`HIGH` phải sửa ở bước gốc) |
| 8 | `speckit-implement` | Kiểm tra cổng `checklists/`, thực thi `tasks.md` theo thứ tự pha & cờ `[P]`, chạy test, đánh dấu `[X]` | Mã nguồn + bài kiểm thử + cập nhật `[X]` trong `tasks.md` (không sửa checklist) |
| 9 | `speckit-converge` | Đối soát thực trạng mã nguồn với `spec.md`, `plan.md`, `tasks.md` và `constitution.md` (**append-only**) | Nếu còn thiếu/lệch (`missing`/`partial`/`contradicts`/`unrequested`): nối `## Phase N: Convergence` vào `tasks.md` để chạy lại bước 8; nếu đủ 100%: giữ nguyên `tasks.md` từng byte và báo **`Converged`** |

## 3. Quy tắc nghiệm thu hoàn thành bắt buộc

Không bao giờ báo hoàn thành chỉ dựa trên dấu `[X]` trong `tasks.md`. Một tính năng/yêu cầu chỉ đạt trạng thái **HOÀN THÀNH (`CONVERGED & VERIFIED`)** khi đồng thời thỏa mãn:
1. Lệnh 9 (`speckit-converge`) xác nhận **`Converged`** (`0` phát hiện `missing`, `partial`, `contradicts`, `unrequested`; `0` vi phạm nguyên tắc `MUST` trong `constitution.md`).
2. Toàn bộ cổng kiểm định tự động của dự án (format, static analysis, architecture, quality metrics, unit/widget/integration/golden tests, build) chạy thực tế trả `exit 0` (mọi mục phụ thuộc thiết bị vật lý/hạ tầng ngoài phải ghi rõ `BLOCKED` hoặc `DEVICE_ONLY`).
