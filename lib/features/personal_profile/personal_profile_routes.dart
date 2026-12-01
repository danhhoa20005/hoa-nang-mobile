import 'package:go_router/go_router.dart';

import '../../app/router/app_paths.dart';
import 'presentation/pages/personal_profile_page.dart';

/// Route màn hình hồ sơ cá nhân (`/account/profile`).
List<RouteBase> personalProfileRoutes() => [
  GoRoute(path: AppPaths.personalProfile, builder: (_, _) => const PersonalProfilePage()),
];
