# 10. BẢNG CHẤM ĐIỂM & QUYẾT ĐỊNH PHÁT HÀNH CUỐI CÙNG (FINAL SCORECARD)

**Dự án:** Hoa Nắng School — Mobile App (`school_mobile` `0.2.0+2`)  
**Ngày kiểm định:** `2026-12-07`  
**Quyết định chính thức:** **`NO_GO`** *(cho nộp App Store / Google Play Production)* · **`MOBILE_VERIFIED / STAGING_READY`** *(mã nguồn Mobile `v0.2.0+2` kèm tích hợp FCM `M1` + `M2-Readiness` đạt `1,264/1,264` PASS cục bộ; chờ push xác nhận lại CI trên commit cuối và gỡ `13` cổng P0 `BLOCKED_EXTERNAL`)*

> [!CAUTION]
> **KHÔNG CHẤM ĐIỂM 100/100 GIẢ TẠO VÀ KHÔNG DÙNG ĐIỂM TRUNG BÌNH ĐỂ BỎ QUA HARD GATE.**  
> Theo Master Plan §8 & §10 cùng `HOA_NANG_MOBILE_AGENT_UI_UX_RELEASE_IMPLEMENTATION.md` §13 (`RG-01..RG-08`), quyết định phát hành được xác định nghiêm ngặt bằng **Hard Gates** và trạng thái **18 issue P0**. Toàn bộ **`5` P0 phía Mobile/CI (`HN-001`, `HN-002`, `HN-003`, `HN-011`, `HN-012`)** cùng **`8/10` P1** (gồm `HN-020` song ngữ `4,583` khóa) và **`6/7` P2** (gồm `HN-031` chuẩn hóa `AppDurations`) đã đạt **`VERIFIED`**, nhưng hiện vẫn còn **`13` P0 `BLOCKED_EXTERNAL`** (`HN-004`–`HN-010`, `HN-013`–`HN-018`). Do đó quyết định phát hành Production bắt buộc là **`NO_GO`**.

---

## 1. Khối Tóm tắt Chuẩn Master Plan §10

```yaml
BASELINE_COMMIT:
  monorepo: "4a8d02d8361b67f6c7fee3ed2cc6facfdc4f1329"
  standalone_hoa_nang_mobile_main: "e704df6b408260b2c7fafae631e9fb57a31e50ad"
LATEST_PUSHED_COMMIT_CI_VERIFIED:
  monorepo: "492a50a6e8fee6a44d15f98351cc552d69f4609b (+ working tree v0.2.0+2)"
  standalone_hoa_nang_mobile_main: "12c098c26b1bc560fdc0296401283c5d9eda237e"
BRANCH: "feat/green-sunshine-rebuild-v3 (monorepo) / main (hoa-nang-mobile)"

ISSUES_TOTAL: 35
ISSUES_VERIFIED: 19          # P0: 5 (HN-001,002,003,011,012) | P1: 8 (+HN-020) | P2: 6 (+HN-031)
ISSUES_IN_PROGRESS: 0
ISSUES_OPEN: 2               # P1: 1 (HN-025 live staff usability) | P2: 1 (HN-033 real-device profile benchmark)
ISSUES_BLOCKED_EXTERNAL: 14  # P0: 13 (HN-004..010, HN-013..018) | P1: 1 (HN-028)
ISSUES_FAILED: 0
ISSUES_NOT_APPLICABLE: 0

TESTS_PASS: 1264             # 1,250 non-golden (incl. MTEST-01..27 + M2-READY, UTC/ICT/PST) + 14 golden (0.00% pixel diff)
TESTS_FAIL: 0
TESTS_SKIP: 0

COVERAGE:
  total_lcov: "52,838 / 81,850 (64.55%, includes 11,949 lines of dual VI/EN generated L10n)"
  handwritten_excl_l10n_gen: "48,872 / 69,901 (69.92% vs internal target >=80%, gap -10.08%, +4.17% vs Wave 1)"
  business_logic_domain_data_bloc: "15,847 / 22,988 (68.94% vs internal target >=85%, gap -16.06%, +3.17% vs Wave 1)"
  critical_auth_network_storage_pickup: "1,674 / 2,117 (79.07% vs internal target >=90%, gap -10.93%)"

CI_URLS:
  mobile_quality_gates_latest_pushed: "https://github.com/danhhoa20005/hoa-nang-mobile/actions/runs/47743008026 (SUCCESS on 12c098c; re-run required after pushing working tree)"
  mobile_asset_pipeline_ci_latest_pushed: "https://github.com/danhhoa20005/hoa-nang-mobile/actions/runs/47743008160 (SUCCESS on 12c098c — 6/6 jobs PASS; re-run required after pushing working tree)"

ARTIFACTS_SHA256:
  android_signed_release_aab: "NOT_BUILT / BLOCKED_EXTERNAL (HN-004, HN-015 — fail-closed verified exit 1)"
  ios_signed_release_ipa: "NOT_BUILT / BLOCKED_EXTERNAL (HN-005, HN-015 — no Apple Distribution cert)"
  android_debug_smoke_apk_v0_2_0_2: "025a46f2a7970090f1fbf66204ffb9a9a1d00215b54391bde4e59a0eff6b328c"
  android_local_unsigned_release_armeabi_v7a_31_5MB: "25fd505ee897d7bf34298e7f121c02b8c024da273d5d729764d96c6d87b68157"
  android_local_unsigned_release_arm64_v8a_33_3MB: "1208e793fc6c0eaf740e943003d53117cfea6e2f2e90604d21e0ced71264b958"
  android_local_unsigned_release_x86_64_34_9MB: "aa092ffc13168f92d117ef09c5424d4d0fe2f200c8f6896472d12a9c62ff9493"

DEVICE_MATRIX: "NOT_RUN / BLOCKED_EXTERNAL (0 physical devices attached; OPPO CPH2001 disconnected; Simulator/unit/widget only)"
POLICY_MATRIX: "BLOCKED_EXTERNAL (APL-01..09, GPL-01..10, V1..V2 — mobile controls ready; org signing, legal URLs, DPO/Legal approval, UGC backend & Console declarations pending)"

RELEASE_DECISION: "NO_GO (Production Store Submission) / STAGING_READY (Mobile Code & Live CI)"

REMAINING_BLOCKERS:
  - "HN-004 / HN-005 / HN-006 / HN-015: Org Android Keystore, Apple Distribution cert, signed AAB/IPA, 16 KB runtime check, Xcode Archive Privacy Report"
  - "HN-007 / HN-008 / HN-014 / HN-017: Public HTTPS Legal/Privacy/Support/Deletion URLs, Law 91/2025 & Decree 356/2025 Legal/DPO approval, Store Console declarations"
  - "HN-009: Backend Chat UGC report/block/moderation API + SLA (hoặc quyết định sản phẩm tắt module Chat cho v1.0)"
  - "HN-010 / HN-013: Public HTTPS demo tenant (7 roles + subtype, synthetic data) & live staging cross-tenant BOLA/IDOR test"
  - "HN-016 / HN-018: Physical Android/iOS E2E matrix, TalkBack/VoiceOver, Recents/shield real-device verification, store screenshots & TestFlight/Play Closed Track"
```

---

## 2. Đối soát 7 Hard Gates (`HG-1..HG-7`) ↔ 8 Release Gates (`RG-01..RG-08`)

| Hard Gate / Release Gate | Trạng thái | Bằng chứng thực tế & Khoảng trống còn lại |
|---|---|---|
| **HG-1 / RG-01 (Code, Lint, Architecture & Automated Tests)** | **`PASS` (Local) / `PENDING_PUSH` (Live CI)** | Cục bộ `tools/run_quality_gates.sh --full` PASS 100%: `1,264/1,264` test PASS (`0` FAIL, `0` SKIP, `14/14` golden `0.00%` diff, `MTEST-01..27` + `M2-READY` PASS), `0` analyze issues, `0` Cubit/cycle, `4,588` VI/EN ARB keys. Live CI xanh trên commit đã push gần nhất `12c098c` (`47743008026` & `47743008160`); cần chạy lại trên commit working tree sau khi được phép push. |
| **HG-2 / RG-02 (Zero Unresolved P0 & UI/UX Micro Standard)** | **`FAIL / BLOCKED_EXTERNAL`** | `0` P0 mở phía mã nguồn Mobile (`5/5` Mobile P0 `VERIFIED`; `XUI` + `MIC-015` PASS 100%); còn **`13` P0 `BLOCKED_EXTERNAL`** (`HN-004`–`HN-010`, `HN-013`–`HN-018`) và chưa có chữ ký Release Manager. |
| **HG-3 / RG-05 (Native Android API 36 / 16 KB & iOS Xcode 26 / Privacy)** | **`BLOCKED_EXTERNAL`** | **Mobile đạt:** `targetSdk=36`, 16 KB ELF `7/7` debug & `8/8` release PASS, Android release signing fail-closed verified (`exit 1`), `ENABLE_GITHUB_SELF_UPDATE=false` trên Store build (`HN-REL-09`), Xcode `26.6`/iOS SDK `26.5` simulator PASS, `PrivacyInfo.xcprivacy` (`4,029 B`, `9` nhóm) nhúng hợp lệ.<br>**Chặn ngoài:** Signed AAB, signed IPA, `bundletool` trên signed AAB, Xcode Archive Privacy Report (`HN-004`, `HN-005`, `HN-006`, `HN-015`). |
| **HG-4 / RG-03 & RG-04 & RG-06 (7 Roles E2E, A11y, Security & Perf)** | **`BLOCKED_EXTERNAL`** | **Mobile đạt:** `239/239` endpoint đối soát backend; `RoleNavRegistry`/`SessionScope`/`RedactedLogger`/`PrivacyMask`/`Idempotency-Key` PASS; `320×568 @ 200%`, `LucianSlideConfirm` chạm đơn 2 bước, `ReducedMotion` & `CustomSemanticsAction` PASS.<br>**Chặn ngoài:** Public demo staging tenant (`HN-013`), E2E máy thật Android/iOS, TalkBack/VoiceOver vật lý & profile-mode benchmark (`HN-010`, `HN-016`, `HN-033`). |
| **HG-5 / RG-07 (Privacy, Legal, UGC, Health & Data Safety)** | **`BLOCKED_EXTERNAL`** | **Mobile đạt:** `02_POLICY_MATRIX.md` (`S01..S27`), `03_DATA_INVENTORY.md`, `PrivacyPage`/`TermsPage` pre+post-login, miễn trừ y tế, không nút UGC giả.<br>**Chặn ngoài:** URL HTTPS công khai, duyệt Legal/DPO theo Luật `91/2025/QH15` & NĐ `356/2025/NĐ-CP`, API UGC moderation hoặc quyết định tắt Chat, khai báo Console (`HN-007`, `HN-008`, `HN-009`, `HN-014`, `HN-017`). |
| **HG-6 / RG-08 (Store Listing, Demo Access & Beta Tracks)** | **`BLOCKED_EXTERNAL`** | **Mobile đạt:** `09_STORE_SUBMISSION_PACK.md` hoàn chỉnh.<br>**Chặn ngoài:** Tài khoản Organization Apple/Play, screenshot thật từ tenant demo giả, xác nhận mạng ngoài & chạy track beta (`HN-013`, `HN-018`). |
| **HG-7 (Ownership, Key Rotation, Monitoring & Rollback)** | **`BLOCKED_EXTERNAL`** | Chờ Pháp nhân/DevOps xác nhận quyền sở hữu thương hiệu "Hoa Nắng School", backup/rotation khóa ký, monitoring & diễn tập incident (`HN-015`, `HN-017`). |

---

## 3. Bảng Trạng thái Toàn bộ 35 Issues (Đồng bộ 100% với `01_ISSUE_REGISTRY.md`)

| Mức độ | Tổng | `VERIFIED` | `IN_PROGRESS` | `OPEN` | `BLOCKED_EXTERNAL` | `FAILED` | `NOT_APPLICABLE` |
|---|---:|---:|---:|---:|---:|---:|---:|
| **P0 (Chặn phát hành)** | `18` | `5` | `0` | `0` | `13` | `0` | `0` |
| **P1 (Trước beta rộng)** | `10` | `8` | `0` | `1` | `1` | `0` | `0` |
| **P2 (Chất lượng / tối ưu)** | `7` | `6` | `0` | `1` | `0` | `0` | `0` |
| **Tổng cộng** | **`35`** | **`19`** | **`0`** | **`2`** | **`14`** | **`0`** | **`0`** |

- **`VERIFIED` (`19`):** `HN-001`, `HN-002`, `HN-003`, `HN-011`, `HN-012`, `HN-019`, `HN-020`, `HN-021`, `HN-022`, `HN-023`, `HN-024`, `HN-026`, `HN-027`, `HN-029`, `HN-030`, `HN-031`, `HN-032`, `HN-034`, `HN-035`.
- **`IN_PROGRESS` (`0`):** —
- **`OPEN` (`2`):** `HN-025` (cần kiểm thử usability trực tiếp với nhân sự thật), `HN-033` (cần đo profile-mode benchmark trên thiết bị vật lý).
- **`BLOCKED_EXTERNAL` (`14`):** `HN-004`, `HN-005`, `HN-006`, `HN-007`, `HN-008`, `HN-009`, `HN-010`, `HN-013`, `HN-014`, `HN-015`, `HN-016`, `HN-017`, `HN-018`, `HN-028`.

> [!NOTE]
> Trong số `14` issue `BLOCKED_EXTERNAL`, phần **kỹ thuật phía mã nguồn mobile đã sẵn sàng** ở `HN-004`, `HN-005`, `HN-006`, `HN-007`, `HN-008`, `HN-009` (trung thực không nút giả), `HN-010`, `HN-014` (tài liệu đầu vào), `HN-015` (fail-closed + workflow), `HN-018` (bản nháp hồ sơ). Toàn bộ lộ trình bàn giao theo từng Owner xem tại [`11_EXTERNAL_BLOCKERS.md`](11_EXTERNAL_BLOCKERS.md).

---

## 4. Kết luận Trung thực & Điều kiện Chuyển trạng thái

1. **Tình trạng hiện tại (`NO_GO` Production):** Ứng dụng **không được phép** gửi xét duyệt public Production trên App Store hoặc Google Play khi còn bất kỳ P0 nào ở trạng thái `IN_PROGRESS` hay `BLOCKED_EXTERNAL`.
2. **Đánh giá năng lực mã nguồn Mobile (`STAGING_READY` sau khi live CI xanh):** Kiến trúc Clean Architecture / Full BLoC (79 BLoCs, 0 Cubits, 0 cycles), phân tích tĩnh strict (`0` issues), bộ test tự động (`884/884` PASS, `0` FAIL, `0` SKIP), bảo mật chuỗi cung ứng, căn chỉnh 16 KB ELF, Android API 36, Xcode 26 / iOS SDK 26 và Privacy Manifest phía mobile đã đạt độ ổn định cao để triển khai kiểm thử nội bộ trên staging.
3. **Điều kiện chuyển sang `SUBMISSION_READY`:** Hoàn tất toàn bộ 4 nhóm hành động trong [`11_EXTERNAL_BLOCKERS.md`](11_EXTERNAL_BLOCKERS.md), đóng 100% 7 Hard Gates ở §2, cập nhật `FINAL_COMMIT`, live `CI_URLS`, signed AAB/IPA `SHA-256` và có chữ ký phê duyệt của Release Manager + Legal/DPO.
