import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import 'data/repositories/personal_profile_repository_impl.dart';
import 'domain/repositories/personal_profile_repository.dart';
import 'domain/usecases/personal_profile_usecases.dart';
import 'presentation/bloc/personal_profile_bloc.dart';

/// Đăng ký phụ thuộc của feature `personal_profile`.
void registerPersonalProfileModule(GetIt sl) {
  sl
    ..registerLazySingleton<PersonalProfileRepository>(() => PersonalProfileRepositoryImpl(sl<ApiClient>()))
    ..registerLazySingleton(() => GetPersonalProfile(sl()))
    ..registerLazySingleton(() => UpdatePersonalProfile(sl()))
    ..registerFactory(() => PersonalProfileBloc(getProfile: sl(), updateProfile: sl()));
}
