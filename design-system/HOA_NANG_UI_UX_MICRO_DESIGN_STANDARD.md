# HOA NẮNG MOBILE — UI/UX MICRO DESIGN STANDARD
## Quy chuẩn typography, line-height, spacing, component, interaction và accessibility

**Phiên bản:** 1.0 — đề xuất bổ sung cho Design System Green & Sunshine v7.0.0  
**Ngày nghiên cứu:** 04/12/2026  
**Repository:** https://github.com/danhhoa20005/hoa-nang-mobile  
**Baseline đối chiếu:** `2be3ec4e086ad765d31c57b9155df7690503c859`  
**Đối tượng:** Product Owner, Designer, Flutter Engineer, QA, AI Coding Agent  
**Phạm vi:** Toàn bộ Mobile Android/iOS/iPadOS, 7 workspace hiện có, các subtype nhân sự, đa trường, VI/EN, Light/Dark Mode.

> **Tuyên ngôn:** Vui tươi ở bản sắc, chính xác trong nghiệp vụ, rõ ràng đến từng dòng chữ, nhất quán đến từng khoảng cách. Không đánh đổi khả năng đọc, an toàn trẻ em hoặc tốc độ thao tác để lấy hiệu ứng trang trí.

---

## 0. Cách sử dụng tài liệu

- **MUST**: điều kiện bắt buộc của quy chuẩn đề xuất sau khi được duyệt; **SHOULD**: mặc định, có thể ngoại lệ với lý do và bằng chứng; **MAY**: tùy ngữ cảnh.
- **[R]**: nguyên tắc/thông số từ nguồn công khai; **[P]**: đã đối chiếu mã nguồn tại baseline; **[H]**: quyết định thiết kế đề xuất cho Hoa Nắng, không phải thông số nội bộ của ứng dụng khác.
- Tất cả kích thước trong các bảng Hoa Nắng là **[H]** nếu không ghi khác. `size/line-height` là kích thước font và chiều cao dòng mục tiêu ở text scaling mặc định; kích thước component là logical minimum, không phải chiều cao cố định.
- Tài liệu này bổ sung `design-system/HOA_NANG_UI_UX_MASTER_SPEC.md`, `design-system/tokens.json` và `AGENTS.md`; không tự động thay thế schema token hiện có. File JSON đi kèm là phần mở rộng đề xuất, chưa được merge.
- Không sửa nghiệp vụ, hợp đồng API, phân quyền, tenant isolation, chức năng đang hoạt động, branding hoặc các quality gate khi chỉ thực hiện nhiệm vụ UI/UX. Không thêm endpoint hoặc trạng thái thành công giả.
- Không sao chép font, ảnh, logo, mascot, âm thanh hoặc asset độc quyền của Duolingo/ứng dụng khác.
- Nghiên cứu sử dụng tài liệu công khai và đọc tĩnh một số file của dự án. Không đo pixel trên ứng dụng Duolingo, Facebook, Instagram hay app nội bộ của các hãng; không tuyên bố thông số của chúng khi không có nguồn. Chưa chạy app, chưa đo Nunito trên máy thật, chưa thực hiện visual QA. Mọi kết quả triển khai phải được xác minh sau migration.

## 1. Nghiên cứu design system lớn và cách chuyển giao

| Hệ thống | Thông số hoặc nguyên lý được công bố [R] | Chuyển hóa vào Hoa Nắng [H] |
|---|---|---|
| Google Material 3 [1] | Body large 16/24, body medium 14/20, body small 12/16; phân nhóm display, headline, title, body, label | Type scale theo ngữ nghĩa; body 16/24, supporting 14/20; không tự tạo font size từng màn |
| Apple HIG [2][3] | iOS Body mặc định 17/22, Title 1 28/34, Headline 17/22 semibold; nút hit region khuyến nghị 44×44pt | 16/24 mặc định, 17/25 nội dung nhấn; tăng chữ theo hệ thống; mục tiêu vùng chạm 48×48 logical |
| Atlassian [4][5] | Lưới spacing dựa trên 8px, có bước nhỏ; body 14/20 và 16/24 cho nhu cầu khác nhau | Lưới 4dp, nhịp chính 8dp; mật độ nghiệp vụ và mật độ thân thiện dùng chung token |
| IBM Carbon [6] | Phân tách productive (base 14px) và expressive (base 16px) | Giao diện nhân sự nhiều thông tin không cần dùng chữ đậm lớn trên mọi hàng; Home phụ huynh ưu tiên thở |
| Microsoft Fluent 2 [7] | Semantic type ramp riêng nền tảng; Android body 16/24, iOS body 17/22; ưu tiên sentence case và căn trái | Dùng tên style theo chức năng, câu dễ đọc, không viết in hoa toàn bộ nhãn |
| WCAG 2.2 [8] | AA: tương phản chữ thường 4.5:1, chữ lớn đủ tiêu chuẩn 3:1; resize 200%; target web 24 CSS px với ngoại lệ | Mục tiêu nội bộ chặt hơn cho Mobile: chữ nghiệp vụ ≥4.5:1, hit target 48dp, 200% không mất chức năng |
| Flutter [9][10][11] | Guideline API; scaling phi tuyến TextScaler; khuyến nghị hit target Android/iOS 48dp/44pt | Kiểm thử tự động + máy thật, không vô hiệu hóa font scaling |
| Android adaptive [12][13] | Breakpoint width 600/840dp; target 48dp; khuyến nghị khoảng cách đủ giữa control | Giữ breakpoint repo, thêm compact nhỏ 360dp; layout theo viewport, không theo tên điện thoại |
| Phong cách Duolingo | Nguồn cảm hứng đã ghi trong master spec của repo; không có số đo native được xác minh trong nghiên cứu này | Giữ góc bo, màu sắc và phản hồi tactile nguyên bản Hoa Nắng; không dùng như chuẩn accessibility |

**Kết luận:** Hệ thống trưởng thành sử dụng ngữ nghĩa và token chung; không có một bộ font size cố định phù hợp mọi platform. Số đo web px, Android sp/dp và iOS pt không phải pixel vật lý giống nhau. Quy chuẩn dưới đây là lựa chọn cross-platform cho Flutter.

## 2. Baseline và phát hiện cần xử lý

Đã đọc `design-system/tokens.json` (v7.0.0), `lib/core/theme/app_tokens.dart`, `lib/app/theme/app_theme.dart`, `pubspec.yaml` và master spec tại baseline.

| ID | Bằng chứng [P] | Quyết định / việc cần làm |
|---|---|---|
| UI-M01 | `tokens.json` khai báo `body` 16/24 w400, `supporting` 14/20 w500, `caption` 12/18 w600; AppTheme tương ứng | GIỮ, bổ sung quy tắc ngữ nghĩa, letter spacing và kiểm thử dấu tiếng Việt |
| UI-M02 | `section` 22/30 w800 và `cardTitle` 18/25 w800 khớp `titleLarge/titleMedium`; `headlineSmall` 21/28 không có token riêng | Không xóa ngay; thêm alias `subpageTitle` 21/28 hoặc migration có kiểm soát; tránh tự chế style mới |
| UI-M03 | `bodyEmphasis` 17/25 w700 và `financial` 26/34 w800 có trong JSON nhưng không có slot tương ứng rõ ràng trong `_textTheme` | Ánh xạ qua semantic styles/ThemeExtension; audit chỗ tiêu dùng, không kết luận chúng chưa được dùng ở mọi nơi |
| UI-M04 | JSON `label` 16/24 w600; `titleSmall` 16/24 w700; `labelLarge` 16/22 w800 (nút) | Phân biệt formLabel, rowTitle và buttonText; không dùng cùng token cho 3 ý nghĩa |
| UI-M05 | AppBar tự override 19sp/w800/-0.35; button override tracking 0.3/0.25; nav icon selected tăng 1dp | Đặt tên token cho AppBar/tracking riêng; icon selected/unselected cùng kích thước nếu không cần thay đổi; kiểm tra visual trước khi sửa |
| UI-M06 | Spacing 4/8/12/16/20/24/32/40/48/64; gutter 16/20/24; button 50+4; input 54 | GIỮ kích thước gốc; bổ sung quy tắc min constraints, gap theo quan hệ, kiểm tra custom widget |
| UI-M07 | `AppRadius.input` = 12, `InputDecorationTheme` dùng `AppRadius.buttonRadius` = 14 | Thống nhất input = 12 theo semantic radius sau duyệt hoặc chính thức hóa 14 bằng cập nhật token; không để hai nguồn mâu thuẫn |
| UI-M08 | Input padding vertical `AppSpacing.sm + 3` = 15; AppBar border 1.5; drag handle 44×5 | Đưa giá trị component-specific vào token nếu giữ; không bắt ép mọi viền/chi tiết quang học chia hết cho 4 |
| UI-M09 | `AGENTS.md` từng trỏ tới `HOA_NANG_UI_UX_MANIFESTO.md`, đường dẫn này trả 404 tại baseline; file thực tế là `HOA_NANG_UI_UX_MASTER_SPEC.md` | Sửa đường dẫn tài liệu sau kiểm tra branch hiện tại; ghi quyết định nguồn sự thật |
| UI-M10 | JSON có contrastAudit của các cặp màu opaque; chưa phải chứng nhận toàn UI | Đo contrast trên render, disabled/focus/overlay/glass, trạng thái semantic và tenant branding |
| UI-M11 | Theme dùng `Typography.material2021()` rồi override một số slot; còn slot kế thừa mặc định | Kiểm kê toàn bộ slot đang dùng, explicit mapping hoặc cấm sử dụng ngoài semantic catalog |
| UI-M12 | `pubspec.yaml` bundle Nunito 400/500/600/700/800 | GIỮ; xác minh giấy phép, glyph VI/EN, font fallback và OpenType cho chữ số trước khi áp dụng |
| UI-M13 | Hai tầng `lib/core/theme` và `lib/app/theme` tồn tại; cần audit import/forwarding | Core sở hữu primitive/semantic tokens; App theme ánh xạ. Không tạo nguồn token thứ hai |
| UI-M14 | `design-system` hiện chứa master spec phiên bản đề xuất cũ và tokens v7.0.0 | Đồng bộ spec, changelog, token version; không sao chép những quy tắc lỗi thời vào file mới |

Link baseline: [tokens](https://github.com/danhhoa20005/hoa-nang-mobile/blob/2be3ec4/design-system/tokens.json), [AppSpacing](https://github.com/danhhoa20005/hoa-nang-mobile/blob/2be3ec4/lib/core/theme/app_tokens.dart), [AppTheme](https://github.com/danhhoa20005/hoa-nang-mobile/blob/2be3ec4/lib/app/theme/app_theme.dart), [master spec](https://github.com/danhhoa20005/hoa-nang-mobile/blob/2be3ec4/design-system/HOA_NANG_UI_UX_MASTER_SPEC.md).

## 3. Hệ thống đơn vị đo và nguyên lý thiết kế

| Đơn vị | Dùng cho | Quy tắc |
|---|---|---|
| dp / logical px | padding, kích thước, icon, radius, vùng chạm | Không nhân theo devicePixelRatio khi layout |
| sp (tương đương mục tiêu font trong Flutter logical size) | fontSize ở text scaling mặc định | Text/MediaQuery xử lý scale theo OS |
| pt | Tham chiếu native iOS | Không đổi máy móc thành pixel vật lý |
| px vật lý | raster export, screenshot, ảnh, bộ mật độ | logical size × DPR; không dùng để định cỡ UI |
| em / ratio | Tỷ lệ line-height, typography | Flutter `TextStyle.height = lineHeight / fontSize` |

MUST: Không dùng `screenWidth / 375 * fontSize`, không kéo giãn toàn bộ UI từ một khung Figma. Không cố định chiều cao container chứa chữ khi nội dung có thể wrap. Không dùng `FittedBox` để thu nhỏ thông tin quan trọng.

Các quyết định ưu tiên: an toàn và khả năng tiếp cận → đúng nghiệp vụ → tính nhất quán → mật độ/thẩm mỹ → hiệu ứng.

## 4. Typography: bảng chuẩn áp dụng toàn ứng dụng

### 4.1. Font

- Nunito 400, 500, 600, 700, 800 đã bundle trong app. Giữ một font UI chính; không thêm font vì một màn hình.
- Font cho logo/illustration có thể khác nhưng không dùng làm body UI; font phải có quyền sử dụng thương mại.
- Dùng đúng weight font đã bundle, không giả đậm. 400 cho nội dung dài, 500 cho nội dung phụ, 600 cho nhãn, 700 cho nhấn, 800 cho tiêu đề thương hiệu/nút. Không dùng 800 cho mọi dòng.
- Test glyph: `Ă Â Ê Ô Ơ Ư Đ ă â ê ô ơ ư đ`, `ắ ẵ ặ ế ễ ệ ố ổ ỗ ộ ớ ỡ ợ ứ ữ ự`, họ tên dài, ký hiệu `₫`, phần trăm, số âm, dấu ngoặc, emoji và fallback.
- Nếu bổ sung tiếng Trung: cần kiểm tra glyph CJK, font fallback và line-height riêng theo script; không tự tuyên bố Nunito hỗ trợ toàn bộ CJK.
- Không ghi chữ nghiệp vụ lên PNG/SVG; dùng Text và localization. Không can thiệp font hệ thống bàn phím.

### 4.2. Type scale chính (đề xuất [H], giữ các cặp gốc v7 khi có)

| Semantic token | Font size | Line height | Ratio | Weight | Tracking (logical px) | Dùng cho |
|---|---:|---:|---:|---:|---:|---|
| `display` | 32 | 40 | 1.250 | 800 | -0.30 | Welcome, splash copy, hero hiếm |
| `pageTitle` | 28 | 36 | 1.286 | 800 | -0.30 | Tiêu đề trang chính khi có không gian |
| `section` | 22 | 30 | 1.364 | 800 | 0 | Nhóm nội dung lớn |
| `subpageTitle` | 21 | 28 | 1.333 | 800 | -0.15 | Tiêu đề trang con; alias cho headlineSmall hiện tại |
| `appBarTitle` | 19 | 26 | 1.368 | 800 | -0.20 | Tiêu đề AppBar thông thường |
| `cardTitle` | 18 | 25 | 1.389 | 800 | 0 | Tiêu đề card chính |
| `bodyEmphasis` | 17 | 25 | 1.471 | 700 | 0 | Thông tin chính cần nhấn |
| `body` | 16 | 24 | 1.500 | 400 | 0 | Nội dung chính, chat, mô tả |
| `rowTitle` | 16 | 24 | 1.500 | 700 | 0 | Tên học sinh, hàng danh sách |
| `formLabel` (`label`) | 16 | 24 | 1.500 | 600 | 0 | Nhãn trường nhập |
| `button` | 16 | 22 | 1.375 | 800 | 0.20 | CTA, hành động |
| `supporting` | 14 | 20 | 1.429 | 500 | 0 | Mô tả phụ, metadata rõ |
| `smallLabel` | 14 | 20 | 1.429 | 600 | 0 | Chip, bảng, filter |
| `caption` | 12 | 18 | 1.500 | 600 | 0 | Thời gian, chú thích phụ |
| `tab` | 12 | 16 | 1.333 | 700 | 0 | Nhãn điều hướng |
| `financial` | 26 | 34 | 1.308 | 800 | 0 | Tổng tiền, KPI quan trọng |

Tracking mặc định theo bảng; chỉ chỉnh optical tracking khi được phê duyệt và test font; `body`, `rowTitle`, `formLabel`, `supporting`, `caption`, `tab`, `smallLabel`: 0. Button: 0.20 mặc định. Không tăng tracking để bù font nhỏ. Ratio làm tròn để đọc; trong code tính từ cặp size/lineHeight chính xác.

**Giới hạn:** 12sp là mức thấp nhất thông thường cho text đọc được của Hoa Nắng, không áp dụng cho legal/điều khoản dài, lỗi, cảnh báo, số tiền, tên trẻ, label input và action. Không thêm style 10/11 chỉ vì không đủ chỗ; sửa layout. Caption 12 chỉ cho metadata phụ, phải tương phản đủ. Body nghiệp vụ dài tối thiểu 16; bảng có thể dùng 14 cho dữ liệu phụ với khả năng phóng to. Không coi 12 là yêu cầu phổ quát của Apple/Google.

### 4.3. Ánh xạ Flutter

| Semantic | Slot hiện có/đề xuất | Ghi chú |
|---|---|---|
| display | displaySmall | 32/40 |
| pageTitle | headlineMedium | 28/36 |
| subpageTitle | headlineSmall | 21/28 |
| section | titleLarge | 22/30 |
| cardTitle | titleMedium | 18/25 |
| rowTitle | titleSmall | 16/24/700 |
| body | bodyLarge | 16/24/400 |
| supporting | bodyMedium | 14/20/500 |
| caption | bodySmall | 12/18/600 |
| button | labelLarge | 16/22/800 |
| smallLabel | labelMedium | 14/20/600 |
| tab | labelSmall | 12/16/700 |
| bodyEmphasis, formLabel, financial, appBarTitle | semantic alias hoặc ThemeExtension | Không thêm wrapper vô ích; chọn theo cấu trúc repo |

MUST explicit mapping cho slot dùng trong product, không dựa vào default Material style vô tình. `TextTheme` và semantic alias dùng chung token, không khai báo số lần hai. Color lấy semantic color; `copyWith` chỉ thay thuộc tính có lý do, không copy để tạo kích thước tùy tiện.

### 4.4. Cách dòng, khoảng cách đoạn và căn chữ

| Quan hệ | Khoảng cách mặc định |
|---|---:|
| Title → subtitle liên quan | 4 |
| Label → field (external label) | 8 |
| Heading → nội dung của section | 8–12 |
| Hai đoạn văn riêng | 12–16 |
| Hai đoạn hướng dẫn dài/điều khoản | 16 |
| Body dài | 16/24; có thể 16/26 cho đoạn đọc liên tục nếu được đặt token |
| Tiêu đề card và metadata | 4–8 |
| Danh sách bullet: gap giữa item | 8 |
| Nội dung và CTA cuối card | 12–16 |

- `TextStyle.height` điều khiển line-height, không phải padding. Height `1.5` của font 16 nghĩa là mục tiêu 24 logical mỗi dòng; `height:24` là sai.
- Không áp dụng cùng một ratio cho heading, label và body. Đo chữ thực tế bằng font và glyph thực; các metric ascent/descent, leading distribution và fallback font ảnh hưởng bố cục.
- `TextHeightBehavior` và `StrutStyle` chỉ dùng khi có nhu cầu đo kiểm; không force strut height cứng có thể cắt dấu, emoji hoặc fallback.
- Căn trái/start tiếng Việt và tiếng Anh; dùng `TextAlign.start` và `EdgeInsetsDirectional` khi phù hợp. Không justify đoạn trên màn hẹp. Center chỉ cho welcome, empty state ngắn và CTA.
- Số tiền, số liệu cùng cột căn end/right. Dùng `FontFeature.tabularFigures()` chỉ nếu font có hỗ trợ và đã kiểm thử; không ép monospace vào nội dung người dùng.
- Tránh dòng quá dài trên tablet. Max content 640, max form 560 theo repo; mục tiêu đọc đoạn khoảng 45–75 ký tự/dòng ở bố cục rộng, không bắt buộc với mobile VI. Không chèn line break thủ công theo ảnh Figma.
- Không dùng chữ IN HOA dài, tránh underline cho chữ không phải liên kết. Dùng sentence case, không title-case mọi từ tiếng Việt.
- Ellipsis chỉ cho preview hoặc dòng phụ có đường dẫn mở toàn bộ; tên trẻ, cảnh báo dị ứng, số tiền, label CTA, lỗi không bị ẩn/mất nghĩa. Nếu cần chuyển nhiều dòng.

## 5. Spacing, layout, alignment: quy tắc vi mô

### 5.1. Spacing scale

| Token | Giá trị dp | Ngữ nghĩa ưu tiên |
|---|---:|---|
| xxs | 4 | Icon nhỏ với text, title/subtitle sát nhau |
| xs | 8 | Gap trong nhóm, hai action nhỏ |
| sm | 12 | List/card compact, field helper |
| md | 16 | Padding card, nhóm field, gap standard |
| lg | 20 | Gutter mobile mặc định |
| xl | 24 | Section, gutter tablet, form group |
| xxl | 32 | Tách nhóm lớn |
| xxxl | 40 | Hero, bố cục thoáng |
| touch | 48 | Vùng chạm tối thiểu (không dùng mọi nơi làm spacing) |
| sectionLarge | 64 | Tách khu vực hero lớn, onboarding |

Quy tắc Gestalt: thứ cùng nhóm cách 4–8, giữa các nhóm 16–24, giữa section 24–32. Không dùng 16 cho mọi quan hệ. Đừng tạo khoảng trắng vừa thừa vừa làm thông tin rời rạc.

### 5.2. Khoảng cách theo component

| Vị trí | Compact | Standard / Comfortable |
|---|---:|---:|
| Lề ngang viewport <360 | 16 | 16 |
| Lề ngang viewport 360–599 | 20 | 20 |
| Lề ngang viewport ≥600 | 24 | 24–32 nếu grid đã duyệt |
| Padding card | 12 | 16 |
| Gap giữa card | 8–12 | 12–16 |
| Section trên → section dưới | 24 | 24–32 |
| Avatar → text | 12 | 12 |
| Icon → text | 8 | 8–12 |
| Text → chevron | 8 | 12 |
| Khoảng hai nút | 8 | 8–12 |
| Field → field | 12 | 16 |
| Nhóm field → nhóm field | 24 | 24 |
| Button → helper | 8 | 12 |
| Top nội dung sau AppBar | 8 | 12–16 |
| Bottom nội dung | 24 + safe inset phù hợp | 24 + safe inset phù hợp |

Không tính safe-area hai lần khi Scaffold/nav đã cung cấp. Gutter card nằm trong gutter trang; căn trái mọi title trong cùng cấp.

### 5.3. Grid và adaptive layout

| Chiều rộng viewport (dp) | Layout |
|---|---|
| 320–359 | Một cột; 16 gutter; ưu tiên wrap; nút đôi chuyển stack nếu thiếu chỗ |
| 360–599 | Một cột; 20 gutter; KPI 2 cột nếu đủ min width và scaling |
| 600–839 | 24 gutter; grid 2 cột hoặc list-detail phù hợp |
| 840–1199 | Navigation rail/list-detail khi thực sự hữu ích; giữ feature hiện có |
| ≥1200 | Layout giới hạn max width hoặc 2 panel; không kéo dài form/body |

Viewport được tính từ `LayoutBuilder` constraints/MediaQuery size, không từ thiết bị hay orientation cố định. Grid card dùng min width theo nội dung: đề xuất 152dp ở mức text mặc định, chuyển về 1 cột nếu thiếu chỗ. Không buộc grid 2 cột tại 320dp hoặc 200% text scaling. Hỗ trợ split screen, landscape, tablet và bàn phím. Max form 560, max reading width 640. Dashboard hai pane có max riêng nếu cần.

### 5.4. Hình học và optical alignment

- Lưới chính 4dp; 8dp là nhịp bố cục. Kích thước radius/line-height/border/drag handle có thể là 1, 1.5, 2, 14, 18, 25, 54… khi có semantic token.
- Căn baseline text cạnh nhau, không căn top một cách máy móc nếu hai cỡ font khác nhau.
- Icon SVG cần viewport thống nhất, kiểm tra optical center. Không sửa padding màn hình để bù khoảng trống trong SVG.
- Căn icon, avatar, row text theo trục; row nhiều dòng căn start/top nếu center gây khó đọc.
- Border 1dp cho divider thường; 2dp cho outline tactile theo token; focus dùng ring phân biệt. Không dùng shadow dày cho mọi card.
- Không lặp card lồng card lồng card. Dùng nền surface + divider cho nhóm hàng đơn giản.

## 6. Component sizing (chiều cao tối thiểu ở text scaling mặc định)

| Component | Kích thước | Typography | Padding/gap | Radius |
|---|---|---|---|---|
| Primary tactile CTA | min 54 total (face 50 + depth 4), full width khi chính | 16/22 w800 | H16–24, V12+; icon gap8 | 14 |
| Secondary outlined CTA | min 48–54 theo nhóm, cùng chiều cao primary khi cạnh nhau | 16/22 w800 | H16, V12 | 14 |
| Text button | target min48×48 | 14/20 w600 hoặc 16/22 w800 | H8–12 | 8–14 |
| Icon button | target48×48, glyph24 | tooltip/semantics | target padding12 khi glyph24 | 12/pill |
| FAB | 56×56 minimum | icon24; extended dùng button | H16 | 14 hoặc token hiện tại |
| Text field | min54, tăng theo text/error | input16/24; label16/24; helper14/20 | H16, V12–15 | 12 đề xuất |
| Search field | min48–54 | 16/24 | leading/trailing target48 | 12–14 |
| OTP field | min48 height, width linh hoạt; dùng group input khi hẹp | 22/30 w700–800 | gap8 nếu đủ | 12 |
| Text area | min112, mở rộng theo nội dung hoặc scroll hợp lý | 16/24 | H16 V12 | 12 |
| List row một dòng | min56 | rowTitle16/24 | H16 V12 | 14 hoặc không card |
| List row hai dòng | min72 | rowTitle + supporting | H16 V12, gap4 | 14 |
| List row ba dòng | min88 | title + supporting + caption | H16 V12, gap4 | 14 |
| Student/employee list | min72, avatar40/48 | title16/24, supporting14/20 | avatar-text12 | 14 |
| Interactive chip/filter | visual32–40, hit target48 | 14/20 w600 | H12, icon gap8 | pill/12 theo loại |
| Noninteractive status badge | visual24–32, text đầy đủ | 12/18 hoặc 14/20 nếu quan trọng | H8 V4 | 8 |
| Checkbox/radio | glyph20–24, target48, row min48 | label16/24 | gap12 | native |
| Switch | native kích thước, row min48 | label16/24 | gap12 | native |
| Segmented control | min48 target mỗi segment | 14/20 w600 | H12 | 12/pill |
| AppBar | min56 + safe top | 19/26 w800 | H16, action target48 | — |
| Bottom navigation | content min56, ưu tiên đủ không gian 64–80 + safe bottom | 12/16 w700 | icon24; gap4 | indicator pill |
| Bottom sheet | intrinsic height, max theo viewport; scroll | 22/30 header, 16/24 body | H20–24; bottom24 + inset | top24 |
| Dialog | fit viewport, max width 400 phone / 480 rộng đề xuất | 22/30 + 16/24 | 24, gap16 | 20 |
| Card | chiều cao nội dung | 18/25 + 16/24/14/20 | padding16, compact12 | 16 |
| Snackbar/toast | không che CTA, min48, wrap | 14/20 hoặc 16/24 | 12–16 | 12–16 |
| Progress | thin 4–8; tactile brand bar16 theo repo | label14/20 | gap8 | pill |
| Avatar | 32 compact, 40 small, 48 standard, 64 large | initials phù hợp | — | circle |
| Icons | 16 metadata không bấm; 18 small; 24 standard; 32 feature; 48 illustration | — | hit target tách glyph | — |

Các giá trị 32/40/56/72/88/112 mới là đề xuất. Không sửa token gốc hàng loạt nếu component hiện tại đã hợp lý. Vùng chạm thực tế bao gồm hit region, không phải chỉ nhìn kích thước icon. Khi target liền kề, tránh chồng hit-test; gap 8 ưu tiên nếu có chỗ, ngoại lệ row liền nhau vẫn phải target rõ, không overlap. Điều khiển destructive quan trọng nên tách rõ khỏi action xác nhận.

### 6.1. Nút

- Một primary action nổi bật cho mỗi vùng tác vụ; các nút cùng mức có size đồng nhất. Không làm tất cả nút đều xanh nổi.
- Nội dung hành động là động từ + đối tượng: `Lưu điểm danh`, `Đăng ký đón trẻ`, `Gửi yêu cầu`, không chỉ `OK`.
- State: idle, pressed, focus, hovered (pointer), disabled, loading, success, failure. Loading khóa thao tác trùng, giữ kích thước, label có ý nghĩa; không thay bằng spinner vô nghĩa.
- Disabled nếu thiếu điều kiện và nêu lý do khi cần; nếu không có quyền/phân hệ thì ẩn/chặn đúng chính sách, không upsell trên mọi màn.
- Nút tactile dịch phần face theo depth tối đa 4dp, footprint/hit region không nhảy. Không đổi vị trí nút khác khi nhấn.
- Action có tác động an toàn, tài chính: xác nhận nội dung cụ thể, không optimistic success; timeout → trạng thái chưa rõ + xác minh lại.

### 6.2. Form, keyboard và validation

- Label luôn tồn tại ở ngoài hoặc floating; placeholder chỉ ví dụ, không thay label.
- Mỗi form có thứ tự đọc, focus và next/done phù hợp; inputType/autofill phù hợp username, phone, password, số tiền; không ép numeric keyboard khi username có chữ.
- Required/optional rõ ràng, validate khi hợp lý; không báo lỗi ngay từ ký tự đầu của trường chưa tương tác. Error đặt dưới field, icon/text không chỉ đổi viền màu.
- Error/supporting không có maxLines cắt nội dung; form scroll khi keyboard mở; CTA không bị che; bàn phím không che field focus.
- Password toggle có semantics đổi trạng thái; không cấm paste mật khẩu; giữ clipboard chính sách an toàn với dữ liệu nhạy cảm.
- Tiền, số điện thoại, mã OTP: parse/format đúng locale và hợp đồng API; không đổi vị trí caret tùy tiện.
- Date picker theo locale và múi giờ trường; tránh ngày mơ hồ. Dùng format hiển thị nhất quán (ví dụ dd/MM/yyyy cho VI), không hardcode format cho EN.
- Confirm khi rời form có chỉnh sửa chưa lưu; giữ draft trong RAM nếu phù hợp, không lưu hồ sơ trẻ/lương/PII xuống đĩa trái AGENTS.md.
- Chống submit trùng ở BLoC; không logic business trong Widget. Error từ server phải phân biệt network/forbidden/validation/unknown write.

### 6.3. Navigation và Bottom Sheet

- Giữ 7 workspace hiện hữu; tab tối đa 5, chỉ hiện theo quyền/module. Ít tab hơn là đúng khi module tắt. Menu fallback theo contract.
- Icon selected/unselected cùng grid; dùng indicator, nhãn và semantic selected; không dùng màu làm tín hiệu duy nhất.
- Nhãn tab ngắn, dễ hiểu, không truncate chức năng cốt lõi. Text scale lớn: wrap, chuyển rail/list hoặc adaptive nav sau test; không giảm font người dùng.
- Tab chính giữ vị trí nhất quán trong cùng workspace; module thay đổi cần safe fallback, không hiển thị dữ liệu bị thu hồi.
- Bottom sheet cho filter, chọn ngày/lớp, lựa chọn ngắn, confirm gọn. Full screen cho chi tiết dài, biểu mẫu nhiều trường, đối soát, giao dịch phức tạp. Không chồng nhiều modal.
- Sheet có tiêu đề, nút đóng hoặc back phù hợp, focus trap/focus restore, scroll và safe area; drag handle không phải cách đóng duy nhất.
- Native back gesture, keyboard navigation, predictive back phù hợp; modal destructive không auto dismiss khi đang ghi dữ liệu.

### 6.4. List, card, table, chart

- Dùng `ListView.builder`/Sliver cho dữ liệu dài; không `Column` render tất cả item.
- Một row có primary text + secondary + optional trailing. Tối đa hai loại metadata cùng dòng nếu đủ chỗ.
- Căn số tiền phải, không cắt tiền; danh sách tài chính có currency, dấu âm, số thập phân phù hợp contract.
- Table mobile ưu tiên card/list tóm tắt, mở chi tiết; horizontal scroll chỉ cho bảng thật sự cần so sánh, header/label vẫn rõ. Không ép bảng Web xuống 360dp.
- Chart: legend có nhãn, đơn vị và nguồn thời gian; không chỉ màu; dữ liệu quan trọng có text summary; không fake data/animation tăng số khi chưa load.
- Skeleton tương ứng layout, tránh shimmer mạnh và loop khi Reduce Motion. Empty khác forbidden, error, offline; không biến lỗi thành 0 doanh thu/0 học sinh.
- Pagination không mất scroll, loading footer riêng; pull-to-refresh có cách thay thế như nút retry/refresh.

## 7. Màu sắc, border, elevation, Liquid Glass

- Dùng token semantic: `surface`, `surfaceSubtle`, `textPrimary`, `textSecondary`, `action`, `onAction`, `outline`, `focusRing`, `success`, `warning`, `danger`, `info`; giữ palette Green & Sunshine hiện có.
- Contrast target nội bộ: text nghiệp vụ bình thường ≥4.5:1; ưu tiên ≥7:1 cho cảnh báo an toàn khi palette cho phép; icon/border/focus cần thiết ≥3:1 với màu kề. WCAG large text có ngoại lệ 3:1, không mặc định mọi heading 18sp là large.
- WCAG là chuẩn web; dùng làm mục tiêu kiểm thử native bổ sung, không tuyên bố chứng nhận WCAG cho toàn app từ một bảng token.
- Kiểm tra bằng màu đã composite thật trên nền tương ứng, kể cả gradient, overlay, pressed, selected, dimmed, glass và dark mode. Không dựa mỗi mã hex nguồn khi có alpha.
- Với disabled: WCAG có ngoại lệ cho inactive, nhưng vẫn phân biệt được trạng thái; không làm text hướng dẫn không đọc được.
- Trạng thái không chỉ màu: icon + text; màu nguy hiểm dùng đúng ngữ nghĩa, không dùng đỏ làm trang trí CTA.
- Border divider 1, outline interactive 2, focus ring đề xuất 2 + offset 2 nếu phù hợp; đảm bảo không bị clip.
- Dùng surface/background để phân cấp; elevation/shadow nhẹ theo token, không shadow mọi card; tránh nhiều blur layer.
- Liquid glass chỉ ở khu vực trang trí hoặc navigation nếu tương phản ổn định; không đặt chữ/số tiền/dị ứng trên nền ảnh biến động. Có opaque fallback khi reduce transparency/high contrast hoặc thiết bị yếu.
- Tenant branding: chỉ đổi brand accent được validate contrast; semantic danger/warning, spacing, type scale, accessibility không bị override tùy tiện.

## 8. Iconography, assets và mật độ ảnh

| Thành phần | Chuẩn đề xuất |
|---|---|
| System icon | Một bộ nhất quán (Material Symbols/asset hợp lệ của dự án), 24 logical |
| Icon phụ | 16–18; nếu bấm vẫn target48 |
| Stroke custom SVG | Nhịp 1.5–2 ở viewBox24, optical balance; không ép glyph filled cùng stroke |
| Feature icon | 32 hoặc 48, dùng đúng nhóm, không icon minh họa khổng lồ mọi card |
| Avatar trẻ/nhân sự | 40–48; placeholder chữ cái hoặc asset nguyên bản; không méo |
| Mascot | 128 auth / 192 welcome theo repo; tránh mascot trong form thu phí/an toàn |
| Raster | Chọn kích thước theo DPR cần thiết, Flutter resolution-aware assets nếu phù hợp |
| SVG | viewBox hợp lệ, không text nghiệp vụ trong SVG, không embedded raster lớn vô lý |
| Ảnh | Giữ aspect ratio, crop có chủ đích; alt/semantics khi truyền thông tin |
| Chỉ decorative | ExcludeSemantics nếu không truyền thông tin |

Không nhân đôi 7 bản asset không cần thiết. Android density ldpi/mdpi/hdpi/xhdpi/xxhdpi/xxxhdpi và iOS 1x/2x/3x là phân loại tài nguyên native; Flutter có `2.0x/3.0x`... resolution-aware assets. Không sử dụng nodpi để vô hiệu hóa mật độ của toàn bộ UI. Tránh giải mã ảnh lớn hơn vùng hiển thị; kiểm tra caching/PII.

## 9. Motion, micro-interactions, haptic và feedback

Giữ các duration token đã có; quy tắc dưới là chính sách Hoa Nắng, không phải duration nội bộ Duolingo.

| Interaction | Duration | Hành vi |
|---|---:|---|
| Press | 80ms | phản hồi ngay, tactile face |
| Release | 120ms | trở lại, không overshoot mạnh |
| Selection | 150ms | chuyển selected indicator |
| Fast | 150ms | reveal nhỏ |
| Standard | 200ms | state transition |
| Medium | 240ms | expand/collapse nhẹ |
| Dialog | 250ms | fade/scale nhỏ |
| Navigation | 260ms | transition phù hợp nền tảng |
| Bottom sheet | 280ms | slide, backdrop |
| Progress | 320ms | cập nhật determinate trung thực |
| Success | 650ms tối đa theo token | feedback tùy ngữ cảnh sau server confirm |
| Wave | 800ms | mascot onboarding hiếm |
| Reduced motion | 0ms hoặc fade tối thiểu không dịch chuyển khi cần | giữ thông tin, không loop |

- Easing dùng token semantic: enter ease-out, exit ease-in, transition ease-in-out; prefer native Material/Cupertino cho gesture. Không tự chế easing khác nhau mỗi màn.
- Phản hồi thao tác phải xuất hiện ngay; animation không khóa tương tác lâu. Không delay navigation chỉ để chiếu mascot.
- Không tạo confetti khi xử lý tai nạn, dị ứng, thu tiền lỗi hoặc thất bại bàn giao. Success motion trung tính cho nghiệp vụ.
- Haptic nhẹ, không dùng vibration dài cho mọi tap; tôn trọng tùy chọn người dùng và nền tảng. Haptic/sound không là tín hiệu duy nhất.
- Tôn trọng `MediaQuery.disableAnimationsOf(context)`/accessible navigation và cài đặt hệ thống phù hợp; tắt shimmer loop, parallax, celebration, animated counters khi cần. Không bỏ phản hồi text.
- Profile animation trên máy 60/120Hz; mục tiêu ngân sách frame tương ứng 16.7/8.3ms, không cam kết FPS nếu chưa đo. Đo jank, GPU blur, bộ nhớ, scroll.
- Trạng thái nghiệp vụ không được suy ra từ animation đã chạy xong.

## 10. UX Writing, localization và định dạng

- Sentence case, cụ thể, thân thiện nhưng không trẻ con hóa người dùng. Tên đối tượng chính xác: trẻ, học sinh, phụ huynh, nhân sự.
- Một ý chính mỗi câu; tránh từ kỹ thuật `403`, `null`, `Exception`, `IDOR`, `module_disabled` trên UI. Có mã hỗ trợ kỹ thuật đã ẩn dữ liệu nhạy cảm nếu cần.
- Mẫu error: điều gì xảy ra + người dùng làm gì. Ví dụ `Chưa xác nhận được kết quả thu học phí. Kiểm tra lại giao dịch trước khi thử lại.`
- Loading: `Đang tải sổ chăm sóc…`, không thông báo thành công giả.
- Empty: `Chưa có sổ chăm sóc hôm nay` khác `Bạn không có quyền xem sổ chăm sóc`.
- Duyệt/chi trả/bàn giao: hiển thị trẻ/đối tượng, số tiền, ngày, trạng thái, hành động. Không label `Tiếp tục` khi hành động không thể đảo.
- Không viết hard-coded VI/EN. Giữ ARB fragments + merge script và gen-l10n hiện có. Không nối câu bằng chuỗi thủ công; dùng placeholder/plural/select theo locale.
- Kiểm tra VI và EN với text dài thêm 30–50% (mục tiêu stress test, không phải hệ số dịch cố định), họ tên 40+ ký tự, tên trường dài, số tiền 12 chữ số.
- Sử dụng `intl`/formatter nghiệp vụ hiện có cho currency, number, date, unit. Không đổi dấu thập phân backend.
- Các thông báo cần đọc được qua Semantics, không lặp thông tin gây nhiễu screen reader. Không log nội dung chat/trẻ/lương.

## 11. Accessibility: mục tiêu nghiệm thu

### 11.1. Quy tắc bắt buộc

| Hạng mục | Mục tiêu Hoa Nắng |
|---|---|
| Text scale | Test 100%, 130%, 150%, 200% và cỡ lớn native; không mất nội dung/chức năng |
| Vùng chạm | ≥48×48 logical cho action thông thường, kể cả icon/chip |
| Text contrast | ≥4.5:1 cho chữ nghiệp vụ thông thường |
| Non-text contrast | ≥3:1 cho dấu hiệu/ranh giới cần thiết |
| Focus | Focus rõ, thứ tự hợp lý, không che bởi keyboard/sticky bar |
| Screen reader | TalkBack, VoiceOver, label/role/value/state, heading, live regions phù hợp |
| Gesture | Có lựa chọn thay thế drag-only/swipe-only khi cần |
| Color | Không chỉ màu phân biệt trạng thái |
| Motion | Reduce Motion và không flash nguy hiểm |
| Layout | 320dp + text 200% là test stress bắt buộc; thao tác cốt lõi vẫn khả dụng |
| Privacy | Screen reader không tiết lộ dữ liệu đang bị mask; nút reveal có semantics |

WCAG 2.2 SC 1.4.12 (web) yêu cầu nội dung không mất chức năng khi người dùng override đồng thời line-height 1.5×, paragraph spacing 2×, letter spacing 0.12×, word spacing 0.16× font size; **không** yêu cầu tất cả text mặc định dùng các trị số đó. Với native Flutter, dùng như bài stress test tham khảo khi phù hợp, không nhầm với default spacing. SC 2.5.8 target minimum web 24 CSS px có ngoại lệ; 44 CSS px là tiêu chí enhanced, không phải cùng đơn vị native. Mục tiêu app 48dp chặt hơn về thiết kế native.

### 11.2. Flutter implementation

- Dùng `MediaQuery.textScalerOf(context)` hoặc scaling mặc định của `Text`. Không dùng `textScaleFactor` deprecated; không set `TextScaler.noScaling`/clamp toàn app. Với icon font không truyền nội dung, ngoại lệ giới hạn được giải trình.
- Không giả định scaling tuyến tính; Android 14+ dùng nonlinear scaling. Test tuyến tính trong widget test chỉ là một phần, test OS thực mới kiểm tra nonlinear.
- `Wrap`, `Flexible`, `Expanded`, `LayoutBuilder`, `ConstrainedBox(minHeight: ...)`, `SafeArea`, scroll và intrinsic content là phương án mặc định. Không dùng IntrinsicHeight bừa bãi trong list dài.
- Semantic: sử dụng widget Material chuẩn trước; custom cần `Semantics`, `Tooltip`, trạng thái checked/selected/button và focus. Không double-read label. Kiểm tra thứ tự logic khi layout hai cột.
- Dùng `TextPainter` với TextScaler và locale khi thực sự cần đo. Không dựa vào số ký tự để quyết định width.

Ví dụ minh họa (không phải patch tự động; điều chỉnh tên token theo implementation đã duyệt):

```dart
TextStyle semanticBody(Color color) => TextStyle(
  fontFamily: 'Nunito',
  fontSize: 16,
  height: 24 / 16,
  fontWeight: FontWeight.w400,
  letterSpacing: 0,
  color: color,
);
```

```dart
// Trong widget: lấy theme/tokens thay vì hard-code TextStyle như ví dụ xây token.
Text(
  label,
  style: Theme.of(context).textTheme.bodyLarge,
  softWrap: true,
);
```

```dart
// Ví dụ hit target; dùng component sẵn có nếu đã có semantics/tooltip.
IconButton(
  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
  tooltip: localizedLabel,
  onPressed: onPressed,
  icon: const Icon(Icons.close, size: 24),
);
```

Không copy các số ở ví dụ vào mọi page; triển khai tại theme/component shared.

## 12. Quy chuẩn UI theo nhóm nghiệp vụ Hoa Nắng

| Workspace | Mật độ | Typography và thông tin ưu tiên |
|---|---|---|
| Parent | Comfortable | Body16/24, tên bé17/25 hoặc18/25; trạng thái hôm nay, dị ứng và đón trả nổi rõ; ít số liệu thừa |
| Teacher / head_teacher / assistant | Standard | Row16/24, metadata14/20; lớp, trạng thái điểm danh, sổ chăm sóc, dị ứng; bulk action rõ |
| Principal / vice_principal | Standard/dense có chọn lọc | KPI26/34, label14/20; duyệt cần đọc nội dung chi tiết; không phơi dữ liệu ngoài quyền |
| Accountant / chief accountant | Dense có kiểm soát | Số tiền 16–26, căn cuối cột; label14/20; thao tác tài chính rõ, không micro-font |
| HR / office admin | Standard/dense | Tên nhân viên16/24, ca làm14/20; phân biệt lương cá nhân với lương tổng thể |
| Chef / kitchen helper | Standard | Suất ăn, thực đơn, số lượng16–22; cảnh báo dị ứng body16+; hit target ≥48 trong môi trường bếp |
| Guard/security | Comfortable/action-oriented | Tên trẻ và người đón17–22, xác minh và trạng thái rõ; action chính ≥54; không dùng màu một mình |
| Nurse/cleaner/maintenance/driver | Standard | Workspace đúng quyền, không ép 5 tab; chỉ hiển thị nghiệp vụ API được hỗ trợ |

Đối với dữ liệu trẻ, thông tin dị ứng, đón trả, tài chính, nhân sự: không thay đổi quyền, trạng thái server, dữ liệu tải hoặc tính hợp lệ của thao tác khi chỉ tối ưu giao diện. Không thu nhỏ text cảnh báo để vừa card.

## 13. Mẫu bố cục định lượng

### 13.1. Home phụ huynh ở viewport 390dp

- Gutter trái/phải 20 → content width 350.
- AppBar min56 + safe top; title19/26; action bell48.
- Child selector row min72; avatar48; gap12; tên16–18.
- Gap 16 → hero status card padding16; title18/25, supporting14/20.
- Gap 24 → Section title22/30; gap8–12 → các shortcut.
- Nếu dùng 2 cột, gap12 → mỗi cột (350−12)/2 =169. Mỗi tile min theo nội dung, không ép chiều cao để cắt chữ.
- Gap24 → timeline sổ chăm sóc; row min72; text16/24, timestamp14/20.
- Bottom nav đủ target + safe area; content cuối không bị che.
- 320dp: content width 288; 2 cột với gap12 → 138, dưới min đề xuất152 nên chuyển một cột.
- 200%: layout wrap và tăng chiều cao, không scale toàn bộ hình/spacing theo text.

### 13.2. Form đăng nhập

- Max width560; gutter24 ưu tiên, dưới compact dùng16 nếu cần.
- Mascot 128 hoặc nhỏ hơn theo viewport, không chiếm hết chiều cao keyboard.
- Title28/36, description16/24; gap8.
- Gap24 → label16/24, gap8 → field min54.
- Field group gap16; lỗi14/20 bên dưới gap4–8.
- CTA min54, gap24 trước CTA; legal/support đọc được tối thiểu14, wrap.
- Ở landscape/keyboard: scroll, giữ focus, không cố định hero trên nửa màn.

### 13.3. Hàng danh sách điểm danh

- Gutter20; padding H12–16, V12; avatar40, gap12.
- Tên trẻ16/24 w700; lớp/metadata14/20; gap4.
- Trạng thái badge 14/20 khi quan trọng; không dùng màu duy nhất.
- Tap target action min48; nếu tên quá dài hoặc text scale lớn chuyển trailing xuống dòng.
- Row min72, không fixed 72. Dị ứng có line riêng và đọc đầy đủ.

### 13.4. Hàng thu phí

- Label16/24, số tiền16/24 w700 hoặc financial26/34 cho tổng.
- Số tiền không truncate; khi width thiếu, chuyển tiền xuống dòng.
- Hiển thị kỳ phí, trạng thái, cập nhật; phụ huynh chỉ đọc theo contract.
- Kế toán có action theo quyền; confirm chi/thu nêu đủ đối tượng và số tiền.
- Timeout: báo chưa xác minh; không hiển thị biên lai giả.

### 13.5. Xác minh đón trẻ

- Tên trẻ 20–22, tên người đón17, trạng thái16; warning16/24 trở lên.
- Mã xác minh nếu API hỗ trợ, QR đủ tương phản và có lựa chọn thao tác thay thế.
- CTA xác nhận min54 tách khỏi hủy; không dùng swipe-only.
- Nội dung xác minh không bị che bởi sheet/keyboard; server xác nhận trước success.

## 14. Chuẩn hóa trạng thái, lỗi và feedback

| State | UI |
|---|---|
| Initial loading | skeleton gần hình học content hoặc indicator có semantics |
| Refreshing | giữ dữ liệu hợp lệ; indicator không xóa màn |
| Empty | giải thích không có dữ liệu, CTA phù hợp nếu được quyền |
| Success | hiển thị dữ liệu thực, thời điểm cập nhật nếu cần |
| Partial | section lỗi riêng; phần khác vẫn hoạt động; không giả giá trị 0 |
| Offline | thông báo, retry; không tạo dữ liệu xác nhận giả |
| Error | nguyên nhân dễ hiểu, thao tác lại phù hợp |
| Unauthorized | chuyển luồng auth theo contract |
| Forbidden | nêu giới hạn quyền, không render data đã thu hồi |
| Module disabled | ẩn/chặn theo tenant, fallback route phù hợp |
| Maintenance | thông báo riêng, không nhầm mật khẩu sai |
| Unknown write | xác minh kết quả trước khi người dùng thử lại |
| Disabled control | có lý do nếu cần; không dùng disabled thay security |

Không làm sạch lỗi bằng `catch` rỗng. Không thay đổi BLoC/Repository để phục vụ animation hoặc skeleton. Tất cả state theo hợp đồng app.

## 15. Design token governance và Flutter migration

### 15.1. Nguồn sự thật

1. `design-system/tokens.json` hiện tại là baseline. Đề xuất thêm semantic alias/letterSpacing/component metrics vào schema đã duyệt; file `HOA_NANG_UI_UX_MICRO_TOKENS_PROPOSED.json` chỉ là overlay tham chiếu.
2. `lib/core/theme/app_tokens.dart` sở hữu spacing/radius/sizes/duration primitive hiện có.
3. `lib/app/theme/app_theme.dart` ánh xạ ThemeData/Material component. Nếu có export/alias ở `lib/app/theme`, dùng đúng ranh giới hiện tại; không tạo module trùng.
4. Shared component tại `lib/core/widgets/` (`app_button.dart`, `app_text_field.dart`, `app_inputs.dart`, `app_card.dart`, `app_states.dart`, `lucian_*`) phải ưu tiên sửa tập trung.
5. Feature sử dụng style, theme, component chung. Chỉ exception có tên, lý do và visual evidence. Không auto replace mọi `SizedBox` hay `TextStyle` vì geometry icon/chart khác typography.
6. Figma variables: primitive → semantic → component, modes light/dark; component variants size, state, density. Tên token phải map với code. Không yêu cầu tạo Figma nếu không có file/quyền.

### 15.2. Audit code trước khi sửa

Tìm kiếm bằng `rg` hoặc script phân tích Dart AST, rồi phân loại hợp lệ và vi phạm. Đây là ví dụ inventory, không kết luận mọi match là lỗi.

```bash
rg -n 'fontSize:|letterSpacing:|TextStyle\(|height:|maxLines:|TextOverflow\.' lib --glob '*.dart' --glob '!lib/l10n/gen/**'
rg -n 'textScaleFactor|TextScaler.noScaling|withNoTextScaling|withClampedTextScaling|FittedBox' lib
rg -n 'EdgeInsets\.|SizedBox\(|BorderRadius\.|Duration\(milliseconds:' lib --glob '*.dart'
rg -n 'MaterialTapTargetSize.shrinkWrap|VisualDensity.compact|GestureDetector|InkWell|IconButton' lib
rg -n 'TextAlign.justify|forceStrutHeight|TextHeightBehavior|softWrap: false' lib
```

Lập bảng file:line, feature, semantic intent, before, after, severity, test. Soát generated code riêng, không sửa file l10n generated bằng tay. Ưu tiên mismatch M01–M14. Không thêm wrapper pass-through hoặc đổi API. Tuân thủ AGENTS.md, Full BLoC, Clean Architecture, không Cubit; nếu muốn thay rule 350 dòng thì cần quyết định engineering riêng, không lách gate.

### 15.3. Trình tự triển khai

| Phase | Mục tiêu | Exit gate |
|---|---|---|
| A0 | Snapshot commit mới nhất, inventory + before goldens | Baseline và source refs |
| A1 | Đồng bộ type tokens, AppTheme, semantic alias | Token consistency tests; không đổi nghiệp vụ |
| A2 | Spacing, button, field, icon target, card, row, nav | Component test matrix Light/Dark VI/EN |
| A3 | Sửa layout/scaling cho auth, parent, teacher | 320/390/430 + 200%, không overflow |
| A4 | Rà soát principal/accounting/hr/chef/guard/support | Không vi phạm quyền, thao tác critical test |
| A5 | Motion, semantics, glass, contrast, density | Reduce motion, contrast, target, talkback/voiceover |
| A6 | Kiểm thử regression & rollout | CI xanh đúng SHA, evidence thật, sign-off |

## 16. Bộ kiểm thử, rubric và nghiệm thu

### 16.1. Ma trận thiết bị

| Logical viewport | Mục tiêu |
|---|---|
| 320×568 | Nhỏ, long text, stress |
| 360×640 / 360×800 | Android phổ thông |
| 375×667 / 390×844 | iPhone nhỏ và phổ biến |
| 412×915 / 430×932 | Phone rộng |
| 600×900 / 768×1024 | Tablet portrait, split |
| 844×390 / 1024×768 | Landscape, keyboard |
| 1280×800 | Layout rộng nếu hỗ trợ |

Kết hợp VI/EN, Light/Dark, text 1.0/1.3/1.5/2.0 (widget test) + hệ điều hành max thực, high contrast/reduce motion, safe-area notch, keyboard, long text. Không cần Cartesian toàn bộ cho tất cả màn; full matrix trên shared components, pairwise trên từng màn, toàn bộ case critical chạy với 320 + 200%. Demo dùng dữ liệu giả, che dữ liệu nhạy cảm; không đưa mật khẩu vào báo cáo.

### 16.2. Flutter tests

```dart
testWidgets('core screen accessibility', (tester) async {
  final handle = tester.ensureSemantics();
  addTearDown(handle.dispose);
  // Pump screen fixture đúng role/tenant/module.
  // await tester.pumpWidget(...);
  // await tester.pumpAndSettle();
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
});
```

Snippet minh họa: phải bổ sung fixture thật; không chạy test rỗng rồi đánh dấu PASS. `textContrastGuideline` không thay thế đo contrast ảnh/overlay và manual screen reader. Widget test cần kiểm tra `tester.takeException()` và explicit visibility/reachability của các CTA; không chỉ không crash. Goldens phải pin font, platform/DPR, locale, theme và fake time; không update golden hàng loạt để che regression.

### 16.3. Checklist kiểm định (MUST)

- [ ] Tất cả role screen và modal inventory tại commit mới đã được đối chiếu, có owner và trạng thái.
- [ ] Text chính dùng semantic token; không tự tạo font size tùy ý.
- [ ] Font Nunito VI/EN không mất dấu, không giả weight, không dùng font trái license.
- [ ] Line-height, baseline, label–field, title–subtitle và paragraph gap đúng.
- [ ] Spacing, gutter, radius, border, icon đúng semantic token.
- [ ] 48×48 target thực, không overlap, đủ label/semantics.
- [ ] Nội dung quan trọng không bị ellipsis; 320dp + 200% vẫn thao tác được.
- [ ] Dark/light, tenant accent, pressed/focus/disabled/overlay contrast được đo.
- [ ] Keyboard/safe area/modal không che field hoặc primary CTA.
- [ ] Danh sách dài, tablet, landscape, split screen, localization hoạt động.
- [ ] Không có hard-code strings, lỗi date/currency/format, duplicate text scaling.
- [ ] Reduce Motion, TalkBack, VoiceOver, keyboard focus đạt test thật.
- [ ] Screen state loading/empty/error/partial/offline/forbidden đúng nghiệp vụ.
- [ ] Không tạo mock data, không bỏ quyền/guard, không thay đổi API.
- [ ] Không sửa BLoC/Repo ngoài nhu cầu UI đã phê duyệt; không import cycle.
- [ ] Golden, widget, integration, physical evidence và CI report gắn SHA.

### 16.4. Rubric đánh giá (đề xuất, chưa chấm app)

| Nhóm | Trọng số |
|---|---:|
| Typography, đọc hiểu, line-height | 20 |
| Spacing, alignment, responsive | 15 |
| Component consistency & touch | 15 |
| Accessibility & contrast | 20 |
| State, error, UX writing & localization | 10 |
| Điều hướng theo nghiệp vụ và role | 10 |
| Motion, hiệu năng & assets | 5 |
| Governance, regression và evidence | 5 |
| Tổng | 100 |

Chấm từng nhóm theo tỷ lệ tiêu chí có bằng chứng: verified/total applicable (không tính N/A đã giải trình); không tự cộng điểm cho chưa test. P0 (rò dữ liệu, thao tác an toàn sai, CTA bị che, mất nội dung quan trọng, không thao tác được khi accessibility, giao dịch giả) chặn nghiệm thu dù điểm tổng cao. Mục tiêu nội bộ ≥90/100 và không còn P0/P1; không gọi là đạt chuẩn production chỉ dựa score.

## 17. Issue registry triển khai cho Agent

| ID | Priority | Công việc | Tiêu chí thoát |
|---|---|---|---|
| MIC-001 | P1 | Đồng bộ source spec, links, version, token schema | Không link sai, nguồn sự thật rõ |
| MIC-002 | P1 | Mapping toàn bộ type slots + aliases | Test size/lineHeight/weight/tracking; không magic font size |
| MIC-003 | P0 | Font scale/reflow, tránh fixed height & clamp | 320dp+200%, OS max test |
| MIC-004 | P1 | Nunito glyph, VI/EN, number typography | Dấu, fallback, tiền, tên dài |
| MIC-005 | P1 | Grid/gutter/spacing/radius | Before/after shared + screens |
| MIC-006 | P0 | Touch target và semantics | Guideline tests và manual |
| MIC-007 | P0 | Contrast toàn trạng thái và tenant color | Contrast evidence trên render |
| MIC-008 | P1 | Button/field/nav/sheet/list consistency | Component states, keyboard, modal |
| MIC-009 | P0 | Nghiệp vụ critical pickup/allergy/finance | Không mất thông tin, không fake success |
| MIC-010 | P1 | Density từng role và tablet | Screen matrix, scope regression |
| MIC-011 | P1 | Motion/reduced motion/haptic | Duration tokens, profile evidence |
| MIC-012 | P1 | UX writing, l10n, date/currency | ARB/format tests |
| MIC-013 | P1 | Asset/icon sizing & performance | Aspect, DPR, render test |
| MIC-014 | P1 | QA matrix, goldens, physical | SHA, fixtures, no skipped test |
| MIC-015 | P1 | Token drift prevention | Lint/AST or allowlist, no false positives |
| MIC-016 | P0 | Bảo toàn phân quyền/tenant/API/state | Regression 7 role + subtype, module combinations |

## 18. Master prompt triển khai

> Đọc AGENTS.md, design-system/tokens.json, design-system/HOA_NANG_UI_UX_MASTER_SPEC.md, tài liệu MICRO DESIGN STANDARD và JSON đề xuất. Kiểm tra nhánh hiện tại và ghi BASELINE_COMMIT. Thực hiện audit UI/UX từng màn và component hiện có theo issue registry, ưu tiên sửa tập trung semantic typography, line-height, spacing, sizing, theme, touch targets, accessibility, responsive, UX writing và motion. Dùng tài liệu này như chuẩn đề xuất sau phê duyệt; không ghi đè token v7 máy móc, không tái tạo app, không đổi nghiệp vụ hoặc API, không thêm chức năng giả, không bỏ role/tenant guard, không sửa l10n generated. Giữ Full BLoC và Clean Architecture. Tách code theo trách nhiệm thực tế, không wrapper thừa. Kiểm thử VI/EN, Light/Dark, 320–1280dp, 200% font scaling và máy thật. Với mọi task: ghi mã, file:line, before/after, test, kết quả, bằng chứng SHA, blockers. Không tự tuyên bố PASS/VERIFIED khi chưa test. Các hạng mục không bị chặn tiếp tục theo thứ tự A0–A6. Nếu conflict giữa spec mới và hiện tại, ghi decision log để chủ dự án duyệt; không làm thay đổi hành vi an toàn. Xuất báo cáo diff, test report, token changelog, screenshot before/after, remaining issues.

Đầu ra tối thiểu: `UI_MICRO_AUDIT.md`, `UI_MICRO_ISSUES.md`, `TOKEN_MIGRATION_MAP.md`, `UI_MICRO_QA_REPORT.md`, `VISUAL_EVIDENCE/` và các test. Không upload ảnh có thông tin trẻ thật.

## 19. Nguồn tham khảo công khai

Đối chiếu ngày 04/12/2026. Số liệu nguồn khác nhau theo nền tảng; các bảng Hoa Nắng là quyết định riêng, không suy ra chính xác thiết kế nội bộ của app khác.

1. Google — Material Design 3 in Compose, mục Typography: https://developer.android.com/develop/ui/compose/designsystems/material3
2. Apple HIG — Typography: https://developer.apple.com/design/human-interface-guidelines/typography
3. Apple HIG — Buttons, Accessibility: https://developer.apple.com/design/human-interface-guidelines/buttons ; https://developer.apple.com/design/human-interface-guidelines/accessibility
4. Atlassian Design — Typography: https://atlassian.design/foundations/typography
5. Atlassian Design — Spacing: https://atlassian.design/foundations/spacing
6. IBM Carbon — Type sets: https://www.carbondesignsystem.com/building-blocks/foundations/typography/type-sets
7. Microsoft Fluent 2 — Typography: https://fluent2.microsoft.design/typography
8. W3C — WCAG 2.2, đặc biệt SC 1.4.3, 1.4.4, 1.4.11, 1.4.12, 2.4.11, 2.5.8: https://www.w3.org/TR/WCAG22/
9. Flutter — UI design & styling: https://docs.flutter.dev/ui/accessibility/ui-design-and-styling
10. Flutter — Accessibility testing: https://docs.flutter.dev/ui/accessibility/accessibility-testing
11. Flutter — TextScaler và nonlinear scaling: https://docs.flutter.dev/release/breaking-changes/deprecate-textscalefactor ; https://docs.flutter.dev/release/breaking-changes/android-14-nonlinear-text-scaling-migration
12. Android Developers — Window size classes: https://developer.android.com/develop/adaptive-apps/guides/use-window-size-classes
13. Google Android Accessibility — Touch target size: https://support.google.com/accessibility/android/answer/7101858
14. Apple — Layout: https://developer.apple.com/design/human-interface-guidelines/layout
15. Repository Hoa Nắng — https://github.com/danhhoa20005/hoa-nang-mobile/tree/2be3ec4/design-system
16. Repository Hoa Nắng — https://github.com/danhhoa20005/hoa-nang-mobile/blob/2be3ec4/lib/core/theme/app_tokens.dart
17. Repository Hoa Nắng — https://github.com/danhhoa20005/hoa-nang-mobile/blob/2be3ec4/lib/app/theme/app_theme.dart
18. Repository Hoa Nắng — https://github.com/danhhoa20005/hoa-nang-mobile/blob/2be3ec4/AGENTS.md

**Kết luận:** Đóng góp của chuẩn vi mô này là biến các quyết định nhỏ trong UI thành token, ngữ nghĩa, nguyên tắc reflow và kiểm thử có thể kiểm chứng. Không nhất thiết mọi màn đều giống nhau về mật độ; mọi màn phải nhất quán về hệ thống, khả năng đọc, thao tác, an toàn và chất lượng.
