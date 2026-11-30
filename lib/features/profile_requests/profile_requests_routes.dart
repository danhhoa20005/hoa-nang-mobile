import 'package:go_router/go_router.dart';

import 'presentation/pages/profile_request_form_page.dart';
import 'presentation/pages/profile_requests_page.dart';

/// Đường dẫn tuyệt đối của feature `profile_requests`.
abstract final class ProfileRequestsPaths {
  static const list = '/parent/profile-requests';
  static const create = '/parent/profile-requests/new';
}

/// Route toàn màn hình của feature `profile_requests`.
List<RouteBase> profileRequestsRoutes() => [
  GoRoute(path: ProfileRequestsPaths.list, builder: (_, _) => const ProfileRequestsPage()),
  GoRoute(path: ProfileRequestsPaths.create, builder: (_, _) => const ProfileRequestFormPage()),
];
