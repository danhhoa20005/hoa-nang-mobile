import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import '../auth/presentation/bloc/auth_bloc.dart';
import 'data/repositories/parent_home_repository_impl.dart';
import 'domain/repositories/parent_home_repository.dart';
import 'domain/usecases/parent_home_usecases.dart';
import 'presentation/bloc/parent_home_bloc.dart';

/// Đăng ký phụ thuộc của feature `parent_home`.
void registerParentHomeModule(GetIt sl) {
  sl
    ..registerLazySingleton<ParentHomeRepository>(() => ParentHomeRepositoryImpl(sl<ApiClient>()))
    ..registerLazySingleton(() => GetUnreadNotifications(sl()))
    ..registerLazySingleton(() => GetTodayAttendance(sl()))
    ..registerLazySingleton(() => GetTodayCareReport(sl()))
    ..registerLazySingleton(() => GetTodayMenu(sl()))
    ..registerLazySingleton(() => GetTuitionDue(sl()))
    ..registerLazySingleton(() => GetRecentAnnouncements(sl()))
    ..registerFactory(
      () => ParentHomeBloc(
        getUnreadNotifications: sl(),
        getTodayAttendance: sl(),
        getTodayCareReport: sl(),
        getTodayMenu: sl(),
        getTuitionDue: sl(),
        getRecentAnnouncements: sl(),
        isModuleEnabled: (module) => sl<AuthBloc>().state.session?.tenant.isModuleEnabled(module) ?? true,
      ),
    );
}
