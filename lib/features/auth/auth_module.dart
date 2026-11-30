import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import '../../core/session/session_events.dart';
import '../../core/storage/preferences_storage.dart';
import '../../core/storage/token_storage.dart';
import 'data/datasources/auth_remote_data_source.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/usecases/auth_usecases.dart';
import 'presentation/bloc/auth_bloc.dart';
import 'presentation/bloc/change_password_bloc.dart';

void registerAuthModule(GetIt sl) {
  sl
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        remote: AuthRemoteDataSource(sl<ApiClient>()),
        tokenStorage: sl<TokenStorage>(),
        preferences: sl<PreferencesStorage>(),
        apiClient: sl<ApiClient>(),
        sessionEvents: sl<SessionEvents>(),
      ),
    )
    ..registerLazySingleton(() => LoginUseCase(sl<AuthRepository>()))
    ..registerLazySingleton(() => RestoreSessionUseCase(sl<AuthRepository>()))
    ..registerLazySingleton(() => LogoutUseCase(sl<AuthRepository>()))
    ..registerLazySingleton(() => ChangePasswordUseCase(sl<AuthRepository>()))
    // NOTE: AuthBloc sống suốt vòng đời ứng dụng (nguồn sự thật của phiên).
    ..registerLazySingleton(
      () => AuthBloc(
        login: sl(),
        restoreSession: sl(),
        logout: sl(),
        repository: sl(),
        sessionEvents: sl(),
        initialSchoolCode: sl<PreferencesStorage>().lastSchoolCode,
      ),
      dispose: (bloc) => bloc.close(),
    )
    ..registerFactory(() => ChangePasswordBloc(sl()));
}
