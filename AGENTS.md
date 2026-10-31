# HƯỚNG DẪN BẮT BUỘC CHO TÁC NHÂN LẬP TRÌNH — HOA NẮNG MOBILE

Đọc kỹ bộ tài liệu đặc tả trước khi viết hoặc sửa bất kỳ tệp Dart nào:

1. `hoa_nang_flutter_docs/01_DAC_TA_MVP_FLUTTER.md`: phạm vi chức năng, nghiệm thu và hợp đồng API thực tế từ nhánh `feature/teacher-student-import`.
2. `hoa_nang_flutter_docs/02_RULE_CLEAN_ARCHITECTURE_FULL_BLOC.md`: quy định kiến trúc Clean Architecture chuẩn app lớn, Full BLoC, tách `Page` + `Form`, giới hạn dòng mỗi file và chuẩn chú thích `///`.
3. `hoa_nang_flutter_docs/03_CHECKLIST_MVP.md`: thứ tự và điều kiện hoàn thành từng mốc.
4. `hoa_nang_flutter_docs/04_TAI_LIEU_BAN_GIAO_VA_KE_THUA.md`: tài liệu bàn giao kỹ thuật tổng thể, danh mục 12 Shared Widgets (`lib/shared/widgets/`), bản đồ 8 phân hệ và quy trình 8 bước mở rộng tính năng mới.

## 10 Luật Cốt Lõi Bất Biến

1. **Clean Architecture chuẩn App Lớn (`presentation → domain ← data`)**:
   - Tổ chức theo `lib/app`, `lib/core`, `lib/shared`, `lib/features/<feature_name>/{data,domain,presentation}`.
   - `domain` là Dart thuần 100% (chứa `entities/`, `repositories/`, `usecases/`). **Mỗi `UseCase` bắt buộc nằm ở 1 file riêng biệt**.
   - Widget và `Bloc` tuyệt đối không gọi `Dio`/API trực tiếp; chỉ `RemoteDataSource` được gọi `ApiClient`.
2. **Full `Bloc<Event, State>` — TUYỆT ĐỐI CẤM `Cubit`**:
   - Dùng `Bloc<Event, State>` cho tất cả trạng thái nghiệp vụ, bộ lọc, chọn con/lớp và trạng thái biểu mẫu.
   - Cấm `Cubit`, `Provider`, `Riverpod`, `GetX`, `MobX`, `ChangeNotifier` và cấm dùng `setState` cho dữ liệu nghiệp vụ.
   - Tách riêng 3 file `*_bloc.dart`, `*_event.dart`, `*_state.dart`.
3. **Ghi chú (`///`) Tiếng Việt Rõ Ràng cho Mọi Event / State / Bloc**:
   - Mỗi lớp `Event` bắt buộc có doc comment `///` tiếng Việt giải thích rõ: *(1) Nguồn kích hoạt từ Form/Widget nào, (2) Ý nghĩa dữ liệu truyền vào, (3) Trạng thái/UseCase sẽ thực thi*.
   - Mỗi trường trong `State` và mỗi hàm `_on<Event>` trong `Bloc` phải có chú thích `///` tiếng Việt giải thích luồng xử lý, điều kiện chặn gửi trùng và xử lý lỗi.
4. **Bắt buộc Tách cả `Page` lẫn `Form` (`Page` + `Form` + `Widgets` Pattern)**:
   - `presentation/pages/*_page.dart`: Chỉ nhận tham số route, khởi tạo `BlocProvider`/`MultiBlocProvider` và trả về `Scaffold` bọc `*Form`. Không viết logic giao diện hay `BlocConsumer` dài trong `Page`.
   - `presentation/forms/*_form.dart`: Đặt `BlocListener`/`BlocBuilder`/`BlocSelector`, bố cục màn hình/biểu mẫu và phát `Event` vào `Bloc`.
   - `presentation/widgets/*.dart`: Tách nhỏ từng thành phần giao diện con để tái sử dụng và dễ đọc.
5. **Không để 1 File Đảm Nhiệm Quá Nhiều Dòng (Trần Số Dòng Nghiêm Ngặt)**:
   - `*_page.dart`: khuyến nghị 35–65 dòng, **tối đa 90 dòng**.
   - `*_form.dart`: khuyến nghị 80–150 dòng, **tối đa 200 dòng**.
   - `widgets/*.dart`: khuyến nghị 40–90 dòng, **tối đa 130 dòng**.
   - `*_bloc.dart`: khuyến nghị 80–160 dòng, **tối đa 220 dòng** (tách nhiều Bloc theo trách nhiệm nếu nghiệp vụ lớn).
   - `*_event.dart` / `*_state.dart`: **tối đa 150–160 dòng**.
   - `*_usecase.dart`: 1 file = 1 UseCase, **tối đa 80 dòng**.
   - `*_model.dart` / `*_entity.dart`: 1 file = 1 Model/Entity, **tối đa 120–160 dòng**.
6. **Không Ghost Package**:
   - Chỉ dùng Flutter/Dart SDK, `flutter_bloc`, `equatable`, `dio`, `flutter_secure_storage`, và `bloc_test` (cho kiểm thử).
   - Cấm `go_router`, `auto_route`, `get_it`, `injectable`, `freezed`, `build_runner`, `json_serializable`, `retrofit` trong MVP.
7. **Điều hướng & Tiêm phụ thuộc Thủ công**:
   - Điều hướng bằng `MaterialApp` + `Navigator` + `onGenerateRoute` (`AppRouter`).
   - Tiêm phụ thuộc qua constructor tại `AppDependencies` kết hợp `RepositoryProvider` / `BlocProvider`.
8. **Hợp đồng API Thực Tế (`Loc5783/school-management-api` — `feature/teacher-student-import`)**:
   - Không bịa API, trường JSON, role hoặc enum.
   - Phân biệt rõ `StudentSummary` (`GET /api/students` — `mode: 'list'`) và `StudentDetail` (`GET /api/students/:id` — `mode: 'detail'`).
   - Xử lý đúng mã `403 PARENT_STUDENT_NOT_LINKED` khi đăng nhập, tăng `authVersion` khi đổi mật khẩu (`POST /api/auth/me/password`), và `401` (xóa phiên) ≠ `403` (báo thiếu quyền, giữ phiên).
9. **Chống Rò Rỉ Dữ Liệu Khi Đổi Con / Đổi Lớp**:
   - Gắn `State` với `activeStudentId` / `activeClassroomId` và bộ đếm `requestGeneration`; xóa dữ liệu cũ ngay khi đổi lựa chọn và bỏ qua response của request cũ đến muộn.
10. **Ngôn ngữ & Kiểm thử**:
    - Tên tệp/lớp/hàm/biến bằng tiếng Anh rõ nghĩa, không viết tắt tối nghĩa; chú thích (`///`) và chuỗi giao diện bằng tiếng Việt.
    - Chạy `flutter format --set-exit-if-changed .`, `flutter analyze`, `flutter test` và báo cáo đủ 7 phần sau mỗi nhiệm vụ.

## Tôn Chỉ Thiết Kế UI/UX Dự Án (Design Doctrine)

Mọi giao diện và thành phần hiển thị trong dự án bắt buộc tuân thủ bản thiết kế chuẩn tại `design-system/hoa-nang-mobile/MASTER.md`, kết hợp 4 bộ kỹ năng chuẩn quốc tế và bảng màu gốc từ Backend/Frontend (`Loc5783/school-management-api`):
1. **Apple Design Skill / Apple HIG 2026 (`dickwu/apple-design-skill`)**:
   - Tuân thủ 8 nguyên tắc cốt lõi (*Purpose, Agency, Responsibility, Familiarity, Flexibility, Simplicity, Craft, Delight*) và 5 lăng kính kiểm toán (*Accessibility, Platform Conventions, Visual Design & Craft, Interaction, Content & Writing*).
   - Độ tương phản văn bản đạt chuẩn WCAG AA thực tế (≥ 4.5:1 cho chữ ≤ 17pt, ≥ 3:1 cho chữ đậm/lớn); vùng chạm tối thiểu ≥ 44×44pt (`AppSpacing.minTapTarget = 48.0`); không truyền tải trạng thái chỉ bằng màu sắc đơn thuần.
   - Tiết chế thương hiệu (`branding.md`): chỉ đặt khối Hero thương hiệu tại điểm chạm định danh (như màn Đăng nhập), không lặp lại logo rối mắt trên mọi thanh công cụ; mỗi màn hình chỉ có 1 nút hành động chính nổi bật.
2. **Mobile App UI/UX Pro Max (`noumanzindani/mobile-app-uiux-pro-max-skill`) & UI/UX Pro Max (`nextlevelbuilder/ui-ux-pro-max-skill`)**:
   - Tuân thủ 5 định luật bất biến: *Token-driven* (không rải mã màu/khoảng cách cứng ngoài `AppColors`/`AppSpacing`), *Đầy đủ 7 trạng thái UI* (*ideal, empty, loading, error, offline, success, permission-denied*), *WCAG 2.2 AA*, *Ngưỡng cỡ chữ tối thiểu ≥ 12pt* (`TYP-MIN`) và *Hỗ trợ bố cục điều hướng chuẩn RTL/Directional* (`EdgeInsetsDirectional`, `AlignmentDirectional`).
3. **Flutter Skills (`thienqo/flutter-skills` — `flutter-ui-design` & `flutter-ui-patterns`)**:
   - Thiết kế dựa trên hệ thống `ThemeData` / `ColorScheme` tập trung; dùng `const` constructors, tách bạch trạng thái biểu mẫu và kiểm chứng trực tiếp trên máy ảo.
4. **Bảng Màu Chuẩn Backend/Frontend (`Loc5783/school-management-api` — `:root` CSS Variables)**:
   - Bảng màu 60-30-10: Nền `--hn-page: #F4F8FF` / `#FFFFFF`, viền `--hn-line: #E1E8FB`, chữ mực xanh navy `--hn-ink: #162A66` / `#4A6294`, sắc xanh thương hiệu `--hn-navy: #10275D` / `--hn-blue: #3976EE` / `#2563EB` / `--hn-indigo: #5655DC` và 4 tone biểu tượng ngữ nghĩa (*Blue, Violet, Orange, Green*).
   - Lưới khoảng cách 8pt/4pt nghiêm ngặt, thẻ bo góc `20px`, bóng đổ mềm pha sắc xanh `Color(0x124E65AE)`, chữ số thống kê dùng `FontFeature.tabularFigures()`, mỗi thẻ tối đa 3–4 điểm dữ liệu.


