# TÀI LIỆU BÀN GIAO VÀ KẾ THỪA KỸ THUẬT — HOA NẮNG MOBILE

- **Tên dự án**: Ứng dụng Di động Trường Mầm non Hoa Nắng (`hoa_nang_mobile`)
- **Nền tảng**: Flutter (Android & iOS) — Dart SDK `^3.11.0`
- **Kiến trúc**: Clean Architecture 3 tầng (`presentation → domain ← data`) + Full `Bloc<Event, State>` + Mẫu giao diện `Page` / `Form` / `Widgets`
- **Backend đối chiếu**: `Loc5783/school-management-api` (nhánh `feature/teacher-student-import`, commit `d8ad4b4`)
- **Trạng thái bàn giao MVP (P0)**: Hoàn thành 100% mã nguồn (**246 tệp Dart trong `lib/`**, **14 tệp kiểm thử với 31 test cases đạt 100% trong `test/`**, `flutter analyze` 0 lỗi, `dart format` chuẩn 100%).

---

## MỤC LỤC

1. [Tổng quan Dự án & Bộ Tài liệu Đặc tả](#1-tổng-quan-dự-án--bộ-tài-liệu-đặc-tả)
2. [Kiến trúc Tổng thể & 10 Nguyên tắc Bất biến](#2-kiến-trúc-tổng-thể--10-nguyên-tắc-bất-biến)
3. [Bản đồ Cấu trúc Thư mục Toàn Dự án](#3-bản-đồ-cấu-trúc-thư-mục-toàn-dự-án)
4. [Chi tiết Tầng Hạ tầng (`core`), Khung Ứng dụng (`app`) & Thư viện Widget Dùng chung (`shared`)](#4-chi-tiết-tầng-hạ-tầng-core-khung-ứng-dụng-app--thư-viện-widget-dùng-chung-shared)
5. [Đặc tả Kỹ thuật 8 Phân hệ Nghiệp vụ (`lib/features/*`)](#5-đặc-tả-kỹ-thuật-8-phân-hệ-nghiệp-vụ-libfeatures)
6. [Các Cơ chế Kỹ thuật Trọng yếu Cần Nắm Vững Khi Bảo trì](#6-các-cơ-chế-kỹ-thuật-trọng-yếu-cần-nắm-vững-khi-bảo-trì)
7. [Hướng dẫn Kế thừa & Quy trình 8 Bước Mở rộng Tính năng Mới (P1 / P2)](#7-hướng-dẫn-kế-thừa--quy-trình-8-bước-mở-rộng-tính-năng-mới-p1--p2)
8. [Hướng dẫn Cài đặt, Chạy Ứng dụng, Kiểm thử & Xử lý Sự cố](#8-hướng-dẫn-cài-đặt-chạy-ứng-dụng-kiểm-thử--xử-lý-sự-cố)

---

## 1. Tổng quan Dự án & Bộ Tài liệu Đặc tả

### 1.1. Mục tiêu và Phạm vi Ứng dụng

**Hoa Nắng Mobile** là ứng dụng di động chính thức phục vụ kết nối giữa Nhà trường, Giáo viên và Phụ huynh tại Trường Mầm non Hoa Nắng:

| Vai trò (`role`) | Hỗ trợ trên Mobile MVP | Chức năng chính |
| --- | --- | --- |
| **`parent`** (Phụ huynh) | **Có (Đầy đủ P0)** | Chọn con đang theo học, xem hồ sơ chi tiết & lịch sử chuyển lớp, xem điểm danh theo khoảng ngày, gửi/hủy đơn xin nghỉ phép, xem sổ chăm sóc hằng ngày & thông báo lớp, xem hóa đơn học phí & lịch sử đóng tiền, đăng ký/hủy người đón trẻ, xem thông báo cá nhân, đổi mật khẩu. |
| **`teacher`** (Giáo viên) | **Có (Đầy đủ P0)** | Chọn lớp được phân công, xem chi tiết lớp & sĩ số, tra cứu danh sách học sinh theo lớp (tìm kiếm tên/mã `HS-YYYY-XXXXXX`, phân trang), cập nhật ghi chú giáo viên cho từng trẻ, điểm danh cả lớp hàng loạt hoặc cập nhật lẻ từng trẻ, duyệt/từ chối đơn xin nghỉ, lập sổ chăm sóc ngày/cá nhân, đăng thông báo lớp, xác nhận bàn giao đón trẻ. |
| **`admin` / `accountant` / `guard`** | **Chặn an toàn (`UnsupportedRolePage`)** | Hiển thị màn hình thông báo tài khoản thuộc phân hệ quản trị/kế toán/bảo vệ trên Web Portal và cho phép đăng xuất an toàn (riêng `guard` có lộ trình mở rộng ở P2). |

### 1.2. Bộ Tài liệu Dự án (`hoa_nang_flutter_docs/`)

Mọi kỹ sư tiếp nhận dự án cần đọc bộ 4 tài liệu theo thứ tự sau:

1. `01_DAC_TA_MVP_FLUTTER.md`: Đặc tả nghiệp vụ, ma trận phân quyền, hợp đồng JSON API thực tế và tiêu chí nghiệm thu.
2. `02_RULE_CLEAN_ARCHITECTURE_FULL_BLOC.md`: Quy chuẩn kiến trúc Clean Architecture, Full BLoC, tách `Page` + `Form` + `Widgets`, trần số dòng và quy tắc chú thích `///`.
3. `03_CHECKLIST_MVP.md`: Danh sách kiểm tra tiến độ từng mốc M0 → M4.
4. `04_TAI_LIEU_BAN_GIAO_VA_KE_THUA.md` *(tài liệu này)*: Cẩm nang kiến trúc, bản đồ mã nguồn và hướng dẫn bảo trì/mở rộng cho đội ngũ kế thừa.

### 1.3. Danh mục Thư viện (`pubspec.yaml`) — Chính sách "Zero Ghost Package"

Dự án tuân thủ nguyên tắc tối giản phụ thuộc bên ngoài để dễ nâng cấp Flutter SDK lâu dài và không phụ thuộc vào code generation (`build_runner`):

- **Dependencies chính thức**:
  - `flutter_bloc: ^9.1.0` — Quản lý trạng thái theo kiến trúc `Bloc<Event, State>`.
  - `equatable: ^2.0.7` — So sánh giá trị bất biến cho `Entity`, `Event`, `State`.
  - `dio: ^5.8.0+1` — Giao tiếp HTTP RESTful API kèm Interceptor.
  - `flutter_secure_storage: ^9.2.4` — Lưu trữ JWT Token mã hóa an toàn trên Keychain (iOS) và Keystore (Android).
- **Dev Dependencies**:
  - `flutter_test` (SDK), `bloc_test: ^10.0.0`, `flutter_lints: ^6.0.0`.
- **Các thư viện bị cấm trong MVP**: `Cubit`, `Provider` (cho nghiệp vụ), `Riverpod`, `GetX`, `MobX`, `go_router`, `auto_route`, `get_it`, `injectable`, `freezed`, `json_serializable`, `build_runner`.

---

## 2. Kiến trúc Tổng thể & 10 Nguyên tắc Bất biến

### 2.1. Sơ đồ Luồng Phụ thuộc 3 Tầng (Clean Architecture)

```mermaid
flowchart LR
    subgraph Presentation["Tầng Presentation (UI & BLoC)"]
        Page["Page (*_page.dart)\nKhởi tạo BlocProvider + Scaffold"]
        Form["Form (*_form.dart)\nBlocConsumer + Bố cục màn hình"]
        Widget["Widgets (widgets/*.dart)\nThành phần UI con & Shared Widgets"]
        Bloc["Bloc (*_bloc.dart)\nXử lý Event -> Phát State"]
    end

    subgraph Domain["Tầng Domain (Dart Thuần 100%)"]
        UseCase["UseCase (*_usecase.dart)\n1 File = 1 Nghiệp vụ"]
        RepoContract["Repository Interface\n(*_repository.dart)"]
        Entity["Entity (*_entity.dart)\nĐối tượng nghiệp vụ bất biến"]
    end

    subgraph Data["Tầng Data (Hạ tầng Dữ liệu)"]
        RepoImpl["Repository Impl\n(*_repository_impl.dart)"]
        RemoteDS["RemoteDataSource\n(*_remote_data_source.dart)"]
        Model["Model (*_model.dart)\nfromJson / toJson / toEntity"]
    end

    subgraph Core["Tầng Core Network"]
        ApiClient["ApiClient (Dio)\n+ AuthInterceptor\n+ DioErrorMapper"]
    end

    Page --> Form
    Form --> Widget
    Form -- "add(Event)" --> Bloc
    Bloc -- "emit(State)" --> Form
    Bloc --> UseCase
    UseCase --> RepoContract
    RepoContract -. "implements" .- RepoImpl
    RepoImpl --> RemoteDS
    RemoteDS --> Model
    Model --> Entity
    RemoteDS --> ApiClient
```

### 2.2. Bảng Trần Số Dòng Nghiêm Ngặt (`R04`)

Hệ thống áp dụng giới hạn dòng trên từng tệp để đảm bảo mọi tệp đều dễ đọc và tuân thủ nguyên lý Đơn trách nhiệm (Single Responsibility Principle):

| Loại tệp | Vị trí | Khuyến nghị | Trần tối đa | Trách nhiệm duy nhất |
| --- | --- | --- | --- | --- |
| **Page** | `presentation/pages/*_page.dart` | 35–65 dòng | **≤ 90 dòng** | Nhận tham số route, cấp `BlocProvider`, trả về `Scaffold` bọc `*Form`. |
| **Form** | `presentation/forms/*_form.dart` | 80–150 dòng | **≤ 200 dòng** | Đặt `BlocListener`/`BlocBuilder`, giữ `TextEditingController`, bố cục màn hình. |
| **Widget** | `presentation/widgets/*.dart` & `shared/widgets/*.dart` | 40–90 dòng | **≤ 130 dòng** | Hiển thị một phần tử giao diện độc lập, nhận dữ liệu qua constructor + callback. |
| **Bloc** | `presentation/bloc/*_bloc.dart` | 80–160 dòng | **≤ 220 dòng** | Đăng ký `on<Event>(_onEvent)`, gọi `UseCase`, kiểm soát `requestGeneration` & `isSubmitting`. |
| **Event** | `presentation/bloc/*_event.dart` | 40–110 dòng | **≤ 150 dòng** | Định nghĩa các lớp `sealed class` sự kiện kèm chú thích `///` tiếng Việt 3 ý. |
| **State** | `presentation/bloc/*_state.dart` | 50–120 dòng | **≤ 160 dòng** | Định nghĩa trạng thái bất biến (`Equatable`), `copyWith`, chú thích `///` từng trường. |
| **UseCase** | `domain/usecases/*_usecase.dart` | 25–55 dòng | **≤ 80 dòng** | **1 tệp = 1 UseCase duy nhất**, kiểm tra đầu vào cơ bản và gọi `Repository`. |
| **Entity / Model** | `domain/entities/*` & `data/models/*` | 40–110 dòng | **≤ 160 dòng** | **1 tệp = 1 lớp chính**, ánh xạ JSON an toàn và chuyển đổi `toEntity()`. |

---

## 3. Bản đồ Cấu trúc Thư mục Toàn Dự án

Tổng số tệp Dart hiện tại: **260 tệp** (**246 tệp trong `lib/`** và **14 tệp trong `test/`**).

```text
lib/
├── main.dart                                # Điểm vào ứng dụng, gọi bootstrap()
├── bootstrap.dart                           # Khởi tạo WidgetsFlutterBinding, AppBlocObserver, AppDependencies
├── app/                                     # Khung điều phối toàn cục (16 tệp)
│   ├── app.dart                             # HoaNangApp: MultiRepositoryProvider + MultiBlocProvider + MaterialApp
│   ├── app_bloc_observer.dart               # Giám sát Event/State/Error an toàn (ẩn thông tin nhạy cảm)
│   ├── di/app_dependencies.dart             # Khởi tạo thủ công toàn bộ Storage, ApiClient, 8 Repository, 26 UseCase
│   ├── router/                              # AppRoutes, RouteArgs, AppRouter (onGenerateRoute + Role Guard)
│   ├── session/                             # SessionBloc, SessionEvent, SessionState (quản lý phiên toàn cục)
│   └── shell/                               # RoleLandingPage, RoleShellForm, ParentDashboardForm, NavigationTabBloc...
├── core/                                    # Hạ tầng kỹ thuật dùng chung (17 tệp)
│   ├── config/                              # AppConfig (API_BASE_URL), Environment
│   ├── constants/                           # ApiEndpoints (toàn bộ đường dẫn REST), StorageKeys
│   ├── error/                               # AppFailure (sealed), ServerException, DioErrorMapper, ErrorCodeMessageMapper
│   ├── network/                             # ApiClient (Dio), AuthInterceptor (Bearer Token & 401 handler), ApiResponseParser
│   ├── storage/                             # TokenStorage, SecureTokenStorage (flutter_secure_storage)
│   ├── theme/                               # AppColors, AppTypography, AppSpacing, AppTheme
│   ├── usecase/                             # UseCase<Type, Params>, NoParams, Result<T> (Success / FailureResult)
│   └── utils/                               # VietnamDateUtils (UTC+7), InputValidators, IdempotencyKeyGenerator
├── shared/                                  # Thành phần giao diện tái sử dụng xuyên phân hệ (13 tệp)
│   └── widgets/
│       ├── shared_widgets.dart              # Barrel file xuất toàn bộ 12 widget dùng chung
│       ├── app_section_card.dart            # Thẻ khung nội dung chuẩn (tiêu đề, phụ đề, icon, trailing, child)
│       ├── app_key_value_row.dart           # Dòng nhãn - giá trị chuẩn (hỗ trợ căn phải/trái, làm nổi bật)
│       ├── app_status_badge.dart            # Nhãn trạng thái màu ngữ nghĩa (Thành công, Cảnh báo, Lỗi, Thông tin...)
│       ├── app_avatar.dart                  # Ảnh đại diện tròn tự động lấy chữ cái đầu tên khi thiếu ảnh
│       ├── app_primary_button.dart          # Nút bấm chính tích hợp vòng quay đang gửi (isLoading)
│       ├── app_date_selector_button.dart    # Nút chọn ngày/khoảng ngày chuẩn định dạng Việt Nam
│       ├── app_loading_view.dart            # Màn hình/khối đang tải dữ liệu
│       ├── app_error_view.dart              # Màn hình báo lỗi kèm nút Thử lại
│       ├── app_empty_view.dart              # Màn hình trạng thái rỗng kèm nút hành động
│       ├── confirm_action_dialog.dart       # Hộp thoại xác nhận trước thao tác ghi quan trọng
│       ├── child_selector_bar.dart          # Thanh chọn con (dành cho Phụ huynh có nhiều con)
│       └── classroom_selector_bar.dart      # Thanh chọn lớp (dành cho Giáo viên phụ trách nhiều lớp)
└── features/                                # 8 Phân hệ nghiệp vụ độc lập (198 tệp)
    ├── auth/                                # Xác thực, hồ sơ tài khoản, đổi mật khẩu (22 tệp)
    ├── students/                            # Danh sách học sinh, chi tiết hồ sơ, lịch sử chuyển lớp, ghi chú GV (26 tệp)
    ├── classrooms/                          # Lớp học giáo viên phụ trách, chi tiết lớp (15 tệp)
    ├── attendance/                          # Điểm danh cá nhân/lớp, đơn xin nghỉ phép (41 tệp)
    ├── daily_care/                          # Sổ chăm sóc hằng ngày, thông báo lớp (32 tệp)
    ├── pickup/                              # Đăng ký đón trẻ, hủy lịch đón, giáo viên xác nhận bàn giao (24 tệp)
    ├── tuition/                             # Hóa đơn học phí, chi tiết khoản thu & lịch sử thanh toán (21 tệp)
    └── notifications/                       # Hộp thư thông báo cá nhân, đánh dấu đã đọc (17 tệp)
```

---

## 4. Chi tiết Tầng Hạ tầng (`core`), Khung Ứng dụng (`app`) & Thư viện Widget Dùng chung (`shared`)

### 4.1. Tầng Hạ tầng (`lib/core/`)

1. **`ApiClient` (`lib/core/network/api_client.dart`) & `AuthInterceptor` (`lib/core/network/auth_interceptor.dart`)**:
   - Mọi yêu cầu mạng đều đi qua `ApiClient` (bọc `Dio` với `connectTimeout = 15s`, `receiveTimeout = 15s`).
   - `AuthInterceptor` tự động đọc JWT từ `TokenStorage` để gắn header `Authorization: Bearer <token>`.
   - Khi nhận mã HTTP `401 Unauthorized` trên các API nghiệp vụ (ngoài `/api/auth/login`), `AuthInterceptor` kích hoạt callback `onUnauthorized` để `SessionBloc` xóa token và đưa người dùng về màn hình Đăng nhập.
   - Khi nhận mã HTTP `403 Forbidden`, ứng dụng **không xóa phiên** mà trả về `ForbiddenFailure` để hiển thị thông báo không đủ quyền (trừ mã đặc biệt `PARENT_STUDENT_NOT_LINKED`).

2. **`DioErrorMapper` (`lib/core/error/dio_error_mapper.dart`) & `AppFailure` (`lib/core/error/failures.dart`)**:
   - Chuyển đổi mọi ngoại lệ `DioException` và `ServerException` thành hệ thống lớp `sealed class AppFailure`:
     - `NetworkFailure`: Mất kết nối mạng hoặc quá thời gian chờ (`timeout`).
     - `UnauthorizedFailure`: Phiên đăng nhập hết hạn hoặc thông tin đăng nhập sai (`401`).
     - `ForbiddenFailure`: Không có quyền truy cập tài nguyên (`403`, giữ nguyên `errorCode` như `PARENT_STUDENT_NOT_LINKED`).
     - `NotFoundFailure`: Không tìm thấy dữ liệu (`404`).
     - `ConflictFailure`: Trùng lặp bản ghi hoặc xung đột trạng thái (`409`).
     - `ValidationFailure`: Dữ liệu gửi lên không hợp lệ (`400`/`422`).
     - `ServerFailure`: Lỗi hệ thống máy chủ (`500+`).

3. **`VietnamDateUtils` (`lib/core/utils/vietnam_date_utils.dart`)**:
   - Chuẩn hóa toàn bộ xử lý ngày tháng theo múi giờ Việt Nam (`Asia/Ho_Chi_Minh`, `UTC+7`), định dạng gửi API `YYYY-MM-DD`, hiển thị `dd/MM/yyyy`, và kiểm tra ngày học hợp lệ từ Thứ Hai đến Thứ Sáu (`isWeekday`).

### 4.2. Khung Điều phối Toàn cục (`lib/app/`)

1. **`AppDependencies` (`lib/app/di/app_dependencies.dart`)**:
   - Điểm tập trung duy nhất khởi tạo `TokenStorage`, `ApiClient`, 8 `RemoteDataSource`, 8 `RepositoryImpl` và **26 `UseCase`**.
   - Hỗ trợ truyền `TokenStorage` hoặc `ApiClient` giả lập (mock/fake) qua hàm `AppDependencies.create(...)` phục vụ kiểm thử tích hợp.

2. **`AppRouter` (`lib/app/router/app_router.dart`) & `AppRoutes` (`lib/app/router/app_routes.dart`)**:
   - Quản lý toàn bộ 18 đường dẫn màn hình bằng `onGenerateRoute`.
   - Tích hợp hàm bảo vệ phân quyền `_guardRole(...)`: kiểm tra vai trò hiện tại trong `SessionBloc` (`parent` hay `teacher`) trước khi cho phép mở màn hình; nếu sai vai trò sẽ chặn và hiển thị trang báo lỗi quyền truy cập.

### 4.3. Danh mục 12 Widget Dùng chung (`lib/shared/widgets/`)

Khi xây dựng hoặc chỉnh sửa bất kỳ màn hình nào, lập trình viên **bắt buộc ưu tiên import `package:hoa_nang_mobile/shared/widgets/shared_widgets.dart`** và tái sử dụng 12 thành phần chuẩn sau:

| STT | Tên Widget | Tệp nguồn | Công dụng & Khi nào sử dụng |
| --- | --- | --- | --- |
| 1 | **`AppSectionCard`** | `app_section_card.dart` | Khung thẻ trắng bo góc có viền nhẹ, hỗ trợ `title`, `subtitle`, `leadingIcon`, `trailing` (như badge trạng thái) và `child`. Dùng cho mọi khối thông tin trong chi tiết học sinh, lớp học, học phí, đón trẻ, chăm sóc. |
| 2 | **`AppKeyValueRow`** | `app_key_value_row.dart` | Hiển thị một dòng `Nhãn : Giá trị` chuẩn tỷ lệ, hỗ trợ in đậm giá trị (`emphasizeValue`), màu giá trị tùy chỉnh và căn lề. |
| 3 | **`AppStatusBadge`** | `app_status_badge.dart` | Nhãn trạng thái bo tròn kèm biểu tượng tùy chọn với 5 biến thể màu ngữ nghĩa (`success`, `warning`, `error`, `info`, `neutral`). |
| 4 | **`AppAvatar`** | `app_avatar.dart` | Ảnh đại diện hình tròn, tự động trích xuất chữ cái đầu của họ và tên (ví dụ: `"Nguyễn Minh An"` → `"NA"`) khi không có ảnh mạng hoặc ảnh lỗi. |
| 5 | **`AppPrimaryButton`** | `app_primary_button.dart` | Nút hành động chính toàn chiều ngang, tự động khóa nút và hiển thị vòng xoay khi `isLoading = true` để chống bấm đúp. |
| 6 | **`AppDateSelectorButton`** | `app_date_selector_button.dart` | Nút chọn ngày hoặc khoảng ngày có biểu tượng lịch và nhãn ngày rõ ràng. |
| 7 | **`AppLoadingView`** | `app_loading_view.dart` | Hiển thị vòng quay tải dữ liệu kèm thông điệp tiếng Việt. |
| 8 | **`AppErrorView`** | `app_error_view.dart` | Hiển thị thông báo lỗi thân thiện kèm nút **Thử lại** (`onRetry`). |
| 9 | **`AppEmptyView`** | `app_empty_view.dart` | Hiển thị khi danh sách rỗng kèm biểu tượng, giải thích và nút hành động tùy chọn. |
| 10 | **`ConfirmActionDialog`** | `confirm_action_dialog.dart` | Hộp thoại xác nhận (`ConfirmActionDialog.show(...)`) bắt buộc gọi trước khi thực hiện thao tác hủy đơn, xác nhận bàn giao trẻ hoặc đổi mật khẩu. |
| 11 | **`ChildSelectorBar`** | `child_selector_bar.dart` | Thanh chọn con ngang dành cho Phụ huynh có từ 1 con trở lên. |
| 12 | **`ClassroomSelectorBar`** | `classroom_selector_bar.dart` | Thanh chọn lớp ngang dành cho Giáo viên được phân công dạy một hoặc nhiều lớp. |

---

## 5. Đặc tả Kỹ thuật 8 Phân hệ Nghiệp vụ (`lib/features/*`)

Dưới đây là bảng ánh xạ đầy đủ từ API Backend → Data → Domain (`UseCase`) → Presentation (`Bloc`, `Page`, `Form`, `Widgets`) của cả 8 phân hệ trong dự án:

### 5.1. Phân hệ Xác thực & Tài khoản (`lib/features/auth/`)

- **API Endpoints**:
  - `POST /api/auth/login` — Đăng nhập lấy `token` và `user`.
  - `GET /api/auth/me` — Khôi phục phiên đăng nhập và lấy thông tin tài khoản hiện tại.
  - `POST /api/auth/me/password` — Đổi mật khẩu (Backend tự động tăng `authVersion`, vô hiệu hóa các JWT cũ).
- **UseCases (4 tệp)**: `LoginUseCase`, `GetCurrentUserUseCase`, `ChangePasswordUseCase`, `LogoutUseCase`.
- **BLoCs**:
  - Toàn cục: `SessionBloc` (`lib/app/session/session_bloc.dart`).
  - Cục bộ: `LoginBloc`, `ChangePasswordBloc`.
- **Màn hình (`Page` + `Form`)**:
  - `LoginPage` + `LoginForm` (kèm `LoginHeaderSection`, `LoginIdentifierField`, `LoginPasswordField`).
  - `ProfilePage` + `ProfileForm`.
  - `ChangePasswordPage` + `ChangePasswordForm`.

### 5.2. Phân hệ Hồ sơ Học sinh (`lib/features/students/`)

- **API Endpoints**:
  - `GET /api/students` — Trả về `StudentSummary` (`serializeStudent(..., { mode: 'list' })`). Hỗ trợ lọc `classroomId`, `status`, tìm kiếm `search` và phân trang `page`, `limit`.
  - `GET /api/students/:id` — Trả về `StudentDetail` (`serializeStudent(..., { mode: 'detail' })`), bao gồm thông tin sức khỏe (`allergies`, `medicalNotes`), danh sách phụ huynh (`parents`) và danh sách người đón hợp lệ (`authorizedPickers`).
  - `GET /api/students/:id/transfer-history` — Lịch sử chuyển lớp của học sinh.
  - `PUT /api/students/:id` — Giáo viên cập nhật ghi chú (`notes`) cho học sinh thuộc lớp mình phụ trách (Phụ huynh gọi sẽ nhận `403 Forbidden`).
- **UseCases (4 tệp)**: `GetStudentsUseCase`, `GetStudentDetailUseCase`, `GetStudentTransferHistoryUseCase`, `UpdateStudentNoteUseCase`.
- **BLoCs (2 khối)**: `StudentListBloc`, `StudentDetailBloc`.
- **Màn hình (`Page` + `Form`)**:
  - `StudentListPage` + `StudentListForm` (kèm `StudentSummaryCard`).
  - `StudentDetailPage` + `StudentDetailForm` (kèm `StudentBasicInfoSection`, `StudentHealthSection`, `StudentParentsPickersSection`, `StudentTransferHistorySection`, `StudentTeacherNoteSection`).

### 5.3. Phân hệ Lớp học của Giáo viên (`lib/features/classrooms/`)

- **API Endpoints**:
  - `GET /api/classrooms` — Danh sách các lớp được phân công của giáo viên.
  - `GET /api/classrooms/:id` — Chi tiết lớp học, sĩ số hiện tại/tối đa, danh sách giáo viên chủ nhiệm và giáo viên phụ trách.
- **UseCases (2 tệp)**: `GetAssignedClassroomsUseCase`, `GetClassroomDetailUseCase`.
- **BLoC**: `ClassroomBloc`.
- **Màn hình (`Page` + `Form`)**:
  - `TeacherClassroomsPage` + `TeacherClassroomsForm` (kèm `ClassroomSummaryCard`, `ClassroomDetailSummaryCard`, `TeacherQuickActionsSection`).

### 5.4. Phân hệ Điểm danh & Đơn xin nghỉ phép (`lib/features/attendance/`)

- **API Endpoints**:
  - `GET /api/attendance` — Lịch sử điểm danh lọc theo `studentId`, `classroomId`, `date`, `startDate`, `endDate`.
  - `POST /api/attendance/bulk` — Giáo viên lưu điểm danh hàng loạt cho cả lớp (gắn `Idempotency-Key`).
  - `PUT /api/attendance/:id` — Giáo viên cập nhật lẻ một bản ghi điểm danh đã tồn tại.
  - `GET /api/leave-requests` & `POST /api/leave-requests` — Xem danh sách và tạo đơn xin nghỉ phép (lý do 5–1000 ký tự, chỉ tính ngày học T2–T6).
  - `PATCH /api/leave-requests/:id/approve` & `PATCH /api/leave-requests/:id/reject` — Giáo viên duyệt hoặc từ chối đơn xin nghỉ.
  - `PATCH /api/leave-requests/:id/cancel` — Phụ huynh hủy đơn xin nghỉ khi đang ở trạng thái chờ duyệt (`pending`).
- **UseCases (6 tệp)**: `GetAttendanceRecordsUseCase`, `SubmitBulkAttendanceUseCase`, `UpdateAttendanceRecordUseCase`, `GetLeaveRequestsUseCase`, `CreateLeaveRequestUseCase`, `ReviewLeaveRequestUseCase`.
- **BLoCs (3 khối)**: `StudentAttendanceBloc`, `ClassAttendanceBloc`, `LeaveRequestBloc`.
- **Màn hình (`Page` + `Form`)**:
  - `StudentAttendancePage` + `StudentAttendanceForm` (kèm `AttendanceSummaryBar`, `AttendanceRecordCard`).
  - `ClassAttendancePage` + `ClassAttendanceForm` (kèm `StudentAttendanceRow`).
  - `LeaveRequestListPage` + `LeaveRequestListForm` (kèm `LeaveRequestCard`).
  - `CreateLeaveRequestPage` + `CreateLeaveRequestForm`.

### 5.5. Phân hệ Sổ chăm sóc & Thông báo lớp (`lib/features/daily_care/`)

- **API Endpoints**:
  - `GET /api/care-reports` & `POST /api/care-reports` — Xem và lưu báo cáo chăm sóc hằng ngày (ăn uống, giấc ngủ, vệ sinh, sức khỏe, tâm trạng, ghi chú chung & lưu ý riêng từng trẻ `studentHighlights`).
  - `GET /api/class-announcements` & `POST /api/class-announcements` — Xem và đăng thông báo lớp học.
- **UseCases (4 tệp)**: `GetCareReportsUseCase`, `SaveCareReportUseCase`, `GetClassAnnouncementsUseCase`, `CreateClassAnnouncementUseCase`.
- **BLoCs (2 khối)**: `CareReportBloc`, `ClassAnnouncementBloc`.
- **Màn hình (`Page` + `Form`)**:
  - `DailyCarePage` + `DailyCareForm` (kèm `CareReportCard`).
  - `SaveCareReportPage` + `SaveCareReportForm`.
  - `ClassAnnouncementsPage` + `ClassAnnouncementsForm` (kèm `ClassAnnouncementCard`).
  - `CreateAnnouncementPage` + `CreateAnnouncementForm`.

### 5.6. Phân hệ Đón trẻ (`lib/features/pickup/`)

- **API Endpoints**:
  - `GET /api/pickups` — Danh sách yêu cầu đón trẻ theo học sinh hoặc lớp học.
  - `POST /api/pickups` — Phụ huynh tạo lịch đón trẻ từ danh sách `authorizedPickers` của con (gắn `Idempotency-Key`).
  - `PATCH /api/pickups/:id/cancel` — Phụ huynh hủy yêu cầu đón trẻ khi chưa bàn giao.
  - `PATCH /api/pickups/:id/confirm` — Giáo viên xác nhận đã bàn giao trẻ cho người đón.
- **UseCases (3 tệp)**: `GetPickupRequestsUseCase`, `CreatePickupRequestUseCase`, `UpdatePickupStatusUseCase`.
- **BLoC**: `PickupBloc`.
- **Màn hình (`Page` + `Form`)**:
  - `PickupListPage` + `PickupListForm` (kèm `PickupRequestCard`).
  - `CreatePickupPage` + `CreatePickupForm`.

### 5.7. Phân hệ Học phí (`lib/features/tuition/`)

- **API Endpoints**:
  - `GET /api/tuition/invoices` — Danh sách hóa đơn học phí của học sinh kèm tổng hợp Phải thu / Đã thu / Còn nợ.
  - `GET /api/tuition/invoices/:id` — Chi tiết hóa đơn, các khoản mục thu và lịch sử giao dịch thanh toán.
- **UseCases (2 tệp)**: `GetStudentInvoicesUseCase`, `GetInvoiceDetailUseCase`.
- **BLoC**: `TuitionBloc`.
- **Màn hình (`Page` + `Form`)**:
  - `StudentTuitionPage` + `StudentTuitionForm` (kèm `TuitionOverviewBanner`, `InvoiceSummaryCard`).
  - `InvoiceDetailPage` + `InvoiceDetailForm` (kèm `PaymentHistorySection`).

### 5.8. Phân hệ Thông báo Cá nhân (`lib/features/notifications/`)

- **API Endpoints**:
  - `GET /api/notifications` — Danh sách thông báo cá nhân của người dùng hiện tại.
  - `PATCH /api/notifications/:id/read` — Đánh dấu một thông báo là đã đọc.
  - `PATCH /api/notifications/read-all` — Đánh dấu tất cả thông báo là đã đọc.
- **UseCases (3 tệp)**: `GetNotificationsUseCase`, `MarkNotificationReadUseCase`, `MarkAllNotificationsReadUseCase`.
- **BLoC**: `NotificationBloc`.
- **Màn hình (`Page` + `Form`)**:
  - `NotificationListPage` + `NotificationListForm` (kèm `NotificationTile`).

### 5.9. Phân hệ Nhắn tin Phụ huynh – Giáo viên (`lib/features/chat/` — `P1-01`)

- **API Endpoints**:
  - `GET /api/chat/contacts` — Danh bạ giáo viên chủ nhiệm / phụ huynh được phép nhắn tin.
  - `GET /api/chat/conversations` — Danh sách cuộc trò chuyện hiện có.
  - `POST /api/chat/conversations` — Mở hoặc tạo mới cuộc trò chuyện theo `{ userId, studentId }`.
  - `GET /api/chat/conversations/:id/messages` — Lịch sử tin nhắn trong cuộc trò chuyện.
  - `POST /api/chat/conversations/:id/messages` — Gửi tin nhắn mới (1–2000 ký tự).
  - `PATCH /api/chat/conversations/:id/read` — Đánh dấu đã đọc các tin nhắn trong cuộc trò chuyện.
- **UseCases (6 tệp)**: `GetChatContactsUseCase`, `GetChatConversationsUseCase`, `OpenChatConversationUseCase`, `GetChatMessagesUseCase`, `SendChatMessageUseCase`, `MarkChatConversationReadUseCase`.
- **BLoCs (2 khối)**: `ChatListBloc`, `ChatRoomBloc`.
- **Màn hình (`Page` + `Form`)**:
  - `ChatListPage` + `ChatListForm` (kèm `ChatContactSheet`, `ChatConversationTile`).
  - `ChatRoomPage` + `ChatRoomForm` (kèm `ChatMessageBubble`, `ChatMessageInputBar`).

### 5.10. Phân hệ Yêu cầu Chỉnh sửa Hồ sơ Con (`lib/features/profile_change/` — `P1-02`)

- **API Endpoints**:
  - `GET /api/student-profile-change-requests` — Danh sách các yêu cầu cập nhật hồ sơ đã gửi.
  - `POST /api/student-profile-change-requests` — Phụ huynh gửi đề xuất cập nhật địa chỉ, dị ứng, bệnh lý, liên hệ khẩn cấp (xử lý mã `409 Conflict` nếu đang có yêu cầu `pending`).
- **UseCases (2 tệp)**: `GetProfileChangeRequestsUseCase`, `CreateProfileChangeRequestUseCase`.
- **BLoC**: `ProfileChangeBloc`.
- **Màn hình (`Page` + `Form`)**:
  - `ProfileChangeListPage` + `ProfileChangeListForm` (kèm `ProfileChangeRequestCard`).
  - `CreateProfileChangePage` + `CreateProfileChangeForm`.

### 5.11. Phân hệ Phản hồi Phụ huynh & Đánh giá Giáo viên (`lib/features/feedback/` — `P1-03`)

- **API Endpoints**:
  - `GET /api/parent-feedback` & `POST /api/parent-feedback` — Xem và gửi góp ý/phản hồi riêng tới Ban giám hiệu nhà trường.
  - `GET /api/parent-teacher-evaluations/context` & `POST /api/parent-teacher-evaluations` — Tải ngữ cảnh kỳ đánh giá đang mở và gửi phiếu khảo sát giáo viên chủ nhiệm (1–5 sao).
- **UseCases (4 tệp)**: `GetParentFeedbacksUseCase`, `CreateParentFeedbackUseCase`, `GetEvaluationContextUseCase`, `CreateTeacherEvaluationUseCase`.
- **BLoCs (2 khối)**: `ParentFeedbackBloc`, `TeacherEvaluationBloc`.
- **Màn hình (`Page` + `Form`)**:
  - `ParentFeedbackPage` + `ParentFeedbackForm` (kèm `ParentFeedbackCard`).
  - `CreateParentFeedbackPage` + `CreateParentFeedbackForm`.
  - `TeacherEvaluationPage` + `TeacherEvaluationForm` (kèm `TeacherEvaluationTargetCard`, `TeacherEvaluationHistoryCard`, `StarRatingRow`).

---

## 6. Các Cơ chế Kỹ thuật Trọng yếu Cần Nắm Vững Khi Bảo trì

### 6.1. Cơ chế Chống Rò rỉ Dữ liệu Khi Đổi Con / Đổi Lớp (`requestGeneration`)

Trong thực tế, Phụ huynh có thể có 2–3 con học cùng trường, hoặc Giáo viên phụ trách nhiều lớp. Nếu người dùng bấm chuyển từ **Bé A** sang **Bé B** trong khi mạng 4G đang chậm, phản hồi API của **Bé A** có thể trả về sau khi giao diện đã chuyển sang **Bé B**, gây hiển thị nhầm dữ liệu của Bé A dưới tên Bé B.

**Giải pháp đã chuẩn hóa trong toàn bộ BLoC**:
1. Mỗi `State` đều lưu `activeStudentId` (hoặc `activeClassroomId`) và bộ đếm `int requestGeneration`.
2. Ngay khi nhận sự kiện đổi con/lớp:
   - `Bloc` tăng `nextGen = state.requestGeneration + 1`.
   - Phát ngay `State` mới xóa sạch danh sách cũ (`items: const []`), đặt `status: Loading` và `requestGeneration: nextGen`.
3. Khi `await useCase(...)` trả kết quả về:
   - Kiểm tra `if (state.requestGeneration != nextGen) return;` — nếu bộ đếm đã thay đổi, kết quả cũ bị hủy bỏ hoàn toàn.

### 6.2. Cơ chế Xử lý Phiên (`SessionBloc`), `401` vs `403` và `PARENT_STUDENT_NOT_LINKED`

1. **`401 Unauthorized` vs `403 Forbidden`**:
   - **`401`**: Token không hợp lệ, hết hạn hoặc `authVersion` đã tăng sau khi đổi mật khẩu → `AuthInterceptor` báo cho `SessionBloc` xóa `TokenStorage` và chuyển về `SessionUnauthenticated`.
   - **`403`**: Người dùng đã xác thực nhưng truy cập vượt quyền (ví dụ: Phụ huynh gọi API sửa ghi chú học sinh) → **Giữ nguyên phiên đăng nhập**, hiển thị thông báo lỗi phân quyền.
2. **Trường hợp đặc biệt `403 PARENT_STUDENT_NOT_LINKED`**:
   - Khi tài khoản Phụ huynh mới tạo nhưng nhà trường chưa gắn mã học sinh vào tài khoản, Backend trả về `403` với `code: 'PARENT_STUDENT_NOT_LINKED'`.
   - `LoginBloc` và `SessionBloc` bắt riêng mã lỗi này để hiển thị hướng dẫn rõ ràng: *"Tài khoản phụ huynh chưa được liên kết với hồ sơ học sinh. Vui lòng liên hệ nhà trường để được hỗ trợ."*
3. **Đổi mật khẩu (`POST /api/auth/me/password`)**:
   - Sau khi đổi mật khẩu thành công, Backend tăng `authVersion` khiến JWT hiện tại hết hiệu lực. Do đó, `ChangePasswordForm` hiển thị thông báo thành công và phát sự kiện `SessionLogoutRequested` để người dùng đăng nhập lại bằng mật khẩu mới.

### 6.3. Cơ chế Chống Gửi Trùng (`isSubmitting` + `Idempotency-Key`)

- Mọi `Bloc` có thao tác ghi (`POST`, `PUT`, `PATCH`) đều kiểm tra `if (state.isSubmitting) return;` ở dòng đầu tiên của hàm xử lý sự kiện.
- Các thao tác tạo bản ghi quan trọng (điểm danh hàng loạt, tạo đơn xin nghỉ, đăng ký đón trẻ, lưu sổ chăm sóc, đăng thông báo lớp) đều sinh khóa `IdempotencyKeyGenerator.generate(...)` và đính kèm vào header `Idempotency-Key` để Backend chống tạo bản ghi trùng khi mạng chập chờn.

---

## 7. Hướng dẫn Kế thừa & Quy trình 8 Bước Mở rộng Tính năng Mới (P1 / P2)

Khi đội ngũ kế thừa phát triển thêm tính năng mới (ví dụ các tính năng P1/P2 đã có sẵn trên Backend), hãy thực hiện tuần tự theo **Quy trình 8 Bước Chuẩn** sau đây:

### 7.1. Quy trình 8 Bước Thêm Tính năng Mới

1. **Bước 1 — Khai báo Endpoint (`lib/core/constants/api_endpoints.dart`)**:
   - Thêm hằng số đường dẫn API vào `ApiEndpoints`, tuyệt đối không gõ chuỗi URL cứng (`hardcode`) trong `RemoteDataSource`.
2. **Bước 2 — Thiết kế Tầng `domain` (`lib/features/<feature>/domain/`)**:
   - Tạo `entities/*_entity.dart` (kế thừa `Equatable`, Dart thuần 100%).
   - Tạo `repositories/*_repository.dart` trả về `Future<Result<T>>`.
   - Tạo từng tệp `usecases/*_usecase.dart` (**1 tệp = 1 UseCase**, ≤ 80 dòng).
3. **Bước 3 — Triển khai Tầng `data` (`lib/features/<feature>/data/`)**:
   - Tạo `models/*_model.dart` có `fromJson`, `toJson` và `toEntity()` (≤ 160 dòng).
   - Tạo `datasources/*_remote_data_source.dart` gọi `ApiClient`.
   - Tạo `repositories/*_repository_impl.dart` bọc lời gọi trong `try / on DioException / on ServerException` và ánh xạ lỗi qua `DioErrorMapper`.
4. **Bước 4 — Đăng ký Dependency (`lib/app/di/app_dependencies.dart` & `lib/app/app.dart`)**:
   - Khởi tạo `RemoteDataSource`, `RepositoryImpl` và các `UseCase` trong `AppDependencies`.
   - Cung cấp `RepositoryProvider` trong `HoaNangApp` nếu cần truy cập từ nhiều nhánh.
5. **Bước 5 — Xây dựng `Bloc` (`lib/features/<feature>/presentation/bloc/`)**:
   - Tạo đủ 3 tệp `*_event.dart` (≤ 150 dòng), `*_state.dart` (≤ 160 dòng), `*_bloc.dart` (≤ 220 dòng).
   - Viết đầy đủ chú thích `///` tiếng Việt 3 ý cho mỗi `Event`, chú thích từng trường `State` và từng hàm `_on<Event>`.
6. **Bước 6 — Xây dựng Giao diện `Page` + `Form` + `Widgets`**:
   - Tạo `pages/*_page.dart` (≤ 90 dòng): chỉ khởi tạo `BlocProvider` và trả về `Scaffold(body: *Form())`.
   - Tạo `forms/*_form.dart` (≤ 200 dòng): đặt `BlocConsumer`, bố cục màn hình và tái sử dụng tối đa các widget trong `lib/shared/widgets/shared_widgets.dart`.
   - Tách các khối UI lặp lại hoặc dài thành `widgets/*.dart` (≤ 130 dòng).
7. **Bước 7 — Đăng ký Route & Phân quyền (`lib/app/router/`)**:
   - Thêm hằng số route vào `AppRoutes`, kiểu tham số vào `RouteArgs` (nếu có), và đăng ký trong `AppRouter.onGenerateRoute` kèm `_guardRole(...)`.
8. **Bước 8 — Viết Kiểm thử & Chạy Cổng Chất lượng (`test/`)**:
   - Viết unit test cho `Model` và `blocTest` cho `Bloc` mới (kiểm thử luồng thành công, lỗi mạng/phân quyền, chống gửi trùng, `requestGeneration`).
   - Chạy bộ 3 lệnh kiểm tra chất lượng trước khi commit.

### 7.2. Trạng thái Hoàn thành Giai đoạn P1, P2 & P3 (Đã Triển khai Đầy đủ trên Ứng dụng)

| Giai đoạn | Phân hệ đã hoàn thành | API Backend đã kết nối (`Loc5783/school-management-api`) | Thành phần Kiến trúc đã triển khai |
| --- | --- | --- | --- |
| **P1-01** | **Trò chuyện Phụ huynh – Giáo viên (`features/chat`)** | `GET /api/chat/contacts`, `GET/POST /api/chat/conversations`, `GET/POST /api/chat/conversations/:id/messages`, `PATCH /api/chat/conversations/:id/read` | `ChatContact`, `ChatConversation`, `ChatMessage`; `ChatListBloc` & `ChatRoomBloc`; `ChatListPage` + `ChatRoomPage`. |
| **P1-02** | **Yêu cầu sửa hồ sơ học sinh (`features/profile_change`)** | `GET /api/student-profile-change-requests`, `POST /api/student-profile-change-requests` | `ProfileChangeRequest`; `ProfileChangeBloc`; `ProfileChangeListPage` + `CreateProfileChangePage` (bắt mã `409 Conflict`). |
| **P1-03** | **Góp ý Phụ huynh & Đánh giá Giáo viên (`features/feedback`)** | `GET/POST /api/parent-feedback`, `GET /api/parent-teacher-evaluations/context`, `POST /api/parent-teacher-evaluations` | `ParentFeedbackItem`, `TeacherEvaluationContext`; `ParentFeedbackBloc` & `TeacherEvaluationBloc`; `ParentFeedbackPage`, `CreateParentFeedbackPage`, `TeacherEvaluationPage`. |
| **P2-01** | **Giao diện Bảo vệ trực cổng (`features/guard`)** | `GET /api/guard/dashboard`, `GET/POST /api/guard/visitors`, `PATCH /api/guard/visitors/:id/check-out`, `GET/POST /api/guard/incidents` | Mở khóa vai trò `guard` trong `RoleLandingPage` & `RoleShellForm`; `GuardBloc`; `GuardDashboardPage`, `CreateVisitorPage`, `CreateIncidentPage`. |
| **P2-02** | **Chấm công & Đơn chấm công bù (`features/timekeeping`)** | `GET /api/timekeeping/me`, `POST /api/timekeeping/check-in`, `POST /api/timekeeping/corrections` | `StaffAttendanceRecord`, `TimekeepingCorrection`; `TimekeepingBloc`; `StaffTimekeepingPage` + `CreateTimekeepingCorrectionPage`. |
| **P3-01** | **Thực đơn tuần & Cảnh báo dị ứng (`features/nutrition`)** | `GET /api/nutrition/menus`, `GET /api/nutrition/menus/:id`, `GET /api/nutrition/classrooms/:id/dietary-alerts` | `WeeklyMenu`, `DailyMealPlan`, `ClassroomDietaryAlert`; `NutritionBloc`; `WeeklyMenuPage` + `WeeklyMenuForm`. |
| **P3-02** | **Nhân sự cá nhân: Nghỉ phép & Phiếu lương (`features/staff_hr`)** | `GET /api/hr/my-leave-requests`, `POST /api/hr/leave-requests`, `GET /api/hr/my-payroll` | `StaffLeaveRequestItem`, `StaffPayrollSlip`; `StaffHrBloc`; `StaffHrOverviewPage` + `CreateStaffLeavePage`. |

---

## 8. Hướng dẫn Cài đặt, Chạy Ứng dụng, Kiểm thử & Xử lý Sự cố

### 8.1. Yêu cầu Môi trường

- **Flutter SDK**: Kênh `stable` (Dart SDK `^3.11.0`).
- **Backend API**: Máy chủ `school-management-api` nhánh `feature/teacher-student-import` đang chạy kết nối MongoDB Replica Set.

### 8.2. Lệnh Chạy Ứng dụng Theo Môi trường

Sử dụng tham số `--dart-define=API_BASE_URL=...` để cấu hình địa chỉ máy chủ API:

```bash
# 1. Cài đặt các gói phụ thuộc
flutter pub get

# 2. Chạy trên iOS Simulator (kết nối Backend chạy tại máy local cổng 5000)
flutter run --dart-define=API_BASE_URL=http://localhost:5000/api

# 3. Chạy trên Android Emulator (10.0.2.2 trỏ về localhost của máy host)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000/api

# 4. Build bản APK / IPA kết nối môi trường Staging hoặc Production
flutter build apk --release --dart-define=API_BASE_URL=https://staging-api.hoanang.edu.vn/api
flutter build ipa --release --dart-define=API_BASE_URL=https://staging-api.hoanang.edu.vn/api
```

### 8.3. Bộ Lệnh Kiểm tra Chất lượng Bắt buộc (Quality Gate)

Trước khi bàn giao hoặc hợp nhất bất kỳ nhánh mã nguồn nào, lập trình viên bắt buộc chạy 3 lệnh sau và đảm bảo kết quả đạt 100%:

```bash
# 1. Kiểm tra định dạng mã nguồn chuẩn Dart (0 tệp bị lệch chuẩn)
dart format --set-exit-if-changed .

# 2. Phân tích tĩnh toàn bộ dự án (0 lỗi, 0 cảnh báo)
flutter analyze

# 3. Chạy toàn bộ 24 bộ kiểm thử tự động (53/53 kịch bản Pass)
flutter test
```

### 8.4. Danh mục 24 Bộ Kiểm thử Tự động Hiện có (`test/` — 53/53 Kịch bản Đạt)

| STT | Tệp kiểm thử | Phạm vi kiểm chứng |
| --- | --- | --- |
| 1 | `test/widget_test.dart` | Kiểm thử khởi tạo ứng dụng cơ bản (`Smoke Test`). |
| 2 | `test/app/app_dependencies_smoke_test.dart` | Kiểm thử chuẩn hóa `AppConfig.normalizeBaseUrl` và cung cấp đúng kiểu cụ thể cho toàn bộ `RepositoryProvider<UseCase>` (P0, P1, P2, P3). |
| 3 | `test/app/theme/theme_and_connectivity_bloc_test.dart` | Kiểm thử `ThemeBloc` (chế độ Sáng/Tối & chữ lớn trợ năng `1.12x`) và `ConnectivityBloc` (phát hiện mất kết nối & phục hồi mạng). |
| 4 | `test/core/network/retry_and_cache_test.dart` | Kiểm thử `RetryInterceptor` (tự động thử lại yêu cầu bất biến khi lỗi `503`), `GetResponseCache` (TTL) và `SanitizedLogInterceptor` (che giấu mật khẩu/token). |
| 5 | `test/core/error/dio_error_mapper_test.dart` | Ánh xạ mã lỗi HTTP (`400`, `401`, `403`, `404`, `409`, `500`, `timeout`) sang `AppFailure`. |
| 6 | `test/core/utils/vietnam_date_utils_test.dart` | Chuẩn hóa múi giờ `UTC+7`, định dạng ngày và kiểm tra ngày học T2–T6. |
| 7 | `test/app/session/session_bloc_test.dart` | Khôi phục phiên, xử lý `401` xóa token, giữ phiên khi lỗi mạng và bắt mã `PARENT_STUDENT_NOT_LINKED`. |
| 8 | `test/features/auth/data/models/user_model_test.dart` | Giải mã JSON `UserModel` và ánh xạ vai trò `UserRole`. |
| 9 | `test/features/auth/presentation/bloc/login_bloc_test.dart` | Luồng đăng nhập thành công, chặn gửi trùng và báo lỗi `PARENT_STUDENT_NOT_LINKED`. |
| 10 | `test/features/auth/presentation/pages/login_page_test.dart` | Kiểm thử giao diện `LoginPage` + `LoginForm` và tương tác người dùng. |
| 11 | `test/features/students/data/models/student_models_test.dart` | Phân biệt giải mã `StudentSummaryModel` (`mode: 'list'`) và `StudentDetailModel` (`mode: 'detail'`). |
| 12 | `test/features/students/presentation/bloc/student_list_bloc_test.dart` | Tải danh sách học sinh, phân trang và chống rò rỉ dữ liệu khi đổi con/lớp (`requestGeneration`). |
| 13 | `test/features/students/presentation/bloc/student_detail_bloc_test.dart` | Xem hồ sơ chi tiết, lịch sử chuyển lớp và kiểm tra phân quyền `403` khi phụ huynh sửa ghi chú. |
| 14 | `test/features/classrooms/presentation/bloc/classroom_bloc_test.dart` | Tải danh sách lớp giáo viên phụ trách và chuyển đổi lớp an toàn qua `requestGeneration`. |
| 15 | `test/features/attendance/presentation/bloc/attendance_and_leave_bloc_test.dart` | Điểm danh hàng loạt, xử lý `409 Conflict`, tạo/duyệt/hủy đơn xin nghỉ phép. |
| 16 | `test/features/daily_care/presentation/bloc/care_and_pickup_tuition_bloc_test.dart` | Sổ chăm sóc, đăng ký/xác nhận đón trẻ và tra cứu hóa đơn học phí. |
| 17 | `test/features/notifications/presentation/bloc/notification_bloc_test.dart` | Tải hộp thư thông báo cá nhân, đánh dấu đã đọc lẻ và đọc tất cả. |
| 18 | `test/features/chat/presentation/bloc/chat_bloc_test.dart` | `P1-01`: Tải danh bạ & hội thoại, mở phòng chat và gửi tin nhắn (`ChatListBloc` & `ChatRoomBloc`). |
| 19 | `test/features/profile_change/presentation/bloc/profile_change_bloc_test.dart` | `P1-02`: Tải và gửi yêu cầu cập nhật hồ sơ con, kiểm thử lỗi `409 Conflict` (`ProfileChangeBloc`). |
| 20 | `test/features/feedback/presentation/bloc/feedback_and_evaluation_bloc_test.dart` | `P1-03`: Gửi góp ý tới nhà trường và khảo sát 5 sao giáo viên chủ nhiệm (`ParentFeedbackBloc` & `TeacherEvaluationBloc`). |
| 21 | `test/features/guard/presentation/bloc/guard_bloc_test.dart` | `P2-01`: Tải tổng quan trực cổng, ghi nhận khách vào trường, xác nhận khách ra và báo cáo sự cố an ninh (`GuardBloc`). |
| 22 | `test/features/timekeeping/presentation/bloc/timekeeping_bloc_test.dart` | `P2-02`: Tải lịch sử công cá nhân, chấm công thủ công vào ca và gửi đơn chấm công bù (`TimekeepingBloc`). |
| 23 | `test/features/nutrition/presentation/bloc/nutrition_bloc_test.dart` | `P3-01`: Tải thực đơn tuần và cảnh báo dị ứng lớp học (`NutritionBloc`). |
| 24 | `test/features/staff_hr/presentation/bloc/staff_hr_bloc_test.dart` | `P3-02`: Tải hồ sơ nhân sự, phiếu lương cá nhân và gửi đơn xin nghỉ phép nhân sự (`StaffHrBloc`). |

