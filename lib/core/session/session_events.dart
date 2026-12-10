import 'dart:async';

import '../errors/failure.dart';
import '../logging/redacted_logger.dart';

/// Hook thu hồi tài nguyên gắn với phiên (ví dụ liên kết thiết bị push) có giới hạn thời gian
/// ngay trước khi phiên và JWT cục bộ bị hủy (`KX-05`).
typedef PreLogoutTeardown = Future<void> Function({required Duration timeout});

/// Kênh sự kiện phiên đăng nhập toàn ứng dụng.
///
/// SECURITY:
/// - Single-flight khi nhiều request đồng thời nhận 401 hoặc 403 thu hồi phiên.
/// - Throttle 5 giây khi gặp `403 MODULE_DISABLED_BY_SUPERADMIN` để tự đồng bộ
///   lại `GET /auth/me` (khớp `frontend/src/api/axiosConfig.js:81-99` trên Khoa).
/// - Phát tín hiệu `503 MAINTENANCE_MODE` để hiển thị banner bảo trì toàn cục.
class SessionEvents {
  SessionEvents({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const Duration _moduleResyncThrottle = Duration(seconds: 5);

  final DateTime Function() _clock;
  final StreamController<Failure> _expired = StreamController<Failure>.broadcast();
  final StreamController<void> _moduleDesync = StreamController<void>.broadcast();
  final StreamController<Failure> _maintenance = StreamController<Failure>.broadcast();
  final List<void Function()> _clearCallbacks = [];
  final List<PreLogoutTeardown> _preLogoutTeardowns = [];
  bool _expiryInFlight = false;
  DateTime? _lastModuleResyncAt;

  Stream<Failure> get onExpired => _expired.stream;
  Stream<void> get onModuleGateDesync => _moduleDesync.stream;
  Stream<Failure> get onMaintenance => _maintenance.stream;

  /// Gọi bởi ApiClient khi server báo phiên không còn hợp lệ (401/403 thu hồi).
  void notifyExpired(Failure failure) {
    if (_expiryInFlight || _expired.isClosed) return;
    _expiryInFlight = true;
    _expired.add(failure);
  }

  /// Gọi khi API trả `403 MODULE_DISABLED_BY_SUPERADMIN` để đồng bộ lại `enabledModules`.
  void notifyModuleGateDesync() {
    if (_moduleDesync.isClosed) return;
    final now = _clock();
    if (_lastModuleResyncAt != null) {
      final diff = now.difference(_lastModuleResyncAt!);
      if (!diff.isNegative && diff < _moduleResyncThrottle) {
        return;
      }
    }
    _lastModuleResyncAt = now;
    _moduleDesync.add(null);
  }

  /// Gọi khi API trả `503 MAINTENANCE_MODE`.
  void notifyMaintenance(Failure failure) {
    if (_maintenance.isClosed) return;
    _maintenance.add(failure);
  }

  /// Gọi sau khi đăng nhập thành công để cho phép phát hiện hết hạn lần sau.
  void resetExpiry() {
    _expiryInFlight = false;
    _lastModuleResyncAt = null;
  }

  /// Đăng ký callback xóa cache bộ nhớ theo phiên (repository có cache).
  void registerCacheClearer(void Function() clear) => _clearCallbacks.add(clear);

  /// Đăng ký bước thu hồi trên máy chủ trước khi hủy phiên/JWT khi người dùng chủ động đăng xuất (`KX-05`).
  void registerPreLogoutTeardown(PreLogoutTeardown teardown) => _preLogoutTeardowns.add(teardown);

  /// Thực thi các bước thu hồi trước khi hủy JWT với timeout giới hạn; lỗi/timeout không bao giờ chặn đăng xuất.
  Future<void> runPreLogoutTeardowns({required Duration timeout}) async {
    for (final teardown in List<PreLogoutTeardown>.of(_preLogoutTeardowns)) {
      try {
        await teardown(timeout: timeout).timeout(timeout);
      } on Object catch (e, st) {
        RedactedLogger.log('Pre-logout teardown unconfirmed', name: 'session_events', error: e, stackTrace: st);
      }
    }
  }

  /// SECURITY (`AUD-04`): Xóa mọi cache dữ liệu nhạy cảm trong bộ nhớ khi đổi phiên;
  /// cô lập lỗi từng callback để một callback ném ngoại lệ không làm gián đoạn việc xóa các bộ đệm còn lại.
  void clearSessionCaches() {
    for (final clear in List<void Function()>.of(_clearCallbacks)) {
      try {
        clear();
      } on Object catch (e, st) {
        RedactedLogger.log('Session cache clearer threw an error', name: 'session_events', error: e, stackTrace: st);
      }
    }
  }

  Future<void> dispose() async {
    await _expired.close();
    await _moduleDesync.close();
    await _maintenance.close();
  }
}
