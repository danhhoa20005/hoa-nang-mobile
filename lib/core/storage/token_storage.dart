import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Lưu trữ JWT phiên đăng nhập.
///
/// SECURITY: Token chỉ được lưu trong Keychain/Keystore qua
/// flutter_secure_storage; không lưu mật khẩu; xóa khi đăng xuất/hết hạn.
abstract interface class TokenStorage {
  Future<String?> readToken();
  Future<void> writeToken(String token);
  Future<void> clear();
}

class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            // NOTE: Không đồng bộ token qua iCloud Keychain.
            iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
          );

  final FlutterSecureStorage _storage;
  static const _tokenKey = 'auth.jwt';

  // PERFORMANCE: cache trong bộ nhớ để interceptor không đọc Keychain mỗi request.
  String? _cached;
  bool _loaded = false;

  @override
  Future<String?> readToken() async {
    if (_loaded) return _cached;
    _cached = await _storage.read(key: _tokenKey);
    _loaded = true;
    return _cached;
  }

  @override
  Future<void> writeToken(String token) async {
    _cached = token;
    _loaded = true;
    await _storage.write(key: _tokenKey, value: token);
  }

  @override
  Future<void> clear() async {
    _cached = null;
    _loaded = true;
    await _storage.delete(key: _tokenKey);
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
