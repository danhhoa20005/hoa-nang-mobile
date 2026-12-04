# Coding Standard

Áp dụng cùng `AGENTS.md`. Mục này giải thích chi tiết và ngoại lệ.

## Định dạng & lint

- `dart format -l 120` (cấu hình `formatter.page_width: 120` trong `analysis_options.yaml`).
- `flutter_lints` + bổ sung: `strict-casts`, `strict-raw-types`, `avoid_dynamic_calls`, `avoid_print`, `prefer_single_quotes`, `require_trailing_commas`, `directives_ordering`, `unawaited_futures`, `cancel_subscriptions`, `close_sinks`, `use_build_context_synchronously`. Tắt `prefer_initializing_formals` (constructor DI dùng tham số named public gán vào field private).
- `flutter analyze` phải 0 issue trước khi commit.

## Kích thước & Tổ chức tuyến tính (CODE-01)

Không áp đặt giới hạn cứng 350 dòng/file hay chặn build chỉ vì số dòng hàm. Các mốc `> 250` / `> 350` dòng file và `> 40` dòng hàm logic chỉ là tín hiệu **advisory** khi review (`tools/check_file_length.sh`, `tools/check_quality_metrics.dart`). Tổ chức file theo trách nhiệm gắn kết và thứ tự đọc tự nhiên từ trên xuống dưới; chỉ tách file/hàm/widget khi có lý do thực (nhiều trách nhiệm độc lập, tái sử dụng thực, seam kiểm thử, giảm rebuild/coupling). Generated (`lib/l10n/gen/**`) được miễn kiểm tra.

## Đặt tên & comment

- Class/biến/hàm tiếng Anh, ý nghĩa rõ. File `snake_case.dart`.
- DartDoc tiếng Việt cho API public và quyết định nghiệp vụ. Nhãn: `NOTE:` (ràng buộc nghiệp vụ), `SECURITY:`, `PERFORMANCE:`, `TODO(<ticket>):`, `FIXME:`.
- Không comment lặp lại câu lệnh.

## Lỗi

- Tầng data ném `AppException(Failure)`; repository bọc `guardResult` ⇒ `Result<T>`.
- Không `catch (_) {}` rỗng; nếu bỏ qua lỗi có chủ đích phải có comment `NOTE:` giải thích (ví dụ logout best-effort).
- Không `print`; log dev qua `dart:developer` và không chứa dữ liệu người dùng.

## Kiểu dữ liệu

- Không `dynamic` ngoài decode JSON. Dùng `JsonMap` + extension `JsonReader` (`str`, `id`, `integer`, `dateTime`, `obj`, `objList`, `strList`).
- Entity domain immutable (`const`, `final`, `Equatable`). Enum lạ từ backend hiển thị "Không xác định", không gửi ngược.

## Hằng số giao diện

- Màu: `Theme.of(context).colorScheme`, `context.semantic` (success/warning/danger/info/neutral). Không `Color(0x...)` trong feature.
- Khoảng cách/bo góc/kích thước: `AppSpacing`, `AppRadius`, `AppSizes`, `AppDurations`.
- Chuỗi: `context.l10n.<key>` từ ARB fragment của feature.
