import 'dart:async';

import '../errors/failure.dart';

/// Kênh sự kiện phiên đăng nhập toàn ứng dụng.
///
/// SECURITY: Khi nhiều request đồng thời nhận 401, chỉ phát MỘT sự kiện hết
/// hạn (single-flight) để tránh điều hướng/đăng xuất lặp lại.
class SessionEvents {
  final StreamController<UnauthorizedFailure> _expired = StreamController<UnauthorizedFailure>.broadcast();
  final List<void Function()> _clearCallbacks = [];
  bool _expiryInFlight = false;

  Stream<UnauthorizedFailure> get onExpired => _expired.stream;

  /// Gọi bởi ApiClient khi server báo phiên không hợp lệ.
  void notifyExpired(UnauthorizedFailure failure) {
    if (_expiryInFlight) return;
    _expiryInFlight = true;
    _expired.add(failure);
  }

  /// Gọi sau khi đăng nhập thành công để cho phép phát hiện hết hạn lần sau.
  void resetExpiry() => _expiryInFlight = false;

  /// Đăng ký callback xóa cache bộ nhớ theo phiên (repository có cache).
  void registerCacheClearer(void Function() clear) => _clearCallbacks.add(clear);

  /// SECURITY: xóa mọi cache dữ liệu nhạy cảm trong bộ nhớ khi đổi phiên.
  void clearSessionCaches() {
    for (final clear in _clearCallbacks) {
      clear();
    }
  }

  Future<void> dispose() => _expired.close();
}
