# Hoa Nắng Mobile (`hoa_nang_mobile`)

Ứng dụng di động chính thức dành cho **Phụ huynh (`parent`)**, **Giáo viên (`teacher`)** và **Bảo vệ trực cổng (`guard`)** tại **Trường Mầm non Hoa Nắng**, được xây dựng bằng **Flutter** theo kiến trúc **Clean Architecture chuẩn App Lớn (`presentation → domain ← data`)** kết hợp **Full `Bloc<Event, State>`** và mẫu giao diện **`Page` + `Form` + `Widgets`**.

---

## 1. Tài liệu Dự án & Bàn giao Kế thừa (`hoa_nang_flutter_docs/`)

Toàn bộ tài liệu đặc tả nghiệp vụ, quy chuẩn kiến trúc, danh sách nghiệm thu và cẩm nang bàn giao kỹ thuật được lưu trữ tại thư mục [`hoa_nang_flutter_docs/`](hoa_nang_flutter_docs/):

1. **[`01_DAC_TA_MVP_FLUTTER.md`](hoa_nang_flutter_docs/01_DAC_TA_MVP_FLUTTER.md)**: Đặc tả phạm vi chức năng MVP (P0), phân quyền vai trò (`parent`, `teacher`), hợp đồng JSON API thực tế đối chiếu từ nhánh `feature/teacher-student-import` (`Loc5783/school-management-api`, commit `d8ad4b4`).
2. **[`02_RULE_CLEAN_ARCHITECTURE_FULL_BLOC.md`](hoa_nang_flutter_docs/02_RULE_CLEAN_ARCHITECTURE_FULL_BLOC.md)**: Bộ 12 quy tắc bất biến (`R01`–`R12`) về Clean Architecture 3 tầng, Full BLoC (cấm `Cubit`), tách `Page` + `Form` + `Widgets`, giới hạn số dòng mỗi tệp và chuẩn chú thích `///` tiếng Việt.
3. **[`03_CHECKLIST_MVP.md`](hoa_nang_flutter_docs/03_CHECKLIST_MVP.md)**: Danh sách kiểm tra tiến độ và điều kiện nghiệm thu từ Mốc 0 đến Mốc 4.
4. **[`04_TAI_LIEU_BAN_GIAO_VA_KE_THUA.md`](hoa_nang_flutter_docs/04_TAI_LIEU_BAN_GIAO_VA_KE_THUA.md)**: **Tài liệu bàn giao & kế thừa kỹ thuật đầy đủ** (sơ đồ kiến trúc, bản đồ 246 tệp mã nguồn, danh mục 12 Shared Widgets, bảng ánh xạ 8 phân hệ – 26 UseCases – 15 BLoCs, các cơ chế kỹ thuật trọng yếu và quy trình 8 bước mở rộng tính năng P1/P2).

---

## 2. Điểm nổi bật về Kiến trúc Kỹ thuật

- **Clean Architecture 3 tầng nghiêm ngặt (`presentation → domain ← data`)**:
  - `domain` là Dart thuần 100% (`entities/`, `repositories/`, `usecases/`). Mỗi `UseCase` nằm trên 1 tệp độc lập (`26 UseCase` nghiệp vụ).
  - Chỉ `RemoteDataSource` được phép gọi `ApiClient` (`Dio`); `Widget` và `Bloc` hoàn toàn tách biệt khỏi chi tiết hạ tầng mạng.
- **100% Full `Bloc<Event, State>` (Không `Cubit`, Không Ghost Package)**:
  - Toàn bộ 15 khối quản lý trạng thái (`2 App BLoC` + `13 Feature BLoC`) đều tách riêng 3 tệp `*_bloc.dart`, `*_event.dart`, `*_state.dart` với đầy đủ chú thích `///` tiếng Việt.
- **Tách biệt `Page` + `Form` + `Widgets` & Thư viện `lib/shared/widgets/`**:
  - `pages/*_page.dart` (≤ 90 dòng): Nhận tham số điều hướng, khởi tạo `BlocProvider` và trả về `Scaffold` bọc `*Form`.
  - `forms/*_form.dart` (≤ 200 dòng): Đặt `BlocListener`/`BlocBuilder`, quản lý bố cục màn hình và phát `Event`.
  - `lib/shared/widgets/` (12 widget dùng chung qua `shared_widgets.dart`): `AppSectionCard`, `AppKeyValueRow`, `AppStatusBadge`, `AppAvatar`, `AppPrimaryButton`, `AppDateSelectorButton`, `AppLoadingView`, `AppErrorView`, `AppEmptyView`, `ConfirmActionDialog`, `ChildSelectorBar`, `ClassroomSelectorBar`.
- **An toàn dữ liệu & Phiên người dùng**:
  - Chống rò rỉ dữ liệu khi Phụ huynh đổi con hoặc Giáo viên đổi lớp bằng bộ đếm `requestGeneration` gắn kèm `activeStudentId` / `activeClassroomId`.
  - Chống gửi trùng thao tác ghi bằng cờ `isSubmitting` kết hợp header `Idempotency-Key`.
  - Phân biệt rõ lỗi `401 Unauthorized` (xóa phiên, đưa về màn đăng nhập), `403 Forbidden` (giữ phiên, báo thiếu quyền) và `403 PARENT_STUDENT_NOT_LINKED`.

---

## 3. Cấu trúc Thư mục Chính

```text
lib/
├── main.dart                     # Điểm khởi chạy ứng dụng
├── bootstrap.dart                # Khởi tạo AppBlocObserver, AppDependencies và chạy HoaNangApp
├── app/                          # Khung ứng dụng: DI (AppDependencies), Router (AppRouter), SessionBloc, RoleLandingPage
├── core/                         # Hạ tầng: ApiClient, AuthInterceptor, DioErrorMapper, TokenStorage, Theme, Utils
├── shared/widgets/               # 12 Widget dùng chung toàn dự án (shared_widgets.dart)
└── features/                     # 15 Phân hệ nghiệp vụ (P0 + P1 + P2 + P3) theo chuẩn {data, domain, presentation}
    ├── auth/                     # [P0] Đăng nhập, khôi phục phiên, hồ sơ tài khoản, đổi mật khẩu
    ├── students/                 # [P0] Danh sách học sinh, chi tiết hồ sơ, lịch sử chuyển lớp, ghi chú giáo viên
    ├── classrooms/               # [P0] Danh sách lớp phụ trách, thông tin chi tiết lớp học
    ├── attendance/               # [P0] Điểm danh theo ngày/khoảng ngày, điểm danh lớp hàng loạt, đơn xin nghỉ phép
    ├── daily_care/               # [P0] Sổ chăm sóc hằng ngày (ăn, ngủ, sức khỏe) & thông báo lớp học
    ├── pickup/                   # [P0] Đăng ký người đón trẻ, hủy lịch đón, giáo viên xác nhận bàn giao
    ├── tuition/                  # [P0] Tra cứu hóa đơn học phí, chi tiết khoản thu & lịch sử thanh toán
    ├── notifications/            # [P0] Hộp thư thông báo cá nhân & đánh dấu đã đọc
    ├── chat/                     # [P1-01] Nhắn tin 1-1 giữa Phụ huynh và Giáo viên chủ nhiệm
    ├── profile_change/           # [P1-02] Yêu cầu chỉnh sửa hồ sơ học sinh (dị ứng, địa chỉ, liên hệ khẩn cấp)
    ├── feedback/                 # [P1-03] Góp ý của Phụ huynh tới nhà trường & Đánh giá Giáo viên 5 sao
    ├── guard/                    # [P2-01] Giao diện Bảo vệ trực cổng (khách ra/vào cổng & báo cáo sự cố an ninh)
    ├── timekeeping/              # [P2-02] Chấm công nhân sự & Đơn xin chấm công bù cho Giáo viên và Bảo vệ
    ├── nutrition/                # [P3-01] Thực đơn dinh dưỡng tuần & Cảnh báo dị ứng lớp học
    └── staff_hr/                 # [P3-02] Hồ sơ nhân sự cá nhân: Đơn xin nghỉ phép & Phiếu lương chỉ đọc
```

---

## 4. Hướng dẫn Cài đặt & Chạy Ứng dụng

### Yêu cầu hệ thống
- **Flutter SDK**: Kênh `stable` (Dart SDK `^3.11.0`)
- **Backend**: `school-management-api` (nhánh `feature/teacher-student-import`)

### Cài đặt và khởi chạy

```bash
# 1. Tải các gói phụ thuộc
flutter pub get

# 2. Chạy ứng dụng trên iOS Simulator (Backend local tại cổng 5000)
flutter run --dart-define=API_BASE_URL=http://localhost:5000/api

# 3. Chạy ứng dụng trên Android Emulator (10.0.2.2 trỏ về localhost của máy host)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000/api
```

---

## 5. Kiểm tra Chất lượng & Kiểm thử Tự động

Chạy bộ 3 lệnh kiểm định chất lượng bắt buộc trước khi bàn giao hoặc tạo Pull Request:

```bash
# Kiểm tra định dạng mã nguồn
dart format --set-exit-if-changed .

# Phân tích tĩnh toàn bộ mã nguồn
flutter analyze

# Chạy toàn bộ 24 tệp kiểm thử tự động (53 kịch bản kiểm thử)
flutter test
```
