/// Các hằng số mạng dùng chung.
abstract final class ApiConfig {
  static const connectTimeout = Duration(seconds: 10);
  static const receiveTimeout = Duration(seconds: 20);
  static const sendTimeout = Duration(seconds: 20);

  /// PERFORMANCE: retry tối đa 2 lần, chỉ cho request đọc (GET).
  static const maxReadRetries = 2;
  static const retryBaseDelay = Duration(milliseconds: 400);

  /// Tổng thời gian tối đa cho phép 1 request GET (bao gồm các lần chờ retry — HN-R10).
  /// Nếu header `Retry-After` vượt quá phần deadline còn lại, không nén xuống 10s mà trả lỗi 429 ngay.
  static const maxReadTotalDeadline = Duration(seconds: 25);
}
