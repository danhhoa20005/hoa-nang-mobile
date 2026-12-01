# ARCHITECTURE AUDIT — Clean Architecture, BLoC & Code Quality

- **Trạng thái:** **PASS (0 vi phạm kiến trúc, 0 chu trình file, 0 chu trình feature, 0 Cubit)**
- **Công cụ kiểm chứng tự động:** `bash tools/check_file_length.sh` (chạy đồng thời `dart run tools/check_architecture.dart`) và `flutter analyze --fatal-infos --fatal-warnings`.

---

## 1. Cấu trúc Feature-first Clean Architecture (21 Features)

Toàn bộ `435` file Dart viết tay tổ chức thành `app/`, `core/`, và **21 feature** độc lập (bổ sung `personal_profile` đồng bộ nhánh `Khoa`):

```text
announcements -> auth, classrooms
attendance -> students
auth -> (independent)
chat -> auth
classrooms -> attendance, students
daily_care -> classrooms, students
feedback -> students
health -> students
leave_requests -> classrooms, students
notifications -> auth
nutrition -> classrooms, students
parent_home -> auth, students
personal_profile -> auth
pickups -> classrooms, students
profile_requests -> students
settings -> auth
staff_payroll -> (independent)
staff_timekeeping -> (independent)
students -> (independent)
teacher_home -> auth, classrooms
tuition -> students
```

### Quy tắc phụ thuộc đã xác minh tự động (`tools/check_architecture.dart`)
- **Domain thuần Dart (`0` vi phạm):** Không file `domain/` nào import `package:flutter`, `package:dio`, `data/`, hay `presentation/`.
- **Presentation tách biệt Data (`0` vi phạm):** Không widget/BLoC nào gọi `ApiClient` hay import `data/`.
- **Core không phụ thuộc ngược lên App (`0` vi phạm):** Đã di chuyển `app_colors.dart` & `app_tokens.dart` về `lib/core/theme/` (giảm từ `13` vi phạm `CORE_UPWARD` xuống `0`).
- **Route không vòng lặp (`0` vi phạm):** Đã gom toàn bộ hằng đường dẫn vào `lib/app/router/app_paths.dart` (giảm từ `9` `FILE_CYCLE` xuống `0`).
- **Feature DAG không chu trình (`0` vi phạm):** Di chuyển `StudentAllergyItem` về `students` và `SelectionScope` về `app/shell/selection_scope.dart` (giảm từ `1` `FEAT_CYCLE` xuống `0`).

---

## 2. Tuân thủ BLoC Event/State & Concurrency

- **Số lượng Cubit:** **`0`** (đã kiểm tra bằng `grep -rn "Cubit" lib/ test/`).
- **Tổng số BLoC:** `43` BLoC (bổ sung `PersonalProfileBloc` và `TeacherPickupOtpBloc`).
- **Transformers (`bloc_concurrency`):**
  - `restartable()` + `Cancellation`: mọi tác vụ đọc, đổi con, đổi lớp, đổi ngày, tìm kiếm (`ParentHomeBloc`, `TeacherHomeBloc`, `PersonalProfileBloc`, `TeacherPickupOtpBloc`, `ClassStudentsBloc`, `ChatContactsBloc`...).
  - `droppable()`: mọi thao tác ghi quan trọng chống bấm đúp (`AuthBloc` login, `PersonalProfileBloc` submit, `TeacherPickupOtpBloc` request/verify, `TeacherPickupBloc` handover/undo, `LeaveRequestFormBloc`, `NutritionMealServing`...).
  - `sequential()`: các sự kiện kết thúc phiên (`AuthSessionEndEvent`) để logout và 401/403 không đua nhau.
- **Không còn `stream.firstWhere` dễ crash:** Thay 100% bằng `awaitBlocIdle` (an toàn khi BLoC đóng giữa chừng).
- **DI Lifecycle:** `GetIt` đăng ký `dispose:` cho mọi singleton giữ stream/client (`SessionEvents`, `Dio`, `ApiClient`, `AuthBloc`), `StreamListenable.dispose()` gọi khi hủy `SchoolApp`.

---

## 3. Quy chuẩn kích thước file & Clean Code

- **Ngưỡng cứng 350 dòng:** **`0` file viết tay vượt 350 dòng** (`435 / 435` PASS).
- **Mục tiêu 250 dòng:** `417 / 435` file viết tay (95,9%) ≤ 250 dòng; `18` file trong dải `252–332` dòng là các màn hình/form/entity tổng hợp có lý do rõ ràng (ví dụ `personal_profile_edit_page.dart` 332 dòng, `personal_profile_sections.dart` 315 dòng).
- **Màu sắc / URL / Secrets / Mock:**
  - `0` URL API hardcode trong `lib/`.
  - `0` màu `Color(0x...)` hardcode ngoài `lib/core/theme/` (đã đưa toàn bộ `brandSun` và `avatarLightTones`/`avatarDarkTones` vào `AppPalette`).
  - `0` token/mật khẩu hardcode, `0` mock data trong mã nguồn production, `0` `print()`, `0` `catch` rỗng.
- **Tài liệu quy chuẩn:** Đã cập nhật cả [AGENTS.md](../../../AGENTS.md) gốc và [mobile/AGENTS.md](../../AGENTS.md) phản ánh kiến trúc mới nhất của nhánh `Khoa`.
