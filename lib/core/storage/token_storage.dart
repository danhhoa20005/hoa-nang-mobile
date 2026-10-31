import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Hợp đồng lưu trữ bảo mật mã xác thực JWT trên thiết bị.
abstract interface class TokenStorage {
  /// Đọc JWT token đang lưu trong bộ nhớ bảo mật của hệ điều hành.
  Future<String?> readToken();

  /// Lưu JWT token vào bộ nhớ bảo mật sau khi đăng nhập thành công.
  Future<void> saveToken(String token);

  /// Xóa hoàn toàn JWT token khi đăng xuất hoặc khi gặp lỗi 401.
  Future<void> clearToken();
}

/// Triển khai [TokenStorage] sử dụng [FlutterSecureStorage] (Keychain/Keystore).
class SecureTokenStorage implements TokenStorage {
  const SecureTokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _tokenKey = 'hoa_nang_access_token';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> readToken() async {
    final value = await _storage.read(key: _tokenKey);
    if (value == null || value.trim().isEmpty) return null;
    return value.trim();
  }

  @override
  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token.trim());
  }

  @override
  Future<void> clearToken() async {
    await _storage.delete(key: _tokenKey);
  }
}
