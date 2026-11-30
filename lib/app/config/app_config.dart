import 'package:flutter/foundation.dart';

/// Môi trường build của ứng dụng.
enum AppEnvironment { development, staging, production }

/// Cấu hình runtime đọc từ `--dart-define`.
///
/// SECURITY: Không hard-code IP LAN hay secret trong mã nguồn. Base URL được
/// truyền lúc build: `--dart-define=API_BASE_URL=... --dart-define=APP_ENV=dev`.
/// Bản release (`kReleaseMode`) luôn ép môi trường tối thiểu `production` và
/// bắt buộc HTTPS, kể cả khi quên truyền `APP_ENV`.
class AppConfig {
  const AppConfig({required this.environment, required this.apiBaseUrl});

  factory AppConfig.fromEnvironment() {
    const rawEnv = String.fromEnvironment('APP_ENV');
    const url = String.fromEnvironment('API_BASE_URL');
    final env = rawEnv.isEmpty ? (kReleaseMode ? 'prod' : 'dev') : rawEnv;
    return AppConfig.parse(env: env, baseUrl: url, isReleaseMode: kReleaseMode);
  }

  /// Tách riêng để kiểm thử quy tắc xác thực cấu hình.
  factory AppConfig.parse({required String env, required String baseUrl, bool isReleaseMode = false}) {
    final parsedEnv = switch (env.trim().toLowerCase()) {
      'prod' || 'production' => AppEnvironment.production,
      'staging' => AppEnvironment.staging,
      _ => AppEnvironment.development,
    };
    // SECURITY: bản release không bao giờ chạy ở chế độ development.
    final environment = isReleaseMode && parsedEnv == AppEnvironment.development
        ? AppEnvironment.production
        : parsedEnv;
    final trimmed = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (trimmed.isEmpty) {
      throw const AppConfigException('Thiếu API_BASE_URL (--dart-define=API_BASE_URL=...)');
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw AppConfigException('API_BASE_URL không hợp lệ: $trimmed');
    }
    // SECURITY: chỉ development (debug/profile) mới được phép HTTP (LAN nội bộ).
    if ((isReleaseMode || environment != AppEnvironment.development) && uri.scheme != 'https') {
      throw const AppConfigException('Release/Staging/Production bắt buộc dùng HTTPS');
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
