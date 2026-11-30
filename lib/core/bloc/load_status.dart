import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

/// Trạng thái tải dữ liệu đọc dùng chung cho mọi BLoC.
///
/// NOTE: `refreshing` giữ nguyên dữ liệu cũ trên màn hình trong lúc tải lại
/// (pull-to-refresh) để tránh giật layout.
enum LoadStatus { initial, loading, success, empty, failure, refreshing }

/// Trạng thái gửi biểu mẫu/thao tác ghi.
enum SubmitStatus { idle, submitting, success, failure }

extension LoadStatusX on LoadStatus {
  bool get isBusy => this == LoadStatus.loading || this == LoadStatus.refreshing;
  bool get hasContent => this == LoadStatus.success || this == LoadStatus.refreshing;
}

/// Chờ BLoC kết thúc trạng thái bận (dùng cho `RefreshIndicator.onRefresh`).
///
/// NOTE: Trả về state hiện tại nếu BLoC đóng giữa chừng (thoát trang, đăng xuất)
/// thay vì ném `StateError: Bad state: No element`. Không đọc `bloc.isClosed`
/// trực tiếp để tương thích cả `MockBloc` trong widget test.
Future<S> awaitBlocIdle<S>(BlocBase<S> bloc, bool Function(S state) isBusy) {
  return bloc.stream.firstWhere((state) => !isBusy(state), orElse: () => bloc.state);
}

/// Phạm vi dữ liệu hiện hành (trẻ/lớp/ngày) để chặn response cũ ghi đè.
///
/// PERFORMANCE/SECURITY: BLoC so sánh [ScopeKey] của response với state hiện
/// tại; response thuộc scope cũ bị bỏ qua.
class ScopeKey extends Equatable {
  const ScopeKey(this.parts);

  final List<Object?> parts;

  @override
  List<Object?> get props => parts;
}
