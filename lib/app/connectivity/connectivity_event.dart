import 'package:equatable/equatable.dart';

/// Lớp sự kiện cơ sở của `ConnectivityBloc` theo dõi trạng thái kết nối mạng.
sealed class ConnectivityEvent extends Equatable {
  const ConnectivityEvent();

  @override
  List<Object?> get props => [];
}

/// Sự kiện cập nhật trạng thái kết nối mạng phát hiện từ tầng `RetryInterceptor`.
///
/// - **Nguồn kích hoạt**: Callback `onConnectivityChanged` của `ApiClient` / `RetryInterceptor`.
/// - **Dữ liệu truyền vào**: [isOnline] (`true` khi máy chủ phản hồi thành công, `false` khi đứt kết nối/timeout).
/// - **Hành vi xử lý**: `ConnectivityBloc` cập nhật cờ `isOnline` và thời điểm đồng bộ gần nhất.
final class ConnectivityStatusReported extends ConnectivityEvent {
  const ConnectivityStatusReported({required this.isOnline});

  final bool isOnline;

  @override
  List<Object?> get props => [isOnline];
}
