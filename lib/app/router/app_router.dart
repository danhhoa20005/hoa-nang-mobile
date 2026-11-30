import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/change_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/unsupported_role_page.dart';
import '../shell/parent_shell.dart';
import '../shell/teacher_shell.dart';
import 'app_paths.dart';
import 'feature_routes.dart';
import 'route_guard.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Tạo GoRouter lắng nghe [AuthBloc] để chuyển hướng theo phiên.
GoRouter createRouter(AuthBloc authBloc) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppPaths.splash,
    refreshListenable: _StreamListenable(authBloc.stream),
    redirect: (context, state) => resolveRedirect(authBloc.state, state.matchedLocation),
    routes: [
      GoRoute(path: AppPaths.splash, builder: (_, _) => const SplashPage()),
      GoRoute(path: AppPaths.login, builder: (_, _) => const LoginPage()),
      GoRoute(path: AppPaths.unsupportedRole, builder: (_, _) => const UnsupportedRolePage()),
      GoRoute(path: AppPaths.changePassword, builder: (_, _) => const ChangePasswordPage()),
      parentShellRoute(),
      teacherShellRoute(),
      ...featureRoutes(),
    ],
  );
}

/// Chuyển Stream của BLoC thành Listenable cho GoRouter.refreshListenable.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _sub;

  @override
  void dispose() {
    unawaited(_sub.cancel());
    super.dispose();
  }
}
