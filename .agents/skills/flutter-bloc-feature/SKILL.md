---
name: flutter-bloc-feature
description: >-
  Use when implementing or extending a feature in mobile/ using Feature-first Clean
  Architecture and Full BLoC (zero Cubit), including domain entities, repository/mapper,
  BLoC events/states with concurrency, UI pages/widgets, DI registration, go_router paths,
  l10n fragments, and unit/BLoC/widget tests.
---

# Quy trình Triển khai Tính năng Flutter Full BLoC

Quy trình chuẩn cho mọi tính năng mới hoặc mở rộng trong `mobile/lib/features/<feature>/`, bảo đảm đúng Clean Architecture, 0 Cubit và không overengineering.

## Điều kiện tiên quyết

- Đọc `AGENTS.md` (`mobile/AGENTS.md` ở monorepo) và hợp đồng API liên quan trong `docs/02_API_CONTRACT.md` (`mobile/docs/02_API_CONTRACT.md` ở monorepo; không tự chế endpoint hay phân quyền chưa có ở backend).
- Xác nhận module gating (`TenantModules`) và quyền vai trò (7 vai trò non-admin; `admin`/`superadmin` luôn bị chặn).

## Các bước thực hiện

1. **Chốt phạm vi & chống overengineering (Pelloux Rule 0 + APoSD)**
   - Xác định rõ thực thể dữ liệu, trạng thái đọc/ghi và điểm vào điều hướng (`lib/app/router/app_paths.dart`).
   - Chỉ tạo `UseCase` khi cần điều phối ≥ 2 repository, chứa quy tắc miền phức tạp hoặc dùng chung cho nhiều BLoC. Không tạo UseCase pass-through 1-1 rỗng.
   - Luôn dùng duy nhất `Result<T>` (`core/result`) — cấm thêm tầng wrapper trung gian.

2. **Tầng `domain/` (Dart thuần — không Flutter/Dio/BLoC)**
   - Tạo `domain/entities/<f>_entities.dart`: `final class ... extends Equatable`, bất biến (`const`, `List.unmodifiable`), liệt kê đủ field ảnh hưởng UI trong `props`.
   - Tạo `domain/repositories/<f>_repository.dart`: interface trả `Future<Result<T>>` và nhận `Cancellation? cancellation`.
   - (Nếu cần) Tạo `domain/usecases/<f>_usecases.dart`.

3. **Tầng `data/`**
   - Khai báo endpoint mới (nếu có) ở cuối nhóm tương ứng trong `lib/core/network/api_endpoints.dart`.
   - Tạo `data/mappers/<f>_mapper.dart`: đọc bằng `JsonMap` / `JsonReader` (`core/network/api_response.dart`), phòng thủ null/sai kiểu/enum lạ; không dùng `{'optionalKey': String? v}` trong Dart map pattern cho key có thể vắng mặt.
   - Tạo `data/repositories/<f>_repository_impl.dart`: gọi `ApiClient`, bọc `guardResult`, không quy lỗi thành danh sách rỗng, không retry mutation.

4. **Tầng `presentation/bloc/` (Full BLoC — Cấm Cubit)**
   - Tạo 3 file: `<name>_bloc.dart`, `<name>_event.dart` (`part of`, `sealed class ... extends Equatable`), `<name>_state.dart` (`part of`, `final class ... extends Equatable`).
   - Tên file khớp `snake_case` của tên class. Cấm public field, cấm public method ngoài `Bloc`, cấm `BuildContext`/`TextEditingController`/`FocusNode`/`ScrollController`.
   - Gắn `bloc_concurrency`: `restartable()` cho tải/đổi scope (nhớ: không phải debounce), `droppable()` cho submit/mutation, `sequential()` cho ghi tuần tự.
   - Quản lý `Cancellation? _inflight`: hủy khi đổi scope và trong `close()`.
   - Bảo đảm `copyWith` xóa được `Failure?` về `null` (dùng cờ `clearFailure: true` hoặc closure). Refresh lỗi khi đã có dữ liệu giữ nguyên dữ liệu cũ và chỉ gán `failure` cho `BlocListener`.

5. **Tầng `presentation/pages/` & `widgets/`**
   - Tổ chức file theo trách nhiệm gắn kết, đọc tự nhiên từ trên xuống dưới (không bị ép bởi ngưỡng 350 dòng). Tách khối UI con thành `const StatelessWidget` khi giúp giảm rebuild, tái sử dụng hoặc làm rõ cấu trúc thay vì chuỗi `_buildX()`.
   - Dùng component dùng chung tại `lib/core/widgets/`, token tại `lib/core/theme/`, chuỗi từ `lib/l10n/arb/fragments/<feature>_{vi,en}.arb`.
   - Đủ 4 trạng thái (loading skeleton / empty / error / success), pull-to-refresh, `BlocSelector`/`buildWhen`, vùng chạm ≥ `48dp`, `Semantics`, không tràn ở `320dp + 200%` và Light/Dark Mode.
   - Không optimistic update cho đón trả trẻ, điểm danh, suất ăn, tài chính. Che trường nhạy cảm bằng `PrivacyMask`.

6. **DI, Router & Đa ngôn ngữ**
   - Đăng ký `registerFactory` cho BLoC và `registerLazySingleton` cho Repository trong `<f>_module.dart`, nối vào `lib/app/di/feature_modules.dart`.
   - Khai báo path trong `lib/app/router/app_paths.dart` và route trong `<f>_routes.dart` (đúng tiền tố vai trò).
   - Nếu thêm chuỗi l10n: chạy `cd mobile && dart run tools/merge_arb.dart && flutter gen-l10n`.

7. **Kiểm thử & Cổng chất lượng**
   - Viết unit test mapper/repository (`mocktail`), `bloc_test` (success/empty/failure/refresh-failure/double-submit/stale-scope/close), widget test (`320dp + 200%`, Dark Mode).
   - Chạy kiểm chứng bắt buộc:
     ```bash
     cd mobile && bash tools/run_quality_gates.sh --full
     ```

## Tiêu chí hoàn thành

- Toàn bộ cổng trong `run_quality_gates.sh --full` trả về exit `0`.
- 0 vi phạm `check_architecture.dart`, 0 lỗi `check_quality_metrics.dart`, 0 issue `flutter analyze --fatal-infos --fatal-warnings`.
