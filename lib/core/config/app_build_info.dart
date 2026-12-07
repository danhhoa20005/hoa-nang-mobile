/// Thông tin phiên bản ứng dụng dùng chung toàn hệ thống.
///
/// Cho phép ghi đè qua `--dart-define=APP_VERSION=...` khi đóng gói phát hành,
/// đồng thời mặc định đồng bộ tuyệt đối với trường `version:` trong `pubspec.yaml`.
abstract final class AppBuildInfo {
  static const String appVersion = String.fromEnvironment('APP_VERSION', defaultValue: '0.2.1');
  static const String displayVersion = 'v$appVersion';
}
