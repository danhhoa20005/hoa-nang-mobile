import 'package:get_it/get_it.dart';

import '../../app/config/app_config.dart';
import '../../core/storage/preferences_storage.dart';
import 'data/repositories/app_update_repository_impl.dart';
import 'domain/repositories/app_update_repository.dart';
import 'presentation/bloc/app_update_bloc.dart';

void registerAppUpdateModule(GetIt sl) {
  if (sl.isRegistered<AppConfig>()) {
    final config = sl<AppConfig>();
    if (config.channel == AppDistributionChannel.store || !config.enableGitHubSelfUpdate) {
      return;
    }
  }
  sl
    ..registerLazySingleton<AppUpdateRepository>(
      () => AppUpdateRepositoryImpl(preferences: sl<PreferencesStorage>()),
      dispose: (repo) {
        if (repo is AppUpdateRepositoryImpl) repo.dispose();
      },
    )
    ..registerLazySingleton<AppUpdateBloc>(
      () => AppUpdateBloc(repository: sl<AppUpdateRepository>()),
      dispose: (bloc) => bloc.close(),
    );
}
