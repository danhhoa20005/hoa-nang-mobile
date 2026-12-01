import 'bootstrap.dart';

/// Điểm vào ứng dụng.
///
/// Chạy dev: `flutter run --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=http://<host>:5001/api/v1`
/// Production: `--dart-define=APP_ENV=prod --dart-define=API_BASE_URL=https://<domain>/api/v1`
Future<void> main() => bootstrap();
