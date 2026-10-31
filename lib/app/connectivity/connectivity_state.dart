import 'package:equatable/equatable.dart';

/// Trạng thái kết nối mạng toàn cục của ứng dụng.
final class ConnectivityState extends Equatable {
  const ConnectivityState({this.isOnline = true, this.hasRecovered = false});

  /// Cờ cho biết thiết bị hiện đang kết nối thành công tới máy chủ hay đang mất mạng.
  final bool isOnline;

  /// Cờ đánh dấu vừa khôi phục lại kết nối mạng sau khi bị gián đoạn.
  final bool hasRecovered;

  /// Sao chép trạng thái với các thuộc tính được cập nhật.
  ConnectivityState copyWith({bool? isOnline, bool? hasRecovered}) {
    return ConnectivityState(
      isOnline: isOnline ?? this.isOnline,
      hasRecovered: hasRecovered ?? this.hasRecovered,
    );
  }

  @override
  List<Object?> get props => [isOnline, hasRecovered];
}
