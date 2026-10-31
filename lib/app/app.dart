import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import 'app_dependencies.dart';
import 'connectivity/connectivity_bloc.dart';
import 'router/app_router.dart';
import 'router/app_routes.dart';
import 'session/session_bloc.dart';
import 'session/session_state.dart';
import 'theme/theme_bloc.dart';
import 'theme/theme_state.dart';

/// Khung ứng dụng gốc Hoa Nắng Mobile (`MultiRepositoryProvider` + `MultiBlocProvider` + `MaterialApp`).
///
/// Tích hợp [SessionBloc] (quản lý phiên đăng nhập), [ThemeBloc] (giao diện Sáng/Tối & cỡ chữ trợ năng)
/// và [ConnectivityBloc] (giám sát trạng thái kết nối mạng thời gian thực).
class HoaNangApp extends StatelessWidget {
  const HoaNangApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  static final GlobalKey<NavigatorState> _navigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: dependencies.repositoryProviders,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<SessionBloc>.value(value: dependencies.sessionBloc),
          BlocProvider<ThemeBloc>.value(value: dependencies.themeBloc),
          BlocProvider<ConnectivityBloc>.value(
            value: dependencies.connectivityBloc,
          ),
        ],
        child: BlocListener<SessionBloc, SessionState>(
          listenWhen: (previous, current) =>
              previous.status != current.status ||
              previous.message != current.message,
          listener: (context, state) {
            if (state.status == SessionStatus.unauthenticated) {
              _navigatorKey.currentState?.popUntil((route) => route.isFirst);
              final msg = state.message;
              if (msg != null && msg.trim().isNotEmpty) {
                _messengerKey.currentState
                  ?..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(msg)));
              }
            }
          },
          child: BlocBuilder<ThemeBloc, ThemeState>(
            builder: (context, themeState) {
              return MaterialApp(
                navigatorKey: _navigatorKey,
                scaffoldMessengerKey: _messengerKey,
                title: AppStrings.appName,
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeState.themeMode,
                builder: (context, child) {
                  final mediaQuery = MediaQuery.of(context);
                  return MediaQuery(
                    data: mediaQuery.copyWith(
                      textScaler: TextScaler.linear(themeState.textScaleFactor),
                    ),
                    child: child ?? const SizedBox.shrink(),
                  );
                },
                initialRoute: AppRoutes.root,
                onGenerateRoute: AppRouter.onGenerateRoute,
              );
            },
          ),
        ),
      ),
    );
  }
}
