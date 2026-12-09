---
trigger: model_decision
description: "Quy chuẩn kiến trúc Flutter 3.44.4, Dart 3.12.2, Feature-first Clean Architecture và Full BLoC (CẤM Cubit) cho mobile/. Nạp khi tạo, chỉnh sửa hoặc review mã Dart trong mobile/lib/."
---

# Quy chuẩn Kiến trúc Flutter & Full BLoC (`mobile/lib/`)

> **Phạm vi:** Toàn bộ mã nguồn Dart trong `mobile/lib/` (không áp dụng cho tệp sinh tự động `lib/l10n/gen/**`, `*.g.dart`).

## 1. Ranh giới tầng Clean Architecture

| Tầng | Đường dẫn | Được phép import | Cấm import | Kiểm chứng |
|---|---|---|---|---|
| **Domain** | `features/<f>/domain/` | `dart:*`, `equatable`, `core/result`, `core/errors`, entity domain liên quan được phép | `package:flutter/*`, `package:dio/*`, `package:flutter_bloc/*`, `data/`, `presentation/`, `app/` | `check_architecture.dart` (`DOMAIN_PKG`, `DOMAIN_LAYER`) |
| **Data** | `features/<f>/data/` | `domain/`, `core/network`, `core/storage`, `core/result`, `dio` | `presentation/`, `package:flutter/widgets.dart` | `check_architecture.dart` (`DATA_TO_UI`) |
| **Presentation** | `features/<f>/presentation/` | `domain/`, `core/widgets`, `core/theme`, `core/bloc`, `flutter_bloc`, `app/router/app_paths.dart` | `data/`, `core/network/api_client.dart`, BLoC feature khác | `check_architecture.dart` (`UI_TO_DATA`, `BLOC_TO_BLOC`) |
| **Core** | `lib/core/` | `dart:*`, Flutter SDK, package lõi | `lib/app/`, `lib/features/` | `check_architecture.dart` (`CORE_UPWARD`) |

- **UseCase thực dụng (chống wrapper rỗng):** Chỉ tạo class `UseCase` khi (a) phối hợp từ 2 repository trở lên, (b) chứa quy tắc nghiệp vụ/validate miền độc lập, hoặc (c) tái sử dụng qua nhiều BLoC. Với lệnh đọc/ghi 1-1 đơn giản, BLoC gọi trực tiếp Repository interface (hoặc gom usecase mỏng vào `<f>_usecases.dart` theo cấu trúc sẵn có của feature).
- **Luồng đọc tuyến tính & gắn kết trách nhiệm (CODE-01):** Đọc tự nhiên từ trên xuống dưới (`Page/Widget → Event → BLoC handler → [UseCase nếu có giá trị thật] → Repository interface → RepositoryImpl → ApiClient`). Không đặt trần cứng 350 dòng/file hay ép xé handler mạch lạc chỉ vì số dòng; chỉ tách khi giảm coupling/rebuild hoặc phân tách trách nhiệm thực sự.
- **Trả kết quả thống nhất:** Dùng duy nhất `Result<T>` (`core/result`) xuyên suốt Repository → UseCase → BLoC. Cấm tạo nhiều tầng wrapper kiểu `NetworkResponse → RepoResponse → UseCaseResponse`.

## 2. Hợp đồng Full BLoC (Cấm tuyệt đối Cubit)

- **Bắt buộc `Bloc<Event, State>`:** Cấm `extends Cubit`, `Cubit<...>`, `HydratedCubit`, GetX, Riverpod/Provider thay thế BLoC.
  - *Kiểm chứng:* `check_architecture.dart` (`CUBIT`) và cấu hình `bloc: rules: prefer_bloc: error` trong `mobile/analysis_options.yaml`.
- **Cấu trúc & Đặt tên:**
  - `x_bloc.dart` (`class XBloc extends Bloc<XEvent, XState>`) + `part 'x_event.dart'` + `part 'x_state.dart'`. Tên file khớp `snake_case` của tên class.
  - Event: `sealed class XEvent extends Equatable`, tên danh từ + động từ quá khứ/yêu cầu (`AttendanceStarted`, `AttendanceSubmitted`).
  - State: `final class XState extends Equatable` bất biến với `LoadStatus` / `SubmitStatus` (`core/bloc/load_status.dart`), hoặc `sealed class` khi các trạng thái hoàn toàn loại trừ nhau.
- **Quy tắc an toàn trạng thái:**
  - `copyWith` **phải** xóa được trường nullable về `null` (dùng cờ `clearFailure: true` hoặc sentinel/closure `Failure? Function()? failure` — không viết `failure: failure ?? this.failure` khiến lỗi cũ dính vĩnh viễn!).
  - Mọi `List`/`Map`/`Set` trong State phải là bản sao mới hoặc bất biến (`List.unmodifiable(...)`, `[...state.items, item]`) — không mutate tại chỗ và không copy lại trong `props`.
  - **Không công khai trường/hàm nội bộ:** Cấm public field và public method ngoài API `Bloc` (`check_architecture.dart`: `BLOC_PUBLIC_FIELD`, `BLOC_PUBLIC_METHOD`).
  - **Không mang Flutter UI vào BLoC:** Cấm `BuildContext`, `TextEditingController`, `FocusNode`, `ScrollController`, `AnimationController`, navigation, snackbar/dialog trong BLoC. UI controller nằm trong `StatefulWidget` và `dispose()` đúng vòng đời.
- **Concurrency (`bloc_concurrency`):**
  - `restartable()`: Tải danh sách, đổi học sinh/lớp/ngày. *Lưu ý kỹ thuật:* `restartable()` hủy tác vụ trước (latest-wins), **không tự debounce**; nếu cần chờ ngừng gõ hãy debounce rõ ràng trước khi gọi API.
  - `droppable()`: Submit biểu mẫu, đăng nhập, điểm danh, bàn giao trẻ (chống bấm đúp).
  - `sequential()`: Các thao tác ghi cần đảm bảo thứ tự tuyệt đối.
  - Luôn gắn `Cancellation` (`core/result/cancellation.dart`) cho tác vụ in-flight, hủy khi đổi scope và trong `close()`.

## 3. DI (`get_it`) & Điều hướng (`go_router`)

- **Constructor Injection tường minh:** Dùng tham số constructor rõ ràng (`final` private field), không `late final` cho dependency inject, không gọi `sl<T>()` ẩn bên trong domain/repository.
- **Vòng đời đăng ký (`*_module.dart`):** `registerFactory` cho mọi BLoC cấp màn hình (không bao giờ đăng ký BLoC màn hình là singleton); `registerLazySingleton` cho dịch vụ/repository không giữ state người dùng. Reset `sl.reset()` trong `setUp`/`tearDown` của test.
- **`go_router`:** Đường dẫn khai báo tập trung tại `lib/app/router/app_paths.dart`; dùng `StatefulShellRoute.indexedStack` cho tab gốc; dùng `go` cho chuyển tab gốc, `push` cho màn chi tiết; không phụ thuộc `extra` làm nguồn duy nhất khi có deep link; luôn có `errorBuilder` và `refreshListenable` theo `AuthBloc`.

## 4. Dart `3.12.2` & Flutter `3.44.4` Chuẩn chính thức

- **SDK Gate:** Dự án cố định Dart `3.12.2` / Flutter `3.44.4`. **Không** bật thử nghiệm `primary-constructors` (chỉ chính thức từ Dart 3.13+). **Không** dùng `synthetic-package: true` hay `package:flutter_gen/...` trong `l10n.yaml`.
- **Pattern matching đúng cách (`dart-lang/skills`):**
  - Dùng `switch` expression cho biểu thức trả về giá trị trên `sealed class` để trình biên dịch kiểm tra đủ nhánh (exhaustive).
  - *Cạm bẫy JSON Map Pattern:* `case {'note': String? note}` kiểm tra `map.containsKey('note')` — nếu key bị thiếu sẽ không khớp! Chỉ destructure key bắt buộc hoặc dùng `JsonMap` / `JsonReader` chuẩn của dự án (`core/network/api_response.dart`).
  - Không viết `switch (bool)` hay `switch` chỉ có 1 case; kiểm tra dữ liệu đầu vào sai kiểu phải fail-fast, không bỏ qua im lặng.
- **Widget & Responsive (`flutter/agent-plugins`):**
  - Đo không gian bằng `MediaQuery.sizeOf(context)` hoặc `LayoutBuilder`; không đoán loại thiết bị bằng `OrientationBuilder` hay tỷ lệ màn hình cứng.
  - Tách khối UI lớn thành **`const StatelessWidget`** riêng thay vì viết hàm `_buildHeader()` trong `State` (tối ưu rebuild và tận dụng `const`).
  - Dùng `BlocSelector` / `buildWhen` để khoanh vùng rebuild; dùng `Padding`, `SizedBox`, `ColoredBox`, `DecoratedBox` thay `Container` không cần thiết.
  - `ValueKey` cho item danh sách động; luôn giữ `320dp + 200%` font scaling và giao diện Sáng đang được phát hành (Dark chỉ kiểm tra tương thích component) sạch lỗi tràn khung.

## 5. Tài liệu DartDoc (`///`)

- Định danh (class, method, field, file) dùng **tiếng Anh**; DartDoc `///` dùng **tiếng Việt có dấu** cho public API, hợp đồng, bất biến và lý do quyết định (*WHY*). Không bắt buộc viết DartDoc cho getter/widget nội bộ hiển nhiên.
- Đặt `///` phía trên `@override`; câu đầu ngắn gọn kết thúc bằng dấu chấm, ngăn cách đoạn giải thích bằng dòng `///`; dùng `[TenSymbol]` để liên kết mã nguồn (được kiểm tra bởi lint `comment_references`), backtick cho giá trị hằng (`` `null` ``, `` `true` ``); **cấm** thẻ Javadoc (`@param`, `@return`, `@throws`).

## 6. Ví dụ Chuẩn vs Sai

```dart
// ĐÚNG: BLoC thuần Dart, droppable chống bấm đúp, không UI controller, copyWith xóa được lỗi.
class LeaveSubmitBloc extends Bloc<LeaveSubmitEvent, LeaveSubmitState> {
  LeaveSubmitBloc({required LeaveRepository repository})
      : _repository = repository,
        super(const LeaveSubmitState()) {
    on<LeaveSubmitted>(_onSubmitted, transformer: droppable());
  }
  final LeaveRepository _repository;
}

// SAI: Dùng Cubit, giữ TextEditingController trong BLoC, gọi thẳng ApiClient hoặc copyWith không xóa lỗi.
class BadLeaveCubit extends Cubit<BadState> {
  final TextEditingController reasonController = TextEditingController(); // CẤM!
}
```
