import 'package:get_it/get_it.dart';

import '../../core/storage/preferences_storage.dart';
import 'presentation/bloc/settings_bloc.dart';

void registerSettingsModule(GetIt sl) {
  sl.registerLazySingleton(() => SettingsBloc(sl<PreferencesStorage>()), dispose: (bloc) => bloc.close());
}
