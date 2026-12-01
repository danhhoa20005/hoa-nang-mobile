import 'package:go_router/go_router.dart';

import '../auth/domain/entities/auth_entities.dart';
import 'presentation/pages/privacy_page.dart';

/// Đường dẫn của feature tài khoản/cài đặt (dùng cho `context.push`).
abstract final class SettingsPaths {
  static const parentPrivacy = '/parent/privacy';
  static const teacherPrivacy = '/teacher/privacy';

  static String privacyFor(UserRole role) => role == UserRole.teacher ? teacherPrivacy : parentPrivacy;
}

/// Route toàn màn hình của feature `settings`.
List<RouteBase> settingsRoutes() => [
  GoRoute(path: SettingsPaths.parentPrivacy, builder: (_, _) => const PrivacyPage()),
  GoRoute(path: SettingsPaths.teacherPrivacy, builder: (_, _) => const PrivacyPage()),
];
