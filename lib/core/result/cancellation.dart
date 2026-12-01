import 'dart:async';

/// Tín hiệu hủy thuần Dart dùng ở tầng domain/presentation.
///
/// NOTE: Domain không được phụ thuộc Dio, nên BLoC tạo [Cancellation] và
/// tầng data chuyển nó thành `CancelToken` của Dio.
class Cancellation {
  final Completer<void> _completer = Completer<void>();

  bool get isCancelled => _completer.isCompleted;

  /// Future hoàn tất khi bị hủy, để tầng data đăng ký callback.
  Future<void> get whenCancelled => _completer.future;

  void cancel() {
    if (!_completer.isCompleted) _completer.complete();
  }
}
