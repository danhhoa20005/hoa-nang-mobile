import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../errors/app_exception.dart';
import '../errors/failure.dart';

/// Lưu trữ JWT phiên đăng nhập.
///
/// SECURITY: Token chỉ được lưu trong Keychain/Keystore qua
/// flutter_secure_storage; không lưu mật khẩu; xóa khi đăng xuất/hết hạn.
abstract interface class TokenStorage {
  Future<String?> readToken();
  Future<void> writeToken(String token);
  Future<void> clear();
}

/// Triển khai [TokenStorage] có hàng đợi tuần tự và cờ thu hồi bền vững xuyên tiến trình (`AUD-04` / `HN-R04`).
///
/// - Mọi thao tác đọc/ghi/xóa được tuần tự hóa qua [_tail] kết hợp bộ đếm [_generation].
/// - Bên cạnh khóa `'auth.jwt'`, lưu thêm dấu trạng thái phiên không chứa PII `'auth.session_state'`
///   (`'active'` | `'revoked'`).
/// - Khi `clear()` được gọi, dấu `'revoked'` được ghi bền vững TRƯỚC khi xóa `'auth.jwt'`; nếu lệnh xóa
///   `'auth.jwt'` ném [PlatformException] rồi ứng dụng khởi động lại ở tiến trình mới, `readToken()`
///   thấy `'revoked'` sẽ chặn hồi sinh token cũ, dọn dẹp best-effort và trả về `null`.
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            // NOTE: Không đồng bộ token qua iCloud Keychain / Android Backup; tự xóa entry hỏng Keystore.
            aOptions: AndroidOptions.defaultOptions,
            iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
          );

  final FlutterSecureStorage _storage;
  static const String _tokenKey = 'auth.jwt';
  static const String _sessionStateKey = 'auth.session_state';
  static const String _stateActive = 'active';
  static const String _stateRevoked = 'revoked';

  // PERFORMANCE: cache trong bộ nhớ để interceptor không đọc Keychain mỗi request.
  String? _cached;
  bool _loaded = false;
  bool _revokedInSession = false;
  int _generation = 0;
  Future<void> _tail = Future<void>.value();

  Future<T> _serialize<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    final prev = _tail;
    _tail = prev.catchError((Object _) {}).then((_) async {
      try {
        completer.complete(await action());
      } on Object catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  Never _throwStorageFailure(Object error, String fallbackCode) {
    if (error is AppException) throw error;
    final code = error is PlatformException && error.code.isNotEmpty ? error.code : fallbackCode;
    throw AppException(StorageFailure(code: code));
  }

  Future<String?> _readSessionStateMarker() async {
    try {
      return await _storage.read(key: _sessionStateKey);
    } on Object catch (error) {
      _throwStorageFailure(error, 'STORAGE_READ_FAILED');
    }
  }

  Future<void> _writeSessionStateMarker(String marker, {required String fallbackCode}) async {
    try {
      await _storage.write(key: _sessionStateKey, value: marker);
    } on Object catch (error) {
      _throwStorageFailure(error, fallbackCode);
    }
  }

  Future<void> _bestEffortRollbackDisk() async {
    try {
      await _storage.write(key: _sessionStateKey, value: _stateRevoked);
    } on Object {
      // Best-effort revoke marker.
    }
    try {
      await _storage.delete(key: _tokenKey);
    } on Object {
      // Best-effort token cleanup.
    }
  }

  @override
  Future<String?> readToken() {
    final requestedGen = _generation;
    return _serialize(() async {
      if (_revokedInSession || requestedGen != _generation) return null;
      if (_loaded) return _cached;

      final stateMarker = await _readSessionStateMarker();
      if (_revokedInSession || requestedGen != _generation) return null;

      // SECURITY (AUD-04): Nếu dấu bền vững là 'revoked' hoặc giá trị lạ, tuyệt đối chặn khôi phục token sót lại.
      if (stateMarker != null && stateMarker != _stateActive) {
        try {
          await _storage.delete(key: _tokenKey);
        } on Object {
          // Bỏ qua lỗi dọn dẹp phụ khi đã fail-closed.
        }
        _cached = null;
        _loaded = true;
        return null;
      }

      final String? value;
      try {
        value = await _storage.read(key: _tokenKey);
      } on Object catch (error) {
        _throwStorageFailure(error, 'STORAGE_READ_FAILED');
      }
      if (_revokedInSession || requestedGen != _generation) return null;

      // Migration từ bản cũ (chưa có marker nhưng có JWT hợp lệ): ghi marker 'active' một lần.
      if (stateMarker == null && value != null && value.isNotEmpty) {
        await _writeSessionStateMarker(_stateActive, fallbackCode: 'STORAGE_WRITE_FAILED');
        if (_revokedInSession || requestedGen != _generation) return null;
      }

      _cached = value;
      _loaded = true;
      return _cached;
    });
  }

  @override
  Future<void> writeToken(String token) {
    final writeGen = ++_generation;
    // SECURITY (SEC-02): Hủy ngay cache RAM của phiên trước để nếu lệnh ghi mới gặp lỗi đĩa,
    // readToken() tuyệt đối không trả lại JWT cũ còn nằm trong bộ nhớ.
    _cached = null;
    _loaded = false;
    return _serialize(() async {
      // SECURITY (HN-R04): Nếu clear() hoặc writeToken() mới hơn đã xảy ra trước
      // khi đến lượt chạy, bỏ qua lệnh ghi cũ để không hồi sinh phiên cũ.
      if (writeGen != _generation) return;
      try {
        await _storage.write(key: _tokenKey, value: token);
      } on Object catch (error) {
        await _bestEffortRollbackDisk();
        _throwStorageFailure(error, 'STORAGE_WRITE_FAILED');
      }
      if (writeGen != _generation) {
        await _bestEffortRollbackDisk();
        return;
      }
      try {
        await _writeSessionStateMarker(_stateActive, fallbackCode: 'STORAGE_WRITE_FAILED');
      } on Object {
        try {
          await _storage.delete(key: _tokenKey);
        } on Object {
          // Best-effort rollback.
        }
        rethrow;
      }
      if (writeGen != _generation) {
        await _bestEffortRollbackDisk();
        return;
      }
      _cached = token;
      _loaded = true;
      _revokedInSession = false;
    });
  }

  @override
  Future<void> clear() {
    // SECURITY (AUD-04 / HN-R04): Hủy ngay trạng thái bộ nhớ đệm đồng bộ và ghi dấu 'revoked'
    // bền vững trước khi xóa JWT để fail-closed xuyên cả lần khởi động lại tiến trình.
    _generation++;
    _cached = null;
    _loaded = true;
    _revokedInSession = true;
    return _serialize(() async {
      Object? markerError;
      Object? deleteError;
      try {
        await _writeSessionStateMarker(_stateRevoked, fallbackCode: 'STORAGE_CLEAR_FAILED');
      } on Object catch (error) {
        markerError = error;
      }
      try {
        await _storage.delete(key: _tokenKey);
      } on Object catch (error) {
        deleteError = error;
      }
      final firstError = deleteError ?? markerError;
      if (firstError != null) {
        _throwStorageFailure(firstError, 'STORAGE_CLEAR_FAILED');
      }
    });
  }
}

/// Bộ nhớ tạm dùng cho test.
class InMemoryTokenStorage implements TokenStorage {
  String? _token;

  @override
  Future<void> clear() async => _token = null;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> writeToken(String token) async => _token = token;
}
