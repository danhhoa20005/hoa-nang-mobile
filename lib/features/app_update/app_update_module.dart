import 'package:get_it/get_it.dart';

import '../../app/config/app_config.dart';
import '../../core/network/network_info.dart';
import '../../core/storage/preferences_storage.dart';
import 'data/datasources/method_channel_app_update_platform.dart';
import 'data/repositories/app_update_repository_impl.dart';
import 'domain/repositories/app_update_repository.dart';
import 'domain/usecases/app_update_usecases.dart';
import 'presentation/bloc/app_update_bloc.dart';

/// Đăng ký DI cho tính năng kiểm tra & cập nhật ứng dụng qua GitHub Releases.
void registerAppUpdateModule(GetIt sl) {
  sl
    ..registerLazySingleton<AppUpdatePlatform>(MethodChannelAppUpdatePlatform.new)
    ..registerLazySingleton<AppUpdateRepository>(
      () => AppUpdateRepositoryImpl(
        githubRepo: sl<AppConfig>().updateGithubRepo,
        platform: sl<AppUpdatePlatform>(),
        preferences: sl<PreferencesStorage>(),
        networkInfo: sl<NetworkInfo>(),
      ),
    )
    ..registerLazySingleton(() => CheckAppUpdate(sl<AppUpdateRepository>()))
    ..registerLazySingleton(() => DownloadAppUpdate(sl<AppUpdateRepository>()))
    ..registerLazySingleton(() => InstallAppUpdate(sl<AppUpdateRepository>()))
    ..registerLazySingleton<AppUpdateBloc>(
      () => AppUpdateBloc(
        checkAppUpdate: sl<CheckAppUpdate>(),
        downloadAppUpdate: sl<DownloadAppUpdate>(),
        installAppUpdate: sl<InstallAppUpdate>(),
      ),
      dispose: (bloc) => bloc.close(),
    );
}
