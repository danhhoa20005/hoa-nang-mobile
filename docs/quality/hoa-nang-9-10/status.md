> Cập nhật phạm vi09/12/2026: đợt hiện tại chỉ hoàn thiện mobile theo API hiện có. Các kết quả/điểm và yêu cầu full-stack bên dưới thuộc hồ sơ lịch sử; xem [hồ sơ mobile hiện hành](../mobile-remediation-2026-12-09/README.md) để biết thay đổi và bằng chứng của nhánh remediation.

# Kindexa (Hoa Nắng Mobile) — Hồ sơ Trạng thái Chương trình Nâng cấp 9–10/10 (`status.md`)

- **Chương trình**: Kindexa (Hoa Nắng Mobile + Monorepo SaaS Multi-Tenant Backend) — Nâng cấp & Nghiệm thu Toàn diện `C01–C20` (`9–10/10`) theo GitHub Spec Kit `v1.4.8`
- **Repository**: `https://github.com/danhhoa20005/kindexa` (redirect từ `danhhoa20005/hoa-nang-mobile`)
- **Workspace**: `/Users/MAC/Developer/school-management-mobile` (`mobile/`, `backend/`, `.github/workflows/`)
- **Nhánh làm việc**: `developer` (khởi đầu từ commit `b94da6b079f0673501cc3c430c0b73aa878a3e49`; baseline báo cáo PDF gốc: `c5e61418373bc21a0381be811acab8d1be9cdd5c`; duy trì đúng 2 nhánh `main` & `developer`, bảo toàn toàn bộ thay đổi trên working tree và không tự ý commit/push khi chưa có lệnh)
- **Active Spec Kit Feature**: `specs/006-hoa-nang-9-10-upgrade` (`.specify/feature.json`)
- **Constitution Version**: `1.3.0` (`2026-12-09`, đã dọn sạch scratch comment)
- **Specify CLI / Integration**: `v1.4.8` / `agy` (`sh`)
- **Toolchain đã xác minh**:
  - Mobile: `Flutter 3.47.9` (stable, vá `GHSA-frr6-h895-5pxp`) / `Dart 3.13.7`, `Xcode 26.6` (`iOS SDK 26.5`, `IPHONEOS_DEPLOYMENT_TARGET=15.0`), `AGP 9.0.1 / Gradle 9.1.0` (`Android API 24–36`, NDK `28.2.13676358`, `16 KB` ELF & runtime `PAGE_SIZE=16384`)
  - Backend: `Node.js v22.16.0`, `Express 5.2.1`, `Mongoose 9.9.3`, `MongoDB Replica Set` (`MongoMemoryReplSet` wiredTiger cho kiểm thử ACID đa trường)
- **Trạng thái nghiệm thu tổng thể (theo Mục 8)**: **`PARTIALLY_VERIFIED`**
  - **Trong phạm vi kho mã & runtime giả lập/máy ảo (`Full-Stack Monorepo + Quality Gates + Live 2-Tenant iOS 26.5 Simulator & 16 KB Android ARM64`)**: **`CONVERGED & VERIFIED`**
    - **`63/63` Spec Kit tasks `[X]`** (`Phase 1` → `Phase 14`)
    - **`TZ=UTC bash tools/run_quality_gates.sh --full` `exit 0`**: `1,592` non-golden + `14` Golden (`0.00%` diff) + `10` Multi-Timezone lượt chạy `PASS` (`0` skip, `0` fail)
    - **Nợ cấu trúc (`tools/quality_baseline.json`)**: kéo giảm từ **`29 → 10 → 0` khoản nợ** (khóa trần `MAX_QUALITY_BASELINE_ENTRIES = 0`)
    - **Độ phủ dòng lệnh LCOV 4 tầng + 28 phân hệ**: `total = 80.12%`, `handwritten = 85.26%`, `domain_data_bloc = 87.34%`, `critical_paths = 90.21%`, **toàn bộ `28/28` phân hệ `>= 80.13%` (`80.13% – 92.06%`)**, khóa cứng sàn `>= 80.00%` trong `tools/coverage_baseline.json`
    - **Kiểm thử Fuzz & Đột biến Chốt chặn**: `600` mẫu seeded contract fuzz (`0` lọt trạng thái an toàn giả) + **`8/8` safety mutants bị tiêu diệt** qua `tools/verify_guard_mutations.py`
    - **Full-Stack Backend & Live 2-Tenant E2E**: Hoàn tất `Idempotency-Key` trên `POST /api/v1/students`, API `PUT/DELETE /api/v1/push/devices*` + `PushOutboxEvent` không PII (`11` mã sự kiện chuẩn `v="1"`), API `POST /api/v1/chat/reports` + `GET/POST/DELETE /api/v1/chat/blocks*` + `GET/PATCH /api/v1/principal/chat-reports*`, và chạy `integration_test/app_test.dart` trực tiếp với máy chủ Express + MongoDB Replica Set 2 trường (`KINDEXA-QA-A`, `KINDEXA-QA-B`) đạt `PASS` (`exit 0`) trên cả **`iPhone 17 Pro` (`iOS 26.5` Simulator)** và **`Pixel_9` (`PAGE_SIZE=16384` Android ARM64 Emulator)**
    - **Điểm số Rubric `C01–C20`**: Trung bình có trọng số tăng từ **`7.0 / 10.0` (`6.955`)** lên **`9.3 / 10.0` (`9.295`, tức `93.0 / 100`)**, với **toàn bộ `20/20` hạng mục đạt `>= 9.0/10`** (`2` hạng mục đạt `10.0/10`, `7` hạng mục đạt `9.5/10`, `11` hạng mục đạt `9.0/10`) và được kiểm toán đối kháng độc lập (`Reviewer Subagent 0bac2bd1`).
  - **Phụ thuộc đám mây/pháp lý/chứng chỉ tổ chức & điện thoại USB vật lý**: Còn **`4` nhóm phụ thuộc ngoài kho mã (`BLK-EXT-01`, `BLK-EXT-04`, `BLK-EXT-05`, `BLK-DEV-01`)** tại [blockers.md](blockers.md) được giữ trung thực ở trạng thái `BLOCKED_EXTERNAL` / `DEVICE_ONLY` (hai blocker mã nguồn backend cũ `BLK-EXT-02` và `BLK-EXT-03` đã được giải quyết dứt điểm trong monorepo).

---

## 1. Kiểm kê Tài liệu Đầu vào & Quy mô Mã nguồn Hiện tại (Trung thực theo Mục 1)

| Tài liệu / Chỉ số Kiểm kê | Trạng thái / Giá trị tại `HEAD` | Ghi chú đối chiếu |
|---|---|---|
| `Hoa_Nang_Danh_Gia_Va_Nang_Cap_9_10.pdf` (`43` trang) | **ĐÃ ĐỌC & ĐỐI CHIẾU 100%** | Đối chiếu đủ `C01–C20`, trọng số §3, điều kiện mức 9–10 §4, `HN9-001..HN9-020`, `28` phân hệ, `P01–P12`, `T01–T48` và bộ quy tắc chống gian lận §14. |
| `Hoa_Nang_Agent_Execution_9_10.md` | **KHÔNG CÓ TỆP RỜI TRÊN ĐĨA** | Đã quét toàn bộ workspace; toàn bộ quy trình thực thi lấy trực tiếp từ Mục 11–15 của PDF và yêu cầu Spec Kit 9 lệnh. |
| `Hoa_Nang_Backlog_48_Task.csv` | **KHÔNG CÓ TỆP RỜI TRÊN ĐĨA** | Toàn bộ 48 ID `T01–T48`, đợt `W1–W6`, ưu tiên và phụ thuộc được lấy nguyên văn từ Mục 12 (trang 36–39) của PDF. |
| `Hoa_Nang_Test_Matrix_65_Case.csv` | **KHÔNG CÓ TỆP RỜI TRÊN ĐĨA** | Ma trận kiểm thử theo tầng và ca nghiệm thu lấy trực tiếp từ Mục 5, 7, 8 và 10.2 của PDF; ghi rõ không tự bịa tệp CSV rời. |
| `Hoa_Nang_Coverage_28_Feature.csv` | **KHÔNG CÓ TỆP RỜI TRÊN ĐĨA** | Số liệu baseline `hit/found` và `%` của đủ 28 phân hệ lấy nguyên văn từ Bảng 10.1 (trang 27–28) của PDF. |
| `Hoa_Nang_Evidence_Baseline.json` | **KHÔNG CÓ TỆP RỜI TRÊN ĐĨA** | Các mốc SHA, CI run ID (`16145648315`) và SHA-256 artifact baseline lấy nguyên văn từ Mục 2 và Mục 15.1 của PDF. |
| Quy mô `mobile/` được `verify_doc_inventory.py` khóa tự động | **`28` features · `83` BLoCs / `0` Cubits · `68` pages · `978` tệp `lib/` · `264 + 2` tệp test · `4,670` khóa `vi`/`en` · `230` tệp `assets/` (`6,187,232 B`) · `0` nợ `quality_baseline.json`** | Mọi sai lệch giữa tài liệu và mã nguồn đều làm đỏ cổng `--full`. |

---

## 2. Tiến độ Chu trình 9 Lệnh GitHub Spec Kit (`v1.4.8`)

| Bước | Lệnh Spec Kit | Trạng thái | Kết quả / Tệp đầu ra |
|---:|---|---|---|
| 1 | `/speckit-constitution` | **DONE** | `.specify/memory/constitution.md` (`v1.3.0`, 6 nguyên tắc cốt lõi, 0 vi phạm) |
| 2 | `/speckit-specify` | **DONE** | `specs/006-hoa-nang-9-10-upgrade/spec.md` (`FR-001..FR-025`, `SC-001..SC-008`) + `checklists/requirements.md` (`16/16`) |
| 3 | `/speckit-clarify` | **DONE** | Các quyết định làm rõ tích hợp trực tiếp vào `spec.md` (`Session 2026-12-09`, `0` `[NEEDS CLARIFICATION]`) |
| 4 | `/speckit-plan` | **DONE** | `plan.md`, `research.md`, `data-model.md`, `contracts/mobile_safety_and_platform_contracts.md`, `quickstart.md` |
| 5 | `/speckit-checklist` | **DONE** | 4 checklist miền (`CHK001..CHK033` trong `security-rbac.md`, `mutation-data-safety.md`, `ux-accessibility.md`, `integration-ops.md`) được Reviewer độc lập xác nhận `33/33` (`49/49` tổng cộng kèm `requirements.md`) |
| 6 | `/speckit-tasks` | **DONE** | `specs/006-hoa-nang-9-10-upgrade/tasks.md` (`T001..T063` qua `14` phase, phủ `48/48` `T01–T48`, `20/20` `HN9-001..020` và mở rộng full-stack/zero-debt/80%-coverage/live-runtime) |
| 7 | `/speckit-analyze` | **DONE** | `0 CRITICAL / 0 HIGH / 0 MEDIUM` giữa `constitution.md`, `spec.md`, `plan.md`, `checklists/` và `tasks.md` |
| 8 | `/speckit-implement` | **DONE** | `63/63` tasks (`T001..T063`) hoàn tất `[X]`; đóng luôn 3 phát hiện hậu kiểm của Reviewer đối kháng (`DEFECT-01..03`) bằng TDD đỏ → xanh |
| 9 | `/speckit-converge` | **DONE (`✅ Converged`)** | `0` lỗ hổng `missing` / `partial` / `contradicts` / `unrequested` trên toàn bộ `FR-001..FR-025`, `SC-001..SC-008`, `plan.md` và `T001..T063` |
