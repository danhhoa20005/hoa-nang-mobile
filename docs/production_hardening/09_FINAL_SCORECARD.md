# 09 — Bảng chấm điểm nghiệm thu cuối cùng (Final Scorecard)

- **Ngày đánh giá:** 01/12/2026
- **Nhánh đánh giá:** `fix/production-hardening-v1` (commit mã nguồn `6e5f8cf`, gốc baseline `32b5a0a`, nhánh backend tham chiếu `Khoa` `74ca36e`)

## 1. Bảng điểm theo trọng số (100 điểm)

| Hạng mục | Trọng số | Điểm đạt | Tỷ lệ | Cơ sở bằng chứng & Điểm trừ trung thực |
|---|---:|---:|---:|---|
| 1. Architecture & Code Quality | 12 | **12.0** | 100% | `0` Cubit, `0` analyze issues, `0` arch/cycle violations (`446` files), `0` files > 350 dòng, `dart format` 0 diff, `0` TODO/print. |
| 2. Security & Privacy | 20 | **18.5** | 92.5% | `HN-R02/03/04/05/11`, `HN-A09` đạt chuẩn & test đầy đủ (`token_storage` 100%, `native_privacy_shield` 100%, `redacted_logger` 90.91%). Trừ `1.5` vì chưa có ảnh chụp Recents/App Switcher trên thiết bị vật lý và chưa nạp release keystore thật (`HN-KI03` — `BLOCKED_EXTERNAL`). |
| 3. API Contract & Data Integrity | 14 | **13.0** | 92.9% | Khớp 21 phân hệ nhánh `Khoa`, `HN-R06/07/08/09/10` + `HN-014` kiểm thử đầy đủ. Trừ `1.0` do phụ thuộc ngoài: xác nhận deploy `Khoa` trên production (`HN-KI01`) và backend chưa có `Idempotency-Key` (`HN-KI02`). |
| 4. UI/UX, Accessibility & Visual Polish | 12 | **11.5** | 95.8% | Sunny Garden + Nunito SIL OFL 1.1, `39/39` WCAG 2.2 AA, 4 golden screens, `HN-KI04` fix `320dp + 200% font` PASS, `T-R11-02` Semantics PASS. Trừ `0.5` do chưa kiểm tra TalkBack/VoiceOver thủ công trên máy thật (`BLOCKED_EXTERNAL`). |
| 5. Reliability, Concurrency & Offline Resilience | 12 | **12.0** | 100% | `AuthBloc._epoch`, `ApiClient._sessionGeneration` (gồm `skipAuth`), `SecureTokenStorage` tuần tự fail-closed, Chat `DeliveryState.unknown` + đối chiếu refresh + `markRead`/polling recovery, `RetryPolicyInterceptor` HTTP-date + deadline `25s` + hủy backoff tức thời. |
| 6. Performance & Resource Hygiene | 8 | **6.5** | 81.3% | Hủy sạch timer/stream/lifecycle, asset `244.5 KiB`, `BlocSelector`/`const` chuẩn. Trừ `1.5` do chưa có số đo Profile-mode p50/p95/p99 & cold-start trên thiết bị vật lý (`BLOCKED_EXTERNAL`). |
| 7. Asset Pipeline & Supply Chain | 8 | **8.0** | 100% | `HN-R01` fix & xác minh cài sạch `uv venv`, `28/28 pytest`, `24/24` validate + `.vec` compile + `--strict-unused`, `npm audit` `0` lỗ hổng. |
| 8. Testing & Coverage Evidence | 8 | **7.5** | 93.8% | `481/481` Flutter tests + `28/28` pytest (`509/509` PASS, `0` skip), coverage viết tay thực đo **`75.44%`** (`>= 75%`). Trừ `0.5` do `personal_profile` mới đạt `51.78%` (UI form) và chưa chạy `integration_test/` trên thiết bị thật. |
| 9. CI/CD & Release Readiness | 6 | **5.5** | 91.7% | Nâng cấp CI 5 job + tạo `mobile-release.yml` chuẩn production, `T-R12-02` Gradle fail-closed PASS, `:app:compileDebugKotlin` & `swiftc -parse` PASS. Trừ `0.5` do chưa chạy thực tế trên GitHub Actions remote (chờ người dùng duyệt push). |
| **TỔNG CỘNG (End-to-End có tính cổng ngoài)** | **100** | **94.5** | **94.5%** | **Phạm vi mã nguồn kiểm soát được tại local đạt `97.5 / 100`; 5.0/5.5 điểm trừ đến từ các cổng `BLOCKED_EXTERNAL` (máy thật, keystore, backend production, remote CI).** |

## 2. Đánh giá Cổng cứng (Hard Gates)

| Cổng cứng bắt buộc | Trạng thái | Ghi chú |
|---|---|---|
| `0` lỗi P0 mở trong mã nguồn mobile | **PASS** | `HN-R01` đã đóng & kiểm chứng trên venv sạch; `HN-001..007` đã khóa cứng. |
| `0` `Cubit`, `0` analyze issues, `0` arch/cycle violations, `0` files > 350 dòng | **PASS** | Xác minh trên commit `6e5f8cf`. |
| `100%` bài kiểm thử tự động PASS (`0` skip, `0` fail) | **PASS** | `481/481` Flutter + `28/28` Python Asset Pipeline. |
| Độ phủ mã nguồn viết tay `>= 75%` | **PASS** | **`75.44%`** (`13,718 / 18,184` dòng từ `coverage/lcov.info`). |
| Ký release Android fail-closed | **PASS** | `T-R12-02` xác minh Gradle từ chối ký debug. |
| E2E + Recents capture + Profile-mode benchmark trên thiết bị thật Android & iOS | **BLOCKED_EXTERNAL** | Không có thiết bị vật lý gắn trên máy build. |
| Android Release Keystore & Apple Distribution signing (`HN-KI03`) | **BLOCKED_EXTERNAL** | Chờ IT/Release Manager nạp secrets vào GitHub Environment. |
| Backend production xác nhận deploy nhánh `Khoa` (`HN-KI01`) | **BLOCKED_EXTERNAL** | Chờ Backend/DevOps xác nhận endpoint mới trên production. |
| Remote GitHub Actions CI run xanh | **BLOCKED_EXTERNAL** | Chờ người dùng duyệt push nhánh `fix/production-hardening-v1`. |

## 3. Kết luận phát hành (Release Decision)

- **`RELEASE_DECISION`: `STAGING_READY`**
- **Giải thích:** Toàn bộ rủi ro kỹ thuật có thể xử lý trong repository mobile (`HN-R01..R12`, `HN-A01..A09`, `HN-KI04`) đã được sửa gốc, kiểm thử hồi quy và đạt toàn bộ cổng chất lượng mã nguồn/coverage/build cục bộ. Tuy nhiên, theo nguyên tắc trung thực tuyệt đối, ứng dụng **chưa đủ điều kiện gắn nhãn `PRODUCTION_READY`** cho đến khi hoàn tất 4 cổng ngoài (`HN-KI03` keystore/chứng chỉ phát hành, `HN-KI01` xác nhận deploy backend `Khoa`, xác minh trên thiết bị thật Android/iOS, và xác nhận GitHub Actions remote run xanh sau khi được phép push).
