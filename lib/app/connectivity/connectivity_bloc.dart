import 'package:flutter_bloc/flutter_bloc.dart';
import 'connectivity_event.dart';
import 'connectivity_state.dart';

/// Khối quản lý trạng thái kết nối mạng toàn cục (`Full Bloc<ConnectivityEvent, ConnectivityState>`).
class ConnectivityBloc extends Bloc<ConnectivityEvent, ConnectivityState> {
  ConnectivityBloc() : super(const ConnectivityState()) {
    on<ConnectivityStatusReported>(_onConnectivityStatusReported);
  }

  /// Xử lý [ConnectivityStatusReported]: chuyển đổi giữa trạng thái trực tuyến và ngoại tuyến,
  /// đồng thời đánh dấu `hasRecovered: true` khi vừa có mạng trở lại.
  void _onConnectivityStatusReported(
    ConnectivityStatusReported event,
    Emitter<ConnectivityState> emit,
  ) {
    if (state.isOnline == event.isOnline) return;
    final recovered = !state.isOnline && event.isOnline;
    emit(state.copyWith(isOnline: event.isOnline, hasRecovered: recovered));
  }
}
