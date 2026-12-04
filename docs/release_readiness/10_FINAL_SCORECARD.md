# 10. BẢNG CHẤM ĐIỂM & QUYẾT ĐỊNH PHÁT HÀNH CUỐI CÙNG (FINAL SCORECARD)

**Dự án:** Hoa Nắng School — Mobile App (`school_mobile` `0.1.0+1`)  
**Ngày kiểm định:** `2026-12-04`  
**Quyết định chính thức:** **`NO_GO`** *(cho nộp App Store / Google Play Production)* · **`STAGING_READY`** *(cho Mã nguồn Mobile & Cổng CI tự động — 2/2 workflow GitHub Actions đã XANH 100%)*

> [!CAUTION]
> **KHÔNG CHẤM ĐIỂM 100/100 GIẢ TẠO VÀ KHÔNG DÙNG ĐIỂM TRUNG BÌNH ĐỂ BỎ QUA HARD GATE.**  
> Theo Master Plan §8 & §10, quyết định phát hành được xác định nghiêm ngặt bằng **7 Cổng cứng (Hard Gates)** và trạng thái **18 issue P0**. Dù **HG-1 (CI xanh 100%)** và toàn bộ **`5` P0 phía Mobile/CI (`HN-001`, `HN-002`, `HN-003`, `HN-011`, `HN-012`)** đã đạt **`VERIFIED`**, hiện vẫn còn **`13` P0 `BLOCKED_EXTERNAL`** (`HN-004`–`HN-010`, `HN-013`–`HN-018`). Do đó quyết định phát hành bắt buộc là **`NO_GO`** đối với Production Store Submission.

---

## 1. Khối Tóm tắt Chuẩn Master Plan §10

```yaml
BASELINE_COMMIT:
  monorepo: "4a8d02d8361b67f6c7fee3ed2cc6facfdc4f1329"
  standalone_hoa_nang_mobile_main: "e704df6b408260b2c7fafae631e9fb57a31e50ad"
FINAL_CODE_COMMIT_CI_VERIFIED:
  monorepo: "4c73588e14e0bc4d69f8f65d0e969984846bdbd3"
  standalone_hoa_nang_mobile_main: "a24e5ab68d60babb14e190d91996328663b5e9d5"
BRANCH: "feat/green-sunshine-rebuild-v3 (monorepo) / main (hoa-nang-mobile)"

ISSUES_TOTAL: 35
ISSUES_VERIFIED: 17          # P0: 5 (HN-001,002,003,011,012) | P1: 7 | P2: 5
ISSUES_IN_PROGRESS: 0
ISSUES_OPEN: 4               # P1: 2 (HN-020 ops l10n, HN-025 live usability) | P2: 2 (HN-031, HN-033)
ISSUES_BLOCKED_EXTERNAL: 14  # P0: 13 (HN-004..010, HN-013..018) | P1: 1 (HN-028)
ISSUES_FAILED: 0
ISSUES_NOT_APPLICABLE: 0

TESTS_PASS: 884              # 870 non-golden (Linux UTC & macOS UTC) + 14 golden (0.00% diff Linux & macOS)
TESTS_FAIL: 0
TESTS_SKIP: 0

COVERAGE:
  total_lcov: "37,752 / 58,380 (64.67%, baseline 63.84%, +0.83%)"
  handwritten_excl_l10n_gen: "36,745 / 55,890 (65.75% vs internal target >=80%, gap -14.25%)"
  business_logic_domain_data_bloc: "13,006 / 19,776 (65.77% vs internal target >=85%, gap -19.23%)"
  critical_auth_network_storage_pickup: "1,342 / 1,654 (81.14% vs internal target >=90%, gap -8.86%)"

CI_URLS:
  mobile_quality_gates: "https://github.com/danhhoa20005/hoa-nang-mobile/actions/runs/47272463362 (SUCCESS — 3/3 jobs PASS, 0 warnings)"
  mobile_asset_pipeline_ci: "https://github.com/danhhoa20005/hoa-nang-mobile/actions/runs/47272463391 (SUCCESS — 6/6 jobs PASS, incl. Android 16 KB ELF & iOS macOS 26 / Xcode 26)"

ARTIFACTS_SHA256:
  android_signed_release_aab: "NOT_BUILT / BLOCKED_EXTERNAL (HN-004, HN-015 — fail-closed verified exit 1)"
  ios_signed_release_ipa: "NOT_BUILT / BLOCKED_EXTERNAL (HN-005, HN-015 — no Apple Distribution cert)"
  android_debug_smoke_apk: "3e4fc2a6381faf29b3f6d4b59eb5ffee78cdf1c2658eed95ec46dd9425340765"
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

## 2. Đối soát 7 Hard Gates trước Production (Master Plan §8)

| # | Hard Gate (Master Plan §8) | Trạng thái | Bằng chứng thực tế & Khoảng trống còn lại |
|---|---|---|---|
| **HG-1** | Cả hai CI workflow PASS trên `FINAL_COMMIT`, `0` test fail/skip không giải thích; Android/iOS smoke và release validate đạt. | **`PASS`** | Live CI xanh 100% trên `a24e5ab`: Engineering [`47272463362`](https://github.com/danhhoa20005/hoa-nang-mobile/actions/runs/47272463362) (`3/3` jobs PASS) & Production [`47272463391`](https://github.com/danhhoa20005/hoa-nang-mobile/actions/runs/47272463391) (`6/6` jobs PASS: Asset Pipeline, `870` non-golden Linux UTC + `14` golden Linux `0.00%` diff, SVG Compiler, Android Debug + 16 KB ELF + Fail-Closed, iOS Simulator `macos-26` / Xcode 26 + `PrivacyInfo.xcprivacy`). |
| **HG-2** | Không còn P0 mở hoặc `BLOCKED_EXTERNAL` áp dụng; không P1 ảnh hưởng an toàn/tuân thủ; Release Manager ký xác nhận. | **`FAIL / BLOCKED_EXTERNAL`** | Còn **`13` P0 `BLOCKED_EXTERNAL`** (`HN-004`–`HN-010`, `HN-013`–`HN-018`). Chưa có chữ ký Release Manager. |
| **HG-3** | Build Android target/API/16 KB/signing và iOS SDK/archive/privacy/signing đạt. | **`BLOCKED_EXTERNAL`** | **Mobile đạt:** `targetSdk=36`, 16 KB ELF `7/7` debug & `8/8` release PASS, Android release signing fail-closed verified (`exit 1`), Xcode `26.6`/iOS SDK `26.5` simulator PASS, `PrivacyInfo.xcprivacy` (`3,258 B`) đã nhúng.<br>**Chặn ngoài:** Chưa có signed AAB, signed IPA, `bundletool` check trên signed AAB, Xcode Archive Privacy Report (`HN-004`, `HN-005`, `HN-006`, `HN-015`). |
| **HG-4** | 7 vai trò và subtype liên quan có E2E thật, API staging đúng deployment, dữ liệu không rò rỉ; performance và accessibility có bằng chứng. | **`BLOCKED_EXTERNAL`** | **Mobile đạt:** 236/236 endpoint đối soát backend; `RoleNavRegistry`/`SessionScope`/`RedactedLogger`/`Idempotency-Key` PASS unit & widget test; `320dp + 200%` font & `≥48dp` target PASS.<br>**Chặn ngoài:** Chưa có public demo staging tenant (`HN-013`), chưa chạy E2E vật lý Android/iOS, chưa đo TalkBack/VoiceOver và profile-mode p95/jank/30-min soak (`HN-010`, `HN-016`, `HN-033`). |
| **HG-5** | Privacy policy, data inventory, UGC, account deletion theo áp dụng, health, target audience, rights/retention được xác minh và duyệt. | **`BLOCKED_EXTERNAL`** | **Mobile đạt:** `02_POLICY_MATRIX.md`, `03_DATA_INVENTORY.md`, `PrivacyPage`/`TermsPage` pre+post-login, miễn trừ y tế, không nút UGC giả.<br>**Chặn ngoài:** URL HTTPS công khai, duyệt Legal/DPO theo Luật `91/2025/QH15` & NĐ `356/2025/NĐ-CP`, API UGC moderation hoặc quyết định tắt Chat, khai báo Console (`HN-007`, `HN-008`, `HN-009`, `HN-014`, `HN-017`). |
| **HG-6** | TestFlight / Play testing phù hợp tài khoản; review demo hoạt động, store metadata thật, release notes, support và incident plan. | **`BLOCKED_EXTERNAL`** | **Mobile đạt:** `09_STORE_SUBMISSION_PACK.md` đã chuẩn bị mẫu Store Listing VI/EN, Review Notes, bảng tài khoản reviewer & Release Ledger.<br>**Chặn ngoài:** Tài khoản Organization Apple/Play, screenshot thật từ tenant demo giả, xác nhận mạng ngoài & chạy track beta (`HN-013`, `HN-018`). |
| **HG-7** | Pháp nhân sở hữu app/signing, quyền thương hiệu, backup/rotation, monitoring và rollback/forward-fix đã duyệt. | **`BLOCKED_EXTERNAL`** | Chờ Pháp nhân/DevOps xác nhận quyền sở hữu thương hiệu "Hoa Nắng School", quy trình backup/rotation khóa ký, vận hành monitoring & diễn tập incident (`HN-015`, `HN-017`). |

---

## 3. Bảng Trạng thái Toàn bộ 35 Issues (Đồng bộ 100% với `01_ISSUE_REGISTRY.md`)

| Mức độ | Tổng | `VERIFIED` | `IN_PROGRESS` | `OPEN` | `BLOCKED_EXTERNAL` | `FAILED` | `NOT_APPLICABLE` |
|---|---:|---:|---:|---:|---:|---:|---:|
| **P0 (Chặn phát hành)** | `18` | `5` | `0` | `0` | `13` | `0` | `0` |
| **P1 (Trước beta rộng)** | `10` | `7` | `0` | `2` | `1` | `0` | `0` |
| **P2 (Chất lượng / tối ưu)** | `7` | `5` | `0` | `2` | `0` | `0` | `0` |
| **Tổng cộng** | **`35`** | **`17`** | **`0`** | **`4`** | **`14`** | **`0`** | **`0`** |

- **`VERIFIED` (`17`):** `HN-001`, `HN-002`, `HN-003`, `HN-011`, `HN-012`, `HN-019`, `HN-021`, `HN-022`, `HN-023`, `HN-024`, `HN-026`, `HN-027`, `HN-029`, `HN-030`, `HN-032`, `HN-034`, `HN-035`.
- **`IN_PROGRESS` (`0`):** —
- **`OPEN` (`4`):** `HN-020` (~4,200 chuỗi nội bộ 6 phân hệ ops còn tiếng Việt; phần P0/auth/settings/home/shells đạt `1,139` khóa 100% vi/en), `HN-025` (cần usability study với nhân sự thật), `HN-031` (26 hằng `Duration` nội tuyến trong `lucian_*.dart`), `HN-033` (profile-mode benchmark trên thiết bị vật lý).
- **`BLOCKED_EXTERNAL` (`14`):** `HN-004`, `HN-005`, `HN-006`, `HN-007`, `HN-008`, `HN-009`, `HN-010`, `HN-013`, `HN-014`, `HN-015`, `HN-016`, `HN-017`, `HN-018`, `HN-028`.

> [!NOTE]
> Trong số `14` issue `BLOCKED_EXTERNAL`, phần **kỹ thuật phía mã nguồn mobile đã sẵn sàng** ở `HN-004`, `HN-005`, `HN-006`, `HN-007`, `HN-008`, `HN-009` (trung thực không nút giả), `HN-010`, `HN-014` (tài liệu đầu vào), `HN-015` (fail-closed + workflow), `HN-018` (bản nháp hồ sơ). Toàn bộ lộ trình bàn giao theo từng Owner xem tại [`11_EXTERNAL_BLOCKERS.md`](11_EXTERNAL_BLOCKERS.md).

---

## 4. Kết luận Trung thực & Điều kiện Chuyển trạng thái

1. **Tình trạng hiện tại (`NO_GO` Production):** Ứng dụng **không được phép** gửi xét duyệt public Production trên App Store hoặc Google Play khi còn bất kỳ P0 nào ở trạng thái `IN_PROGRESS` hay `BLOCKED_EXTERNAL`.
2. **Đánh giá năng lực mã nguồn Mobile (`STAGING_READY` sau khi live CI xanh):** Kiến trúc Clean Architecture / Full BLoC (79 BLoCs, 0 Cubits, 0 cycles), phân tích tĩnh strict (`0` issues), bộ test tự động (`884/884` PASS, `0` FAIL, `0` SKIP), bảo mật chuỗi cung ứng, căn chỉnh 16 KB ELF, Android API 36, Xcode 26 / iOS SDK 26 và Privacy Manifest phía mobile đã đạt độ ổn định cao để triển khai kiểm thử nội bộ trên staging.
3. **Điều kiện chuyển sang `SUBMISSION_READY`:** Hoàn tất toàn bộ 4 nhóm hành động trong [`11_EXTERNAL_BLOCKERS.md`](11_EXTERNAL_BLOCKERS.md), đóng 100% 7 Hard Gates ở §2, cập nhật `FINAL_COMMIT`, live `CI_URLS`, signed AAB/IPA `SHA-256` và có chữ ký phê duyệt của Release Manager + Legal/DPO.
