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

/// Triển khai [TokenStorage] có hàng đợi tuần tự và bảo vệ fail-closed (HN-R04).
///
/// - Mọi thao tác đọc/ghi/xóa được tuần tự hóa qua [_tail] kết hợp bộ đếm
///   [_generation] để một `readToken()` đến trễ không thể hồi sinh token đã bị
///   `clear()`.
/// - [_cached] chỉ được cập nhật SAU KHI `_storage.write(...)` thành công.
/// - Khi `clear()` được gọi, bộ nhớ đệm bị xóa ngay lập tức và đánh dấu
///   [_revokedInSession] để fail-closed ngay cả khi lệnh xóa trên Keychain/Keystore
///   ném [PlatformException].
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
  static const _tokenKey = 'auth.jwt';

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

  @override
  Future<String?> readToken() {
    final requestedGen = _generation;
    return _serialize(() async {
      if (_revokedInSession || requestedGen != _generation) return null;
      if (_loaded) return _cached;
      final String? value;
      try {
        value = await _storage.read(key: _tokenKey);
      } on Object catch (error) {
        _throwStorageFailure(error, 'STORAGE_READ_FAILED');
      }
      if (_revokedInSession || requestedGen != _generation) return null;
      _cached = value;
      _loaded = true;
      return _cached;
    });
  }

  @override
  Future<void> writeToken(String token) {
    final writeGen = ++_generation;
    return _serialize(() async {
      // SECURITY (HN-R04): Nếu clear() hoặc writeToken() mới hơn đã xảy ra trước
      // khi đến lượt chạy, bỏ qua lệnh ghi cũ để không hồi sinh phiên cũ.
      if (writeGen != _generation) return;
      try {
        await _storage.write(key: _tokenKey, value: token);
      } on Object catch (error) {
        _throwStorageFailure(error, 'STORAGE_WRITE_FAILED');
      }
      if (writeGen != _generation) return;
      _cached = token;
      _loaded = true;
      _revokedInSession = false;
    });
  }

  @override
  Future<void> clear() {
    // SECURITY (HN-R04): Hủy ngay trạng thái bộ nhớ đệm đồng bộ để mọi interceptor
    // hoặc readToken() đang chờ đều nhận null ngay lập tức.
    _generation++;
    _cached = null;
    _loaded = true;
    _revokedInSession = true;
    return _serialize(() async {
      try {
        await _storage.delete(key: _tokenKey);
      } on Object catch (error) {
        _throwStorageFailure(error, 'STORAGE_CLEAR_FAILED');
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
