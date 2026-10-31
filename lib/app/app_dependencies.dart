import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/config/app_config.dart';
import '../core/network/api_client.dart';
import '../core/storage/token_storage.dart';
import '../features/auth/data/datasources/auth_remote_data_source.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../features/auth/domain/usecases/logout_usecase.dart';
import 'connectivity/connectivity_bloc.dart';
import 'connectivity/connectivity_event.dart';
import 'p0_feature_providers.dart';
import 'p1_feature_providers.dart';
import 'p2_feature_providers.dart';
import 'session/session_bloc.dart';
import 'session/session_event.dart';
import 'theme/theme_bloc.dart';
import 'theme/theme_event.dart';

/// Khởi tạo thủ công toàn bộ phụ thuộc (`Core -> Data -> Domain -> App BLoCs`)
/// tuân thủ quy tắc `R09` (không dùng `get_it` / `injectable`).
class AppDependencies {
  AppDependencies._({
    required this.sessionBloc,
    required this.themeBloc,
    required this.connectivityBloc,
    required this.repositoryProviders,
  });

  final SessionBloc sessionBloc;
  final ThemeBloc themeBloc;
  final ConnectivityBloc connectivityBloc;
  final List<RepositoryProvider<dynamic>> repositoryProviders;

  factory AppDependencies.create({
    AppConfig? config,
    TokenStorage? tokenStorage,
    bool autoRestoreSession = true,
  }) {
    final appConfig = config ?? AppConfig.fromEnvironment();
    final storage = tokenStorage ?? const SecureTokenStorage();

    late final SessionBloc sessionBloc;
    final themeBloc = ThemeBloc();
    final connectivityBloc = ConnectivityBloc();

    final apiClient = ApiClient(
      config: appConfig,
      tokenStorage: storage,
      onUnauthorized: () => sessionBloc.add(const SessionExpiredDetected()),
      onConnectivityChanged: (isOnline) {
        if (!connectivityBloc.isClosed) {
          connectivityBloc.add(ConnectivityStatusReported(isOnline: isOnline));
        }
      },
    );

    final authRepo = AuthRepositoryImpl(
      remoteDataSource: AuthRemoteDataSourceImpl(apiClient),
      tokenStorage: storage,
    );

    final getCurrentUserUseCase = GetCurrentUserUseCase(authRepo);
    final logoutUseCase = LogoutUseCase(authRepo);
    sessionBloc = SessionBloc(
      getCurrentUserUseCase: getCurrentUserUseCase,
      logoutUseCase: logoutUseCase,
    );
    if (autoRestoreSession) {
      sessionBloc.add(const SessionRestoreRequested());
      themeBloc.add(const ThemePreferencesRestoreRequested());
    }

    return AppDependencies._(
      sessionBloc: sessionBloc,
      themeBloc: themeBloc,
      connectivityBloc: connectivityBloc,
      repositoryProviders: [
        ...P0FeatureProviders.build(
          apiClient: apiClient,
          authRepo: authRepo,
          getCurrentUserUseCase: getCurrentUserUseCase,
          logoutUseCase: logoutUseCase,
        ),
        ...P1FeatureProviders.build(apiClient),
        ...P2FeatureProviders.build(apiClient),
      ],
    );
  }
}
