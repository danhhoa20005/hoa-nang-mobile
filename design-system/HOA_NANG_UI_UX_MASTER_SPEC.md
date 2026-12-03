# HOA NẮNG MOBILE — GREEN & SUNSHINE DESIGN SYSTEM

**Đặc tả nghiên cứu và triển khai UI/UX lấy cảm hứng từ Duolingo**  
Phiên bản đề xuất: 3.0.0 · 01/12/2026  
Đối tượng: Product Owner, UI/UX Designer, Illustrator, Motion Designer, Flutter Engineer, QA và coding agent.  
Repository: https://github.com/danhhoa20005/hoa-nang-mobile

> **Tuyên ngôn:** Nhìn vui như một sản phẩm giáo dục, thao tác nhanh như một công cụ chuyên nghiệp, đáng tin như một hệ thống chăm sóc trẻ. Mọi hình ảnh, chuyển động và lời nói đều phục vụ một nhiệm vụ thật.

## 0. Cách đọc, phạm vi và mức độ tin cậy

Đây là đặc tả triển khai mới cho ứng dụng quản lý trường mầm non Hoa Nắng dành cho phụ huynh và giáo viên. Không biến app thành ứng dụng học ngoại ngữ. Không sao chép logo, cú Duo, nhân vật, font độc quyền, âm thanh, mã nguồn hoặc asset của Duolingo; học nguyên lý thiết kế và tạo bộ nhận diện nguyên bản. Không tuyên bố tương thích, được tài trợ hoặc liên kết với Duolingo.

- **[R]** = nghiên cứu tài liệu công khai do Duolingo/nhà cung cấp công bố. **[O]** = phân tích quan sát hoặc nguồn thứ ba; không phải design tokens mobile chính thức. **[H]** = yêu cầu/đề xuất riêng cho Hoa Nắng. **[P]** = bằng chứng từ repository dự án. Mọi kích thước, tỷ lệ hình, thời lượng motion, ngân sách và KPI trong đặc tả này là [H] nếu không ghi khác.
- MUST: bắt buộc; SHOULD: nên làm, có thể đổi nếu giải trình bằng kiểm thử; MAY: tùy chọn. P0: blocker an toàn/đúng nghiệp vụ/khả năng thao tác; P1: cốt lõi trải nghiệm; P2: tinh chỉnh.
- `VERIFIED` chỉ khi có bằng chứng chạy/test phù hợp. `IMPLEMENTED_NOT_VERIFIED`, `BLOCKED_EXTERNAL`, `NOT_APPLICABLE`, `TODO` phải ghi rõ nguyên nhân. Không suy từ ảnh mockup ra API hoặc chất lượng production.
- Tài liệu này đề xuất thay đổi thẩm mỹ so với manifesto và tokens hiện tại, **không ghi đè hợp đồng API, bảo mật, l10n, phân quyền, kiến trúc, release gate**. Chủ dự án phê duyệt nhận diện trước rollout. Tệp `hoa_nang_green_sunshine_tokens.json` là bộ token đề xuất đi kèm, chưa phải schema drop-in của repo.
- Phạm vi: design foundations, component, illustration/character, icon, animation, audio, copy, UX, accessibility, tài liệu Figma, Flutter, asset pipeline, 51 route và 1 modal theo inventory, testing và release.
- Phương pháp: đọc nguồn chính thức, đối chiếu phân tích web, đọc file repository nhánh main. Không đo trực tiếp native Duolingo, không có bộ Figma nội bộ, không cài APK Hoa Nắng hoặc chạy test. Không nhận định đây là bản sao pixel-perfect hay thông số nội bộ.

## 1. Nghiên cứu Duolingo: điều gì tạo nên bản sắc?

### 1.1. Từ hình minh họa đến giao diện sản phẩm

[R01] Duolingo mô tả quá trình chuyển từ hình cứng, màu dịu sang hình tròn, màu tươi và nền trắng vào giai đoạn thiết kế Duolingo KIDS và cải tiến sản phẩm năm 2018. Điều đáng học là một ngôn ngữ hình học có thể tái sử dụng cho icon, nhân vật và UI, giúp sản xuất nhanh và nhận biết tốt ở kích thước nhỏ. Hình minh họa cần mang thông tin, có điểm nhấn và nhịp điệu hình khối; phóng đại có chủ đích tạo cảm xúc. Hình đơn giản nhưng không đồng nghĩa thiếu cá tính.

[R02] Khi xây dựng dàn nhân vật con người, Duolingo bắt đầu từ những đặc trưng hình dáng chung của mascot, rồi phân biệt từng người bằng silhouette, tỉ lệ, tính cách và trang phục. Hoa Nắng cần hệ thống tương tự nhưng dùng motif hoa, tia nắng, hạt mầm và đường cong riêng, không dùng lại cấu trúc nhận diện nhân vật Duolingo.

[R03] Hướng dẫn typography công khai nêu Feather Bold dành cho headline ngắn (font độc quyền); DIN Next Rounded dành cho nội dung dài; Nunito là font thay thế miễn phí có tính tròn. Quy tắc headline Feather trong tài liệu thương hiệu không phải quy tắc áp đặt cho mọi label mobile. Hoa Nắng dùng Nunito và viết tiếng Việt đúng dấu.

[R04] Bài viết cải tiến core tabs mô tả cách thống nhất cấp độ header, giảm kiểu chữ, bỏ khung dư thừa, thử prototype, overlay design và dogfooding đa ngôn ngữ/thiết bị. Không phải màn nào cũng cần card; phân nhóm bằng khoảng cách trước, viền khi cần.

[R05] Thiết kế home theo lộ trình giúp người học biết bước tiếp theo. Áp dụng vào Hoa Nắng bằng trình tự công việc thực tế (đến trường → ăn → ngủ → hoạt động → ra về) chứ không dựng cây bài học, XP hoặc khóa trạng thái.

[R06] Rive cho phép nhân vật chuyển trạng thái theo dữ liệu và phản ứng của người dùng. Tách pose/mouth/idle và events giúp animation phản hồi thật thay vì clip dài chạy cứng. Với Hoa Nắng không cần lip-sync nếu không có nhiệm vụ rõ ràng.

[R07–R09] Duolingo sử dụng nghiên cứu định tính, thử nghiệm có đối chứng, dữ liệu hành vi và cải tiến lặp. Hoa Nắng đo thời gian hoàn thành tác vụ, tỷ lệ lỗi và mức độ an tâm thay vì tối đa hóa thời gian mở app. [R10] Server-driven UI là cách họ tăng khả năng thử nghiệm; với dự án hiện tại chỉ học nguyên lý cấu hình an toàn, không triển khai SDUI phức tạp ngay.

[O01–O03] Các tài liệu phân tích công khai về giao diện web cung cấp ví dụ bảng màu, border, nút có đáy cứng. Chúng khác nhau về font/độ bo và không đại diện mọi phiên bản native. Dùng để đối chiếu, không tải font/asset từ CDN không rõ giấy phép, không nhúng mã nguồn của guide khi chưa kiểm tra license.

### 1.2. Bản đồ chuyển giao nguyên lý

| Nguyên lý | Hoa Nắng làm | Không làm |
|---|---|---|
| Nhận diện nhất quán | Trắng + xanh lá + vàng nắng; silhouette tròn; bộ token duy nhất | Copy chữ Duolingo hoặc biểu tượng cú |
| Tactile UI | Nút đáy 4dp, mặt nút hạ xuống khi nhấn, viền rõ | Đổ bóng mờ toàn trang, glassmorphism, hiệu ứng 3D clay |
| Một mục đích chính | CTA nổi bật; thao tác liên tục trong flow | Nhiều CTA xanh cạnh nhau; banner khuyến mại |
| Nhân vật kể chuyện | Mascot chào, trợ giúp, empty state | Mascot che thông tin y tế hoặc bàn giao |
| Phản hồi rõ | Pending, success, error có icon + chữ | Confetti trước khi server xác nhận |
| Lộ trình dẫn đường | Nhật ký theo giờ, checklist công việc giáo viên | XP, streak bắt buộc, bảng xếp hạng trẻ |
| Động lực tích cực | Xác nhận đã hoàn tất, lời nhắc tùy chọn | Thông báo đổ lỗi, tạo áp lực phụ huynh |
| Tinh chỉnh dựa trên test | Test prototype, overlay, usability | Thay API, fake số liệu hoặc bỏ role guard để đẹp |

## 2. Baseline Hoa Nắng và các ràng buộc bất biến

[P01–P06] Kiểm tra các file `README.md`, `AGENTS.md`, `design-system/tokens.json`, `docs/SCREEN_INVENTORY.md`, `docs/02_API_CONTRACT.md`, `lib/core/theme/app_colors.dart`, `lib/core/theme/app_tokens.dart`, `lib/features/auth/presentation/pages/login_page.dart` và `pubspec.yaml` trên main.

- `tokens.json` v2.0.0: Royal Indigo `#3F59D1`, teacher green `#1E6F54`, background `#F6F8FF`, nhận diện 3D Clay. `AppPalette` có role primary, hero gradient, shadow, pastel. Cần migrate cả theme extension, style helper, golden, thiết kế nguồn; không thay từng màu hardcode.
- `app_tokens.dart` đã có AppSpacing, AppRadius, AppSizes, AppDurations và breakpoint. Tái sử dụng, sửa chỗ lệch giữa JSON và Dart, không tạo bộ token thứ hai. `AGENTS.md` yêu cầu **core/theme** không import ngược app; kiểm tra lớp re-export nếu tồn tại.
- `pubspec.yaml` đã khai báo Nunito 400–800, `flutter_svg`, `vector_graphics`, `animations`, Full BLoC, go_router. Chưa thấy Rive trong file được đọc; cần spike riêng, xác minh compatibility/license và fallback trước thêm dependency.
- `login_page.dart` có hero 276dp + safe area, card chồng ở y=232, gradient và shadow. Thay bằng bố cục tự co giãn, mascot spot, không áp chiều cao cứng. Giữ `_SignedOutBanner`, `LoginForm`, AuthBloc và xử lý mã trường.
- `docs/SCREEN_INVENTORY.md` ghi 51 route; bảng thực tế liệt kê S01–S04, P01–P24 (P02 là modal), T01–T24. Agent phải đối chiếu router thực tế và không nhầm modal với route. Không thêm màn production giả.
- `POST /auth/login` nhận `username`, `password`, `schoolCode?`. `POST /auth/register` luôn 403 theo contract; không có refresh token; đổi mật khẩu 8–72 ký tự, khác mật khẩu cũ, bắt buộc đăng nhập lại. **Không có public signup trong production.** Mẫu đăng ký trong thiết kế là concept bị khóa (P0), không tự kích hoạt. Luồng quên mật khẩu, Google/Apple sign-in, OTP chỉ xuất hiện sau khi có API/quy trình thật được duyệt.
- Không cho tự chọn role để phân quyền. Server quyết định user/tenant/role/scope. Parent chỉ thấy con liên kết, teacher chỉ lớp được giao; không có duyệt đơn nghỉ lớp cho giáo viên theo contract hiện tại. Học phí parent chỉ đọc. Không thêm nút thanh toán trực tuyến giả.
- Duy trì HTTPS staging/prod, secure storage JWT, memory-only cho dữ liệu trẻ/y tế/tài chính, không log thông tin nhạy cảm. Không optimistic update điểm danh/bàn giao/thanh toán; mutation timeout cần reload xác minh. Trạng thái unknown khác empty, khác success.

## 3. Thiết kế nhận diện và hệ màu

### 3.1. Hướng Green & Sunshine

[H] Nền trắng là canvas chính; xanh lá sáng là dấu nhận diện/action; vàng là màu đặc trưng của mascot Hoa Nắng. Giữ vai trò bằng label và icon thay vì hai bộ màu UI rời nhau. Một màn thông thường chỉ một CTA chính xanh, icon minh họa dùng 1–3 màu bổ trợ. Tỷ lệ gợi ý 70–80% diện tích trung tính, 10–20% xanh, còn lại vàng/sky/pink tùy ngữ cảnh, không phải công thức cứng. Ảnh trẻ thật chỉ sử dụng nếu quyền và nguồn hợp lệ.

| Palette tham chiếu [O] | HEX | Cách dùng ở Hoa Nắng |
|---|---|---|
| Green | #58CC02 | Brand, mặt nút xanh với chữ tối |
| Light green | #89E219 | Highlight minh họa, progress highlight |
| Green depth | #58A700 | Lip nút, không dùng mặc định cho body text |
| Snow | #FFFFFF | Background/surface |
| Dark ink | #4B4B4B | Text chính |
| Gray | #777777 | Tham chiếu text phụ; dùng #666666 trên nền input |
| Neutral line | #E5E5E5 | Viền trang trí, divider, track |
| Polar | #F7F7F7 | Input, subtle surface |
| Sky | #1CB0F6 | Minh họa/điểm nhấn; text link dùng màu đậm |
| Sun | #FFC800 | Tia nắng, icon hoạt động |
| Orange | #FF9600 | Bữa ăn, minh họa |
| Red | #FF4B4B | Cảnh báo minh họa; text lỗi dùng màu đậm |
| Purple | #CE82FF | Ngủ nghỉ, hoạt động |

Bảng màu tham khảo từ [O01–O03]; đối chiếu brand palette qua bản lưu/nguồn phân tích do trang gốc một số đường dẫn chuyển hướng. Màu sắc riêng của Hoa Nắng phải được kiểm tra tương phản theo cặp, không coi mọi màu thương hiệu tự nhiên đạt accessibility.

### 3.2. Semantic tokens (bắt buộc dùng theo vai trò)

| Token | Light | Dark | Ý nghĩa |
|---|---|---|---|
| background | #FFFFFF | #182218 | Canvas |
| surface | #FFFFFF | #202820 | Card, sheet |
| surfaceSubtle | #F7F7F7 | #283428 | Input, vùng nhóm |
| textPrimary | #4B4B4B | #F3F6EF | Nội dung |
| textSecondary | #666666 | #B3C0B1 | Mô tả/placeholder |
| brandGreen | #58CC02 | #8BDA52 | Màu nhận diện |
| onBrand | #203300 | #142800 | Chữ trên green |
| buttonDepth | #58A700 | #407A27 | Đáy nút |
| actionStrong | #2E7D00 | #8BDA52 | CTA thay thế tương phản |
| onActionStrong | #FFFFFF | #142800 | Chữ CTA đậm |
| outlineSubtle | #E5E5E5 | #435043 | Viền không thiết yếu |
| outlineInteractive | #858585 | #90A08E | Viền điều khiển thiết yếu |
| focusRing | #0075B8 | #80CBFF | Focus/link |
| danger | #B3261E | #FFB4AC | Lỗi, kèm biểu tượng |
| dangerAction | #C43B38 | #FFB4AC | Hành động phá hủy, text theo cặp |
| disabledContainer | #E5E5E5 | #394539 | Disabled |
| disabledText | #666666 | #B3C0B1 | Disabled label |

Tệp JSON đi kèm mở rộng thành activity pairs, status pairs, dark mode, component tokens, motion và asset budget. Audit tính toán 40 cặp màu opaque đề xuất đều đạt ngưỡng tương phản tương ứng; đây chưa phải kiểm thử accessibility trên thiết bị. Dùng ThemeExtension cho token ngoài ColorScheme. Không đổi ý nghĩa theo feature.

### 3.3. Tương phản và trạng thái nghiệp vụ

[H] Đã tính theo WCAG relative luminance: trắng trên #58CC02 = 2.09:1 (không đạt); #203300 trên #58CC02 = 6.55:1; trắng trên #2E7D00 = 5.19:1; #4B4B4B trên trắng = 8.72:1; #666666 trên #F7F7F7 = 5.36:1; #858585 trên #F7F7F7 = 3.44:1; #0075B8 trên trắng = 4.96:1. Chốt default **mặt nút xanh sáng + chữ xanh rất tối**. Nếu owner muốn chữ trắng, dùng variant `actionStrong` xanh đậm. Không dùng chữ trắng trên vàng, sky hoặc green sáng. Border nhạt được phép cho trang trí; control cần đường biên đủ rõ, focus nhận biết bằng hình/viền chứ không màu đơn độc. Test tất cả cặp semantic và trạng thái thực tế, bao gồm alpha/compositing.

- Success: xanh + dấu check + hành động đã xác nhận. Pending: vàng nhạt + đồng hồ + lý do/chờ. Danger: đỏ + nhãn chính xác + bước xử lý. Info: xanh dương. Unknown: xám + “Chưa có cập nhật”. Không dùng mascot vui trong lỗi sức khỏe, bàn giao, sự cố dữ liệu.
- Activity palette không đồng nhất với trạng thái: meal peach, sleep lavender, care mint, learning sky, attendance sunshine, emotion rose. Ví dụ “Bữa ăn” cam không phải cảnh báo. Dùng nhãn + icon, tránh xanh/đỏ làm phương tiện duy nhất.
- Dark mode: điều chỉnh độ sáng logo/spot, viền và text; không tự động invert ảnh hoặc toàn bộ palette. Không chỉ tạo dark bằng opacity.

## 4. Typography và nội dung chữ

[H] Nunito làm font chính, 400/500/600/700/800 hiện có. Weight 900 MAY thêm từ nguồn OFL chính thức nếu thật sự cần display; không dùng giả bold/remote font. Kiểm tra file license và đầy đủ glyph tiếng Việt (`ă â ê ô ơ ư đ` cùng dấu chồng). Không gửi font độc quyền hoặc sử dụng font Feather từ nguồn tải lậu. [R03, R11]

| Style | Size/line-height (logical px) | Weight | Dùng cho |
|---|---:|---:|---|
| Display | 32/40 | 800 | Chào mừng, empty quan trọng |
| Page title | 28/36 | 800 | Header cấp 1 |
| Section title | 22/30 | 800 | Nhóm nội dung |
| Card title | 18/25 | 700–800 | Tên tác vụ, bé |
| Body | 16/24 | 400–600 | Nội dung |
| Body emphasis | 17/25 | 700 | Thông tin chính |
| Label / input | 16/24 | 600–700 | Form |
| Button | 16/22 | 800 | CTA |
| Supporting | 14/20 | 500–600 | Gợi ý, lỗi |
| Caption / metadata | 12/18 | 600 | Giờ, nhãn phụ; không dùng cho nội dung chính |
| Financial amount | 26/34 | 800 | Số tiền, canh số nếu font hỗ trợ |
| Tab | 12/16 | 700 | Nhãn điều hướng |

- Dùng sentence case tiếng Việt, headline ngắn. CTA uppercase MAY trong mẫu đối chiếu nhưng mặc định title/sentence case có dấu để tránh chữ dài khó đọc. Không áp quy tắc lowercase Feather vào tên riêng tiếng Việt.
- Letter spacing title -0.2dp đến 0; body 0; button 0.2–0.5dp. Không siết dấu tiếng Việt. Không fixed line-height làm cắt dấu; cho phép line wrap, text scaler của hệ điều hành. Typography không scale theo chiều rộng bằng ratio toàn màn.
- Căn trái nội dung, centered auth headline và empty nếu hợp lý; không justify. Tên bé, lớp, số tiền và trạng thái quan trọng không truncate nếu gây nhầm; text overflow ellipsis chỉ phần phụ, có cách xem đầy đủ. Sử dụng l10n ARB, locale vi/en, intl cho ngày/giờ/số tiền. Không hardcode tiếng Việt mới trong widget.

## 5. Layout, spacing, responsiveness và nhịp thị giác

- Grid cơ sở 4dp. Spacing 4, 8, 12, 16, 20, 24, 32, 40, 48, 64. Mỗi nhóm cùng nhiệm vụ cách 8–12, các nhóm khác nhau 24–32. Lề <360dp: 16; 360–599: 20 (auth SHOULD 24 nếu đủ chỗ); ≥600: 24; max form 440–560, content 640; ≥840 xem xét 2 pane cho list/detail chứ không phóng to nguyên mobile UI.
- Frame chuẩn Figma 390×844 logical; thử thêm 320×568, 360×800, 430×932, 600/840 tablet, landscape, keyboard mở, text scale 1.0/1.3/2.0 và lớn nhất của OS. SafeArea top/bottom; không vẽ status bar trong asset thật. Không cố ép một màn auth vào chiều cao cố định; ưu tiên form, cho scroll, mascot co xuống hoặc ẩn khi cần.
- Header tier A: root tab title 28, top padding 12–16; B: detail back + title 22, app bar min56; C: modal title 22, close/back hit48. Chỉ một title chính; action ở phải nếu quan trọng. Không dock floating dày chiếm nội dung.
- Chỉ dùng card khi nhóm dữ liệu, là một control, hoặc cần phân tách nghĩa. Danh sách dùng khoảng trắng, header, divider. Card static 2dp neutral line, radius16, padding16; không thêm lip cho mọi card. Các tile nhấn được có thể dùng lip 2–4dp.
- Sticky bottom CTA chỉ ở form/flow cần action. Bố trí trên safe area, dịch cùng keyboard hoặc scroll để không che input. Không trùng CTA ở đầu và cuối. Dùng Sliver/ListView.builder cho list dài. Không nhúng ảnh screenshot UI làm widget.

## 6. Component system: thông số chuẩn hóa [H]

| Component | Kích thước / hình học | Hành vi / biến thể |
|---|---|---|
| Primary tactile button | mặt min50, đáy4, tổng min54; radius14, padding 16×12; font16/22 w800 | normal, pressed, focus, disabled, busy, long-label; chỉ kích hoạt một lần |
| Secondary tactile button | mặt50 + lip3–4; outline2; radius14 | nền trắng, linkText đủ tương phản; không cùng sức nặng primary |
| Destructive button | như primary, nền dangerAction | xác nhận rõ hậu quả, không ăn mừng; onDanger theo theme |
| Text/link button | hit min48; chữ14–16 w700 | link có affordance, keyboard/focus; không chỉ đổi màu |
| Icon button | glyph24, hit48; radius12 | tooltip/semantics; hover/focus/pressed |
| Input | min54; radius12; padding ngang16, dọc12; border2 | persistent label, helper, focus, error, disabled, read-only, autofill |
| Password | input + trailing hit48 | show/hide, giữ caret, nhãn “Hiện/Ẩn mật khẩu”, không xóa text |
| Search | min48–54; radius12 | clear hit48, debounce/restartable, không log query nhạy cảm |
| Static card | radius16; padding16; border2 tùy ngữ cảnh | không shadow mờ, content co giãn |
| Selection card | min64; radius14–16; border2 | check/radio + selected outline + label; không chọn role thật |
| Checkbox/radio | glyph24; cả row hit48 | disabled/selected/focus/error; consent mặc định bỏ chọn |
| Switch | visual khoảng48×28; hit48 | text label, trạng thái đọc được; không tự cấp quyền |
| Chip/filter | min32 visual, hit48 qua wrapper; radius12/pill | label + icon; scroll ngang hoặc wrap, multi/single select rõ |
| Status chip | glyph16–18, padding 8×4, radius8 | label + màu semantic; không nhấn nếu chỉ hiển thị |
| Progress bar | height16, pill; inset highlight2–4 | determinate chỉ khi có tổng thật, indeterminate khi không biết |
| List row | min64; avatar40–48, icon24; gap12 | trailing action, focus, nhiều dòng, divider |
| Bottom nav | 5 tab hiện có; 64–72 + safe area; icon24–28; label12 | selected shape + label; preserved tab stack, badge có giới hạn |
| Top app bar | min56, hit48, tier title | back predictable; không ẩn nhãn quan trọng |
| Bottom sheet | radius20–24, handle36×4, padding20 | safe-area/scroll/keyboard, drag có nút đóng, focus restoration |
| Dialog | radius16–20, maxWidth 360–440, padding24 | title/body/CTA; action nguy hiểm không default focus |
| Snackbar/banner | padding12–16, radius12 hoặc full-width | kết quả ngắn, retry/undo khi API hỗ trợ; critical inline persistent |
| Skeleton | cùng hình học nội dung | không fake data, reduced motion static; tránh chớp liên tục |
| Empty/error/offline | spot illustration 96–128 nếu thích hợp | câu rõ + next action; error không giả empty |
| Avatar | 40/48/64; circle hoặc radius16 | fallback chữ cái/icon riêng, không AI ảnh trẻ như thật |
| Date selector | hit48 từng cell, tuần/tháng | text ngày đầy đủ, today/selected/disabled/unknown rõ |
| Timeline row | icon40, gap12, content flex | giờ + event + trạng thái + nguồn; không nối line giả khi thiếu |

### 6.1. Nút tactile — cơ chế hình học và tương tác

Normal: giữ một khung layout min54; base màu sâu ở dưới 4dp; mặt nút chiếm min50dp, x/y=0, radius14. Pressed: dịch mặt xuống +4dp, lip biến mất/thu lại, không đổi kích thước vùng chạm, không thay đổi layout xung quanh. Release/cancel: trả mặt về 0; disabled/busy không onTap; busy giữ chiều rộng, icon spinner có semantic live status. Focus: outline rõ ngoài mặt, không cắt focus ring. Dùng button chuẩn Flutter cho semantics/focus/action hoặc custom `ButtonStyle`/composition, không chỉ `GestureDetector` vô nghĩa với screen reader. Hiệu ứng shadow cứng, không blur. Nhấn nhanh, kéo ra ngoài, long press, keyboard Space/Enter, multi-touch và dispose phải trả state đúng. Không thay đổi navigation khi pointer down.

Pseudo-code (đặc tả, không phải file đã compile):

```dart
// Layout/focus semantics phải do Button/FocusableActionDetector + action phù hợp quản lý.
final faceHeight = max(50.0, intrinsicLabelHeight + 24.0);
final depth = enabled ? 4.0 : 0.0;
final faceOffset = pressed && enabled && !busy ? depth : 0.0;
// outer minHeight = faceHeight + 4; hit area không dịch chuyển.
// Stack: base Positioned(top:4, ...), face AnimatedPositioned(top:faceOffset, ...).
// Chỉ gọi onPressed khi valid release hoặc keyboard/assistive activation.
// Press/release animation 80/120ms; reduced motion: 0ms.
// SubmitStatus từ BLoC; Widget giữ transient pressed/focus, không giữ business state.
```

Không ép fixed 50dp khi text scale lớn; tăng cả face và container. Không để chữ trắng trên green sáng. QA so sánh resting/pressed pixel offset và semantics, verify cancel/disabled/busy. Material ripple nhẹ MAY nhưng không phủ texture mạnh hoặc tạo double animation.

### 6.2. Form và UX lỗi

Mỗi input có label thật (persistent/floating), helper khi cần; placeholder chỉ ví dụ. Validation lỗi sau submit/blur phù hợp, không báo đỏ ngay ký tự đầu. Đưa focus vào lỗi đầu sau submit; giữ giá trị không nhạy cảm theo session, không echo password/PII. Keyboard đúng loại theo contract; autofill hints chính xác (username/password), next/done; paste và password manager không bị chặn. Không hardcode yêu cầu mật khẩu ngoài contract. Consent nếu có phải tách từng điều khoản rõ; không tick trước; chính sách thật có đường dẫn hoặc màn đọc được.

### 6.3. Điều hướng

Giữ 5 tab ParentShell và 5 tab TeacherShell theo route đã có. Parent: Trang chủ, Sổ bé, Đón trả, Tin nhắn, Tài khoản. Teacher: Hôm nay, Lớp, Chăm sóc, Tin nhắn, Cá nhân. Tab icons là một family; selected dùng nền xanh nhạt + icon xanh đậm + chữ, không dựa riêng vào màu. Badge chỉ khi unread thực, cap `99+` nếu cần; screen reader đọc số thật. Tác vụ sâu có back, không thay role. Deep link phải qua guard; reload tab không làm mất state bừa. Dùng route hiện có, không hardcode path bên ngoài AppPaths.

## 7. Illustration Bible — ngôn ngữ hình khối Hoa Nắng

Đây là phần bắt buộc với designer, model tạo ảnh và agent. Tất cả minh họa tạo mới theo [H], lấy nguyên lý hình học từ [R01,R02], không tái tạo asset Duolingo.

### 7.1. Art direction

- Flat vector 2D, màu sắc tươi và bão hòa có kiểm soát, silhouette dễ nhận ra, khối lớn rõ ràng, hình tròn/capsule/rounded rectangle/organic path. Không dùng phong cách 3D clay, photorealistic, glossy, metallic, gradient nhiều tầng, texture, outline đen bao toàn thân, đổ bóng blur, mắt anime, ngón tay chi tiết, tóc sợi.
- Ưu tiên 3–5 màu chính và 1 màu tối làm mặt/chi tiết; một mảng bóng phẳng nếu cần để đọc lớp chồng. Hướng ánh sáng quy ước trên-trái; không cần mô phỏng vật lý. Tương phản rõ giữa hình và nền sáng/tối. Không thêm màu ngẫu nhiên cho cùng một nhân vật.
- Chọn hình lớn/nhỏ có nhịp. Với nhân vật người, phóng đại đặc trưng như tóc, kính, dáng người hoặc trang phục, không phóng đại đặc điểm nhạy cảm/định kiến. Mắt và miệng ít nét, mặt dễ đọc ở 48–96dp.
- Mỗi asset có một ý chính; đừng dùng nền trường học full-screen làm trang login. Spot art nền trong suốt, bounding box thống nhất; scene onboarding tối đa 1–3 nhân vật và vài đạo cụ, nền tối giản. Hạn chế confetti và hình trang trí vô nghĩa.
- Đường nét mềm với radius đủ lớn; đường stroke nếu cần dùng round cap/join nhất quán. Kiểm tra silhouette đen trắng, thu nhỏ 24/48/96dp và lật kiểm tra form. Không dựa riêng vào màu để nhận diện icon.

### 7.2. Mascot chủ đạo: “Nắng” (tên làm việc)

| Thành phần | Đặc tả gợi ý |
|---|---|
| Ý tưởng | Mặt trời nhỏ có cánh tia tròn, hai lá xanh dưới thân; thân thiện, chăm sóc, đáng tin |
| Master grid | viewBox 0 0 256 256; safe inset 12; optical center x=128, trọng tâm khoảng y=136 |
| Silhouette | mặt tròn/oval mềm rộng khoảng 120–132 units; 8 tia dạng pill/rounded wedge quanh thân; 2 lá xanh thấp; không tai cú, không cánh/đầu cú |
| Tỷ lệ | đầu/tia chiếm ~65–75% chiều cao; thân/lá ~20–30%; tay chân tối giản nếu pose cần; giữ cùng tỷ lệ ở front/3⁄4 |
| Mặt | 2 mắt oval tối, đồng tử hướng theo hành động; miệng khối cong; má cam nhạt tùy biểu cảm; không mũi chi tiết |
| Palette | ray #FFC800, face #FFE16B, leaf #58CC02, leaf shade #58A700, ink #203300, mouth accent #FF9600 hoặc màu riêng được duyệt |
| Cá tính | nhiệt tình vừa phải, kiên nhẫn, hướng dẫn người lớn; không trêu, không gây tội lỗi |
| Props | sách, lá, lịch, thư, bút, cốc nước, cây nhỏ; không mang đạo cụ làm nhầm chức năng |
| Kích thước UI | 32–48 mini icon riêng, 96–128 spot auth, 160–192 welcome; không dùng cùng bản chi tiết ở mọi kích thước |

Tỉ lệ cụ thể là điểm xuất phát cho artist, không phải thông số Duolingo. Tạo model sheet (front, 3/4, side, back, neutral silhouette, palette, construction, joints). Giữ ray count, vị trí mặt, màu, kích cỡ mắt và chiều dài chi. Nếu góc nhìn nghiêng, dùng ellipse/occlusion và foreshortening nhất quán thay vì vẽ nhân vật khác. Pivot rig: body center, ray group, eyes, pupils, brows, mouth, arms/leaf; mỗi lớp có tên. Tạo bản SVG static fallback cho mọi animation.

### 7.3. Expression và pose inventory

| ID | Pose / biểu cảm | Ngữ cảnh | Điều kiện |
|---|---|---|---|
| sun_idle | Mỉm cười nhẹ, đứng | Default | Rest frame đẹp |
| sun_wave | Vẫy tay | Welcome | Một lần, không lặp mãi |
| sun_peek | Nhìn từ mép card | Onboarding | Không che nội dung |
| sun_think | Nghiêng đầu, chú ý | Hướng dẫn nhập | Không giả dữ liệu |
| sun_read | Cầm sách | Sổ bé / empty | Chỉ spot art |
| sun_calendar | Cầm lịch | Lịch, xin nghỉ | Không biểu thị đã duyệt |
| sun_letter | Cầm thư | Tin nhắn empty | Không báo có thư giả |
| sun_water | Cầm bình nước | Chăm sóc | Không dùng để biểu thị tình trạng sức khỏe |
| sun_sleep | Mắt khép nhẹ, trăng | Ngủ nghỉ | Chỉ minh họa category |
| sun_check | Vui nhẹ, check riêng | Success | Chỉ sau server xác nhận |
| sun_patient | Tư thế chờ | Loading/offline thông thường | Không thay loading label |
| sun_support | Mặt đồng cảm, đưa tay | Lỗi không nghiêm trọng | Không trách người dùng |
| sun_privacy | Ôm khiên biểu tượng | Hướng dẫn bảo mật | Không hứa an toàn tuyệt đối |
| sun_goodbye | Vẫy tạm biệt | Logout nếu cần | Không cản thao tác |
| sun_celebrate | Hai tay lên, 2–3 sao | Milestone không nhạy cảm | Opt-in hoặc 1 lần; không dùng bàn giao/y tế |

Face library: neutral, smile, happy, blink, curious, concerned, relieved, focused, sleepy. Các expression phải dùng cùng model, không vẽ lại tỷ lệ. Với UI nghiêm túc dùng icon hệ thống, không dùng mặt khóc/hoảng sợ.

### 7.4. Dàn nhân vật phụ (tên làm việc, không phải người thật)

| Nhân vật | Silhouette/đặc trưng | Palette / vai trò |
|---|---|---|
| Mầm | Thân giọt mầm, hai lá, mắt nhỏ | Green + cream; khám phá, học/chơi |
| Mây | Mây tròn mềm, 3 múi chính | Sky + white; giấc ngủ, bình tĩnh |
| Cô Hoa | Người lớn, tóc bob hoặc búi tròn, áo đơn giản | Peach + green; hướng dẫn giáo viên |
| Bé Bông | Trẻ minh họa, đầu tròn, dáng nhỏ, balo | Sun + sky; minh họa chung, không thay ảnh hồ sơ |
| Bạn Sóc | Silhouette đuôi lá/cuộn riêng | Warm orange; đồ dùng/sinh hoạt, optional |

Không gán giới tính/nghề nghiệp cố định qua màu hay tính cách; tạo đa dạng dáng người, tóc, màu da, kính/thiết bị hỗ trợ khi phù hợp, không biến khuyết tật thành trò đùa. Dùng asset minh họa rõ ràng là hư cấu. Không đưa hình con thật vào model AI hoặc công cụ ngoài nếu chưa có quyền và policy phù hợp. Không tạo avatar giả giống học sinh cụ thể.

### 7.5. Quy chuẩn minh họa theo loại

| Loại | Grid | Quy tắc |
|---|---|---|
| UI functional icon | 24×24, inset2 | 2dp stroke hoặc filled family riêng, round cap/join; monochrome semantic; không 3D |
| Feature icon | 48×48 hoặc 64×64 | 2–4 màu, chi tiết lớn, optical padding 4–6 |
| Spot illustration | 128 hoặc 256 | 1 subject, nền trong, silhouette rõ, 3–5 màu |
| Character model sheet | 256 artboard mỗi pose | same scale, pivot, face, palette |
| Hero welcome | 320×240 hoặc 4:3 vector | ≤3 subjects, nhiều khoảng trắng; chỉ một điểm nhấn |
| Empty state | 128×128 | gần CTA nhưng không lấn text |
| App icon | master 1024×1024 | biểu tượng Hoa Nắng riêng; theo safe zone adaptive icon iOS/Android; không text nhỏ |
| Brand mark | vector | khoảng trống ≥1/4 icon, light/dark/mono; không chế lại từ Duolingo wordmark |

Không mix outline mảnh, emoji, clay icon, ảnh render 3D trong cùng thư viện. Functional icon cần mô tả thật: meal (muỗng/bát), sleep (trăng/giường), care (tim), learning (sách/khối), attendance (calendar check), pickup (người + check), leave (calendar), finance (receipt), health (cross/medical kit), message (bubble), profile (person). Mỗi icon có trạng thái selected/unselected nếu cần; trạng thái phải giữ nghĩa khi nhìn grayscale.

## 8. Asset production pipeline và prompt cho model ảnh

### 8.1. Quy trình từ ý tưởng đến file Flutter

1. Inventory asset hiện tại, route dùng, style, kích thước thật, quyền. Không xóa asset cũ trước khi verify tất cả reference. Chụp screenshot baseline. Đặt naming convention trước.
2. Dựng moodboard từ nguồn công khai (chỉ xem nghiên cứu) và shape grammar Hoa Nắng. Dựng mascot model sheet master và duyệt một lần. Sau đó dùng sheet làm reference nội bộ cho các pose, không prompt từ đầu mỗi ảnh.
3. Sử dụng Banana/Gemini hoặc model ảnh phù hợp để tạo concept/pose sheet raster, nếu môi trường có quyền. Ghi model/version, prompt, seed nếu có, nguồn tham chiếu hợp lệ, thời điểm, license. Không yêu cầu model trích lại asset Duolingo. Không upload thông tin trẻ hoặc dữ liệu thật.
4. Vẽ lại bằng Figma/Inkscape/Illustrator hoặc code SVG primitive. Auto trace chỉ là bản nháp: tối ưu path, sửa node, làm phẳng màu, giữ layer theo rig. SVG chuẩn phải là vector thực; không đổi đuôi PNG, không embed base64 raster cho icon vector, không script/external URL/filter nặng.
5. Xuất từng asset độc lập, viewBox chuẩn, nền trong, không text UI trong ảnh, no crop. Preview light/dark, 1x/2x/3x, ở 24/48/96dp. Lint XML, validate svg renderer Flutter và compile vector_graphics khi thích hợp. Các mask/clip/filter chỉ dùng khi đã verify.
6. Tạo Rive rig nếu cần: pivot/constraints, states, blend, fallback static. Tạo manifest asset (id, path, category, version, license, dimensions/viewBox, usage, alt/semantics, file bytes, SHA256, source, status). Lưu cả source editable trong design_sources; không ship source lớn vào bundle.
7. Add asset path/pubspec, AppAssets constants, smoke/golden, đo build size. Thay dần bằng PR nhỏ. Nếu model tạo ảnh không có sẵn, vẽ vector thủ công hoặc giữ TODO; không dùng hình AI giả làm tài nguyên final.

### 8.2. Prompt master (copy vào model chuyên ảnh)

```text
Create an ORIGINAL flat 2D vector-style character for Hoa Nắng, a Vietnamese preschool family communication app. The character is a small smiling sunshine flower, NOT an owl and NOT any existing brand character. Use a round warm-yellow face, eight softly rounded sun rays and two simple green leaves, a compact silhouette, tiny expressive oval eyes, a simple curved mouth, clear large geometric shapes. Palette: #FFC800 #FFE16B #58CC02 #58A700 #203300, optional small orange accent. No outlines around the whole character, no gradients, no 3D clay, no texture, no glossy lighting, no detailed fingers, no realistic human features. Friendly, reassuring, professional, playful in moderation. Center on a 256x256 conceptual grid with safe clear margins. Flat opaque color fills, clean edges, transparent background if supported. No typography, no UI, no watermark, no existing brand logo. Keep silhouette legible at 48px. Output one isolated character; use the approved Hoa Nắng model sheet for exact proportions, face, ray count and colors. Result is a concept raster to be redrawn and validated as real vector before shipping.
```

Prompt sheet: thêm `Create a 4-view turnaround: front, three-quarter, side, back. Same scale, same proportions, same palette, evenly spaced artboards. Do not redesign the character between views. No text. No cropped parts.` Tách mỗi pose thành file nguồn riêng sau dựng vector; không chỉ cắt ảnh nếu yêu cầu vector thật.

Prompt expression: `Using the approved Hoa Nắng mascot model sheet, create 6 separate facial expressions: neutral smile, curious, happy, blinking, focused, gentle concern. Preserve the exact outer silhouette, rays, eye positions and palette. Vary only eyelids, pupils, brows and mouth. Each expression centered and consistent scale.`

Prompt icon: `Original set of twelve flat feature icons for a preschool management app: meal bowl, nap moon, book blocks, check-in calendar, pickup authorized adult, absence calendar, menu, health kit, receipt, chat bubble, school announcement, profile. Each in its own 64x64 grid, consistent optical weight, rounded geometric forms, 2–3 flat colors, readable at 24–48px. No text, no shadows, no 3D, no gradients, no background. Create original shapes, no copied icons.`

Prompt scene: `Original minimal flat vector welcome spot for Hoa Nắng: sunshine mascot waves beside a simple leaf and a book, white/transparent background, lots of negative space, palette green/yellow, no full school landscape, no UI elements, no text, no realistic children. Use approved character sheet. Composition readable at 160dp.`

### 8.3. Export, density và hiệu năng

- SVG là ưu tiên cho icon/spot. Raster thực (ảnh, texture nếu có lý do) dùng WebP/PNG/JPEG phù hợp. Không cần tạo ldpi/mdpi... thủ công cho SVG; Flutter raster resolution-aware assets dùng thư mục `2.0x/`, `3.0x/`, `4.0x/` dưới asset path, base 1x. Android native resource riêng mới dùng `drawable-mdpi`, `hdpi`, `xhdpi`, `xxhdpi`, `xxxhdpi`, `nodpi`; `nodpi` không được auto-scale bởi Android, không phải cách tự tăng chi tiết ảnh nhỏ.
- Ví dụ spot 128dp: raster master ≥512px, export 128/256/384/512, downsample chất lượng; không upscale ảnh thấp rồi nhận là nét. Figma dùng frame logical, export theo density; asset PNG trong suốt kiểm tra viền alpha.
- Ngân sách đề xuất: icon SVG ≤10KB (ưu tiên ≤5KB), spot ≤100KB vector, raster spot ≤150KB ở resolution phù hợp, Rive mỗi mascot ≤250KB mục tiêu, không preload toàn bộ. Đo APK/AAB delta, frame time, memory; nếu vượt cần giải trình. Không bắt giảm chất lượng vô lý.
- Naming: `assets/branding/hn_mark_light.svg`, `assets/illustrations/mascot/sun_wave.svg`, `assets/icons/features/ic_pickup.svg`, `assets/animations/mascot/sun_v1.riv`, `design_sources/characters/sun_master.svg`; cập nhật pubspec cho subfolder thật. Không overwrite tài sản cũ không liên quan, giữ license/source metadata.

## 9. Motion, micro-interactions, âm thanh và haptic

[R06] Duolingo mô tả Rive state machine để tách logic chuyển động khỏi render, đồng bộ phản ứng theo input. Các duration sau là [H], không phải duration nội bộ Duolingo. Motion phải hướng mắt, xác nhận hoặc giúp hiểu quan hệ không gian; không trì hoãn tác vụ.

| Tương tác | Thời lượng | Cơ chế |
|---|---:|---|
| Button down/up | 80/120ms | translateY 4dp, ease-out, lip co |
| Checkbox/select | 120–160ms | check reveal, border/fill crossfade |
| Tab | 150–200ms | selected state, không slide toàn trang nếu không cần |
| Navigation detail | 220–300ms | native-compatible, back gesture giữ đúng |
| Modal/sheet | 250/280ms | fade/translate, focus after transition |
| Progress | 250–350ms | interpolate tới dữ liệu thật, không vượt |
| Success spot | 500–800ms | 1 lần nhẹ, không khóa CTA |
| Mascot wave | 600–1000ms | một lần welcome, có fallback |
| Idle blink | cách 3–6 giây nếu visible | subtle, không loop vô hạn khi background |
| Error | 120–200ms | inline text + focus; tránh shake lớn |

- Rive state model: `Idle`, `Wave`, `Thinking`, `Success`, `Concern`, `Paused`; signals `triggerWelcome`, `triggerSuccess`, `triggerConcern`, `isVisible`, `reducedMotion`. API runtime phụ thuộc phiên bản thực tế; không assume class cũ. BLoC chỉ phát trạng thái nghiệp vụ; presentation adapter trigger một lần với event/result ID, không trigger theo mỗi rebuild. Cancel/mute khi route hidden, app background, reduce motion. Static SVG fallback nếu `.riv` lỗi. Không để animation chiếm pointer hoặc semantics không cần.
- Flutter animation dùng `AnimatedContainer`, `AnimatedPositioned`, `AnimatedSwitcher`, `TweenAnimationBuilder` hoặc controller được dispose; duration token. `MediaQuery.disableAnimationsOf(context)`/platform accessibility phù hợp: zero/short transition, không bounce/shake/loop, giữ mọi thông tin và affordance. Test frame 60Hz/90/120Hz trên thiết bị thực.
- Sound design riêng: click/select MAY một âm ngắn nhẹ; success thông thường MAY một 2-note chime tự tạo/có license; lỗi mặc định chỉ inline/haptic nhẹ. Không copy sound Duolingo. Không auto-play giọng nói hoặc tiếng reo trường học. Mute theo cài đặt app và nền tảng, không phát trong thông báo nhạy cảm. Haptic light/selection cho tương tác rõ khi bật; không rung mỗi scroll, mỗi ký tự, mỗi rebuild. Có setting Sound effects/Haptic nếu hỗ trợ thật; mặc định thận trọng, tôn trọng silent/DND theo OS. Không yêu cầu quyền không cần thiết. Test bật/tắt, background, screen reader, audio focus. Critical confirmation cần chữ/biểu tượng ngay cả khi sound/haptic tắt.

## 10. UX writing, thông báo và đạo đức thiết kế

[R08,R12] Học cách nói ngắn, tích cực và điều chỉnh tone theo hoàn cảnh; Hoa Nắng không sử dụng guilt trip hoặc meme để ép phụ huynh tương tác. Người dùng là người lớn bận rộn; ngôn ngữ rõ việc, đúng nguồn dữ liệu.

| Không dùng | Dùng |
|---|---|
| “Bạn đã bỏ lỡ một ngày! Nắng buồn lắm!” | “Sổ bé hôm nay đã có cập nhật.” |
| “Bé an toàn rồi!” khi chưa xác minh | “Chưa có bản ghi bàn giao.” |
| “Thành công!” chung chung | “Đã gửi đơn xin nghỉ. Đang chờ duyệt.” |
| “Không có dị ứng” khi thiếu hồ sơ | “Chưa có thông tin dị ứng được cập nhật.” |
| “Error 403 / undefined” | “Bạn không có quyền thực hiện thao tác này.” |
| “Đã đăng ký” trước server | “Đang gửi yêu cầu…” |
| “Tên đăng nhập không tồn tại” | “Tên đăng nhập hoặc mật khẩu chưa đúng.” |
| “Bạn nợ học phí!” | “Hóa đơn tháng này còn số tiền cần thanh toán.” (nếu có dữ liệu thật) |
| “Bấm OK” | “Xác nhận bàn giao”, “Lưu thay đổi”, “Đóng” |

Notifications: phân biệt tin mới, việc cần xử lý và critical event; ưu tiên thiết lập tần suất, category, quiet hours nếu backend hỗ trợ. Không push chứa tên trẻ, sức khỏe, số tiền hoặc nội dung chat trên lock screen mặc định. Deep link guard, mở đúng scope sau auth; permission request đúng ngữ cảnh, từ chối vẫn dùng app. Không giả unread, countdown, scarcity. Không lạm dụng red dot. Thông báo sự cố an toàn không bị chậm bởi animation hoặc thí nghiệm retention.

Gamification: chỉ ứng dụng tiến độ công việc thật, checklist, feedback hoàn tất; không XP, gem, hearts, loss streak, leaderboard trẻ, so sánh giáo viên công khai, thưởng điểm cho bàn giao/điểm danh, thúc đẩy skip quy trình. Không dùng engagement làm mục tiêu cao hơn an toàn. Khi user không muốn animation/nhắc việc, cho tắt nếu chức năng có thực.

## 11. Mẫu screen spec theo hành trình

### 11.1. Auth — P0, sửa đầu tiên

Login layout 390×844 tham chiếu: SafeArea → header nhỏ (brand mark + tên Hoa Nắng) → mascot 96–128 → headline 28 → supporting 16 → form. Lề 24, gap header/mascot 20–24, headline/body 8, body/form 24; username/password min54, gap12. Mã trường chỉ hiển thị khi contract yêu cầu hoặc đã có ngữ cảnh, giữ giá trị hợp lệ; không khóa chiều cao. CTA min54, margin top24. Helper “Tài khoản do nhà trường cấp. Liên hệ nhà trường nếu cần hỗ trợ.” nếu đúng quy trình. Không Google/Apple/OTP/register button giả. Không đặt checkbox chọn role. AuthBloc/route guard quyết định đích. Khi keyboard mở co hoặc ẩn mascot, scroll input đang focus. Giữ signed-out banner, school suspended, account locked, rate-limit, network, unsupported role; lỗi chung không rò account. Form không clear vô cớ khi thất bại; không persist mật khẩu.

Concept đăng ký: chỉ tồn tại trong Figma/QA preview, label rõ `CONCEPT / BLOCKED_API`; CTA không liên kết production. Nếu owner muốn triển khai, mở hạng mục backend riêng: xác định onboarding invite hoặc cấp tài khoản do trường, tenant binding, server-side role, consent, recovery, rate limit, chống enumeration, test cross-tenant. **Không tự bật `/auth/register` hay bỏ kiểm soát.** Luồng quên mật khẩu chỉ thêm nếu có contract hoặc quy trình liên hệ thật.

### 11.2. Parent home — một ngày của bé

Header “Hôm nay” + child selector; ngay dưới là trạng thái đi học/ra về có giờ và nguồn. Ưu tiên thông báo quan trọng. “Hành trình hôm nay” là timeline theo thời gian, nhóm bữa ăn/ngủ/chăm sóc/học nếu data có. Nút shortcut đón trả, xin nghỉ, thực đơn, học phí; 2 cột chỉ nếu text đủ, 1 cột khi scale lớn. Tin trường và lớp phân biệt. Không banner 3D lớn, không số 0 giả hoặc badge đỏ nếu không có unread. Mỗi nguồn tải độc lập, partial error giữ vùng khác. Hiển thị lastUpdated đúng nguồn; chuyển bé cancel request cũ và xóa UI nhạy cảm ngay. Không hiển thị ảnh bé từ tenant/scope cũ.

### 11.3. Teacher home — hoàn tất công việc

Header “Hôm nay” + lớp/ngày, checklist theo quy trình thực: điểm danh, sổ chăm sóc, đón trả. Hiện progress nếu số lượng thật, ví dụ đã có 12/20 bản ghi; không biến thành điểm. Ưu tiên dị ứng/cảnh báo cần xử lý trước art. Danh sách lớp có search, filter, status, target đủ lớn. Hành động lưu luôn hiển thị số dòng thay đổi và trạng thái kết quả; partial success tách từng dòng. Không cho duyệt đơn nghỉ nếu role không có quyền. Không tự đánh dấu tất cả có mặt.

### 11.4. Pickup — critical P0

Header bé/lớp, ngày, trạng thái đã xác minh, tên người được phép đón theo dữ liệu; chỉ hiển thị thông tin cần thiết và đúng quyền. CTA “Xác nhận bàn giao” sau kiểm tra; confirm summary, không mascot ăn mừng, không swipe-to-confirm duy nhất. Trong pending khóa duplicate, timeout hiển thị “Chưa xác định kết quả. Tải lại để kiểm tra.”; reload server. Undo chỉ nếu API, quyền, trạng thái cho phép; ghi rõ hậu quả. Không suy diễn an toàn chỉ từ màu xanh. Hủy yêu cầu có confirmation phù hợp.

### 11.5. Care, health, finance và chat

Care timeline phân loại bằng icon/màu và text, timestamp và nguồn cập nhật; draft/submit theo contract, teacher giữ thay đổi trong session và warn unsaved; không lưu ra disk dữ liệu nhạy cảm. Health dùng bảng/biểu đồ có đơn vị, ngày đo, accessible summary; dị ứng cần alert riêng; unknown không biến thành normal. Finance dùng typography số tiền và label trạng thái, không CTA pay nếu read-only, không mascot bên cạnh tiền nợ; che dữ liệu nhạy cảm theo PrivacyMask. Chat phân biệt sent/pending/failed theo server; không fake delivered/read; input không che latest, pagination, retry an toàn và scope guard. Empty “Chưa có tin nhắn”, không hiển thị chat giả.

## 12. Mapping toàn bộ inventory hiện có (52 mục, gồm 51 route + 1 modal theo tài liệu)

Nguồn [P04]. Cột priority là thứ tự migrate đề xuất, không phải xác nhận tình trạng runtime. Các màn cần có loading, content, empty nếu hợp lệ, failure, offline, permission, dark mode và large text tương ứng. Kiểm tra route thực tế trước khi tạo/đổi tên. Không mở thêm tính năng ngoài contract.

| ID / màn hình | Route / surface | Yêu cầu thiết kế / kiểm thử | Priority |
|---|---|---|---|
| S01 Splash | `/` | Brand mark gọn; phục hồi phiên, retry/offline, không fake progress | P0 |
| S02 Login | `/login` | Mascot nhỏ, form phẳng, username/password/schoolCode theo contract | P0 |
| S03 Unsupported role | `/unsupported` | Giải thích trung tính, liên hệ/web thật, logout | P0 |
| S04 Change password | `/account/password` | 3 field phù hợp validation, reveal, sign-in lại | P0 |
| P01 Parent home | `/parent/home` | Child selector, trạng thái, timeline, việc cần làm, partial error | P0 |
| P02 Child selector | Modal | Bottom sheet avatar/tên/lớp, selected, guard/scope switch | P0 |
| P03 Sổ bé | `/parent/care` | Ngày + timeline hoạt động, nguồn và trạng thái thiếu dữ liệu | P1 |
| P04 Đón trả | `/parent/pickup` | Danh sách người đón, yêu cầu, trạng thái, hủy theo quyền | P0 |
| P05 Đăng ký người đón | `/parent/pickups/new` | Form, summary, confirm đúng bé/ngày/người | P0 |
| P06 Điểm danh tháng | `/parent/attendance` | Lịch có legend text, chi tiết ngày, không suy diễn ngày trống | P0 |
| P07 Đơn nghỉ | `/parent/leave-requests` | Filter trạng thái, ngày, review note nếu có | P1 |
| P08 Xin nghỉ | `/parent/leave-requests/new` | Bé, ngày bắt đầu/kết thúc, lý do, validation xung đột | P0 |
| P09 Học phí | `/parent/tuition` | Read-only, tổng theo dữ liệu, trạng thái rõ, privacy | P0 |
| P10 Chi tiết hóa đơn | `/parent/tuition/:invoiceId` | Chi tiết khoản thu/điều chỉnh/biên lai thật, không CTA pay giả | P0 |
| P11 Sức khỏe | `/parent/health` | Chart + accessible table, đơn vị/nguồn/ngày, không bình thường giả | P0 |
| P12 Hồ sơ bé | `/parent/profile` | Thông tin theo quyền, mask dữ liệu, avatar thật hợp lệ | P0 |
| P13 Thực đơn tuần | `/parent/menu` | Tuần/ngày, nhóm bữa, no-data khác không có món | P1 |
| P14 Góp ý | `/parent/feedback` | Danh sách, tình trạng, filter nếu hỗ trợ | P1 |
| P15 Tạo góp ý | `/parent/feedback/new` | Textarea, gửi, xác nhận server | P1 |
| P16 Yêu cầu cập nhật hồ sơ | `/parent/profile-requests` | Danh sách, field thay đổi, trạng thái | P0 |
| P17 Tạo yêu cầu cập nhật | `/parent/profile-requests/new` | Giá trị hiện tại/mới, validation, preview | P0 |
| P18 Thông báo | `/parent/notifications` | Read/unread đúng data, nhóm theo ngày, mark-read | P1 |
| P19 Thông báo lớp | `/parent/announcements` | Feed phẳng, thời gian/nguồn/lớp | P1 |
| P20 Hội thoại | `/parent/messages` | List, unread, preview che nhạy cảm, search nếu hỗ trợ | P0 |
| P21 Danh bạ | `/parent/contacts` | Chỉ giáo viên được phép, tạo conversation đúng scope | P0 |
| P22 Chat detail | `/parent/messages/:conversationId` | Bubble, pagination, retry, unread/read thật, keyboard | P0 |
| P23 Tài khoản | `/parent/account` | Avatar, role, language/theme, privacy, đổi mật khẩu, logout | P1 |
| P24 Quyền riêng tư | `/parent/privacy` | Nội dung chính sách thật, scroll, dễ đọc | P0 |
| T01 Teacher home | `/teacher/home` | Lớp/ngày, action queue, cảnh báo, nguồn độc lập | P0 |
| T02 Danh sách lớp | `/teacher/class` | Selector, search, status, danh sách dễ bấm | P0 |
| T03 Hồ sơ trẻ | `/teacher/students/:studentId` | Scope lớp, allergy/health/authorized pickup theo quyền | P0 |
| T04 Điểm danh lớp | `/teacher/attendance` | Row trạng thái, diff, bulk/PUT đúng contract, partial success | P0 |
| T05 Đơn nghỉ lớp | `/teacher/leave-requests` | Chỉ xem, không nút duyệt teacher | P0 |
| T06 Sổ chăm sóc | `/teacher/care` | Form theo nhóm, lớp/ngày, note trẻ, unsaved changes | P0 |
| T07 Lịch sử chăm sóc | `/teacher/care/history` | Ngày, lớp, detail, source status | P1 |
| T08 Roster bàn giao | `/teacher/pickups` | Verify người đón, confirm/undo đúng API, reload timeout | P0 |
| T09 Thực đơn/dị ứng | `/teacher/menu` | Cảnh báo dị ứng trước trang trí, món và nhóm bữa | P0 |
| T10 Thông báo lớp | `/teacher/announcements` | Danh sách, CTA đăng đúng quyền | P1 |
| T11 Đăng thông báo | `/teacher/announcements/new` | Form, preview đối tượng nhận, confirm server | P0 |
| T12 Hội thoại | `/teacher/messages` | Tin mới, preview theo privacy, pagination | P0 |
| T13 Danh bạ phụ huynh | `/teacher/contacts` | Scope lớp/tenant, không global search | P0 |
| T14 Chat detail | `/teacher/messages/:conversationId` | Same component, lifecycle và permission | P0 |
| T15 Thông báo cá nhân | `/teacher/notifications` | Read/unread, action theo dữ liệu | P1 |
| T16 Chấm công cá nhân | `/teacher/timekeeping` | Ca và record, điều chỉnh đúng API, không tự đánh dấu | P0 |
| T17 Lịch làm việc | `/teacher/schedule` | Lịch, phân công, giờ và timezone rõ | P1 |
| T18 Xác nhận bảng công | `/teacher/timesheets` | Summary, version conflict `__v`, không ghi đè mù | P0 |
| T19 Thông báo nội bộ | `/teacher/internal-notices` | Feed theo quyền, nội dung rõ | P1 |
| T20 Phiếu lương | `/teacher/payroll` | Privacy mask, đơn vị tiền, memory-only, không lưu screenshot tự động | P0 |
| T21 Đơn nghỉ cá nhân | `/teacher/staff-leave` | Danh sách, trạng thái, review note | P1 |
| T22 Tạo đơn nghỉ cá nhân | `/teacher/staff-leave/new` | Date, reason, employeeId hợp lệ, validation | P0 |
| T23 Cá nhân | `/teacher/account` | Settings dùng chung, role đã xác thực | P1 |
| T24 Quyền riêng tư | `/teacher/privacy` | Cùng component policy, nội dung theo role | P0 |

## 13. Figma system và bàn giao thiết kế

- Tổ chức pages: `00_README`, `01_Foundations`, `02_Components`, `03_Illustration_Bible`, `04_Motion_Storyboards`, `05_Auth_System`, `06_Parent`, `07_Teacher`, `08_States_A11y`, `09_Prototype`, `10_Archive`. Nếu làm trong file hiện có, sao lưu version, không xóa frame cũ và không ghi đè main components trước duyệt.
- Variables collections: primitives (colors/space), semantic (light/dark modes), component; typography text styles Nunito, effect styles chỉ hard lip nếu cần. Component variants: `kind`, `state`, `size`, `icon`, `theme`, `longText`. Autolayout, constraints fill/hug, min size; tránh đặt pixel y tuyệt đối.
- Mỗi screen frame: `ID / Role / Route / State / Light|Dark / Width`; frame 390×844 tham chiếu, compact/large-text variants, keyboard overlay; status bar mock chỉ để preview. Design actual text vi/en với dummy không nhận diện, không dùng ảnh thật trẻ.
- Prototype 4 hành trình: login/school code/role guard; parent xem bé → xin nghỉ hoặc người đón → kết quả; teacher chọn lớp → điểm danh → partial failure; teacher bàn giao → timeout → xác minh. Focus order, sheet dismissal, keyboard và loading/error được annotate. Không prototype tự đăng ký như luồng live.
- Handoff: link frame/component, token ID, state mapping, asset ID, semantics, API contract, behavior và acceptance criteria; export SVG riêng, source editable. QA overlay screenshot Flutter thực với Figma cùng width/scale; không coi pixel lệch do font rendering là bug nghiệp vụ, ghi sai khác đáng kể. Không copy font/logo/asset Duolingo.

## 14. Kiến trúc Flutter và migration strategy

### 14.1. Cấu trúc đúng với AGENTS.md

```text
lib/core/theme/                 # single source Dart tokens + ThemeExtension
  app_colors.dart               # AppPalette, SemanticColors, ActivityColors
  app_tokens.dart               # spacing, radius, sizes, motion
  ...                           # typography/theme extension nếu phù hợp
lib/app/theme/                  # ThemeData assembly, adapters/re-export hiện có
lib/core/widgets/               # kiểm kê widgets hiện có trước khi tạo
  design_system/               # dùng nếu không xung đột structure repo
    hn_tactile_button.dart
    hn_selection_card.dart
    hn_text_field.dart
    hn_progress.dart
    hn_status.dart
    hn_empty_state.dart
    hn_mascot.dart
lib/core/assets/app_assets.dart # constants/asset manifest binding
lib/features/<feature>/         # domain/data/presentation không đảo chiều
lib/app/router/app_paths.dart   # source of route constants
lib/l10n/                       # ARB fragments hiện có
```

- Không tạo `core → app` import; map token JSON vào Dart hiện có, viết test parity. Tạo `ThemeData` Material3, `ColorScheme` explicit, `TextTheme` Nunito; `ThemeExtension` chứa lip, accessible pairs, activity; hạn chế hardcode trong feature. `copyWith`/`lerp` đầy đủ cho theme extension. Core widget nhận style/slots/semantics, không gọi repository và không phụ thuộc BLoC feature.
- Phân lớp `UI → Event → BLoC → UseCase → Repository interface → RepositoryImpl → ApiClient`; domain Dart thuần, presentation không import data/API. Dùng BLoC (không Cubit, GetX, provider thay thế). `setState` chỉ cho transient animation/focus/controller; `BlocSelector`/`buildWhen` giảm rebuild; `BlocListener` điều hướng/snackbar khi transition thích hợp.
- `LoadStatus`/`SubmitStatus` giữ hiện có. Khi refresh lỗi, giữ data còn hợp lệ với scope + thông báo lỗi; không giữ data nhạy cảm của scope cũ. `restartable` cho load theo scope, `droppable` submit, `sequential` nếu thứ tự ghi quan trọng. Không retry mutation tự động, timeout xác minh lại.
- Giữ DI, AppPaths, parent/teacher shells, `StatefulShellRoute.indexedStack`, guard, route params, l10n, secure storage. Không sửa API để phù hợp mockup. Nếu dependency mới phải có kiểm tra phiên bản, license, platform build, kích thước, fallback và ADR.
- Rive chỉ sau khi spike chứng minh asset ổn định trên iOS/Android và release size. Không bắt buộc backend SDUI; nếu sau này cần remote config, chỉ allowlist token/variant, schema/version/fallback, không remote code/eval/route tự do; không thay bảo mật, permission hoặc validation.

### 14.2. Phân chia triển khai agent

| Phase | Việc và đầu ra | Gate |
|---|---|---|
| 0 Baseline | `git status`, HEAD SHA, inventory route/component/asset, screenshot + test baseline, đọc docs | Không mất thay đổi user; ghi evidence |
| 1 Foundations | Token v3, theme/light-dark, Nunito, color contrast audit, spacing và parity tests | Không hardcode mới; contrast và theme test pass |
| 2 Component | Tactile buttons, fields, status, nav, sheet, skeleton, error; gallery debug/test | Widget/golden/semantics, cancel và busy pass |
| 3 Illustration | Model sheet, pose/icon SVG, manifest, dark previews, fallback; rig spike | Asset license, SVG render, owner visual approval |
| 4 Auth | Refactor login/splash/unsupported/password, states, school code, no fake register | Auth E2E/guard/l10n/keyboard pass |
| 5 Parent | Home/selector/care/pickup/attendance/tuition/health, rồi các màn còn lại | Scoped data, accessibility, integration critical pass |
| 6 Teacher | Home/class/attendance/care/pickup/allergy, còn lại | Partial success, permission, mutation timeout pass |
| 7 Polish | Motion, optional audio/haptic, dark, language, responsiveness, performance | Manual QA, physical devices, reduce motion |
| 8 Release | Evidence, visual compare, changelog, QA review, staged rollout/rollback | Không P0/P1 unresolved; owner release decision |

Worker song song theo feature có thể tạo branch/worktree độc lập. Lead sở hữu tokens, DI/router, shared API endpoints và shared widgets; worker không sửa trùng. Integrate sau test, small commits, không tự push main, release hoặc dùng production credentials. Không xóa code/asset ngoài scope. Giữ baseline để rollback UI, không rollback dữ liệu nghiệp vụ. Nếu external blocker, báo đúng và chuyển hạng mục khác không phụ thuộc.

## 15. Accessibility, performance và an toàn thông tin

[R13] Flutter hướng dẫn hỗ trợ text scaling, screen reader, contrast và tap target. Áp dụng cross-platform ≥48×48 logical px; tương phản text thường ≥4.5:1, text lớn ≥3:1 theo điều kiện tiêu chuẩn; non-text control thiết yếu ≥3:1. Với nút và thông tin nghiệp vụ ưu tiên ≥4.5:1 dù chữ lớn. Không ép font scale, không chỉ dựa màu; semantics đọc label, state, role, action, status. Decorative illustration `ExcludeSemantics`; meaningful image có mô tả ngắn. Focus order tự nhiên, keyboard/switch access, back, modal focus restoration. Không dùng hình/animation thay thông báo text. Kiểm thử TalkBack/VoiceOver thật; không tuyên bố compliance chỉ dựa trên color calculator.

- Responsive và l10n: vi/en, long name/class, label dài, 200% text, 320dp, landscape, tablet, contrast/high contrast, grayscale, keyboard, locale ngày/số tiền; không cho cuộn ngang form.
- Performance: dùng list lazy, const, selector scoped, ảnh decode đúng kích thước, vector cache có giới hạn, không animation full tree; dispose controllers/subscriptions. Ngân sách đề xuất: median first useful content ≤2.5s/p90 ≤5s trên thiết bị tầm trung/mạng staging ổn định (báo cấu hình/sample); p95 frame build+raster phù hợp refresh rate, không memory growth bất thường sau 30 scope/tab switches. Đo bằng profile mode/DevTools, không suy từ debug. Theo dõi bundle delta; asset không dùng phải có bằng chứng trước xóa.
- Security/privacy: không thêm telemetry chứa token, tên trẻ, hồ sơ, message, học phí, lương. Không log form. Dùng dữ liệu giả cho test/golden, không call mutation vào shared/prod server. Không cache disk thông tin nhạy cảm. Guard route + API tenant/role/scope. App resume/expired session che dữ liệu, clear scope cũ. Không hiển thị PII trong notification mặc định. Không thu ảnh/voice của trẻ để tạo AI asset.

## 16. UX research và đo chất lượng

[R07,R09] Học quy trình test hypothesis thay vì clone retention metrics. Chọn 5–8 phụ huynh và 5–8 giáo viên mỗi vòng nếu tuyển được; mẫu nhỏ là nghiên cứu định tính, không suy rộng thống kê. Dùng dữ liệu giả và test consent. Bài tập không dẫn dắt: đăng nhập mã trường; xem trạng thái con; xin nghỉ; tìm học phí; đổi bé; teacher điểm danh lớp; kiểm tra dị ứng; xác nhận bàn giao; xử lý mất mạng. Ghi thời gian, lỗi, số bước, hiểu trạng thái, phản hồi. Pilot trên thiết bị thật, đo baseline trước thay đổi.

| Metric đề xuất [H] | Mục tiêu / guardrail |
|---|---|
| Task completion critical | ≥95% trong test định lượng đủ mẫu; định tính ghi từng lỗi, không giả thống kê |
| Critical state comprehension | 100% người test hiểu pending/unknown/confirmed trong kịch bản an toàn; sửa nếu nhầm |
| Parent tìm trạng thái đi học | Median ≤10 giây từ home đã load; so baseline |
| Teacher nhập điểm danh | Giảm thời gian/thao tác so baseline, không tăng lỗi |
| Duplicate/mis-scoped writes | 0 trong test; release blocker |
| Accessibility | 100% critical flows qua checks + manual AT |
| Crash/jank | Không regression có ý nghĩa trên test matrix |
| Visual consistency | 100% component mới dùng token; không hardcode ngoài ngoại lệ ghi rõ |

Nếu dùng A/B: chỉ các biến thể không nhạy cảm (layout shortcut, copy, mascot size); define hypothesis, population, primary metric, guardrail, sample/power, rollback và data minimization. Không thí nghiệm giảm cảnh báo dị ứng, bỏ bước xác minh người đón hoặc làm yếu security. Không dùng session length làm KPI chính. Không tự đưa analytics SDK mới nếu chưa phê duyệt.

## 17. Checklist kiểm thử và Definition of Done

### 17.1. Automated gates

Chạy từ root thực tế có pubspec; nếu repo monorepo `mobile/` thì cd đúng thư mục. Các lệnh đối chiếu README và AGENTS; kiểm tra file tồn tại trước khi chạy.

```bash
flutter pub get
dart run tools/merge_arb.dart
flutter gen-l10n
dart format --output=none --set-exit-if-changed lib test integration_test tools
flutter analyze
./tools/check_file_length.sh
flutter test --coverage
# E2E trên thiết bị/emulator được phép với backend local/staging dữ liệu giả:
flutter test integration_test/app_test.dart -d <device_id>
```

Live API contract test chỉ backend local dữ liệu giả theo README (`--dart-define=LIVE_API_URL=http://127.0.0.1:5055/api/v1`); không chạy vào production. Không thay đổi script/tests để ép xanh. Nếu môi trường thiếu Flutter/iOS signing/backend, ghi `BLOCKED_EXTERNAL` và lệnh cần chạy, không báo pass.

| Test | Cases bắt buộc |
|---|---|
| Token tests | JSON/Dart parity, all light/dark text/interactive contrast, no unexplained magic numbers |
| Button widgets | Rest/press/cancel/focus/keyboard, long label, disabled/busy, double tap, action once, reduced motion |
| Form widgets | Persistent label, password reveal, error/focus, autofill, keyboard, school code, large text |
| Golden | 320/390/430 widths, vi/en, light/dark, 1×/2× scale, success/error/offline; deterministic assets/fonts |
| Router/role | Login valid/invalid, tenant selection, role unsupported, expired/deep-link, back/tab preserve |
| Scope/async | Switch child/class while request pending; cancel stale results; hide old PII |
| Mutations | Partial attendance, duplicate submit, timeout unknown/reload, conflict, no optimistic critical update |
| Assets | SVG parse/render, no script/external refs, alpha/crop, fallback, manifest license, Rive reduced motion |
| Semantics | Label, touch target, contrast guideline APIs, focus traversal, status announcements |
| E2E | Parent view + leave/pickup; teacher attendance/care/handover; network failure; logout privacy |

### 17.2. Visual QA manual

- [ ] So Figma frame với ảnh thực cùng viewport; font/weight/line-height đúng; tiếng Việt không mất dấu.
- [ ] Nền trắng/green/yellow nhất quán, không còn hero 3D/gradient/shadow cũ ngoài ngoại lệ được duyệt.
- [ ] Nút nhấn có lip 4dp, vùng chạm cố định, không dịch cả layout, không white-on-green thiếu contrast.
- [ ] Không cắt nội dung khi keyboard, 320dp, long text, 2×, landscape; safe area đúng.
- [ ] Mascot và icon cùng visual family, pose/model nhất quán; không copy asset nhận diện của đối thủ.
- [ ] Mọi action có kết quả thực hoặc trạng thái disabled rõ; không demo signup/OTP/Google/online pay trong production.
- [ ] Critical flows rõ pending/unknown/failure/success, không animation vui trong lỗi an toàn.
- [ ] TalkBack/VoiceOver, reduce motion, sound/haptic off, focus, back, tab stack đã test.
- [ ] Dark mode, vi/en, loading/empty/error/offline/permission có screenshot.
- [ ] Không PII/secret trong test assets, logs, screenshots, analytics, export design.

### 17.3. Evidence và report

Mỗi hạng mục ghi: ID, priority, baseline SHA, PR/commit, files, requirement, before/after screenshot, test command + kết quả, device/OS/locale/scale, status, blocker, regression risk, rollback. Một màn chỉ `VERIFIED` nếu hành vi nghiệp vụ, visual, states, a11y đã được xác minh ở phạm vi ghi rõ. Critical flows không ship nếu P0 mở; P1 phải có owner quyết định và mitigation. Không dùng score 100/100 nếu chưa có evidence.

## 18. Master prompt cho coding agent

Sao chép đoạn sau, đặt tài liệu và token JSON vào thư mục làm việc của repository. Agent phải đọc toàn bộ tài liệu, không chỉ prompt.

```text
ROLE: Lead Product Designer + Senior Flutter Engineer + Illustration/Motion Lead + QA/Security Reviewer.
PROJECT: https://github.com/danhhoa20005/hoa-nang-mobile
OBJECTIVE: Migrate existing Hoa Nắng Mobile from Royal Indigo + 3D Clay to the approved Green & Sunshine flat-vector design language inspired by Duolingo's public principles. Preserve all business behavior, API contracts, role/tenant isolation, privacy, routes, Clean Architecture and full BLoC. Do not use Cubit. No proprietary Duolingo fonts, art, audio, logos or copied assets.
INPUTS: HOA_NANG_UI_UX_MASTER_SPEC.md and hoa_nang_green_sunshine_tokens.json. Read AGENTS.md, README, existing tokens, API contract, screen inventory, actual routes/theme/components/assets, tests. Confirm HEAD and baseline; never overwrite unrelated user changes. Treat project code and current API contract as source of truth for behavior; document conflicts with this spec.
PLAN: Inventory routes, screens, assets and components. Build a task graph with P0/P1/P2, acceptance criteria, dependencies, owners and evidence. First migrate shared tokens and theme, then component gallery/tests, then original mascot/icon assets, then auth, parent and teacher flows, then motion and QA. Use separate branches/worktrees for parallel workers if available; lead controls shared files, merges after review. Do not create duplicate token systems or break core->app dependency direction.
DESIGN: Use Nunito local assets; bright green #58CC02 with dark #203300 CTA text (or accessible darker green with white); white canvas, 2dp useful borders, hard 4dp tactile lip, rounded geometry, 4dp spacing grid. All screen sizes are logical minimums and must adapt to text scale and keyboard. Build original flat vector mascot and icons from model sheet; AI image tools can create concepts but redraw as validated SVG, not fake vector. Use Rive only after compatibility/size spike and provide static fallback; honor reduce motion.
CRITICAL: Public /auth/register is disabled in the read contract (403). Keep registration mockups design-only until authorized backend work proves support. Do not add Google/Apple/OTP or online payment without verified contract. Server controls role/tenant. Never fake success, unread counts, child health or pickup status. Never optimistic-update safety-critical or finance mutations. On uncertain mutation outcome reload to verify; avoid duplicate writes. Never upload real children/PII to generative tools. No production mutations or credentials.
DELIVER: Updated design tokens/docs/component library, editable art sources and verified assets, migrated screens, state and accessibility coverage, before/after screenshots, tests and QA report. Use existing localization and routing. Run format/analyze/test/coverage and authorized local E2E; inspect renders and actual devices when available. Record explicit blockers and follow-up commands; do not claim verified without evidence. No forced release, no push main without permission. Continue independent unblocked tasks without asking repetitive questions; ask only when required owner decision or access cannot be resolved safely.
STOP CONDITIONS: All in-scope items verified or explicitly blocked/not applicable with evidence, no known open P0, all P1 handled or accepted by owner, tests and build reported truthfully, visual review complete, final report with changed files/commits/remaining risks/rollback. Never conceal failures to claim completion.
```

## 19. Nguồn tham khảo và đối chiếu

Nguồn chính thức / nghiên cứu công khai (truy cập trong phiên nghiên cứu 01/12/2026):

| ID | Nguồn | Phạm vi |
|---|---|---|
| R01 | https://blog.duolingo.com/shape-language-duolingos-art-style/ | Lịch sử art direction, hình khối, sự rõ ràng, phóng đại, hướng chú ý |
| R02 | https://blog.duolingo.com/building-character/ | Phát triển hệ nhân vật, silhouette và tính cách |
| R03 | https://design.duolingo.com/identity/typography | Feather Bold, DIN Next Rounded, Nunito substitute; một số URL có thể redirect |
| R04 | https://blog.duolingo.com/core-tabs-redesign/ | Hệ header/type/spacing, prototype, design QA, dogfooding |
| R05 | https://blog.duolingo.com/new-duolingo-home-screen-design/ | Lộ trình và giảm quyết định không cần thiết |
| R06 | https://blog.duolingo.com/world-character-visemes/ | Rive, state machine và visemes |
| R07 | https://blog.duolingo.com/how-duolingo-works-with-learners/ | UX research |
| R08 | https://design.duolingo.com/writing/duo | Mascot tone, phạm vi lời thoại; không áp dụng guilt trip |
| R09 | https://blog.duolingo.com/improving-duolingo-one-experiment-at-a-time/ | A/B experiment design |
| R10 | https://blog.duolingo.com/server-driven-ui/ | Component-driven SDUI và thử nghiệm |
| R11 | https://github.com/googlefonts/nunito ; https://fonts.google.com/specimen/Nunito | Font Nunito, OFL; kiểm tra bản font dự án |
| R12 | https://design.duolingo.com/illustration/duo | Tính nhất quán pose và biểu cảm; chỉ học nguyên lý |
| R13 | https://docs.flutter.dev/ui/accessibility/ui-design-and-styling ; https://docs.flutter.dev/ui/accessibility | Contrast, text scale, target, release checklist |
| R14 | https://rive.app/use-cases ; https://rive.app/use-cases/character-animation | Case studies, motion runtime |
| R15 | https://blog.duolingo.com/duolingo-101-how-to-learn-a-language-on-duolingo/ | Gamification, tùy chọn notification/haptic |
| R16 | https://blog.duolingo.com/widget-feature/ | Minh họa theo ngữ cảnh và nhắc việc |

Nguồn thứ ba, **không phải token native chính thức**:

- O01 https://www.canny-creative.com/atlas/brand/duolingo/ — bảng màu và nhận diện tổng hợp.
- O02 https://www.unfairly.ai/brand-guidelines/duolingo/ — quan sát web, nút lip/radius; phân biệt thông số quan sát và công bố.
- O03 https://github.com/nexu-io/open-design/blob/main/plugins/_official/design-systems/duolingo/DESIGN.md — ví dụ component CSS; chỉ tham khảo cấu trúc, không coi font/body hay token là chính thức.
- O04 https://github.com/udn/duolingo-style-guide — stylebook cộng đồng; không tải Feather hoặc asset độc quyền theo link trong guide.
- O05 https://github.com/virgiliojr94/duolingo-ux-reference — agent reference không chính thức; kiểm tra license trước sử dụng.

Nguồn repository dự án (nhánh main lúc đọc; agent phải xác minh HEAD mới):

- P01 https://github.com/danhhoa20005/hoa-nang-mobile/blob/main/README.md — architecture, feature list, lệnh test.
- P02 https://github.com/danhhoa20005/hoa-nang-mobile/blob/main/AGENTS.md — dependency direction, BLoC, security, API behavior.
- P03 https://github.com/danhhoa20005/hoa-nang-mobile/blob/main/design-system/tokens.json — v2.0.0, SHA blob `66e9311e9eec39a59bf7c5ec198f0f82cbf70dd8`; https://github.com/danhhoa20005/hoa-nang-mobile/blob/main/lib/core/theme/app_colors.dart ; https://github.com/danhhoa20005/hoa-nang-mobile/blob/main/lib/core/theme/app_tokens.dart.
- P04 https://github.com/danhhoa20005/hoa-nang-mobile/blob/main/docs/SCREEN_INVENTORY.md — SHA blob `0882e4c366dd48f749652a3b25da75b27049e739`.
- P05 https://github.com/danhhoa20005/hoa-nang-mobile/blob/main/docs/02_API_CONTRACT.md — SHA blob `01e12e67a8e6ce135e2ec56e64e701ba78c98055` (documented contract, không gọi API trong phiên nghiên cứu).
- P06 https://github.com/danhhoa20005/hoa-nang-mobile/blob/main/lib/features/auth/presentation/pages/login_page.dart ; https://github.com/danhhoa20005/hoa-nang-mobile/blob/main/pubspec.yaml — auth layout hiện tại, fonts, dependencies.

**Kết luận:** Green & Sunshine là một hệ thống thiết kế riêng, không phải một bộ ảnh mockup. Chất lượng cuối cùng phải được chứng minh bằng assets có nguồn hợp lệ, token nhất quán, widget có hành vi đúng, trải nghiệm thật của phụ huynh/giáo viên và các cổng kiểm thử an toàn.
