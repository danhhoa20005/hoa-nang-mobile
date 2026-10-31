/// Cấu hình môi trường chạy của ứng dụng Hoa Nắng Mobile.
///
/// Đọc biến môi trường qua `--dart-define` để không ghi cứng địa chỉ máy chủ
/// hoặc thông tin nhạy cảm trong mã nguồn.
final class AppConfig {
  const AppConfig({required this.apiBaseUrl, required this.environment});

  /// Chuẩn hóa URL gốc của máy chủ: loại bỏ dấu `/` dư ở cuối và hậu tố `/api`
  /// (vì các hằng số trong `ApiEndpoints` đã bắt đầu bằng `/api/...`).
  static String normalizeBaseUrl(String rawUrl) {
    var url = rawUrl.trim();
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    if (url.endsWith('/api')) {
      url = url.substring(0, url.length - 4);
    }
    return url;
  }

  /// Khởi tạo cấu hình từ biến môi trường biên dịch (`--dart-define`).
  ///
  /// Ví dụ chạy thử nghiệm:
  /// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000 --dart-define=APP_ENV=dev`
  factory AppConfig.fromEnvironment() {
    const rawUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://localhost:5000',
    );
    const rawEnv = String.fromEnvironment(
      'APP_ENV',
      defaultValue: 'development',
    );

    final normalizedUrl = normalizeBaseUrl(rawUrl);

    if (rawEnv == 'production' && !normalizedUrl.startsWith('https://')) {
      throw StateError(
        'Môi trường sản xuất (production) bắt buộc cấu hình API_BASE_URL dùng giao thức HTTPS.',
      );
    }

    return AppConfig(apiBaseUrl: normalizedUrl, environment: rawEnv);
  }

  /// Địa chỉ gốc của máy chủ API (không có dấu `/` hoặc `/api` ở cuối).
  final String apiBaseUrl;

  /// Tên môi trường hiện tại (`development`, `staging`, `production`).
  final String environment;

  /// Kiểm tra ứng dụng có đang chạy ở môi trường sản xuất hay không.
  bool get isProduction => environment == 'production';
}
