---
title: "HOA NẮNG MOBILE — UI/UX MANIFESTO"
version: "1.0.0"
date: "2026-12-01"
status: "Proposed project standard — adopt after owner review"
product: "Hoa Nắng Mobile"
design_direction: "Sunny Garden / Vườn Hoa Nắng"
platform: "Flutter · Android · iOS"
architecture: "Clean Architecture · Full BLoC (no Cubit)"
---

# HOA NẮNG MOBILE — CHÂM NGÔN & HIẾN CHƯƠNG UI/UX

> **Mỗi ngày đến trường là một ngày vui. Mỗi lần mở Hoa Nắng là một lần người lớn cảm thấy an tâm.**
>
> **Lấy trẻ làm trung tâm của nội dung. Lấy người lớn làm trung tâm của thao tác. Lấy an toàn làm trung tâm của mọi quyết định.**

## 0. Cách sử dụng tài liệu

Đây là chuẩn thiết kế đề xuất để đưa vào repository và làm nguồn tham chiếu chung cho Product Owner, designer, Flutter engineer, backend engineer, QA và coding agent. Khi được chủ dự án thông qua, mọi màn hình mới và mọi thay đổi UI/UX phải tuân thủ tài liệu này. Không phải báo cáo đã triển khai hoặc chứng nhận ứng dụng đã đạt chuẩn.

- Repository: <https://github.com/danhhoa20005/hoa-nang-mobile>.
- Baseline rà soát trước đó: `78fe661fc494fb76b65cf3fb4ebbf53aa73243ff`. Agent phải xác minh HEAD hiện tại trước khi sửa.
- File Figma: <https://www.figma.com/design/cj1rfyFMwpJ1auxl0vSZbf>. 69 frame tham chiếu, trong đó theme đã được chỉnh và visual kit đã được tạo; chưa xác nhận việc áp dụng toàn bộ bố cục Sunny Garden và chưa kiểm tra trực quan toàn bộ bản mới.
- Bản thiết kế: [Visual kit Sunny Garden](https://www.figma.com/design/cj1rfyFMwpJ1auxl0vSZbf?node-id=12-999). Các ID màn hình ở §14 là ID nghiệp vụ thiết kế, không phải cam kết mọi API/route đều tồn tại.
- Tài liệu đi kèm: `HOA_NANG_MOBILE_MASTER_REMEDIATION_PLAN.md` (nếu có trong repo). Các quy tắc bảo mật, toàn vẹn dữ liệu và release gate của tài liệu đó không bị thay thế bởi châm ngôn UI/UX.
- Tài liệu này có chủ ý chọn nhận diện mới thay Ocean Blue: nền kem, màu nắng, cam đất, xanh lá, hình minh họa dịu và font Nunito. Đây là quyết định thiết kế đề xuất, chưa phải nhận diện chính thức do trường phê duyệt.

**Từ khóa:** MUST = bắt buộc; SHOULD = ưu tiên, được thay đổi có giải trình; MAY = tùy chọn. P0 = cản trở phát hành vì an toàn, dữ liệu, quyền truy cập hoặc khả năng thao tác thiết yếu; P1 = ảnh hưởng đáng kể đến trải nghiệm; P2 = polish. Trạng thái: VERIFIED, IMPLEMENTED_NOT_VERIFIED, BLOCKED_EXTERNAL, NOT_APPLICABLE (kèm lý do), TODO. Không đánh dấu VERIFIED chỉ vì có mockup.

**Thứ tự ưu tiên khi xung đột:** an toàn trẻ và quyền riêng tư → tính đúng của dữ liệu/phân quyền → khả năng tiếp cận → hoàn thành tác vụ → nhất quán → thẩm mỹ → hiệu ứng trang trí. Không hy sinh thứ tự này để làm đẹp.

---

## 1. Châm ngôn không được phá vỡ

| ID | Luật thiết kế | Cách áp dụng bắt buộc |
|---|---|---|
| UX-01 | Trẻ em là câu chuyện, không phải bảng thống kê | Trang chủ phụ huynh bắt đầu với bé, trạng thái đi học và hành trình trong ngày, không bắt đầu với biểu đồ quản trị. |
| UX-02 | Người lớn là người thao tác | Thân thiện nhưng không biến app thành game; font dễ đọc, thao tác ít, không mascot gây nhiễu lúc làm nghiệp vụ. |
| UX-03 | Một màn hình, một mục đích chính | Một CTA nổi bật; hành động phụ nhẹ hơn; không rải nút cam khắp màn hình. |
| UX-04 | Nhìn là hiểu, chạm là biết | Icon + nhãn; phản hồi chạm; điều hướng và vị trí nút nhất quán. |
| UX-05 | An tâm hơn bất ngờ | Chỉ nói đã đến trường, đã bàn giao, đã thanh toán khi có dữ liệu xác nhận phù hợp. |
| UX-06 | Không có dữ liệu không có nghĩa là mọi thứ tốt | Chưa cập nhật khác bình thường; chưa xác minh khác đã xác minh; không tạo số 0 giả. |
| UX-07 | Không dùng màu làm tín hiệu duy nhất | Trạng thái có từ ngữ, biểu tượng và màu phù hợp; ưu tiên đọc được với người mù màu. |
| UX-08 | Thiết kế cho ngón tay, mắt và thời gian thật | Vùng chạm đủ lớn, chữ theo thiết bị, hỗ trợ một tay, không ép người dùng tìm chức năng. |
| UX-09 | Đẹp là nhất quán, không phải nhiều màu | Dùng semantic tokens, thư viện icon và các component chuẩn; không custom mỗi màn một kiểu. |
| UX-10 | Không làm mất công sức | Giữ bản nháp, phục hồi khi lỗi, xử lý retry và thay đổi ngữ cảnh an toàn. |
| UX-11 | Quyền riêng tư từ màn đầu tiên | Giảm thông tin trẻ hiển thị, phân quyền theo đối tượng, ẩn nội dung nhạy cảm khỏi thông báo mặc định. |
| UX-12 | Thiết kế trên thiết bị thật | Figma không thay thế Flutter rendering, kiểm thử thao tác, mạng chậm hoặc thiết bị thật. |
| UX-13 | Hình ảnh hỗ trợ thông tin | Minh họa vui ở chào mừng, home, empty; tối giản ở bàn giao, y tế, học phí và lỗi nghiêm trọng. |
| UX-14 | Chỉ báo sự thật, không dark pattern | Không dùng bộ đếm giả, áp lực thanh toán, thông báo giả, ép cấp quyền hoặc quảng cáo gây nhiễu. |
| UX-15 | Hoàn thiện cả hành trình | Không chỉ home đẹp: form, dữ liệu dài, loading, empty, error, offline, permission và success đều phải có thiết kế. |
| UX-16 | Không thay đổi nghiệp vụ bằng mỹ thuật | Bất kỳ giả định API, quyền, trạng thái mới nào phải được xác minh trước khi bật trong production. |

## 2. Nghiên cứu sản phẩm thực tế và quyết định thiết kế

Phương pháp: đối chiếu hướng dẫn sử dụng, trang sản phẩm và tài liệu hỗ trợ chính thức có hình/luồng nghiệp vụ; tham chiếu Apple HIG, Android và Flutter, WCAG. Ngày tham chiếu 01/12/2026. Không khẳng định đã cài và kiểm thử bản mới nhất của tất cả app, không suy diễn mã màu/font của đối thủ từ ảnh marketing, không sao chép nhận diện hoặc asset của họ.

| Sản phẩm | Điều được nguồn công khai xác nhận | Quy tắc rút ra cho Hoa Nắng |
|---|---|---|
| Brightwheel [R01–R03] | Phụ huynh xem activity feed của trẻ, cập nhật vào/ra trường, nội dung chăm sóc và ảnh/video tùy quyền; giáo viên ghi hoạt động theo lớp/trẻ. | P01/P07 dùng timeline có giờ, icon và nguồn cập nhật; T08/T09 ưu tiên tốc độ ghi nhận; chỉ gửi đúng đối tượng. |
| Famly [R04–R06] | Parent hub/newsfeed, hồ sơ và activity feed từng trẻ, tin tức và các yêu cầu nghỉ. | Home phân biệt tin riêng của bé và tin lớp/trường; child switcher rõ; thẻ công việc quan trọng đặt trước nội dung đọc thêm. |
| LittleLives / Little Family Room [R07–R08] | Chuyển hồ sơ các con, lịch sử check-in/out, portfolio, học phí và biên lai. | Scope học sinh luôn hiện; tách trạng thái đến/về, hóa đơn và biên lai; ảnh chỉ hiện đúng quyền và có nguồn. |
| KidsOnline [R09] | Hướng dẫn phiên bản cũ mô tả chuyên cần, chọn con, gửi đơn nghỉ và theo dõi tình trạng. | Ngôn ngữ nghiệp vụ tiếng Việt dễ hiểu; date range, chọn con, xem trạng thái duyệt; không dùng thuật ngữ tiếng Anh không cần thiết. |
| Lillio (HiMama) [R10–R11] | Daily report ghi bữa ăn, giấc ngủ, hoạt động và cảm xúc; báo cáo có thể chưa hoàn tất tùy thiết lập trường. | P07 nhóm chăm sóc theo sự kiện; hiển thị chưa cập nhật/chưa chốt; T09 có draft/preview; không diễn giải dữ liệu thiếu là ổn định. |

**Tổng hợp:** thân thiện không đồng nghĩa quá nhiều màu hay hình vẽ. Sức mạnh của sản phẩm mầm non đến từ nội dung gắn với bé, nhịp hoạt động theo ngày, thông tin đáng tin cậy, giao tiếp có kiểm soát và quy trình nhanh cho giáo viên. Sunny Garden là hướng hình ảnh riêng của Hoa Nắng, không phải bản sao của bất kỳ app nào.

### 2.1. Người dùng và bối cảnh thực tế

| Vai trò | Việc họ cần làm | Điều thiết kế phải tối ưu |
|---|---|---|
| Phụ huynh | Biết con đã đến trường chưa, ăn/ngủ ra sao, đón con, xem thông báo, xin nghỉ, học phí | Mở app thấy ngay bé và trạng thái; thao tác chính trong tầm ngón cái; giải thích dữ liệu chưa cập nhật; dễ chuyển con. |
| Giáo viên | Điểm danh lớp, ghi chăm sóc, xem dị ứng, xác minh bàn giao, nhắn tin, chấm công | Ít lần chạm nhưng không bỏ xác minh; lọc theo lớp, nhóm trạng thái, batch khi được phép; giữ draft; thao tác nhanh giữa nhiều trẻ. |
| Bảo vệ | Quản lý cổng, khách, kiểm tra quyền đón, báo sự cố và ca trực | Chữ và nút đủ lớn khi đứng ngoài trời; thông tin ít nhưng đủ xác minh; trạng thái rõ, thao tác không cần cuộn quá nhiều. |
| Người dùng có nhu cầu trợ năng | Đọc bằng screen reader, chữ lớn, thị lực giảm, sử dụng một tay | Text scaling, focus, contrast, semantics, giảm chuyển động; không bắt buộc gesture khó. |

Mục tiêu usability đề xuất (đo trên người dùng đại diện, không phải kết quả hiện tại): ≥90% hoàn thành nhiệm vụ thông thường không cần trợ giúp; 100% tình huống an toàn giả lập không được xác nhận nhầm do UI; tìm trạng thái đến trường ≤10 giây trung vị sau khi dữ liệu tải; mở tác vụ chính ≤2 lần chạm từ home khi có quyền; 0 lỗi thao tác nghiêm trọng trong các test case trọng yếu. Không dùng số lượng thao tác để ép bỏ bước xác minh.

---

## 3. Art direction — Sunny Garden

**Modern Preschool × Soft Playful × Calm Utility.** Tưởng tượng một lớp học có cửa sổ đón nắng, đồ chơi gỗ, giấy vẽ, cây non và màu sắc dịu. Giao diện có nét hồn nhiên, nhưng không mang mật độ trang trí của trò chơi.

### 3.1. Hình dáng, cảm xúc và phân cấp

- MUST: nền kem/giấy trắng, bề mặt trắng, bo tròn có chủ đích; hình khối hữu cơ ở minh họa, đường cong nhẹ ở thẻ và icon.
- MUST: nội dung có thứ bậc: tên/ảnh bé hoặc mục tiêu tác vụ → trạng thái → thông tin hỗ trợ → hành động. Phần quan trọng nhất phải đọc được trong 3–5 giây đầu khi dữ liệu đã tải.
- SHOULD: bố cục editorial nhẹ nhàng: một hero có vai trò cụ thể, tiêu đề ngắn, khoảng trắng rõ, thẻ nhật ký có ảnh nếu dữ liệu được phép.
- SHOULD: sử dụng mascot mặt trời/mầm cây như spot illustration, không nhân hóa thông báo sự cố y tế hay cảnh báo bàn giao.
- MUST NOT: nền navy chiếm cả trang; neon, kính mờ hàng loạt, bóng đổ nặng, nhiều gradient, chữ tất cả viết hoa, nhồi widget dạng dashboard ERP, banner quảng cáo, emoji thay icon nghiệp vụ.
- MUST NOT: ảnh AI trẻ em minh họa bị trình bày như ảnh học sinh thật; ảnh cá nhân của trẻ không có quyền sử dụng; khuôn mặt thật làm ảnh mặc định.

### 3.2. Mức độ vui tươi theo ngữ cảnh

| Ngữ cảnh | Trang trí | Cách dùng |
|---|---|---|
| Welcome, đăng nhập | Cao vừa | Một minh họa chủ đạo, thông điệp ngắn, không đẩy form ra ngoài tầm nhìn. |
| Home phụ huynh | Vừa | Avatar/illustration, card nắng, icon pastel, ảnh hoạt động được phép. |
| Home giáo viên | Thấp–vừa | Thẻ lớp, tổng quan, icon tác vụ; ưu tiên công việc. |
| Home bảo vệ | Thấp | Ít hình trang trí, nút lớn, tương phản mạnh. |
| Chăm sóc, thực đơn | Vừa | Màu phân loại ăn/ngủ/học/chăm sóc; icon nhất quán. |
| Học phí, HR, bảo mật | Thấp | Bề mặt trung tính, số tiền rõ, trạng thái semantic. |
| Dị ứng, bàn giao, mất quyền | Tối thiểu | Chỉ dùng biểu tượng có nghĩa, cảnh báo rõ; không confetti, mascot cười hoặc hình vui. |

---

## 4. Design tokens — Màu sắc và chế độ hiển thị

### 4.1. Màu semantic (Light / Dark đề xuất)

Semantic tokens là nguồn dùng trong widget. Không gọi màu bằng tên vật lý ở code nghiệp vụ; `color/primary`, `color/onPrimary`, `status/warning/container` thay vì `orangeButton`. Các primitive/alias có thể được đặt khác tên nhưng mapping phải được kiểm soát. Dark là đặc tả mục tiêu, chưa được áp dụng/kiểm tra trong toàn bộ Figma hiện tại.

| Semantic token | Light | Dark | Ý nghĩa |
|---|---|---|---|
| `background` | `#FFFAF2` | `#202A23` | Nền ứng dụng |
| `surface` | `#FFFFFF` | `#303D34` | Card, sheet, input |
| `surfaceSubtle` | `#FFF0D5` | `#3B3E2D` | Nền nhấn mềm |
| `onSurface` | `#28382F` | `#FFF8EB` | Nội dung chính |
| `onSurfaceMuted` | `#626E60` | `#D4E6CE` | Nội dung phụ |
| `primary` | `#B54D28` | `#F7B66F` | CTA chính / link |
| `onPrimary` | `#FFFFFF` | `#342116` | Chữ trên CTA |
| `primaryContainer` | `#FCE6D7` | `#573525` | Thẻ mềm màu cam |
| `onPrimaryContainer` | `#A34C2E` | `#FFE0C5` | Chữ trong thẻ |
| `secondary` | `#32654A` | `#B2DCAC` | Màu lá |
| `accentDecorative` | `#F4BC53` | `#F4BC53` | Trang trí nắng, không dùng chữ trắng mặc định |
| `outlineSubtle` | `#EADDCF` | `#506151` | Divider trang trí; không dùng làm biên nhận diện duy nhất |
| `outlineInteractive` | `#8A9283` | `#9DAE98` | Biên control khi cần phân biệt |
| `focusRing` | `#2B607D` | `#AAD8FF` | Viền focus |
| `disabledContainer` | `#EEEAE3` | `#3B463C` | Control bị khóa |
| `disabledText` | `#596556` | `#B8C5B5` | Nhãn bị khóa; giải thích lý do |
| `scrim` | `#00000066` | `#00000099` | Modal overlay, alpha ARGB cần chuyển đúng trong Dart |

### 4.2. Màu theo hoạt động

Các màu pastel hỗ trợ nhận diện nhóm. Màu semantic trạng thái có ưu tiên cao hơn; ví dụ một sự cố dị ứng phải đỏ cảnh báo, không tô xanh vì thuộc nhóm chăm sóc.

| Nhóm | Light container | Light foreground | Dark container đề xuất | Dark foreground đề xuất | Biểu tượng |
|---|---|---|---|---|---|
| Bữa ăn | `#FCE6D7` | `#A34C2E` | `#573525` | `#FFE0C5` | Muỗng/nĩa |
| Giấc ngủ | `#EEE8FA` | `#6B5095` | `#43374F` | `#E8DBFF` | Trăng/giường |
| Chăm sóc | `#E4F2DF` | `#32654A` | `#314B37` | `#D8F0CE` | Trái tim |
| Học và chơi | `#E1EFF8` | `#2B607D` | `#2D4453` | `#D1EBFF` | Sách/khối đồ chơi |
| Điểm danh | `#FFF1C8` | `#8B5B14` | `#4E4028` | `#FFE6AC` | Lịch/dấu kiểm |
| Cảm xúc | `#FCE4EA` | `#A34B67` | `#513340` | `#FFD7E6` | Mặt cười trung tính |

### 4.3. Trạng thái semantic

| Trạng thái | Light container / foreground | Dark container / foreground | Bắt buộc |
|---|---|---|---|
| Success | `#E4F4E6` / `#276A4B` | `#284B37` / `#BCEBC7` | Dấu kiểm + trạng thái đã xác nhận |
| Info | `#E1EFF8` / `#2B607D` | `#2D4453` / `#D1EBFF` | Icon thông tin + nội dung |
| Warning / Pending | `#FFF2CE` / `#8A5617` | `#4E4028` / `#FFE6AC` | Đồng hồ/cảnh báo + lý do |
| Error / Danger | `#FCE6E3` / `#AD3C40` | `#542C31` / `#FFD4D3` | Cảnh báo + hành động an toàn |
| Unknown / Neutral | `#F2EEE7` / `#626E60` | `#3B463C` / `#D4E6CE` | Chưa cập nhật/chưa kiểm tra |

### 4.4. Quy tắc sử dụng

- 70% nền trung tính, 20% pastel phân nhóm, 10% nhấn là hướng dẫn thẩm mỹ, không phải định lượng cứng. Chỉ một CTA chính trên mỗi task screen; link và secondary có hierarchy riêng.
- Không dùng pastel sáng làm chữ trên nền trắng. Cặp màu phải được kiểm tra trên nền thực tế sau khi áp dụng overlay, alpha, elevation và font.
- Mục tiêu bắt buộc: chữ thường ≥4.5:1; chữ lớn ≥3:1 theo tiêu chí WCAG 2.2; đồ họa và biên tương tác cần nhận diện ≥3:1 với màu kề liên quan. Đây là chuẩn mục tiêu thiết kế native tham chiếu WCAG, không tuyên bố chứng nhận web/native. [R12–R14]
- Không dùng `outlineSubtle` làm biên duy nhất của input trắng trên nền kem; dùng `outlineInteractive`, label và fill phù hợp.
- Chế độ tối dùng semantic mode, không đảo màu toàn bộ ảnh hoặc SVG. Cho phép theo hệ thống / sáng / tối nếu đã triển khai; kiểm tra cả khi OS đổi theme lúc app đang mở.
- Màu gradient chỉ dùng tối đa hai stop nhẹ cho hero trang trí khi cần; không đặt text trực tiếp lên vùng tương phản thất thường.
- Nút disabled có lý do đọc được bên cạnh hoặc bên dưới; không làm trạng thái disabled trông như thành công. Disabled không phải cách duy nhất ngăn nghiệp vụ trái quyền.

### 4.5. Kiểm chứng độ tương phản

Bảng tỷ lệ tính toán từ các cặp màu đặc trong phụ lục A, làm tròn hai chữ số; ngưỡng xét bằng giá trị chưa làm tròn. Các giá trị không thay cho kiểm tra screenshot trên thiết bị, nhất là chữ trên ảnh, lớp phủ và state pressed/focus.

---

## 5. Typography, nội dung và số liệu

### 5.1. Kiểu chữ

- Font thương hiệu đề xuất: **Nunito** (Regular 400, Medium 500, SemiBold 600, Bold 700, ExtraBold 800), có dấu tiếng Việt. Font hệ thống/Roboto là fallback khi không có glyph; xác minh font file được phép phân phối, bundle nội bộ để offline không phụ thuộc tải font. Không yêu cầu tải font từ mạng khi mở app. Font cũ trong dự án không tự động được thay đổi chỉ vì Figma dùng Nunito.
- Chữ thân thiện, không dùng typeface viết tay cho nội dung đọc, số tiền, y tế hay form. Không dùng chữ mảnh <400 cho chữ nhỏ. Không giả in đậm chữ bằng shadow.
- Dùng `TextTheme` và semantic styles; không hardcode font size/color trên từng màn.

| Style | Size / line height (logical px) | Weight | Dùng |
|---|---|---|---|
| Display | 32 / 40 | 800 | Tên thương hiệu hoặc hero chào mừng |
| Page title | 26 / 34 | 800 | Tiêu đề màn |
| Section | 20 / 28 | 800 | Nhóm chức năng |
| Card title | 17 / 24 | 700 | Thẻ, dòng danh sách |
| Body | 16 / 24 | 400 | Nội dung chính, nhãn form |
| Body small | 14 / 20 | 500 | Thông tin phụ |
| Label / button | 14–16 / 20–24 | 700 | CTA, nhãn tác vụ |
| Caption | 12 / 18 | 500 | Thời gian, metadata không trọng yếu |
| Financial / metric | 24–28 / 32–36 | 700–800 | Số tiền hoặc tổng hợp ngắn |

**MUST:** hỗ trợ cỡ chữ của thiết bị; không ghi đè `MediaQuery.textScaler` toàn cục bằng 1.0/1.12. Cho phép wrap; chiều cao card/form theo nội dung; ở 200% chữ, đổi grid 2 cột thành 1 nếu cần. Không ellipsis tên bé, người được ủy quyền, số tiền, cảnh báo hoặc tiêu đề quyết định an toàn khi không có cách mở đầy đủ.

### 5.2. Microcopy

| Tránh | Dùng |
|---|---|
| Error 500 / null / undefined | Chưa tải được thông tin. Thử lại. |
| Success! | Đã lưu điểm danh lớp Mầm 1. |
| OK | Xác nhận bàn giao / Lưu thay đổi / Đóng. |
| Không có dị ứng (khi chưa có dữ liệu) | Chưa có thông tin dị ứng được xác nhận. |
| Bé an toàn! (khi không biết trạng thái) | Chưa có cập nhật đón/trả trẻ. |
| Check-in / checkout mặc định mọi nơi | Đến trường / Ra về (trẻ); Bắt đầu ca / Kết thúc ca (nhân viên). |
| User invalid | Tên đăng nhập hoặc mật khẩu chưa đúng. |
| Chưa trả nợ! | Học phí còn phải đóng · Hạn 10/12/2026. |

- Cách xưng hô phù hợp: “Ba mẹ”/“phụ huynh” trong nội dung thân thiện; “Giáo viên”, “bảo vệ” trong nghiệp vụ; không giả định giới tính/quan hệ của người đón nếu hệ thống không có dữ liệu.
- Dùng một thuật ngữ xuyên suốt cho mỗi trạng thái. Không nói “đã gửi” khi mới enqueue, “đã duyệt” khi mới gửi đơn, “đã đóng” khi chờ đối soát.
- Ngày giờ theo locale (mặc định `vi-VN`, múi giờ trường theo cấu hình đã xác minh, dự kiến `Asia/Ho_Chi_Minh`); dùng 24h; có ngày đầy đủ với sự kiện cũ. Dữ liệu ngày nghiệp vụ và instant UTC phân biệt rõ. Không tự cộng 7h rồi coi kết quả là instant UTC.
- Số tiền: nhóm hàng nghìn, ký hiệu đ/₫ nhất quán, ví dụ `2.450.000 ₫`; hiển thị loại tiền, hạn, trạng thái đối soát; không làm tròn/suy ra số tiền thiếu thành 0. Tính toán dùng kiểu phù hợp hợp đồng tài chính.
- `vi` là locale chính; `en` chỉ bật khi dịch đủ; mọi chuỗi qua ARB/l10n, hỗ trợ plural/format; không cắt chữ khi đổi ngôn ngữ. Không dịch tự động thông báo riêng của nhà trường nếu không được yêu cầu.

---

## 6. Hình khối, khoảng cách, layout và responsive

### 6.1. Bộ token kích thước

| Loại | Token / giá trị |
|---|---|
| Spacing | 4, 8, 12, 16, 20, 24, 32, 40, 48 |
| Screen gutter | 16 với 320–359dp; 20 với 360–599dp; 24–32 ở màn rộng |
| Component padding | 12 cho compact; 16 chuẩn; 20–24 cho hero/sheet |
| Grid gap | 12–16; một cột nếu thiếu không gian hoặc text scale cao |
| Radius | 8 (chip nhỏ), 12 (input nhỏ), 16 (row), 20 (card), 24 (hero), 28 (sheet), 999 (pill) |
| Stroke | 1dp divider/border; 2dp selected/focus khi cần; không viền dày hàng loạt |
| Elevation | 0 mặc định; 1–2 nhẹ cho bề mặt nổi; 3–6 cho modal; không đặt shadow cho mọi thẻ |
| Icon | 16 (metadata), 20–24 (hành động), 32–40 (feature), 64–160 (illustration) |
| Tap target | 48×48 logical px theo chuẩn nội bộ cross-platform; iOS ít nhất theo default control 44pt, Android 48dp; ưu tiên 48 mọi nơi [R15–R16] |
| Primary button | minHeight 52; cho tăng chiều cao khi text wrap; radius 20–24 |
| Input | minHeight 52; label ngoài, helper/error bên dưới; không đặt height cứng cho multiline |
| Bottom nav | nội dung khoảng 64–72 + safe inset thực tế; 4–5 item; không hardcode system bar |
| App bar | 56–64 cho compact, large title theo context; header không chiếm quá nhiều |
| Avatar | 40 list; 56–64 selector; 64–88 hero; placeholder vector |
| Image | Activity card 4:3 hoặc 3:2; thumbnail 1:1; giữ tỷ lệ khi tải; không crop mặt tùy tiện |

### 6.2. Frame thiết kế và layout runtime

- Figma reference 390×844 logical px (không phải kích thước bắt buộc app). Các biến thể QA: 320×568, 360×640, 390×844, 430×932, landscape và ≥600dp. Tính diện tích dựa vào window constraints, không theo tên model thiết bị. [R17–R18]
- Grid mobile 4 cột tham chiếu, margin 20, gap 12; content 350 ở 390dp. Cột 2 ưu tiên cho các shortcut hoặc summary; danh sách quan trọng một cột.
- Mobile compact dưới 360dp: gutter 16, card nhỏ xếp dọc nếu không đủ; 360–599dp: default; 600–839dp: bố cục hai vùng thích hợp (list/detail hoặc rail), max width form ~560dp; ≥840dp: adaptive rail + panel, không kéo rộng hàng chữ vô hạn. Đây là breakpoint dự án, kiểm thử theo nội dung và cỡ chữ.
- `SafeArea`/`MediaQuery`, `LayoutBuilder`, scroll phù hợp, bàn phím không che ô nhập/CTA. Tôn trọng edge-to-edge, inset hệ thống, back gesture và home indicator.
- Bottom action cố định theo safe area với nội dung cuộn; footer không che dòng cuối; khi bàn phím mở, điều chỉnh nội dung và CTA hợp lý, không nhảy layout.
- Không `Stack` tuyệt đối cho mọi UI, không fixed height body 642 trong code chỉ vì Figma, không scale toàn app theo tỉ lệ 390. Dùng Flexible/Expanded/Wrap, constraints, sliver và list builder.
- Tương phản, text scaling và layout QA áp dụng cả cho dialog, sheet, toast/snackbar, keyboard và error state.

### 6.3. Cấu trúc màn hình tiêu chuẩn

```text
┌──────────────────────────────────┐
│ Safe area + system status        │
│ Tên màn / vai trò / hành động phụ │
│ Ngữ cảnh trẻ/lớp/ngày nếu cần     │
│ ┌──────────────────────────────┐ │
│ │ Nội dung quan trọng nhất     │ │
│ └──────────────────────────────┘ │
│ Nhóm thông tin liên quan         │
│ Thẻ / timeline / form / danh sách│
│ ... vùng cuộn ...                │
│ CTA chính HOẶC bottom nav        │
│ Safe area                        │
└──────────────────────────────────┘
```

- Home: không back button; greeting phù hợp giờ địa phương nếu có; trường hợp thiếu tên thì lời chào trung tính. Detail: back có nhãn trợ năng; tiêu đề không cần lặp app name. Task screen: CTA sticky khi cần; không đồng thời bottom nav và sticky CTA nếu chật.
- Chỉ dùng hero ở home, welcome và detail có giá trị (học phí tổng, hồ sơ bé). Không hero cho mọi danh sách; bề mặt form đơn giản, spacing rõ.

---

## 7. Icon, illustration, ảnh và pipeline asset

### 7.1. Quy tắc hình ảnh

| Loại | Hướng thiết kế | Không được |
|---|---|---|
| Logo | Giữ logo trường nếu được cung cấp/phê duyệt; placeholder nhận diện có ghi rõ trong Figma | Tự tuyên bố mascot là logo chính thức |
| Mascot | Mặt trời/mầm cây hình mềm, 2–4 màu, biểu cảm nhẹ | Lạm dụng trên màn thao tác nghiêm trọng |
| Feature icon | Rounded, nét đồng nhất 1.75–2px trên canvas 24×24, optical alignment; chọn một bộ nhất quán | Trộn icon outline/fill tùy tiện, dùng emoji hệ thống thay asset |
| Status icon | Dấu kiểm, đồng hồ, info, cảnh báo, khóa; có nhãn | Chỉ màu hoặc chỉ hình mà thiếu chữ |
| Avatar | Ảnh được phép; fallback chữ cái hoặc minh họa chung | AI giả làm ảnh trẻ thật, hiển thị hình của bé khác khi chuyển scope |
| Activity photo | Ảnh có consent và quyền từ server, caption/ngày, loading placeholder | Full ảnh màn hình khóa, tải toàn bộ ảnh trước, tự xuất ảnh hàng loạt |
| Empty illustration | Đơn giản, đúng ngữ cảnh, tối đa 1 spot | Hình vui khi có lỗi an toàn hoặc không có quyền |

**Nguồn asset:** dùng icon Material phù hợp Flutter hoặc bộ rounded được chọn và kiểm tra giấy phép. Figma visual kit đang tham chiếu vector Material Icons (Apache 2.0) và Twemoji graphics (CC BY 4.0); khi đưa vào sản phẩm cần giữ attribution/license theo asset thực tế [R21–R22]. Không dùng icon/glyph SF Symbols làm asset cross-platform nếu không phù hợp điều khoản; kiểm tra quyền với logo, font, illustration. Chủ dự án cần duyệt mascot và nhận diện trường trước khi phát hành.

### 7.2. Tạo asset với AI nếu sử dụng

AI chỉ tạo **asset rời**, không tạo screenshot UI rồi cắt thành widget. Có thể dùng model ảnh chuyên dụng như Banana hoặc công cụ vector phù hợp trong môi trường Agent, nhưng không giả định công cụ có sẵn hay được phép tiêu credit.

Prompt tham chiếu (asset):

```text
Create a single isolated preschool spot illustration for Hoa Nang / Sunny Garden.
Subject: [smiling sun / sprout / rainbow / reading book].
Soft flat vector, warm cream, butter yellow, peach and sage leaf green.
Rounded silhouettes, simple shapes, minimal detail, no text, no letters,
no logo, no watermarks, no real child likeness, no drop shadow outside bounds.
Transparent background, clean optical padding, one asset only.
For icons: 24x24 viewBox, consistent 2-unit rounded strokes, one semantic color.
For illustrations: 128x128 or 256x256 viewBox; preserve editable vector paths.
```

MUST: raster AI không được đổi đuôi `.svg` để giả vector. Nếu vectorize, kiểm tra và tối ưu path bằng công cụ phù hợp; không nhúng ảnh base64 vào SVG cho icon; loại script/event/external href, kiểm tra viewBox, dimensions, clipping/mask và khả năng render thực tế với renderer Flutter được chọn. Với ảnh thật giữ format raster, không vectorize.

### 7.3. Asset specifications

| Asset | Format | Kích thước / ngân sách đề xuất |
|---|---|---|
| Icon UI | SVG vector | viewBox 24×24; lý tưởng ≤10KB sau tối ưu; 1 màu semantic nếu có thể |
| Spot illustration | SVG hoặc WebP/PNG | viewBox 128/256; lý tưởng ≤100KB vector; raster ≤150KB ở kích thước sử dụng |
| Avatar fallback | SVG hoặc PNG | 48/64dp logical, 1x/2x/3x/4x nếu raster |
| Ảnh hoạt động | WebP/JPEG theo server | thumbnail ~320–480px, full vừa đủ theo viewport; ngân sách thumbnail mục tiêu ≤120KB, điều chỉnh theo chất lượng/mạng |
| App icon Android | Adaptive icon foreground/background, legacy density variants nếu cần | Theo Android launcher guidelines; không đưa text dài lên icon |
| App icon iOS | Asset catalog | Tạo master 1024×1024, export theo yêu cầu Xcode, kiểm tra alpha/quy định hiện hành |
| Splash | Native splash | Thương hiệu tối giản, không animation dài, không che thời gian tải |

Flutter raster resolution-aware [R19]: ví dụ icon 24dp có asset gốc 24×24, `1.5x/` 36×36, `2.0x/` 48×48, `3.0x/` 72×72, `4.0x/` 96×96. Android native density `ldpi/mdpi/hdpi/xhdpi/xxhdpi/xxxhdpi` tương ứng 0.75x/1x/1.5x/2x/3x/4x, `nodpi` không tự scale theo density; chỉ dùng thư mục native khi đó là native resource. Không xuất thủ công mọi icon nếu SVG/Material icon phù hợp. Không upscale ảnh raster nhỏ rồi coi là chất lượng cao.

```text
assets/
  icons/               # SVG hoặc icon pack đã duyệt
  illustrations/       # spot vectors
  images/              # raster app-owned, resolution-aware variants
  branding/            # logo được duyệt, splash, source icon
  fonts/               # Nunito static weights + LICENSE nếu dùng
  licenses/            # nguồn, quyền, attribution
```

Tên file: `snake_case`, ví dụ `activity_meal.svg`, `status_unverified.svg`, `mascot_sun_welcome.svg`. Không đặt thông tin trẻ/PII vào tên file. Manifest asset nên có source URL/author/license, kind, viewBox, intended size, palette, sha256 và trạng thái review. Lưu nguồn editable, script export có thể tái chạy; dùng CI kiểm tra kích thước, decode lỗi, license thiếu, asset trùng, unused asset; không xóa asset đang được tham chiếu.

---

## 8. Component library — thiết kế một lần, dùng đúng mọi nơi

Mỗi component phải có tên Figma, mapping Flutter, semantic tokens, variant, trạng thái, vùng chạm, behavior/semantics và test. Dùng `ThemeData`, `ColorScheme`, `ThemeExtension` khi cần. Chỉ hardcode kích thước thực sự thuộc contract hình học, không rải hex.

| Component | Kích thước/hình dáng | Variant / hành vi |
|---|---|---|
| `HNButton` | min 52h, radius 20/24, 16 text | primary/secondary/outline/text/destructive; enabled/pressed/focus/disabled/loading; không submit trùng |
| `HNIconButton` | icon 20–24, hit ≥48 | tooltip/semantic label, focus, selected/disabled |
| `HNField` | min 52h, radius 16 | label, helper, prefix/suffix có nghĩa, password reveal, error inline, disabled, read-only; autofill hợp lệ |
| `HNSelect` | min 52h | searchable list khi nhiều item, selected rõ, context giữ nguyên; keyboard accessible |
| `HNDatePicker` | native/adaptive | day/date range, timezone trường, min/max theo nghiệp vụ, validation khi bắt đầu > kết thúc |
| `HNChoiceChip` | hit ≥48 dù visual nhỏ | single/multi-select rõ, dùng text + check; không dùng checkbox cho lựa chọn đơn nếu radio phù hợp |
| `HNCheckbox` / `HNRadio` | vùng chạm ≥48 | unchecked/checked/indeterminate/disabled; rõ dấu check; semantics checked; safety check không mặc định true |
| `HNAvatar` | 40/56/64/80 | image/fallback/loading/error; tránh lộ danh tính sai scope |
| `HNChildSwitcher` | avatar 48 + tên/lớp + chevron | chỉ con có quyền; selected, loading, switch failure; clear scoped data |
| `HNClassSwitcher` | tên lớp + ngày + số trẻ | context rõ, đổi lớp khi dirty draft cần giải quyết; không tái dùng roster cũ |
| `HNStatusChip` | radius pill; icon 16 | success/pending/warning/error/unknown; không chỉ màu; label ngắn, wrap khi cần |
| `HNNoticeBanner` | radius 16; icon 20, text 14–16 | info/warning/danger/success; action optional; không tự biến mất cảnh báo nghiêm trọng |
| `HNFeatureTile` | min 84h, radius 20; icon 32–40 | pastel theo category; nhãn tối đa 2 dòng; subtitle tùy chọn; wrap/1 cột ở màn nhỏ |
| `HNMetricCard` | radius 20, số 24–28 | dùng cho staff/tuition; có đơn vị, kỳ và trạng thái; không dùng số 0 khi unknown |
| `HNListRow` | min 56h, radius 16 hoặc divider | leading avatar/icon, title, subtitle, trailing status/chevron; ưu tiên hierarchy không biến mọi dòng thành card lớn |
| `HNActivityCard` | radius 20, icon category, timestamp | title, details, nguồn, media nếu có quyền; draft/published/stale; không suy diễn tình trạng sức khỏe |
| `HNTimeline` | mốc thời gian + trục dọc | nhóm theo ngày, sự kiện mới nhất hoặc chronological theo màn; xác định sort rõ; timezone chuẩn |
| `HNPhotoCard` | 4:3 hoặc 3:2 | loading, error, no consent, fullscreen, caption; bảo mật URL/media |
| `HNAttendanceRow` | min 64h, avatar + tên + status | unmarked/present/late/absent/leave theo API; explicit select; cập nhật theo studentId |
| `HNPickupVerification` | checklist + identity card | independent checks, expiry, mismatch, no vehicle policy; disable submit khi chưa đủ, không optimistic success |
| `HNInvoiceCard` | số tiền + kỳ + trạng thái | unpaid/partial/paid/unknown theo contract; rõ deadline, không suy diễn đối soát |
| `HNChatBubble` | max ~78% content width; radius 16–20 | sent/receiving/sending/failed/unknown; timestamp, retry; giữ nội dung |
| `HNChatComposer` | adaptive multiline, send target ≥48 | draft, typing, disabled, retry; bàn phím và safe area; không hỗ trợ attach nếu backend chưa có |
| `HNNotificationRow` | title, tóm tắt, timestamp | unread/read có icon/chữ/dấu; action/deep link đúng quyền |
| `HNAppBar` | compact/large | back, tiêu đề, action phụ ≤2; không show back tại root |
| `HNBottomNav` | 4–5 mục, icon 24 + label | selected/unselected + unread badge nếu có; giữ tab state đúng scope |
| `HNBottomAction` | sticky + inset | CTA chính, secondary nhẹ khi cần; nội dung cuộn tới cuối |
| `HNBottomSheet` | radius 28 trên | snap/scroll, close, keyboard, drag optional; critical confirm dialog có CTA rõ |
| `HNDialog` | radius 24, max width hợp lý | title + hậu quả + cancel + confirm; destructive không default focus confirm |
| `HNEmptyState` | illustration nhỏ + title + action | true empty/filter empty/permission denied phân biệt |
| `HNSkeleton` | đúng kích thước nội dung | giảm layout shift, không shimmer khi reduce motion, accessible announcement một lần |
| `HNErrorState` / `HNOfflineBanner` | message + retry | offline/stale/forbidden/unknown outcome; không lộ lỗi kỹ thuật nhạy cảm |
| `HNSnackbar` | ngắn, có action khi cần | feedback không quan trọng, không là nguồn duy nhất của cảnh báo P0 |

### 8.1. Quy tắc tương tác dùng chung

- Pressed state nhẹ, focus ring rõ, hover chỉ cho chuột, không yêu cầu hover trên mobile; selected dùng text/icon/outline ngoài màu.
- Khi đang gửi: disable hành động tương đương, spinner + nhãn đang xử lý; không thay đổi vị trí CTA; giữ thông tin đã nhập. Sau lỗi: trạng thái rõ, retry chỉ khi hợp đồng an toàn.
- Nếu thao tác có thể đảo ngược (đánh dấu đã đọc thông thường), có thể optimistic update khi reconcile/rollback được; không optimistic update cho bàn giao, học phí, điểm danh đã chốt hay dị ứng.
- Modal không chồng nhiều lớp, không bắt swipe để thoát. Back với draft dirty: giải thích và cho lưu nháp/bỏ/ở lại khi phù hợp. Hành động nguy hiểm có confirmation đủ thông tin, không cần confirm mọi tác vụ vô hại.
- Chỉ hiển thị nút có chức năng thật. Disabled với lý do hữu ích. Không tạo nút bấm không làm gì, form giả, badge giả hoặc dữ liệu demo trong production.

---

## 9. Điều hướng, kiến trúc thông tin và trải nghiệm theo vai trò

### 9.1. Điều hướng chính đề xuất

Giữ mô hình 4 tab nhất quán với bộ Figma hiện có (có thể bổ sung tab thứ 5 sau nghiên cứu người dùng và review route): `Trang chủ | Tin nhắn | Thông báo | Tài khoản`. Vai trò được xác định từ phiên đã xác thực, không cho tự chọn vai trò để tăng quyền. Tab có icon và nhãn, selected rõ, số chưa đọc từ server hoặc dữ liệu có thể đối soát. Chức năng riêng theo vai trò xuất hiện ở home, không giấu trong menu nhiều tầng. Với màn rộng có thể dùng NavigationRail nhưng giữ cùng semantics.

| Vai trò | Các shortcut chính | Nhóm thứ cấp |
|---|---|---|
| Phụ huynh | Sổ chăm sóc, Điểm danh/Xin nghỉ, Đón bé, Học phí | Hồ sơ bé, thực đơn, người được ủy quyền, góp ý/thay đổi hồ sơ |
| Giáo viên | Điểm danh, Sổ chăm sóc, Bàn giao, Thông báo lớp | Danh sách lớp, dị ứng, nhân sự, chấm công, đơn nghỉ |
| Bảo vệ | Lịch đón tại cổng, Khách ra/vào, Báo sự cố, Ca trực | Lịch sử, hồ sơ xác minh tối thiểu |

Các route chi tiết phải nhận `childId/classId/date/roomId` phù hợp contract, hiển thị scope rõ. Khi chuyển bé/lớp/tài khoản, hủy hoặc bỏ qua response cũ theo generation, clear scoped state/cache, không lộ dữ liệu cũ trên màn mới. Không tin route args là quyền; backend xác minh mỗi yêu cầu. Deep link từ push kiểm tra session và quyền trước khi mở, không chuyển sang hồ sơ khác ngầm.

### 9.2. Home phụ huynh — P01 (layout ưu tiên)

```text
[Avatar / Hoa Nắng]                  [Chuông]
Chào buổi sáng, ba mẹ!
Thứ Ba, 01 tháng 12
[ Avatar bé | Minh Anh — Mầm 1 | Đổi bé > ]
[ ✓ Đã đến trường 07:35 | cập nhật 07:35 ]
Một ngày của bé                        Hôm nay
[ Ăn trưa: ... ]       [ Ngủ: ... ]
[ Sức khỏe: ... (hoặc Chưa cập nhật)     ]
[ Việc cần làm / Cảnh báo quan trọng    ]
Tiện ích
[ Sổ chăm sóc ]        [ Điểm danh ]
[ Đón bé ]             [ Học phí ]
Nhật ký hôm nay (nếu API hỗ trợ)
07:35 • Đến trường
11:15 • Bữa trưa — thông tin đã ghi
... scroll ...
[Trang chủ] [Tin nhắn] [Thông báo] [Tài khoản]
```

- Không lấy ví dụ giờ/sức khỏe ở mockup làm giá trị mặc định. Nếu chưa có bản ghi, trạng thái “Chưa có cập nhật”, không hiển thị dấu kiểm màu xanh.
- Phần trên fold ưu tiên xác định bé + trạng thái + thông tin cần chú ý. Nhật ký dưới fold là cuộn tự nhiên, không nhồi tất cả vào 844px. Không bắt buộc hero có minh họa nếu ảnh/avatar đã đủ.
- Nếu có nhiều con: selector có tên/lớp/avatar; không trộn feed, số học phí hoặc thông báo riêng. Tin chung ghi đối tượng lớp/trường, không giả thuộc riêng bé.
- Không hiển thị chỉ số tăng trưởng, bảng xếp hạng trẻ, điểm số hoặc badge thi đua nếu không có mục tiêu nghiệp vụ và quyền thích hợp.

### 9.3. Home giáo viên — T01

```text
Chào cô/thầy!                         [Chuông]
[Lớp Mầm 1 ▾] [Hôm nay ▾]
[Đã kiểm tra 21/24] [Chờ bàn giao 12]
[Còn 3 bé chưa kiểm tra • Mở danh sách]
[ Cảnh báo dị ứng nếu có quyền ]
Công việc hôm nay
[Điểm danh] [Sổ chăm sóc]
[Bàn giao]  [Thông báo lớp]
[Ca trực / Chấm công / Nhân sự]
Bottom navigation
```

Dùng progress có mẫu số và trạng thái, không chỉ màu; danh sách chưa hoàn tất có thể lọc, giữ ngày/lớp; giáo viên được phép xem đúng trẻ. Batch action phải preview phạm vi, số trẻ và trạng thái, không mặc định có mặt. Điều hướng tới công việc đang dang dở nếu hợp đồng hỗ trợ.

### 9.4. Home bảo vệ — G01

- Header ca trực và cổng; status check-in/check-out thật; lối vào nhanh “Lịch đón”, “Khách ra/vào”. Hiển thị nhiệm vụ ưu tiên và cảnh báo quyền đón. Tránh ảnh trang trí lớn; chỉ thông tin phục vụ cổng trường, không học phí, dị ứng hoặc nhật ký riêng nếu không có nhu cầu/quyền.
- Tìm theo thông tin được phép; không tìm toàn bộ trẻ tùy ý. Dòng danh sách dễ đọc ngoài trời, timestamp rõ, CTA không cạnh nút nguy hiểm.
- Giáo viên/bảo vệ có thể có quyền khác nhau theo backend; không mặc định bảo vệ được xác nhận bàn giao cuối cùng. Nếu quy trình trường quy định bảo vệ chỉ chuyển tiếp, hiển thị đúng hành động “Báo giáo viên”, không “Đã bàn giao”.

---

## 10. Luồng nghiệp vụ và trạng thái an toàn — MUST (P0/P1)

### 10.1. Điểm danh

1. Xác định lớp, ngày, roster đúng scope, tất cả trang cần thiết. Chưa tải đủ phải báo và không chốt thiếu nếu backend yêu cầu đầy đủ.
2. Trạng thái mặc định là chưa kiểm tra nếu server chưa có bản ghi; không tự coi có mặt. Trạng thái thực tế theo contract (có mặt, đến muộn, vắng có phép/không phép...).
3. Chọn từng trẻ hoặc batch có chủ đích; hiển thị danh sách sẽ thay đổi và tổng số. Phân biệt draft/đã lưu/đã chốt; không dùng màu thay text.
4. Preview thống kê và xác nhận trước lưu/chốt khi nghiệp vụ yêu cầu. Không bắt tất cả phải có trạng thái nếu API cho lưu nháp; chỉ cho chốt khi thỏa điều kiện.
5. Khi lưu, khóa edit liên quan hoặc snapshot bất biến; khóa duplicate, không merge kết quả về lớp/ngày khác. Partial success phải nêu rõ từng bản ghi đã lưu/chưa lưu/cần đối soát; không báo thành công toàn bộ.
6. Nếu timeout sau khi gửi, “Chưa rõ kết quả lưu” + đối soát bằng operation ID hợp lệ; không phát sinh thao tác mới chỉ vì bấm retry.

### 10.2. Đón và bàn giao trẻ

- Parent tạo đăng ký cho đúng trẻ, ngày/giờ, người đón đã được ủy quyền; nếu chưa có quyền thì hướng dẫn đúng quy trình trường, không tự thêm người chưa duyệt.
- T13/G06 xác minh theo policy: danh tính/ảnh, phương tiện nếu áp dụng, ủy quyền còn hiệu lực, scope trẻ, thời gian, trạng thái lịch. Mỗi bước độc lập, checkbox mặc định off. “Không áp dụng phương tiện” chỉ khi contract/policy hỗ trợ, có lý do và audit; không coi auto true.
- Mismatch, hết hạn, đã hủy, mất mạng, dữ liệu stale: cảnh báo rõ; khóa xác nhận; chuyển quy trình ngoại lệ có thẩm quyền. Không cho bypass bằng UI.
- T14 preview danh tính và checklist, xác nhận cuối, dùng request snapshot và idempotency theo backend. Chỉ báo “Đã bàn giao” khi server xác nhận; lưu actor, time, event theo backend; thông báo phụ huynh sau thành công thực.
- Không hiển thị thông tin giấy tờ, ảnh xác minh, biển số vượt phạm vi cần thiết; ảnh có quyền, không lưu vào thư viện tự động.
- Trường hợp khẩn cấp hướng dẫn liên hệ người có trách nhiệm theo quy trình đã xác minh; không tạo số điện thoại giả.

### 10.3. Chăm sóc, sức khỏe và dị ứng

- “Đã ghi nhận” khác “Đã công bố”; hiển thị timestamp và nguồn (giáo viên/nhà trường) nếu có. Không đánh giá y tế dựa trên field null. Tránh thông điệp trấn an vô căn cứ.
- `unknown`, `notYetRecorded`, `recorded` và `unavailable` phải phân biệt được; dữ liệu dị ứng lỗi parse không được biến thành “Không có dị ứng”. Cảnh báo dị ứng không bị mascot, ảnh hoặc trạng thái loading che.
- Biểu mẫu giáo viên có trường hợp bỏ trống có chủ đích theo API, validation, draft, xem trước, hủy/sửa theo quyền. Gửi batch chỉ đến đúng đối tượng; không đính kèm ảnh trẻ khác vào sai hồ sơ.
- Không đưa dữ liệu nhạy cảm vào thông báo lớp. Tính năng thuốc, hồ sơ y tế, incident chi tiết chỉ bật khi policy/quyền và backend hỗ trợ; không tự tạo chẩn đoán hoặc chỉ dẫn dùng thuốc.

### 10.4. Học phí

- Tóm tắt theo bé, kỳ, số còn phải đóng, ngày đến hạn, trạng thái. Hóa đơn và biên lai tách riêng; hiển thị số tiền xác thực, khoản thu, giảm trừ và thanh toán theo contract.
- Không dựng QR thanh toán, nút thanh toán online, số tài khoản ngân hàng giả, trạng thái paid giả. Nếu API chỉ đọc hóa đơn, CTA là “Xem hóa đơn” hoặc hướng dẫn liên hệ nhà trường đúng dữ liệu.
- Khi không tải được dữ liệu số tiền, hiển thị “Chưa tải được số tiền” và retry; không hiện `0 ₫` thay cho null. Lịch sử/biên lai có quyền đúng trẻ, không cache lộ giữa phiên.

### 10.5. Tin nhắn và thông báo

- Inbox phân biệt chưa đọc/đã đọc bằng label + icon/dot; chỉ người tham gia có quyền; danh sách phân trang.
- Composer giữ draft theo room/session; gửi dùng trạng thái sending/sent/failed/unknown; retry cùng logical operation khi an toàn; không append tin cũ vào room mới; xử lý scroll anchor khi tải lịch sử.
- Không tuyên bố realtime nếu chỉ polling; hiển thị thời gian cập nhật phù hợp; push/deep link phải kiểm tra quyền và phiên. Chỉ hiển thị typing/read receipt nếu backend hỗ trợ.
- Thông báo quan trọng: loại, thời điểm, đối tượng, hành động. Mark-read idempotent và reconcile; không trừ badge lần hai. Không yêu cầu permission notification ngay ở splash; giải thích giá trị, có từ chối và vào cài đặt sau.
- Lock screen notification mặc định chung chung (ví dụ “Bạn có cập nhật mới từ nhà trường”), không tên/ảnh trẻ, nội dung chăm sóc, học phí hoặc dữ liệu nhạy cảm nếu không có policy rõ ràng.

---

## 11. UI state system — không màn hình nào chỉ có happy path

| State | UI bắt buộc | Quy tắc dữ liệu |
|---|---|---|
| Initial loading | Skeleton theo layout, label accessibility, không chặn toàn app nếu chỉ một section tải | Không bịa số liệu |
| Refreshing | Giữ nội dung đúng scope, indicator nhỏ | Không xóa danh sách vô ích; đánh dấu stale khi cần |
| Content | Nội dung rõ, last updated nếu có ý nghĩa | Server/nguồn hợp lệ |
| Partial | Nội dung có sẵn + lỗi ở section chưa tải | Không coi lỗi một section là tất cả trống |
| True empty | Hình nhỏ, giải thích, CTA hợp lý | Chỉ khi dữ liệu trả về hợp lệ và thật sự trống |
| Filter empty | “Không tìm thấy theo bộ lọc” + bỏ lọc | Không nói chưa có dữ liệu toàn bộ |
| Error | Điều gì lỗi, cách khôi phục, retry nếu an toàn | Không raw stack, token, PII; không lẫn malformed với empty |
| Offline | Banner, timestamp lần đồng bộ, nội dung cache chỉ đúng session/scope nếu được phép | Không xác nhận hành động an toàn offline; không đưa dữ liệu cũ sang phiên mới |
| Forbidden | Thông tin tối thiểu, về trang an toàn | Không làm lộ existence/data trái quyền; không logout bừa với 403 |
| Session expired | Che nội dung nhạy cảm, đăng nhập lại | Cancel/clear theo session; không giữ draft nhạy cảm trái policy |
| Submitting | CTA spinner + giữ form, khóa duplicate | Không coi là success |
| Conflict | Dữ liệu vừa thay đổi, tải lại/so sánh, giữ draft nếu phù hợp | Không ghi đè mù quáng |
| Unknown write | Chưa rõ kết quả, đối soát | Cùng operation ID nếu contract hỗ trợ; không retry mù |
| Success | Xác nhận cụ thể, bước tiếp theo | Chỉ sau server xác nhận hoặc local preference thật đã lưu |
| Permission missing | Rationale, cho phép sau/tiếp tục nếu có thể | Không ép consent; không giả kết quả |

BLoC state phải biểu đạt trạng thái trên theo domain; không ép mọi màn dùng chung enum nếu làm mất ngữ nghĩa. `isLoading/isSuccess` đơn lẻ không đủ cho mutation quan trọng. Dùng immutable state, event scope/generation, `BlocListener` cho side effect, `BlocSelector` cho UI nhỏ; không emit trực tiếp từ widget. Phân biệt đọc dữ liệu và submission để refresh không làm mất draft. Không chuyển Cubit.

---

## 12. Motion, haptic, sound và cảm giác tương tác

Tham chiếu Apple HIG Motion [R20], chọn motion có mục đích. Các số dưới đây là token đề xuất của dự án, không phải thời lượng Apple/Google bắt buộc.

| Interaction | Duration | Curve / behavior |
|---|---:|---|
| Pressed/opacity | 80–120ms | easeOut, scale rất nhẹ 0.98 nếu phù hợp; không thu hit target |
| Tab / chip selection | 120–180ms | easeOutCubic, không làm giật vị trí item |
| Card expand/collapse | 180–240ms | easeInOut, preserve context |
| Screen transition | 200–300ms | native/adaptive, back đúng gesture; không zoom toàn màn |
| Bottom sheet / modal | 220–320ms | hệ thống hoặc spring giảm bounce |
| Success feedback | 180–300ms | icon fade/check; không delay điều hướng, không confetti ở nghiệp vụ an toàn |
| Loading | skeleton tĩnh hoặc shimmer nhẹ | tôn trọng reduce motion; không animation vô tận khi lỗi |

- `MediaQuery.disableAnimations`/accessible navigation và platform settings được tôn trọng; khi giảm chuyển động, dùng fade ngắn hoặc không animation, giữ feedback text/semantics.
- Haptic nhẹ cho chọn/confirm phù hợp, tôn trọng thiết bị và setting; không rung mọi lần nhập/chạm, không dùng làm tín hiệu duy nhất. Âm thanh mặc định không tự phát.
- Không autoplay video âm thanh, không parallax nhiều lớp, không lottie nặng làm nghẽn scroll, không speed-ramp/orbit. Profile frame time trên thiết bị thật; mục tiêu 60Hz ~16.7ms/frame, 120Hz ~8.3ms/frame theo refresh rate, không tuyên bố đạt khi chưa đo.

## 13. Accessibility, privacy và inclusive UX

**Mục tiêu:** WCAG 2.2 AA các tiêu chí có liên quan, Apple HIG và Android accessibility, Flutter accessibility testing [R12–R16, R23]. Đây là kế hoạch và acceptance gates, không phải chứng nhận tuân thủ pháp luật.

- TalkBack/VoiceOver: mỗi hành động có accessible name/role/value/state; thứ tự đọc theo hierarchy; không đọc icon trang trí; label ảnh có ý nghĩa nhưng không lộ dữ liệu không cần thiết. Focus rõ, trap focus trong dialog phù hợp, restore focus về nút gọi khi đóng.
- Text scale: kiểm 100%, 130%, 150%, 200% hoặc cỡ lớn OS. Không crop/wrap sai số tiền, ngày, tên; layout đổi sang 1 cột khi cần. Không khóa orientation tùy tiện nếu app hỗ trợ được.
- Touch target ≥48×48; khoảng cách hit đủ, không overlap, không đặt destructive cạnh primary không có phân cách. Hành động swipe có phương án nút; không chỉ gesture/long press để phát hiện chức năng chính.
- Contrast: kiểm cặp màu trong mọi theme/state, trên ảnh và dưới ánh nắng; label và icon cùng trạng thái. Focus ring và selected không chỉ phụ thuộc màu; không animation nhấp nháy.
- Không tự thu thập ảnh/số điện thoại ngoài mục đích, không lưu ảnh/PII vào log, analytics, screenshot test, crash report hoặc tên file. Dùng dữ liệu synthetic cho Figma và QA.
- Kiểm tra phân quyền server cho mọi resource. UI chỉ hỗ trợ giảm rủi ro; ẩn nút không phải bảo mật. Khóa nội dung nhạy cảm khi logout, chuyển scope, app background theo policy; hạn chế preview app switcher nếu phù hợp nền tảng. Không khẳng định chặn screenshot tuyệt đối trên mọi OS.
- Media: authorization, URL có thời hạn nếu backend hỗ trợ, consent/retention theo chính sách trường, không tự share/download ảnh trẻ. Có cách xem/cập nhật quyền và liên hệ nhà trường khi phù hợp.
- Không làm trẻ bị so sánh hoặc gắn nhãn tiêu cực. Mô tả sự kiện quan sát được, không suy diễn hành vi hay chẩn đoán. Không dùng bảng xếp hạng bé, streak, reward gamification gây áp lực.

---
## 14. Screen contract — danh mục 69 màn hình

Mỗi dòng dưới đây là đặc tả UI/UX mục tiêu của frame đã tạo trong Figma, không phải bằng chứng mọi route hoặc API đã triển khai. Agent MUST lập bảng mapping `screenId → route → role → feature → API → component → test` theo HEAD thực tế. Không tự thêm endpoint hoặc thông tin giả để đáp ứng mẫu. Màn không có backend/role phù hợp được đánh dấu `BLOCKED_EXTERNAL` hoặc `NOT_APPLICABLE` có giải trình; không hiển thị nút giả trong production. Mỗi màn phải có UI state phù hợp §11, dark/light nếu hỗ trợ và semantics. P0 áp dụng cho lỗi chặn an toàn, không phải tất cả trang được đánh P0 đều đang có lỗi.

### 14.1. Authentication & Account — 6

| ID | Màn hình | Nội dung/bố cục bắt buộc | Hành động và tiêu chí riêng |
|---|---|---|---|
| A01 | Chào mừng | Logo đã duyệt, mascot nắng/mầm cây, lời chào ngắn, 1 illustration chủ đạo | Bắt đầu → đăng nhập; có thể bỏ qua onboarding; không ép cấp quyền; P1 |
| A02 | Đăng nhập | Nhận diện Hoa Nắng, tên đăng nhập, mật khẩu, reveal, helper, form nhìn thấy khi bàn phím mở | Đăng nhập; autofill hợp lệ; lỗi chung không tiết lộ account; không demo login production; P0 |
| A03 | Quên mật khẩu | Hướng dẫn hỗ trợ theo quy trình trường; trường nhập đúng contract | Gửi yêu cầu nếu API hỗ trợ; nếu không, liên hệ thật; không giả OTP gửi thành công; P0 |
| A04 | Đổi mật khẩu | Mật khẩu hiện tại/mới/xác nhận; quy tắc từ backend, show/hide | Lưu; validation, lỗi server; phiên cũ xử lý theo hợp đồng; P0 |
| A05 | Tài khoản | Avatar, vai trò đã xác thực, thông tin cá nhân tối thiểu, settings, hỗ trợ | Mở đúng tính năng theo quyền; đăng xuất có xác nhận nếu cần; không đổi vai trò tự do; P0 |
| A06 | Hết phiên | Nội dung riêng đã che, giải thích ngắn, CTA duy nhất | Đăng nhập lại; cancel request/cache scope cũ; không lộ dữ liệu bé; P0 |

### 14.2. Parent experience — 18

| ID | Màn hình | Nội dung/bố cục bắt buộc | Hành động và tiêu chí riêng |
|---|---|---|---|
| P01 | Trang chủ | Greeting, child switcher, trạng thái đến/về, ăn/ngủ/chăm sóc, việc cần làm, shortcut pastel, feed nếu hỗ trợ | Đổi bé; mở tác vụ ≤2 chạm; unknown rõ; không fake health/feed; P0 |
| P02 | Chọn học sinh | Danh sách con được liên kết, avatar/tên/lớp, selected rõ | Chọn và chuyển scope; không tải/lộ bé ngoài quyền; P0 |
| P03 | Hồ sơ bé | Avatar, tên, mã/lớp khi được phép, thông tin cơ bản, sức khỏe, người đón | Xem/yêu cầu sửa; ẩn trường trái quyền; không cho sửa trực tiếp dữ liệu chính thức nếu chỉ có request; P0 |
| P04 | Điểm danh | Bộ lọc ngày/tháng, thống kê đúng mẫu số, timeline/list giờ vào ra | Xem ngày, mở xin nghỉ; trạng thái rõ; phân trang và timezone; P0 |
| P05 | Đơn xin nghỉ | Danh sách ngày, lý do rút gọn, pending/approved/rejected/cancelled theo API | Tạo đơn, xem trạng thái; không tự coi đã duyệt; P1 |
| P06 | Tạo đơn xin nghỉ | Bé, date range, lý do, ghi chú | Validation ngày; giữ draft; gửi đúng người nhận; chống duplicate; P1 |
| P07 | Sổ chăm sóc | Ngày, nhóm ăn/ngủ/hoạt động/sức khỏe, timeline, thời điểm ghi và trạng thái báo cáo | Đổi ngày; chưa cập nhật khác bình thường; hình ảnh theo quyền; P0 |
| P08 | Thực đơn tuần | Tuần/ngày, meal cards, thành phần nếu có dữ liệu, lưu ý dị ứng | Đổi ngày/tuần; không suy diễn thành phần/dị ứng; thông báo unavailable khi tải lỗi; P0 |
| P09 | Lịch đón | Bé/ngày, đăng ký hiện tại, status + lịch sử | Đăng ký mới/xem chi tiết; chỉ đã bàn giao khi server xác nhận; P0 |
| P10 | Đăng ký đón | Bé, ngày/giờ, danh sách người đón đang được ủy quyền, ghi chú | Chọn người thật; xác thực scope/expiry; gửi idempotent nếu hỗ trợ; P0 |
| P11 | Chi tiết lịch đón | Mã lịch, bé, người đón, giờ, trạng thái, điều kiện hủy | Hủy/sửa chỉ đúng trạng thái và quyền; confirmation; không lộ dữ liệu nhạy cảm; P0 |
| P12 | Người được ủy quyền | Danh sách người được phép, quan hệ thực tế, trạng thái hiệu lực | Yêu cầu cập nhật theo policy; không tự cấp quyền khi chưa duyệt; P0 |
| P13 | Học phí | Số còn phải đóng, kỳ, deadline, list hóa đơn + trạng thái | Xem hóa đơn; unknown không thành 0; scope bé rõ; P0 |
| P14 | Chi tiết hóa đơn | Khoản thu, giảm trừ, đã đóng, còn phải đóng, trạng thái đối soát | Xem thanh toán theo contract; không tạo QR hoặc phương thức giả; P0 |
| P15 | Biên lai | Mã, kỳ, số tiền, ngày, status xác nhận, đơn vị phát hành | Xem/tải nếu được phép; secure media; không lộ cache liên phiên; P0 |
| P16 | Chỉnh sửa hồ sơ | Field cần đổi, thông tin hiện tại/mới, lý do | Gửi request có preview; rõ chưa cập nhật chính thức; P1 |
| P17 | Góp ý | Chủ đề, tiêu đề, nội dung, phạm vi người nhận | Gửi; draft, xác nhận đúng quyền; không hứa ẩn danh nếu không được hỗ trợ; P1 |
| P18 | Đánh giá giáo viên | Đối tượng, tiêu chí thang điểm, nhận xét riêng, chính sách | Chỉ bật nếu feedback contract hỗ trợ; không công khai xếp hạng; P1 |

### 14.3. Teacher experience — 18

| ID | Màn hình | Nội dung/bố cục bắt buộc | Hành động và tiêu chí riêng |
|---|---|---|---|
| T01 | Trang chủ giáo viên | Lớp/ngày, tiến độ đã kiểm tra, việc còn lại, cảnh báo có quyền, shortcut | Chọn lớp/ngày; mở danh sách; không reuse roster sai scope; P0 |
| T02 | Lớp phụ trách | Lớp được giao, số trẻ đúng dữ liệu, phân loại vai trò/phân công | Chọn lớp; rõ quyền; cảnh báo draft dirty nếu cần; P0 |
| T03 | Chi tiết lớp | Lớp/ngày, tổng số, tiến độ, lối vào danh sách/dinh dưỡng/thông báo | Mở tác vụ đúng lớp; tránh chỉ số giả; P1 |
| T04 | Danh sách học sinh | Search/filter, avatar/tên/mã tối thiểu, danh sách lazy/paginated | Tìm/mở hồ sơ; không bỏ roster ngoài trang đầu; P0 |
| T05 | Chi tiết học sinh | Hồ sơ cần thiết, cảnh báo dị ứng đã xác thực, người đón, ghi chú được phép | Mở thông tin/sửa ghi chú theo quyền; unknown ≠ an toàn; P0 |
| T06 | Điểm danh lớp | Lớp/ngày cố định scope, counters, filter chưa kiểm tra, row lựa chọn rõ | Explicit state; không default present; draft/chốt theo contract; P0 |
| T07 | Xác nhận điểm danh | Tổng trạng thái, danh sách thay đổi, số chưa kiểm tra, preview | Lưu/chốt đúng điều kiện; snapshot, duplicate protection, partial success; P0 |
| T08 | Sổ chăm sóc lớp | Ngày/lớp, progress theo trẻ, bộ lọc chưa cập nhật, danh sách | Chọn bé hoặc batch được phép; draft giữ đúng scope; P0 |
| T09 | Cập nhật chăm sóc | Ăn/ngủ/sức khỏe/hoạt động/nhận xét; trạng thái bản nháp | Xem trước/lưu/công bố theo API; không tự chọn tình trạng ổn định; P0 |
| T10 | Thông báo lớp | Lớp/ngày, tiêu đề, trạng thái và thời điểm, list phân trang | Xem/tạo; đúng audience; không lộ thông tin riêng của trẻ; P1 |
| T11 | Tạo thông báo | Audience rõ, tiêu đề/nội dung, preview, cảnh báo privacy | Xác nhận người nhận, gửi; chống trùng và phân quyền; P0 |
| T12 | Danh sách bàn giao | Lớp/ngày, lọc chờ/đã giao/hủy, giờ và trạng thái | Chọn lịch; đúng trẻ/ủy quyền; stale state phải refresh; P0 |
| T13 | Kiểm tra người đón | Identity, ảnh/phương tiện theo policy, checklist độc lập mặc định off | Kiểm tra từng mục, mismatch/expired/offline khóa tiếp; P0 |
| T14 | Xác nhận bàn giao | Preview bé/người đón/lịch/checklist, ghi chú, hậu quả xác nhận | Confirm cuối chỉ khi đủ; server xác minh lại; không optimistic success; P0 |
| T15 | Cảnh báo dị ứng | Alert thật, tên bé theo quyền, thực phẩm/lưu ý từ hồ sơ, thời điểm | Mở chi tiết; lỗi tải hiển thị unavailable; không tư vấn y tế tự động; P0 |
| T16 | Chấm công cá nhân | Ca, thời điểm vào/ra, tổng theo kỳ và lịch sử | Bắt đầu/kết thúc ca theo hợp đồng; server time; không giả ca hiện tại; P1 |
| T17 | Đơn nghỉ nhân sự | Danh sách ngày/lý do/trạng thái; chỉ cá nhân có quyền | Tạo đơn nếu API hỗ trợ; giữ draft, trạng thái duyệt thật; P1 |
| T18 | Phiếu lương | Kỳ lương, trạng thái công bố, thông tin riêng tối thiểu | Mở phiếu nếu có quyền và backend; không suy diễn lương, không lộ thông báo; P0 |

### 14.4. Guard experience — 8

| ID | Màn hình | Nội dung/bố cục bắt buộc | Hành động và tiêu chí riêng |
|---|---|---|---|
| G01 | Cổng trường | Ca/cổng, khách đang ở, lịch đón, cảnh báo, 4 shortcut rõ | Mở tác vụ nhanh, ít trang trí, chữ đọc được ngoài trời; P0 |
| G02 | Khách ra vào | Filter theo trạng thái/ngày, tên hoặc mã tối thiểu, giờ, mục đích | Tìm/đăng ký; dữ liệu phân trang; không tiết lộ PII thừa; P1 |
| G03 | Đăng ký khách | Họ tên/mục đích/người tiếp nhận, liên hệ khi cần theo policy | Xác nhận vào; validation và chống duplicate; P1 |
| G04 | Khách ra cổng | Bản ghi vào, thông tin xác minh, giờ ra, ghi chú | Xác nhận đúng bản ghi; không auto check; P1 |
| G05 | Lịch đón tại cổng | Ngày/cổng, lịch dự kiến, scope tối thiểu, trạng thái xác minh | Mở kiểm tra; chỉ hiển thị quyền được phép; P0 |
| G06 | Kiểm tra quyền đón | Bé/người đón, thời gian, trạng thái ủy quyền, kiểm tra độc lập | Chuyển giáo viên hoặc xác nhận theo role contract; không giả handover; P0 |
| G07 | Báo cáo sự cố | Loại/mức độ/vị trí/mô tả, hướng dẫn khẩn cấp đã xác minh | Gửi báo cáo nếu có API; liên hệ quy trình thật; không chặn khẩn cấp bằng loading; P0 |
| G08 | Chấm công bảo vệ | Ca, trạng thái, timestamp, lịch sử | Bắt đầu/kết thúc ca theo contract; đối soát khi mất mạng; P1 |

### 14.5. Communication — 6

| ID | Màn hình | Nội dung/bố cục bắt buộc | Hành động và tiêu chí riêng |
|---|---|---|---|
| M01 | Tin nhắn | Search, unread filter, avatar, tên, preview tối thiểu, timestamp | Mở room, pagination; unread từ dữ liệu xác thực; P1 |
| M02 | Hội thoại | Header đối tượng, timeline bubble, ngày, trạng thái gửi, composer | Gửi/giữ draft, tải lịch sử, đúng room; keyboard safe; P0 |
| M03 | Tin nhắn mới | Danh sách liên hệ có quyền, search, scope rõ | Chọn người nhận; không cho nhắn người ngoài quyền; P0 |
| M04 | Tin nhắn gửi lỗi | Bubble lỗi, draft còn nguyên, retry rõ | Retry đúng logical operation; nếu unknown thì đối soát trước; P1 |
| M05 | Thông báo | Unread/read, filter, time, nội dung chung/riêng, loại ưu tiên | Mark read idempotent, pagination, badge reconcile; P1 |
| M06 | Chi tiết thông báo | Tiêu đề, nguồn, ngày, đối tượng, nội dung/CTA hợp lệ | Đánh dấu đã đọc/mở deep link; xác minh quyền; P0 |

### 14.6. Settings & Accessibility — 5

| ID | Màn hình | Nội dung/bố cục bắt buộc | Hành động và tiêu chí riêng |
|---|---|---|---|
| S01 | Cài đặt | Nhóm giao diện, ngôn ngữ, trợ năng, thông báo, privacy, phiên bản | Mở tùy chọn đã triển khai; không có toggle giả; P1 |
| S02 | Giao diện | Theo hệ thống/sáng/tối dạng radio, preview, mô tả | Áp dụng thật, persist theme; không giả Dark nếu chưa hoàn tất; P1 |
| S03 | Trợ năng | Cỡ chữ OS, giảm chuyển động, tăng tương phản nếu có, preview | Tôn trọng text scaling/OS; không override toàn cục; P0 |
| S04 | Ngôn ngữ | Danh sách locale hỗ trợ, selected, giải thích nội dung gốc | Đổi locale và persist, không cắt nội dung; P1 |
| S05 | Quyền riêng tư | Permission, preview thông báo, dữ liệu thiết bị, chính sách, logout | Tôn trọng revoke, purge cache theo policy, link chính sách thật; P0 |

### 14.7. System states — 8

| ID | Màn hình | Nội dung/bố cục bắt buộc | Hành động và tiêu chí riêng |
|---|---|---|---|
| E01 | Đang tải | Skeleton tương ứng nội dung, accessible label | Không khóa app vô thời hạn, timeout/error rõ; P1 |
| E02 | Chưa có dữ liệu | Spot illustration nhỏ, giải thích đúng phạm vi | Tải lại/xóa lọc; không nhầm malformed response; P0 |
| E03 | Mất kết nối | Banner offline, timestamp, giới hạn tác vụ quan trọng | Kết nối lại; không handover offline, cache đúng session; P0 |
| E04 | Không tải được | Error ngắn, hướng phục hồi, support code không PII nếu có | Retry an toàn, không expose stack/token; P0 |
| E05 | Không có quyền | Thông tin tối thiểu, không hiển thị nội dung nhạy cảm | Về trang an toàn, xác thực session theo API; P0 |
| E06 | Dữ liệu thay đổi | Conflict, dữ liệu mới vs draft khi có quyền | Tải/so sánh, không overwrite mù quáng; P0 |
| E07 | Chưa rõ kết quả lưu | Unknown result, hướng dẫn không gửi trùng | Kiểm tra kết quả/đối soát; không mặc định retry new key; P0 |
| E08 | Đã lưu thành công | Trạng thái và bản ghi cụ thể, timestamp nếu có | Quay lại danh sách; chỉ success khi có bằng chứng; P0 |

**Bổ sung variant (không tính vào 69 màn chính):** input error, long name, missing avatar, list >100, no permission, refresh/partial, 200% text scale, narrow display, dark mode, keyboard open, empty filter, timeout, double tap, stale request, child/class switch, unauthorized deep link, no vehicle theo policy, allergy unavailable. Mỗi variant có case ID trong test matrix.

---

## 15. Figma — cấu trúc, handoff và QA thiết kế

### 15.1. Tổ chức file

Giữ nguyên file và ID frame hiện có khi cập nhật; không xóa màn cũ hoặc tạo hàng loạt bản trùng nếu không được yêu cầu. Nếu cần bản so sánh, dùng page/frame archive có version và ghi chú; không làm lộn xộn canvas. Mô hình trang đích có thể dùng page hoặc section nếu Starter giới hạn số page:

```text
00 / Foundations & Tokens
01 / Components & States
02 / Authentication — A01–A06
03 / Parent — P01–P18
04 / Teacher — T01–T18
05 / Guard — G01–G08
06 / Communication — M01–M06
07 / Settings — S01–S05
08 / System States — E01–E08
09 / Responsive & Accessibility
10 / Prototype & Handoff
99 / Archive (optional)
```

- Frame naming: `P01 / Parent Home / Light / 390`, `T13 / Pickup Verification / Unverified / Light`; thống nhất ID và route map. 69 màn là màn chính, trạng thái/variant có thể nằm bên cạnh hoặc component variants.
- Auto Layout: dùng fill/hug/fixed hợp lý, nested layout theo section, component instance có text property/icon swap/boolean; không flatten toàn UI thành PNG, không đặt ảnh screenshot làm nền.
- Variables: primitive → semantic → component nếu cần; light/dark modes tương ứng token code. Text styles, effect styles, size/spacing. Nếu plan Figma không hỗ trợ số mode/library cần thiết, duy trì mapping trong repo và ghi rõ giới hạn; không giả đã tạo mode.
- Icon và illustration nguồn SVG editable; alt/description/handoff note cho asset; variant theo category và semantic status, tránh copy nhiều component tương đương. Không thiết kế màu sắc khác code mà không cập nhật token.
- Dùng prototype cho flow A02→role landing, P01→P02/P07/P10/P13, T01→T06→T07, T12→T13→T14, G01→G05→G06, M01→M02→M04, S01→S02/S03. Prototype có branch lỗi, back/cancel và route scope; chỉ minh họa interaction, không phải bảo mật thật.
- Dùng dữ liệu synthetic: tên bé giả, tên lớp giả, ảnh placeholder, số tiền minh họa, không upload dữ liệu thật của trường vào Figma hoặc công cụ AI.
- QA phải chụp đại diện từng loại màn và kiểm tra 69 màn: typography, align, clipping, contrast, state, content flow, icon, focus/target và asset license. Kiểm thử prototype trên điện thoại nếu có; không gọi ảnh preview là app chạy thật.

### 15.2. Redesign Figma hiện tại (ưu tiên)

1. Kiểm tra file `cj1rfyFMwpJ1auxl0vSZbf` và visual kit `12:999`; giữ 69 frame hiện tại. Bản trước đã đổi theme và font, thêm 12 feature cards, 8 icon nav components và 4 vector illustrations; chưa xác nhận việc thay bố cục chính do Figma MCP Starter báo giới hạn lượt thao tác.
2. Làm lại A01/A02, P01/P07, T01/T06/T13/T14, G01/G06 trước. So sánh hình ảnh thực với quy chuẩn; duyệt hướng mỹ thuật bằng 5–10 màn đại diện, không tự tuyên bố duyệt.
3. Dùng component mới thực sự thay thẻ chữ cũ, không chỉ đổi màu. Cải tiến timeline và avatar/illustration; gắn icon phù hợp thay text-only navigation. Bố cục bảo vệ ưu tiên công việc.
4. Áp dụng toàn bộ 69 frame theo §14, thêm variant trọng yếu, dark mode (nếu làm được), prototype, responsive. Kiểm tra từng màn không tràn cột, label, CTA và trạng thái. Không áp dụng hình minh họa vào cảnh báo an toàn một cách thiếu cân nhắc.
5. Nếu MCP hết quota, báo `BLOCKED_EXTERNAL: FIGMA_MCP_RATE_LIMIT`; không tìm cách vượt giới hạn. Tiếp tục triển khai tài liệu, token, widget, test hoặc script hợp lệ để chủ dự án chạy khi có quyền; không tuyên bố Figma đã chỉnh nếu tool thất bại.

## 16. Flutter implementation contract

### 16.1. Nguyên tắc kiến trúc

- Giữ nguyên Clean Architecture + Full BLoC (no Cubit). Đọc AGENTS.md, theme, router, DI, module docs, API contract, test và trạng thái working tree trước khi code. Cấu trúc đề xuất bên dưới phải map vào cấu trúc hiện có, không tự rewrite toàn repo.
- Presentation: `Page` lo orchestration/route và binding BLoC; `Form` lo input và action; `Widgets` lo reusable view; BLoC nhận event và emit immutable state. Domain không import Flutter/UI; Data mapping schema/error, không trả success/empty giả. Không gọi API trực tiếp từ widget. Không tạo business logic trong design tokens.
- Giữ theme tập trung tại `lib/core/theme/` hoặc vị trí theme thực tế; source đã rà soát có `app_colors.dart`, `app_text_styles.dart`, `lib/app/theme/`. Không tạo theme song song rồi bỏ theme cũ. Dùng migration tương thích và thay từng component.

```text
lib/
  core/
    theme/                     # cập nhật nơi đã có: colors, typography, tokens, ThemeExtension
    ui/                        # shared widgets nếu phù hợp cấu trúc hiện tại
      components/             # HNButton, HNField, HNStatusChip, HNFeatureTile...
      states/                 # loading, empty, error, offline, permission
      layout/                 # shell, safe areas, adaptive layout
  features/
    <feature>/
      data/                    # data source, model, repository impl
      domain/                  # entity, repository, use case theo kiến trúc repo
      presentation/
        bloc/
        pages/
        forms/
        widgets/
  l10n/                        # ARB, localization
assets/                        # xem §7
test/                          # unit, widget, golden, semantics
integration_test/              # E2E flows, staging hoặc test fixtures được cấp phép
```

### 16.2. Token implementation mẫu (minh họa, không phải code đã build)

```dart
import 'package:flutter/material.dart';

abstract final class HNSpacing {
  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 16.0;
  static const gutter = 20.0, xl = 24.0, xxl = 32.0;
  static const touch = 48.0;
}

abstract final class HNRadius {
  static const row = 16.0, card = 20.0, hero = 24.0, sheet = 28.0;
}

abstract final class HNMotion {
  static const press = Duration(milliseconds: 100);
  static const standard = Duration(milliseconds: 200);
  static const sheet = Duration(milliseconds: 280);
}

const hnLightBase = ColorScheme.light(
  primary: Color(0xFFB54D28), onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFFCE6D7), onPrimaryContainer: Color(0xFFA34C2E),
  secondary: Color(0xFF32654A), onSecondary: Color(0xFFFFFFFF),
  surface: Color(0xFFFFFFFF), onSurface: Color(0xFF28382F),
  onSurfaceVariant: Color(0xFF626E60), outline: Color(0xFF8A9283),
  error: Color(0xFFAD3C40), onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFFCE6E3), onErrorContainer: Color(0xFFAD3C40),
);

const hnDarkBase = ColorScheme.dark(
  primary: Color(0xFFF7B66F), onPrimary: Color(0xFF342116),
  primaryContainer: Color(0xFF573525), onPrimaryContainer: Color(0xFFFFE0C5),
  secondary: Color(0xFFB2DCAC), onSecondary: Color(0xFF202A23),
  surface: Color(0xFF303D34), onSurface: Color(0xFFFFF8EB),
  onSurfaceVariant: Color(0xFFD4E6CE), outline: Color(0xFF9DAE98),
  error: Color(0xFFFFD4D3), onError: Color(0xFF542C31),
  errorContainer: Color(0xFF542C31), onErrorContainer: Color(0xFFFFD4D3),
);
```

Đây chỉ là base `ColorScheme`, MUST xác định mọi cặp Material 3 dùng thật (secondary/tertiary containers, surfaceContainer levels, inverse, tint, selected/disabled, focus, overlays) trước khi phát hành, không để default ngẫu nhiên gây lệch brand hoặc contrast. Dùng `ThemeExtension` cho status/category/bg; hỗ trợ `copyWith`, `lerp`, light/dark. `ThemeData` dùng `colorScheme`, `textTheme`, `fontFamily: 'Nunito'` sau khi bundle font đúng, scaffold bg theo token; component themes cho input, button, chip, nav, sheet, dialog. Dùng test cho mapping token. Không áp dụng code mẫu nguyên xi nếu SDK hiện tại khác; xác minh bằng `flutter analyze` và test.

### 16.3. Workflow design-to-code

1. Inventory 15 phân hệ, routes, BLoCs, endpoints; ghi baseline SHA, branch, status, ảnh chạy local/test fixture nếu build được.
2. Token source of truth: tài liệu + `design-system/tokens.json` đề xuất; Figma semantic variable và Dart tokens đồng bộ qua script kiểm tra. Nếu `design-system/hoa-nang-mobile/MASTER.md` tồn tại, cập nhật/ghi bản kế thừa, không giữ hai chuẩn mâu thuẫn. Không đưa token generated chứa bí mật.
3. Xây shared components và stories/test gallery trong debug/test, không đưa demo auth hoặc dữ liệu giả vào production; visual review với owner.
4. Migrate theo role và luồng critical. Mỗi feature commit nhỏ, kiểm tra behavior cũ và thay đổi UI; không đổi API backend chỉ để đẹp, không phá deep link/route.
5. L10n, accessibility, dark, responsive, state variants. Không force text scale; không fixed-height labels; focus và keyboard traversal.
6. Kiểm thử và fix; cập nhật Figma ↔ Flutter mapping; ghi rõ phần chưa triển khai.

### 16.4. Hiệu năng và mạng

- `ListView.builder`/sliver và pagination; ảnh thumbnail decode theo kích thước hiển thị, không tải tất cả ảnh full. Có placeholder ổn định, cache hợp lệ theo auth scope và policy; cancel stale loads. Không cache học phí, ảnh xác minh hoặc hồ sơ nhạy cảm tùy tiện.
- Rebuild scoped bằng selector/const; tránh animation toàn cây, intrinsic layout nặng trong list; dispose controller, focus node, subscription. Dùng profile mode và Flutter DevTools để đo frame/memory; không tối ưu mù.
- Ngân sách nội bộ đề xuất: first useful content ≤2.5s trung vị và ≤5s p90 trên thiết bị test tầm trung/mạng ổn định với staging tương đương; p95 build+raster trong khả năng refresh rate của thiết bị với kịch bản scroll đại diện; không crash/jank rõ rệt hoặc tăng bộ nhớ bất thường khi chuyển scope nhiều lần. Ghi cấu hình, sample count, network, baseline; không coi số này là SLA nếu chưa đo và thống nhất.
- Khi offline: hiển thị trạng thái cache chính xác, retry/cancel và đối soát; không queue hành động bàn giao/điểm danh chốt một cách mù quáng. Không để loading vô hạn.

---

## 17. QA, usability, release gate và đánh giá

### 17.1. Ma trận kiểm thử bắt buộc

| Test ID | Kịch bản | Kỳ vọng |
|---|---|---|
| UI-T01 | 69 màn chính ở 390×844 | Đúng ID, title, state, scope; không clip/overflow; không CTA giả |
| UI-T02 | 320/360/430dp, landscape, tablet ≥600dp | Không overflow; responsive/adaptive, vùng chạm không co; scroll tới cuối |
| UI-T03 | Text scale 1.0/1.3/1.5/2.0 và tên Việt dài | Không cắt dữ liệu quan trọng; wrap, 1 cột khi cần; dấu tiếng Việt đúng |
| UI-T04 | Light/Dark/System và đổi theme runtime | Màu semantic đúng; contrast, ảnh/asset không đảo màu tùy tiện |
| UI-T05 | TalkBack/VoiceOver | Role, tên, trạng thái, focus/order, dialog/back; icon trang trí không đọc dư |
| UI-T06 | Vùng chạm/keyboard | ≥48dp, focus rõ; bàn phím không che field/CTA; submit không trùng |
| UI-T07 | Loading/empty/filter/error/partial | Không data giả, retry đúng phạm vi, malformed ≠ empty |
| UI-T08 | Offline và response cũ sau logout | Không lộ dữ liệu, không success giả, yêu cầu cũ bị bỏ |
| UI-T09 | Chuyển 2 bé liên tục khi request đang chạy | Chỉ bé mới có dữ liệu; không trộn cache/hóa đơn/chat |
| UI-T10 | Chuyển lớp/ngày trong khi điểm danh/lưu | Không dùng roster cũ; snapshot; stale response bị bỏ |
| UI-T11 | Roster nhiều trang, chưa kiểm tra | Không default present, không chốt khi điều kiện chưa đủ; không mất trẻ |
| UI-T12 | Điểm danh partial success/timeout | Hiển thị chính xác phần đã lưu/chưa lưu/unknown; đối soát trước retry |
| UI-T13 | Đón trẻ chưa kiểm tra, sai người, hết hạn, đã hủy | CTA khóa, server từ chối; không có đường UI xác nhận mù |
| UI-T14 | Đón trẻ đã kiểm tra từng mục | Confirmation rõ, đúng scope, server success mới hiển thị hoàn tất |
| UI-T15 | Bàn giao mất mạng/timeout/double tap | Không tạo sự kiện trùng; unknown → reconcile; không handover offline |
| UI-T16 | Dị ứng null, schema sai, timeout | Không hiển thị không dị ứng/bình thường; báo thiếu dữ liệu |
| UI-T17 | Học phí thiếu số, malformed, khác bé | Không zero giả, không trả tiền giả, quyền đúng scope |
| UI-T18 | Chat gửi thất bại, chuyển room giữa send | Giữ draft, retry đúng ID, không append nhầm room |
| UI-T19 | Mark read nhiều lần, phân trang notifications | Badge/count chính xác, không âm, không mất bản ghi |
| UI-T20 | Deep link trái quyền/expired session | Không mở dữ liệu; route an toàn và xác minh quyền |
| UI-T21 | Permission từ chối và revoke | Không ép cấp quyền; giải thích; app còn dùng được phần không phụ thuộc |
| UI-T22 | Reduce motion, haptic off | Không animation dư, không mất feedback semantic |
| UI-T23 | Asset lỗi, mất avatar, ảnh lớn | Placeholder đúng; UI không giật; không ảnh sai scope |
| UI-T24 | Log/screenshot/test fixtures/privacy | Không PII, token, ảnh trẻ thật; production không có demo sandbox |
| UI-T25 | Back/đổi tab khi draft dirty | Không mất nội dung vô ý; giải quyết draft theo policy |
| UI-T26 | Golden và font Nunito | Font được bundle/render đúng; screenshot ổn định; không chấp nhận visual diff chưa review |
| UI-T27 | Profile scroll 100+ rows/ảnh, mạng chậm | Có số liệu frame, memory, network; không crash; pagination/cancel |
| UI-T28 | Android/iOS release | Kiểm tra safe area/status bar, permission, dark, font, ký release thật, thiết bị thật |
| UI-T29 | Usability phụ huynh/giáo viên/bảo vệ | Hoàn thành kịch bản dưới đây; ghi lỗi/thời gian/tỷ lệ, không tự bịa kết quả |

**Kịch bản usability thực tế:** dùng tài khoản staging/synthetic, xin consent người thử; ít nhất 3–5 người đại diện mỗi vai trò cho vòng formative nếu có điều kiện. Cho họ tìm trạng thái bé và tạo đơn nghỉ, giáo viên tìm 3 bé chưa kiểm tra rồi lưu, bảo vệ xác minh lịch đón và xử lý mismatch, người dùng thử đổi bé, tải lỗi, đổi chữ. Đo success rate, thời gian, số lỗi, điểm khó hiểu và phản hồi; không hướng dẫn trong lúc đo trừ khi cần bảo đảm an toàn. Sửa các lỗi quan sát được rồi test lại. Không thu dữ liệu trẻ thật.

### 17.2. Đánh giá UI/UX theo trọng số (100 điểm)

| Hạng mục | Điểm tối đa | Điều kiện |
|---|---:|---|
| Tính phù hợp trường mầm non / brand | 12 | Sunny Garden nhất quán; không ERP/game; asset đúng nguồn |
| Information architecture / role UX | 12 | Home đúng vai trò, context, navigation rõ, task dễ tìm |
| Visual hierarchy / typography / color | 12 | Tokens, contrast, font, spacing, responsive hierarchy |
| Components / design-system consistency | 10 | Shared component/variants, không hardcode bừa, mapping Figma–Flutter |
| Business correctness & child safety | 18 | Attendance, pickup, allergy, tuition, session, đúng state/authority |
| Accessibility & inclusive design | 12 | Text scaling, semantics, touch targets, focus, contrast, reduce motion |
| UI state & recovery | 8 | Loading/empty/error/offline/unknown, draft, retry và reconcile |
| Performance & responsive | 6 | Đo profile thực tế, list/asset tối ưu, kích thước thiết bị |
| Privacy & localization | 5 | Scope, media consent, không PII, tiếng Việt/locale đúng |
| Verification & handoff | 5 | Test, evidence, Figma/code mapping, documentation |
| **Tổng** | **100** | Chấm theo evidence, không chấm điểm giả |

Mục tiêu đề xuất ≥90/100 trước release candidate. **Hard gate không thể bù bằng điểm:** bất kỳ P0 chưa xử lý hoặc chưa xác minh phải `NO-GO` cho phát hành production; không release chỉ vì tổng điểm cao. Nếu external gate chưa có thiết bị, backend, ký, quyền hoặc dữ liệu staging, báo blocker; không xem đó là pass. Ưu tiên an toàn hơn điểm số.

### 17.3. Definition of Done cho mỗi màn

- [ ] Có screen ID, route/role/feature mapping, API contract và permission được xác minh.
- [ ] Có Figma frame/variant editable, hoặc ghi rõ blocker Figma; được review đúng phạm vi.
- [ ] Dùng token, component, font, asset có nguồn/license; bố cục Sunny Garden phù hợp ngữ cảnh.
- [ ] Đủ states áp dụng được, không success giả, không dữ liệu hardcoded production.
- [ ] Text scaling, contrast, touch targets, focus, semantics, keyboard, safe area.
- [ ] Test unit/BLoC/widget/golden/integration thích hợp; test case rủi ro scope/race/duplicate.
- [ ] Kiểm tra light/dark khi đã hỗ trợ, kích thước tham chiếu và thiết bị thật nếu có.
- [ ] Không log PII/token; phân quyền backend hoặc ghi blocker có bằng chứng.
- [ ] Có ảnh trước/sau (synthetic), kết quả test thực tế, commit SHA, lỗi tồn tại.
- [ ] Product/Design/QA review hoặc ghi rõ chưa có người duyệt; không tự nhận approval.

### 17.4. Release gates

```bash
# Chạy trong repo đúng SDK và môi trường, không copy kết quả minh họa làm evidence.
flutter --version
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --coverage
# Nếu integration_test tồn tại và môi trường được cấp phép:
flutter test integration_test
# Build profile/release theo flavor và config thật đã xác minh:
# flutter build appbundle --release --flavor <prod-flavor> ...
# iOS build cần macOS/Xcode, signing phù hợp và thiết bị/test environment.
```

Không tự chạy lệnh production mutation hoặc release/merge khi chưa được phép. Lệnh chỉ là mẫu, điều chỉnh flavor/SDK theo dự án. Không hạ chuẩn lint, bỏ test, mock server success, ghi coverage tự tạo hoặc vô hiệu hóa bảo mật để pass. Mục tiêu coverage tham chiếu remediation: ≥80% toàn codebase và ≥90% phân hệ critical có ý nghĩa; phải báo coverage thực tế và gap, không đo UI quality chỉ bằng coverage.

---

## 18. Roadmap triển khai và quản trị thay đổi

| Phase | Deliverable | Điều kiện ra phase |
|---|---|---|
| 0 — Discovery | Inventory 69 screens/15 feature, baseline, route/API matrix, current screenshot, constraints | Xác minh dữ liệu, scope, Figma status; không đoán contract |
| 1 — Foundations | Sunny Garden tokens, typography, asset/license, shared components, state patterns | Contrast/token tests, design review, component gallery |
| 2 — Key experience | A01/A02, P01/P07, T01/T06/T07, T13/T14, G01/G06 | Visual & usability review; P0 flows không suy diễn dữ liệu |
| 3 — Full migration | 69 screens + variant phù hợp, chat/notification, forms/settings | Mapping và smoke test từng màn; backend gap được ghi rõ |
| 4 — Accessibility & responsive | Dark mode, text scale, safe area, semantics, locale, reduced motion | Ma trận kiểm thử UI-T02–06/UI-T22; không tràn |
| 5 — Reliability & polish | Performance, offline/error, security integration, motion, photo loading | Test critical, profile, regression; không bỏ chức năng thật |
| 6 — Release readiness | Build, device E2E, final report, design handoff | 0 P0 unresolved; owner/QA phê duyệt; release do người có quyền quyết định |

Quản trị: mọi thay đổi token/component cần ghi rationale, ảnh trước/sau, ảnh hưởng light/dark/accessibility, test; review một lần tại shared foundation thay vì chỉnh rời rạc. Duy trì version design system (`1.0.0`, minor cho component mới, major cho thay đổi phá mapping); cập nhật changelog. Nếu thay đổi navigation, test deep link và route restoration. Exception được ghi ID/rationale/owner/expiry, không được ngoại lệ P0 vì thẩm mỹ.

## 19. MASTER INSTRUCTIONS cho Agent

Copy toàn bộ nội dung trong khối bên dưới vào coding agent hoặc `AGENTS.md` dưới dạng tham chiếu (không ghi đè AGENTS.md hiện có). Tài liệu này nên lưu tại `design-system/HOA_NANG_UI_UX_MANIFESTO.md` hoặc vị trí owner chọn; liên kết từ README/AGENTS.md. Không cần copy nội dung toàn bộ vào mọi prompt.

```text
Bạn là Product Designer, Senior Flutter Engineer, Accessibility Engineer,
Security-minded QA Lead của Hoa Nắng Mobile.

Nguồn chuẩn: HOA_NANG_UI_UX_MANIFESTO.md, AGENTS.md, tài liệu backend,
HOA_NANG_MOBILE_MASTER_REMEDIATION_PLAN.md và HEAD repository thực tế.
Đọc và đối chiếu tất cả trước khi sửa. Khi mâu thuẫn, ưu tiên an toàn trẻ,
quyền riêng tư, toàn vẹn dữ liệu, phân quyền, trợ năng rồi mới đến thẩm mỹ.

Mục tiêu: biến app hiện có thành sản phẩm mầm non hiện đại, ấm áp, dễ đọc,
với Sunny Garden design system và trải nghiệm riêng cho phụ huynh,
giáo viên và bảo vệ. Không chỉ đổi màu. Không tạo game trẻ con hay dashboard ERP.

1. Chụp baseline, xác minh SHA, nhánh, SDK, route, feature, quyền và API.
2. Lập screen matrix 69 màn, phân biệt đã có / cần sửa / chưa hỗ trợ API.
3. Xây tokens, typography, component library, asset SVG thật và manifest license.
   Giữ Flutter Clean Architecture + Full BLoC, không Cubit.
4. Tạo prototype/key screens và kiểm tra visual. Dùng component/Auto Layout
   Figma editable nếu connector có quyền. Không dùng ảnh full UI làm layout.
5. Triển khai từng phase §18; sửa gốc các vấn đề an toàn P0 đồng thời giữ
   đúng hợp đồng backend và scope. Không thêm nghiệp vụ fake.
6. Mỗi màn phải có states, accessibility, responsive, localization,
   đúng spacing/token; kiểm tra trên device/test khi có thể.
7. Mỗi mutation quan trọng có guard chống duplicate, snapshot, server confirmation,
   xử lý timeout/unknown, reconcile. Không default present, auto check pickup,
   suy ra không dị ứng khi thiếu dữ liệu hay học phí 0 giả.
8. Tiếp tục các nhiệm vụ độc lập khi có blocker. Ghi BLOCKED_EXTERNAL cho
   API/permission/asset approval/Figma quota/device/signing chưa có; không lách.
9. Không lưu secret/PII vào code, log, screenshot, Figma hoặc AI; chỉ dùng
   dữ liệu synthetic/staging được phép. Không gửi thông báo/đổi dữ liệu production.
10. Không thay đổi architecture lớn, merge main, publish app, phát sinh chi phí,
    cấp quyền hoặc triển khai production khi chưa có phê duyệt phù hợp.
11. Chạy kiểm thử sau từng nhóm thay đổi. Không bỏ test, tắt lint, giả success,
    giả coverage hoặc tuyên bố VERIFIED nếu không có evidence.
12. Xuất báo cáo, screen inventory, token mapping, screenshot trước/sau,
    test results, commit SHA, điểm thực tế, blocker, GO/NO-GO.

Không dừng ở kế hoạch nếu môi trường có thể triển khai. Không hỏi lại các thông tin
đã có trong repo/tài liệu. Nếu thiếu quyết định bắt buộc về quyền, dữ liệu hoặc
an toàn, ghi blocker cụ thể, yêu cầu chủ dự án xác nhận đúng phần đó và tiếp tục
công việc độc lập. Mọi thay đổi không được chỉ định phải ghi rõ rationale.
```

### 19.1. Deliverables Agent phải bàn giao

- `design-system/tokens.json` + mapping semantic Figma/Dart + changelog.
- `docs/ui-ux/SCREEN_MATRIX.md`: đủ 69 ID, route/API/role, state, priority, status, evidence, blocker.
- `docs/ui-ux/COMPONENT_CATALOG.md`: token, variants, semantics, Figma node, widget path, tests.
- `docs/ui-ux/ASSET_MANIFEST.md`: license/source, export sizes, SVG/raster QA, brand approval.
- `docs/ui-ux/USER_FLOWS.md`: parent/teacher/guard, critical states, prototype links.
- `docs/ui-ux/QA_MATRIX.md`: UI-T01–29, device/OS, dark/light, text scale, kết quả thực, không PII.
- `docs/ui-ux/FINAL_UI_UX_REPORT.md`: baseline/final commit, số màn VERIFIED, số blocker, test/coverage/profile thực tế, visual diff, weighted score có evidence, release verdict.

Mẫu dòng báo cáo:

```text
SCREEN_ID | ROLE | ROUTE | API/CONTRACT | CHANGE | TEST_ID | STATUS | EVIDENCE | BLOCKER
T13 | teacher | <route verified> | <contract> | explicit checks | UI-T13 | TODO | — | —
```

Trạng thái `VERIFIED` cần dẫn evidence test/visual/contract phù hợp. Không dùng mẫu làm kết quả thực tế. Nếu màn bị bỏ do contract không có, ghi rõ lý do và tác động; không thêm màn fake chỉ để đủ 69.

---

## 20. Tài liệu tham chiếu

Các nguồn dưới đây được dùng để hình thành quy tắc sản phẩm và chuẩn kỹ thuật; phần diễn giải, màu, kích thước nội bộ, scoring và roadmap là đặc tả đề xuất riêng của Hoa Nắng. Không sao chép asset, screenshot, nhận diện hoặc nội dung hướng dẫn của đối thủ vào sản phẩm.

| ID | Nguồn | URL |
|---|---|---|
| R01 | Brightwheel — Activity feed của trẻ | <https://help.mybrightwheel.com/en/articles/942392-view-your-child-s-activity-feed> |
| R02 | Brightwheel — Hồ sơ trẻ | <https://help.mybrightwheel.com/en/articles/8757525-view-your-child-s-brightwheel-profile> |
| R03 | Brightwheel — Ghi hoạt động | <https://help.mybrightwheel.com/en/articles/1332274-log-activities> |
| R04 | Famly — Guide for parents | <https://help.famly.co/en/articles/9717430-parents-a-guide-to-the-famly-app> |
| R05 | Famly — Parent Home/Hub | <https://help.famly.co/en/articles/14057336-what-parents-see-in-famly> |
| R06 | Famly — Activity tab | <https://help.famly.co/en/articles/4912447-parents-the-activity-tab> |
| R07 | LittleLives — Little Family Room user guide | <https://littlelives.freshdesk.com/en/support/solutions/articles/51000150260-user-guide-little-family-room-app> |
| R08 | LittleLives — Product overview | <https://www.littlelives.com/product/little-family-room> |
| R09 | KidsOnline — Hướng dẫn phụ huynh (phiên bản cũ) | <https://kidsonline.edu.vn/huong-dan-su-dung-kidsonline-danh-cho-phu-huynh-phien-ban-moi/> |
| R10 | Lillio — Daily Reports | <https://www.lillio.com/features/manage-your-center/daily-reports> |
| R11 | Lillio — FAQ về báo cáo chưa finalized | <https://www.lillio.com/faq> |
| R12 | W3C — WCAG 2.2 | <https://www.w3.org/TR/WCAG22/> |
| R13 | W3C — Contrast Minimum | <https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum> |
| R14 | W3C — Non-text contrast (trong WCAG 2.2, SC 1.4.11) | <https://www.w3.org/TR/WCAG22/#non-text-contrast> |
| R15 | Apple HIG — Accessibility | <https://developer.apple.com/design/human-interface-guidelines/accessibility> |
| R16 | Android — Touch target size | <https://support.google.com/accessibility/android/answer/7101858?hl=en> |
| R17 | Flutter — Adaptive and responsive design | <https://docs.flutter.dev/ui/adaptive-responsive> |
| R18 | Flutter — Adaptive design best practices | <https://docs.flutter.dev/ui/adaptive-responsive/best-practices> |
| R19 | Flutter — Assets and resolution-aware images | <https://docs.flutter.dev/ui/assets/assets-and-images> |
| R20 | Apple HIG — Motion | <https://developer.apple.com/design/human-interface-guidelines/motion> |
| R21 | Google Material Icons — source và license cần kiểm tra | <https://github.com/google/material-design-icons> |
| R22 | Twemoji — source và attribution cần kiểm tra | <https://github.com/jdecked/twemoji> |
| R23 | Flutter — Accessibility | <https://docs.flutter.dev/ui/accessibility> |
| R24 | Apple HIG — Design principles | <https://developer.apple.com/design/human-interface-guidelines/design-principles> |

Ngày tham chiếu: 01/12/2026. Các trang có thể đổi nội dung theo thời gian. Agent kiểm tra lại phiên bản SDK/tài liệu, license và policy phát hành tại thời điểm triển khai.

## Phụ lục A. Kiểm tra contrast token

Phương pháp: relative luminance sRGB theo WCAG; `(Lmax + 0.05) / (Lmin + 0.05)`. Các cặp chữ thông thường kiểm 4,5:1; cặp outline/focus 3:1. Đây là phép tính màu đặc, không phải chứng nhận mọi state giao diện.

| Cặp kiểm tra | Foreground | Background | Tỷ lệ | Ngưỡng | Kết quả |
|---|---|---|---:|---:|---|
| Light primary / white | `#FFFFFF` | `#B54D28` | 5.18:1 | 4.5:1 | Đạt |
| Light body / background | `#28382F` | `#FFFAF2` | 11.91:1 | 4.5:1 | Đạt |
| Light muted / background | `#626E60` | `#FFFAF2` | 5.16:1 | 4.5:1 | Đạt |
| Light muted / white | `#626E60` | `#FFFFFF` | 5.36:1 | 4.5:1 | Đạt |
| Light primary / cream | `#B54D28` | `#FFFAF2` | 4.98:1 | 4.5:1 | Đạt |
| Light input outline / white | `#8A9283` | `#FFFFFF` | 3.22:1 | 3:1 | Đạt |
| Light input outline / cream | `#8A9283` | `#FFFAF2` | 3.10:1 | 3:1 | Đạt |
| Light focus / cream | `#2B607D` | `#FFFAF2` | 6.58:1 | 3:1 | Đạt |
| Light disabled text | `#596556` | `#EEEAE3` | 5.12:1 | 4.5:1 | Đạt |
| Light meal | `#A34C2E` | `#FCE6D7` | 4.80:1 | 4.5:1 | Đạt |
| Light sleep | `#6B5095` | `#EEE8FA` | 5.48:1 | 4.5:1 | Đạt |
| Light care | `#32654A` | `#E4F2DF` | 5.84:1 | 4.5:1 | Đạt |
| Light learning | `#2B607D` | `#E1EFF8` | 5.83:1 | 4.5:1 | Đạt |
| Light attendance | `#8B5B14` | `#FFF1C8` | 5.18:1 | 4.5:1 | Đạt |
| Light emotion | `#A34B67` | `#FCE4EA` | 4.63:1 | 4.5:1 | Đạt |
| Light success | `#276A4B` | `#E4F4E6` | 5.66:1 | 4.5:1 | Đạt |
| Light warning | `#8A5617` | `#FFF2CE` | 5.50:1 | 4.5:1 | Đạt |
| Light danger | `#AD3C40` | `#FCE6E3` | 5.02:1 | 4.5:1 | Đạt |
| Light neutral | `#626E60` | `#F2EEE7` | 4.63:1 | 4.5:1 | Đạt |
| Light error CTA / white | `#FFFFFF` | `#AD3C40` | 6.00:1 | 4.5:1 | Đạt |
| Light secondary / white | `#FFFFFF` | `#32654A` | 6.78:1 | 4.5:1 | Đạt |
| Dark primary | `#342116` | `#F7B66F` | 8.64:1 | 4.5:1 | Đạt |
| Dark primary on background | `#F7B66F` | `#202A23` | 8.38:1 | 4.5:1 | Đạt |
| Dark body on background | `#FFF8EB` | `#202A23` | 14.03:1 | 4.5:1 | Đạt |
| Dark body on surface | `#FFF8EB` | `#303D34` | 10.79:1 | 4.5:1 | Đạt |
| Dark muted on surface | `#D4E6CE` | `#303D34` | 8.69:1 | 4.5:1 | Đạt |
| Dark outline on surface | `#9DAE98` | `#303D34` | 4.85:1 | 3:1 | Đạt |
| Dark focus on surface | `#AAD8FF` | `#303D34` | 7.58:1 | 3:1 | Đạt |
| Dark disabled | `#B8C5B5` | `#3B463C` | 5.50:1 | 4.5:1 | Đạt |
| Dark meal | `#FFE0C5` | `#573525` | 8.61:1 | 4.5:1 | Đạt |
| Dark sleep | `#E8DBFF` | `#43374F` | 8.43:1 | 4.5:1 | Đạt |
| Dark care | `#D8F0CE` | `#314B37` | 7.88:1 | 4.5:1 | Đạt |
| Dark learning | `#D1EBFF` | `#2D4453` | 8.26:1 | 4.5:1 | Đạt |
| Dark attendance | `#FFE6AC` | `#4E4028` | 8.22:1 | 4.5:1 | Đạt |
| Dark emotion | `#FFD7E6` | `#513340` | 8.49:1 | 4.5:1 | Đạt |
| Dark success | `#BCEBC7` | `#284B37` | 7.36:1 | 4.5:1 | Đạt |
| Dark danger | `#FFD4D3` | `#542C31` | 8.76:1 | 4.5:1 | Đạt |
| Dark neutral | `#D4E6CE` | `#3B463C` | 7.53:1 | 4.5:1 | Đạt |
| Dark secondary | `#202A23` | `#B2DCAC` | 9.69:1 | 4.5:1 | Đạt |

Kết quả: 39/39 cặp đã tính đạt ngưỡng tương ứng. Các cặp khác, pressed/hover/focus/alpha và ảnh nền phải kiểm thêm trong QA runtime.

## Phụ lục B. Câu hỏi trước mỗi thay đổi UI

- Màn này phục vụ ai và tác vụ chính là gì?
- Người dùng có biết mình đang thao tác với bé/lớp/ngày nào không?
- Nếu dữ liệu thiếu, mất mạng, timeout, sai quyền hoặc gửi trùng, UI sẽ nói gì?
- Thiết kế có thật sự ấm áp, thân thiện nhưng vẫn dễ sử dụng bởi người lớn không?
- Có thể dùng lại component, token và icon đã có thay vì tạo mới không?
- Có đọc được khi tăng cỡ chữ, dưới ánh nắng, qua screen reader và ở dark mode không?
- Có bằng chứng test, screenshot và nguồn dữ liệu hợp lệ không?

**Nếu một thay đổi làm giao diện đẹp hơn nhưng giảm an toàn, độ tin cậy hoặc khả năng hoàn thành công việc, thay đổi đó không được chấp nhận.**

> HOA NẮNG — Đẹp để gần gũi. Rõ để dễ dùng. Đúng để an tâm.
