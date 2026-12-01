import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import '../auth/presentation/bloc/auth_bloc.dart';
import 'data/repositories/teacher_home_repository_impl.dart';
import 'domain/repositories/teacher_home_repository.dart';
import 'domain/usecases/teacher_home_usecases.dart';
import 'presentation/bloc/teacher_home_bloc.dart';

/// Đăng ký phụ thuộc của feature `teacher_home`.
void registerTeacherHomeModule(GetIt sl) {
  sl
    ..registerLazySingleton<TeacherHomeRepository>(() => TeacherHomeRepositoryImpl(sl<ApiClient>()))
    ..registerLazySingleton(() => GetTeacherUnreadNotifications(sl()))
    ..registerLazySingleton(() => GetTeacherClassOverview(sl()))
    ..registerLazySingleton(() => GetTeacherPickupOverview(sl()))
    ..registerLazySingleton(() => GetClassPendingLeaves(sl()))
    ..registerLazySingleton(() => GetClassDietaryAlerts(sl()))
    ..registerLazySingleton(() => GetTeacherOperationalAlerts(sl()))
    ..registerFactory(
      () => TeacherHomeBloc(
        getUnreadNotifications: sl(),
        getClassOverview: sl(),
        getPickupOverview: sl(),
        getPendingLeaves: sl(),
        getDietaryAlerts: sl(),
        getOperationalAlerts: sl(),
        isModuleEnabled: (module) => sl<AuthBloc>().state.session?.tenant.isModuleEnabled(module) ?? true,
      ),
    );
}
