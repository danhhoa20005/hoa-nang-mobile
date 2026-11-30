/// Môi trường build của ứng dụng.
enum AppEnvironment { development, staging, production }

/// Cấu hình runtime đọc từ `--dart-define`.
///
/// SECURITY: Không hard-code IP LAN hay secret trong mã nguồn. Base URL được
/// truyền lúc build: `--dart-define=API_BASE_URL=... --dart-define=APP_ENV=dev`.
/// Production bắt buộc HTTPS; HTTP chỉ chấp nhận cho development.
class AppConfig {
  const AppConfig({required this.environment, required this.apiBaseUrl});

  factory AppConfig.fromEnvironment() {
    const env = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
    const url = String.fromEnvironment('API_BASE_URL');
    return AppConfig.parse(env: env, baseUrl: url);
  }

  /// Tách riêng để kiểm thử quy tắc xác thực cấu hình.
  factory AppConfig.parse({required String env, required String baseUrl}) {
    final environment = switch (env) {
      'prod' || 'production' => AppEnvironment.production,
      'staging' => AppEnvironment.staging,
      _ => AppEnvironment.development,
    };
    final trimmed = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (trimmed.isEmpty) {
      throw const AppConfigException('Thiếu API_BASE_URL (--dart-define=API_BASE_URL=...)');
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw AppConfigException('API_BASE_URL không hợp lệ: $trimmed');
    }
    // SECURITY: chỉ development được phép HTTP (LAN nội bộ khi debug).
    if (environment != AppEnvironment.development && uri.scheme != 'https') {
      throw const AppConfigException('Staging/Production bắt buộc dùng HTTPS');
    }
    return AppConfig(environment: environment, apiBaseUrl: trimmed);
  }

  final AppEnvironment environment;
  final String apiBaseUrl;

  bool get isProduction => environment == AppEnvironment.production;

  Uri get apiUri => Uri.parse(apiBaseUrl);
}

class AppConfigException implements Exception {
  const AppConfigException(this.message);

  final String message;

  @override
  String toString() => 'AppConfigException: $message';
}
