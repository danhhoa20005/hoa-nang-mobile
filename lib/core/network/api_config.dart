/// Các hằng số mạng dùng chung.
abstract final class ApiConfig {
  static const connectTimeout = Duration(seconds: 10);
  static const receiveTimeout = Duration(seconds: 20);
  static const sendTimeout = Duration(seconds: 20);

  /// PERFORMANCE: retry tối đa 2 lần, chỉ cho request đọc (GET).
  static const maxReadRetries = 2;
  static const retryBaseDelay = Duration(milliseconds: 400);
}
