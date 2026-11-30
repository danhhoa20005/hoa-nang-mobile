# BLoC Guideline

## Cấu trúc file

```
presentation/bloc/
├── x_bloc.dart    // class XBloc extends Bloc<XEvent, XState>; part 'x_event.dart'; part 'x_state.dart';
├── x_event.dart   // sealed class XEvent extends Equatable
└── x_state.dart   // final class XState extends Equatable (immutable + copyWith)
```

Cấm `Cubit`, `emit` từ bên ngoài, giữ `BuildContext` trong BLoC, navigation/dialog/snackbar trong BLoC.

## Đặt tên event

`<Feature><Hành động quá khứ/yêu cầu>`: `AttendanceStarted`, `AttendanceDateChanged`, `AttendanceClassChanged`, `AttendanceStudentUpdated`, `AttendanceSubmitted`, `AttendanceRefreshed`, `AttendanceRetryRequested`.

## State

```dart
final class XState extends Equatable {
  final LoadStatus status;        // initial/loading/success/empty/failure/refreshing
  final SubmitStatus submitStatus; // idle/submitting/success/failure (nếu có ghi)
  final Data? data;
  final Failure? failure;
  final DateTime? lastUpdated;    // phân biệt dữ liệu cũ/mới
  final ScopeKey? scope;          // (trẻ/lớp/ngày) để bỏ response cũ
}
```

- Lỗi khi refresh đã có dữ liệu ⇒ giữ dữ liệu, `status: success`, `failure` set ⇒ trang hiển thị SnackBar bằng `BlocListener(listenWhen: (a,b)=>a.failure!=b.failure && b.failure!=null)`.
- Danh sách rỗng hợp lệ ⇒ `empty`. Lỗi API ⇒ `failure`. Không bao giờ quy lỗi thành `empty`.

## Concurrency

| Transformer | Dùng cho |
|---|---|
| `restartable()` | Tải dữ liệu, đổi ngày, đổi lớp, đổi trẻ, tìm kiếm (kèm debounce ở UI hoặc event) |
| `droppable()` | Submit form, bàn giao trẻ, gửi tin, đăng nhập (chống bấm đúp) |
| `sequential()` | Các thao tác ghi phải đúng thứ tự (PUT từng bản ghi điểm danh) |
| `concurrent()` (mặc định) | Tác vụ độc lập thật sự |

Chống response cũ (stale): `restartable` hủy emitter của handler trước; đồng thời truyền `Cancellation` xuống repository và gọi `cancel()` khi event mới tới/`close()`. Với dữ liệu nhiều section, so `ScopeKey` trước khi emit.

## Ví dụ rút gọn

```dart
class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  AttendanceBloc(this._load, this._save) : super(const AttendanceState()) {
    on<AttendanceStarted>(_onLoad, transformer: restartable());
    on<AttendanceDateChanged>(_onLoad, transformer: restartable());
    on<AttendanceSubmitted>(_onSubmit, transformer: droppable());
  }
  Cancellation? _inflight;

  Future<void> _onLoad(AttendanceEvent e, Emitter<AttendanceState> emit) async {
    _inflight?.cancel();
    final c = _inflight = Cancellation();
    emit(state.copyWith(status: LoadStatus.loading));
    final r = await _load(classId, date, cancellation: c);
    if (c.isCancelled) return; // NOTE: scope đã đổi
    r.fold((f) => emit(...failure), (v) => emit(...success));
  }

  @override
  Future<void> close() { _inflight?.cancel(); return super.close(); }
}
```

## UI

- `BlocProvider(create: (_) => sl<XBloc>()..add(const XStarted()))` ở cấp trang.
- `BlocSelector`/`buildWhen` cho phần nhỏ; `BlocListener`/`BlocConsumer` cho side effect một lần.
- Ngữ cảnh phiên: `ChildSelectorBloc`/`ClassSelectorBloc` do `SessionScope` cung cấp (key theo user) ⇒ đổi tài khoản là BLoC mới.

## Test (bloc_test)

Bắt buộc mỗi BLoC: success, empty, failure, refresh failure giữ dữ liệu, double submit (droppable gọi repository 1 lần), stale scope (đổi trẻ/lớp khi đang tải không ghi đè).
