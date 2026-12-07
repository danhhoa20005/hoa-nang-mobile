# 09. HỒ SƠ ĐỆ TRÌNH STORE (STORE SUBMISSION PACK — DRAFT)

**Dự án:** Hoa Nắng School — Mobile App (`school_mobile` `0.2.0+2`)  
**Ngày soạn thảo:** `2026-12-07`  
**Trạng thái:** **`DRAFT — PENDING OWNER CONFIRMATION & EXTERNAL PREREQUISITES`**

> [!CAUTION]
> **KHÔNG TỰ ĐỘNG SUBMIT HOẶC UPLOAD BẢN BUILD TỪ TÀI LIỆU NÀY.**  
> Mọi mục có nhãn `[OWNER_CONFIRM]` yêu cầu Pháp chế / Ban Giám đốc / Product Owner xác nhận trước khi nhập vào App Store Connect (ASC) hoặc Google Play Console. **Tuyệt đối không ghi mật khẩu thật, token hay dữ liệu trẻ em thật vào tệp này hoặc kho Git.**

---

## 1. Bản nháp Store Listing (Tiếng Việt & Tiếng Anh)

### 1.1. Thông tin định danh ứng dụng

| Trường | Giá trị đề xuất | Giới hạn Store | Cần xác nhận |
|---|---|---|---|
| **App Name** | `Hoa Nắng School` | ≤ 30 ký tự (15 ký tự) | `[OWNER_CONFIRM]` quyền thương hiệu |
| **Apple Bundle ID** | `vn.hoanang.school.schoolMobile` | Cố định trước publish đầu | `[OWNER_CONFIRM]` khớp Apple Org Team ID |
| **Android Package ID** | `vn.hoanang.school.school_mobile` | Cố định trước publish đầu | `[OWNER_CONFIRM]` sở hữu tên miền `hoanang.vn` |
| **Category** | `Education` (Giáo dục) | Chính | `[OWNER_CONFIRM]` |
| **Price & Business Model** | Miễn phí (`Free`), không có quảng cáo, không có In-App Purchase | — | `[OWNER_CONFIRM]` |
| **Target Audience** | Người lớn (`18+` — Phụ huynh & Cán bộ nhân viên nhà trường); **KHÔNG** chọn Kids Category / Designed for Families | — | `[OWNER_CONFIRM]` (xem `02_POLICY_MATRIX.md`) |
| **Copyright** | `© 2026 [OWNER_CONFIRM: Tên pháp nhân đầy đủ]` | — | `[OWNER_CONFIRM]` |
| **Privacy Policy URL** | `[OWNER_CONFIRM: https://<official-domain>/privacy]` | Công khai HTTPS, không đăng nhập, không PDF | `BLOCKED_EXTERNAL` (`HN-007`) |
| **Terms of Use URL** | `[OWNER_CONFIRM: https://<official-domain>/terms]` | Công khai HTTPS | `BLOCKED_EXTERNAL` (`HN-007`) |
| **Support URL** | `[OWNER_CONFIRM: https://<official-domain>/support]` | Công khai HTTPS | `BLOCKED_EXTERNAL` (`HN-007`) |
| **Account / Data Request URL** | `[OWNER_CONFIRM: https://<official-domain>/account-deletion]` | Công khai HTTPS (nếu áp dụng) | `BLOCKED_EXTERNAL` (`HN-008`) |
| **Support Email** | `[OWNER_CONFIRM: support@<official-domain>]` | — | `[OWNER_CONFIRM]` |

### 1.2. Mô tả tiếng Việt (Ngôn ngữ chính)

- **Mô tả ngắn / Subtitle (52/80 ký tự):**  
  `Theo dõi sinh hoạt của bé và kết nối với nhà trường.`

- **Mô tả đầy đủ (Draft — không quảng cáo tính năng chưa có, không đề cập thương hiệu bên thứ ba):**
  > **Hoa Nắng School** là ứng dụng đồng hành dành riêng cho **phụ huynh và cán bộ, giáo viên, nhân viên được nhà trường cấp tài khoản** trên hệ thống quản lý trường mầm non Hoa Nắng. Ứng dụng được thiết kế cho người trưởng thành quản lý việc chăm sóc trẻ và điều hành công việc hằng ngày tại trường (không dành cho trẻ em tự đăng nhập sử dụng).
  >
  > **Dành cho Phụ huynh:**
  > - Theo dõi trạng thái điểm danh trong ngày có dấu thời gian xác nhận từ lớp học.
  > - Xem sổ nhật ký sinh hoạt hằng ngày của bé: bữa ăn, giấc ngủ, hoạt động và ghi chú chăm sóc.
  > - Quản lý thông tin người đón trẻ được ủy quyền, gửi đơn xin nghỉ phép và theo dõi thực đơn dinh dưỡng.
  > - Xem hồ sơ tăng trưởng (chiều cao, cân nặng), ghi nhận dị ứng thực phẩm và xem thông báo học phí (chỉ đọc; thanh toán thực hiện theo quy trình tại nhà trường, không thu phí qua ứng dụng).
  > - Nhận thông báo từ nhà trường và trao đổi trực tiếp với giáo viên phụ trách lớp.
  >
  > **Dành cho Giáo viên & Cán bộ Nhân viên nhà trường:**
  > - Giáo viên: xem cảnh báo dị ứng ưu tiên, điểm danh theo lớp, ghi nhật ký chăm sóc hằng ngày và bàn giao trẻ an toàn.
  > - Quản trị & Vận hành (Hiệu trưởng, Kế toán, Bếp ăn, Nhân sự, Bảo vệ, Nhân viên hỗ trợ): xử lý phê duyệt, kiểm soát đón trả tại cổng, theo dõi thực đơn và an toàn bếp ăn, lịch chấm công và điều phối công việc theo đúng phân quyền từng cơ sở.
  >
  > **Lưu ý quan trọng:**
  > - Ứng dụng yêu cầu mã trường và tài khoản do nhà trường cung cấp.
  > - Thông tin chiều cao, cân nặng, dị ứng và chăm sóc chỉ phục vụ mục đích theo dõi sinh hoạt tại trường, **không phải là chẩn đoán hay tư vấn y tế**.
  > - Chính sách quyền riêng tư, điều khoản sử dụng và kênh hỗ trợ luôn sẵn có ngay tại màn hình đăng nhập và trong mục Cài đặt.

### 1.3. Mô tả tiếng Anh (Ngôn ngữ phụ / App Review)

- **Short Description / Subtitle (68/80 chars):**  
  `Follow your child's school day and stay connected with school staff.`

- **Full Description (Draft):**
  > **Hoa Nắng School** is a multi-tenant school-management companion app built exclusively for **adult parents/guardians and authorized preschool staff** whose accounts are provisioned by participating schools. Children are not intended to sign in or use this app directly.
  >
  > **For Parents & Guardians:**
  > - View timestamped daily attendance updates recorded by classroom teachers.
  > - Follow daily care journals covering meals, naps, activities, and teacher notes.
  > - Manage authorized pickup persons, submit absence/leave requests, and review school nutrition menus.
  > - Review school-recorded growth measurements, allergy alerts, and read-only tuition fee statements for in-person school services.
  > - Receive school announcements and communicate with assigned classroom teachers.
  >
  > **For Authorized School Staff:**
  > - Teachers: prioritize classroom allergy alerts, record group attendance, log daily care notes, and verify child handovers.
  > - Operations & Administration (Principal, Accountant, Kitchen, HR, Gate Security, Support Staff): manage role-scoped daily workflows, approvals, gate pickups, kitchen menus, and attendance schedules.
  >
  > **Important Notices:**
  > - Requires a school code and account provisioned by a participating school.
  > - Height, weight, allergy, and daily care records are informational school logs only and **do not constitute medical diagnosis or medical advice**.
  > - Privacy policy, terms of use, and support information are accessible from both the sign-in screen and in-app settings.

---

## 2. Danh sách kiểm tra ảnh chụp màn hình (Screenshot Checklist)

> [!IMPORTANT]
> Toàn bộ ảnh chụp phải được lấy từ **bản Release Candidate kết nối tới Tenant Demo dữ liệu giả (`HN-013`)**. Tuyệt đối **không chứa tên thật, ảnh trẻ thật, SĐT/CCCD thật hay bảng lương thật**; không dùng ảnh concept/mockup thay thế giao diện thật; không chứa kênh alpha trên iOS.

| STT | Màn hình chụp | Vai trò Demo | Biến thể yêu cầu | Trạng thái |
|---:|---|---|---|---|
| 1 | Trang chủ Phụ huynh (trạng thái điểm danh hôm nay, sinh hoạt bé, lối tắt) | Parent | Light + Dark (iPhone & Android Phone; iPad/Tablet nếu hỗ trợ) | `PENDING (HN-013)` |
| 2 | Sổ nhật ký chăm sóc hằng ngày (ăn, ngủ, hoạt động) | Parent | Light | `PENDING (HN-013)` |
| 3 | Quản lý đón trẻ & người đón được ủy quyền | Parent | Light | `PENDING (HN-013)` |
| 4 | Thông báo & Trao đổi tin nhắn *(chỉ chụp nếu tính năng Chat được giữ bật cùng `HN-009`)* | Parent / Teacher | Light | `PENDING (HN-009/013)` |
| 5 | Trang chủ Giáo viên (cảnh báo dị ứng, sĩ số, checklist hôm nay) | Teacher | Light + Dark | `PENDING (HN-013)` |
| 6 | Điểm danh lớp học theo nhóm | Teacher | Light | `PENDING (HN-013)` |
| 7 | Không gian Điều hành / Phê duyệt hoặc Trực cổng đón trả | Principal / Guard | Light + Tablet (`NavigationRail`) | `PENDING (HN-013)` |
| 8 | *(Tùy chọn bổ sung)* Bố cục Tablet / Landscape thích ứng | Teacher / Principal | iPad / Android 7" & 10" Tablet | `PENDING (HN-013)` |

### Tài sản đồ họa Store bắt buộc khác
- [ ] **Google Play App Icon:** `512 × 512 px` PNG 32-bit (không nhét chữ nhỏ).
- [ ] **Google Play Feature Graphic:** `1024 × 500 px` PNG/JPEG (vùng an toàn chữ Việt rõ dấu, không dữ liệu trẻ thật).
- [ ] **Apple App Store Screenshots:** Tối thiểu 1, tối đa 10 ảnh cho mỗi cỡ màn hình bắt buộc tại thời điểm submit (kiểm tra quy chuẩn ASC mới nhất ngay trước ngày nộp).

---

## 3. Mẫu Ghi chú xét duyệt Apple App Review & Google Play App Access (Tiếng Anh)

*(Chỉ điền thông tin thật sau khi xác nhận mọi mục `[OWNER_CONFIRM]`; nhập mật khẩu demo trực tiếp tại trường bảo mật của App Store Connect / Google Play Console, không commit vào Git.)*

```text
Hoa Nang School is a multi-tenant school-management companion for adult parents/guardians and authorized school staff.

1. Audience & Accounts:
- Accounts are provisioned exclusively by participating schools; there is no self-registration flow in the app [OWNER_CONFIRM].
- Children are not intended to sign in or use the app directly [OWNER_CONFIRM].

2. Tuition & Payments:
- Tuition and receipt views displayed in the app relate strictly to in-person preschool education services provided outside the app (Guideline 3.1.3(e)) [OWNER_CONFIRM].
- No digital goods, subscriptions, or in-app purchases are sold inside the app [OWNER_CONFIRM].

3. Health & Allergy Records:
- Weight, height, allergy, and daily care records are informational school care logs maintained by teachers and shared with parents. The app does not provide medical diagnosis, treatment, or clinical advice. A non-medical disclaimer is displayed in Terms of Use.

4. User-Generated Content (Chat / Messaging):
- [OWNER_CONFIRM: Choose Option A if HN-009 backend moderation is live: "In-app parent-teacher messaging includes message/user reporting, user blocking, community guidelines, and a school moderator review queue with SLA <24h. Blocking chat does not block mandatory emergency school announcements."]
- [OWNER_CONFIRM: Choose Option B if Chat is disabled for v1.0 release: "The chat module is disabled at the tenant configuration level for this release; only school announcements and structured parent-school requests are active."]

5. Data Rights & Account Deletion:
- Privacy Policy, Terms of Use, and Support contact details are accessible both on the Sign-In screen (before login) and in-app under Menu > Privacy & Terms.
- [OWNER_CONFIRM: Explain school-provisioned account deletion applicability and provide public HTTPS deletion/data-rights request URL.]
- Privacy Policy URL: [OWNER_CONFIRM: https://<official-domain>/privacy]
- Terms URL: [OWNER_CONFIRM: https://<official-domain>/terms]
- Support URL: [OWNER_CONFIRM: https://<official-domain>/support]

6. Demo Tenant & Reviewer Access:
- Please use the dedicated public demo tenant and fictional role accounts provided in the secure App Review Sign-In / App Access fields.
- All student names, attendance logs, care journals, tuition figures, and messages in the demo tenant are 100% synthetic.
- No VPN, local LAN, geo-restriction, or personal SMS/email OTP is required to sign in to the demo tenant.
- Recommended walkthrough:
  (a) Sign in with the Parent demo account (School Code: [OWNER_CONFIRM_DEMO_CODE]) -> inspect Home today attendance, Daily Care timeline, Pickups, Nutrition, Tuition (read-only), and Menu > Privacy/Terms.
  (b) Sign out and sign in with the Teacher demo account -> inspect Classroom allergy alerts, Attendance, and Daily Care.
  (c) Optionally sign in with Principal / Guard / Accountant / Chef / HR accounts to verify role-based navigation and module gating.
```

---

## 4. Mẫu Bảng Tài khoản Reviewer (`HN-013` — Cấu trúc không chứa mật khẩu thật)

> [!CAUTION]
> **Không ghi mật khẩu thật vào bảng này.** Giá trị cột `Demo Username` và `Demo Password` chỉ được quản lý trong Secret Manager nội bộ và điền trực tiếp vào mục *Sign-In Information* (Apple) / *App Access* (Google Play).

| Vai trò | School Code | Demo Username | Demo Password | Luồng chính cần kiểm tra | Thao tác cần tránh | Kết quả mong đợi | Lịch reset dữ liệu giả |
|---|---|---|---|---|---|---|---|
| **Parent** | `[DEMO_SCHOOL_CODE]` | `[SECRET_IN_VAULT]` | `[SECRET_IN_VAULT]` | Home, Sổ bé, Đón trẻ, Thực đơn, Học phí (chỉ đọc), Thông báo, Chat*, Quyền riêng tư | Không đổi mật khẩu demo | Hiển thị đủ dữ liệu bé giả, đổi bé không rò state | Hằng đêm `02:00 ICT` |
| **Teacher** | `[DEMO_SCHOOL_CODE]` | `[SECRET_IN_VAULT]` | `[SECRET_IN_VAULT]` | Home cảnh báo dị ứng, Điểm danh lớp, Chăm sóc, Đón trả, Menu | Không xóa lớp mẫu | Lưu điểm danh & chăm sóc có xác nhận server | Hằng đêm `02:00 ICT` |
| **Principal** | `[DEMO_SCHOOL_CODE]` | `[SECRET_IN_VAULT]` | `[SECRET_IN_VAULT]` | Tổng quan KPI, Phê duyệt đơn/đề xuất, Điều hành, Menu | Không tắt module demo đang review | Phê duyệt thành công, không lỗi phân quyền | Hằng đêm `02:00 ICT` |
| **Accountant** | `[DEMO_SCHOOL_CODE]` | `[SECRET_IN_VAULT]` | `[SECRET_IN_VAULT]` | Tổng quan, Học phí/Công nợ, Thu chi/Hoàn phí, Menu | Không ghi đè kỳ kế toán mẫu | Hóa đơn/thu chi hiển thị đúng, có `Idempotency-Key` | Hằng đêm `02:00 ICT` |
| **Chef** | `[DEMO_SCHOOL_CODE]` | `[SECRET_IN_VAULT]` | `[SECRET_IN_VAULT]` | Hôm nay (suất ăn/dị ứng), Thực đơn, An toàn bếp & Kho, Menu | — | Hiển thị đúng dị ứng lớp & danh mục kiểm thực | Hằng đêm `02:00 ICT` |
| **HR** | `[DEMO_SCHOOL_CODE]` | `[SECRET_IN_VAULT]` | `[SECRET_IN_VAULT]` | Tổng quan, Nhân sự/Phân công, Chấm công, Menu | Không vô hiệu hóa tài khoản demo khác | Truy cập đúng phạm vi module `hr` | Hằng đêm `02:00 ICT` |
| **Guard** | `[DEMO_SCHOOL_CODE]` | `[SECRET_IN_VAULT]` | `[SECRET_IN_VAULT]` | Trực cổng, Đón trả, Khách & Giao hàng, An ninh, Menu | — | Xác nhận đón trả & log cổng hoạt động | Hằng đêm `02:00 ICT` |
| **Support Subtype** *(ví dụ Y tế / Bảo trì)* | `[DEMO_SCHOOL_CODE]` | `[SECRET_IN_VAULT]` | `[SECRET_IN_VAULT]` | Không gian công việc, Nhiệm vụ, Menu | — | **Ẩn hoàn toàn** tab & lối tắt an ninh cổng | Hằng đêm `02:00 ICT` |

---

## 5. Checklist Khai báo Console (Apple & Google Play — `HN-014`)

- [ ] **Apple App Privacy Details:** Khớp 100% với `03_DATA_INVENTORY.md` và `ios/Runner/PrivacyInfo.xcprivacy` (không khai `No Data Collected` khi dữ liệu gửi về server).
- [ ] **Apple Age Rating & Export Compliance:** Trả lời trung thực câu hỏi Age Rating; xác nhận `ITSAppUsesNonExemptEncryption = false`.
- [ ] **Google Play Data Safety & Account Deletion:** Khai đầy đủ dữ liệu thu thập/truyền về server (gồm sức khỏe, thông tin liên hệ, nội dung người dùng); điền đúng quy trình xóa tài khoản/yêu cầu dữ liệu theo xác nhận pháp lý `HN-008`.
- [ ] **Google Play Health Apps Declaration (`GPL-06`):** Khai báo trung thực ứng dụng có truy cập hồ sơ theo dõi sức khỏe/dinh dưỡng/dị ứng trẻ em tại trường (không chẩn đoán/điều trị y tế).
- [ ] **Google Play Target Audience & Families (`GPL-05`):** Khai người dùng trưởng thành (`18+`), rà lại ảnh chụp/mô tả để tránh bị đánh nhầm Kids/Families do màu sắc mầm non.
- [ ] **Google Play Financial Features, Ads & IARC (`GPL-08`):** Không có quảng cáo; không tự khai app tài chính tiêu dùng khi chỉ quản lý học phí nội bộ trường; hoàn thành bảng hỏi IARC.
- [ ] **Google Play Testing Track (`GPL-10`):** Xác nhận loại tài khoản Organization (hay Personal cần 12 tester opted-in liên tục 14 ngày) và chạy Internal/Closed Testing trước khi mở Production.

---

## 6. Sổ cái Phát hành (Release Build Ledger Template — `HN-015`)

> Quy tắc bất biến: **Tuyệt đối không ký hoặc nộp artifact từ commit khác với `FINAL_COMMIT` đã qua toàn bộ cổng kiểm thử.**

| Trường | Android (Google Play AAB) | iOS (App Store Connect IPA) |
|---|---|---|
| **Version / Build (`pubspec.yaml`)** | `[0.1.0+1 hoặc bản nâng cấp]` | `[0.1.0+1 hoặc bản nâng cấp]` |
| **Git `FINAL_COMMIT` SHA** | `[TO_BE_STAMPED]` | `[TO_BE_STAMPED]` |
| **Build Date (UTC)** | `[YYYY-MM-DDTHH:MM:SSZ]` | `[YYYY-MM-DDTHH:MM:SSZ]` |
| **Build Runner & Toolchain** | `ubuntu-24.04` · Flutter `3.44.4` · Java 17 · AGP `9.0.1` | `macos-15` · Flutter `3.44.4` · Xcode `26.6` · iOS SDK `26.5` |
| **Target API / Min OS** | `targetSdk=36` · `minSdk=24` · 16 KB ELF PASS | `iOS SDK 26.5` · `IPHONEOS_DEPLOYMENT_TARGET=13.0` |
| **Backend API Version / Env** | `[prod vX.Y.Z — https://api.example.edu.vn/api/v1]` | `[prod vX.Y.Z — https://api.example.edu.vn/api/v1]` |
| **Signed Artifact Filename** | `app-release.aab` (`NOT_BUILT`) | `Runner.ipa` (`NOT_BUILT`) |
| **Signed Artifact SHA-256** | `[PENDING_SIGNED_BUILD]` | `[PENDING_SIGNED_BUILD]` |
| **Symbols / Mapping Archived** | `mapping.txt` + native debug symbols `[PENDING]` | `dSYMs.zip` + Privacy Report `[PENDING]` |
| **Privacy Policy Revision** | `[vX.Y — ngày duyệt pháp lý]` | `[vX.Y — ngày duyệt pháp lý]` |
| **Release Notes (VI/EN)** | `[OWNER_CONFIRM]` | `[OWNER_CONFIRM]` |
| **Release Manager Sign-Off** | `[Tên / Ngày / Chữ ký]` | `[Tên / Ngày / Chữ ký]` |
| **Store Review ID & Outcome** | `[Play Console Release ID]` | `[ASC Submission ID]` |
| **Rollout Stage** | `Internal → Closed → Staged (5→20→50→100%)` | `TestFlight Internal → External → Manual / Phased` |
