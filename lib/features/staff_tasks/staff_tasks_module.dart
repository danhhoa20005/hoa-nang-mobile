import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import 'data/repositories/staff_tasks_repository_impl.dart';
import 'domain/repositories/staff_tasks_repository.dart';
import 'presentation/bloc/staff_tasks_bloc.dart';

/// Đăng ký DI cho feature `staff_tasks` (nhiệm vụ giao việc từ Ban Giám hiệu).
void registerStaffTasksModule(GetIt sl) {
  sl
    ..registerLazySingleton<StaffTasksRepository>(() => StaffTasksRepositoryImpl(sl<ApiClient>()))
    ..registerFactory<StaffTasksBloc>(() => StaffTasksBloc(sl<StaffTasksRepository>()));
}
