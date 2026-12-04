import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import '../auth/presentation/bloc/auth_bloc.dart';
import 'data/repositories/teacher_home_repository_impl.dart';
import 'domain/repositories/teacher_home_repository.dart';
import 'presentation/bloc/teacher_home_bloc.dart';

/// Đăng ký phụ thuộc của feature `teacher_home`.
void registerTeacherHomeModule(GetIt sl) {
  sl
    ..registerLazySingleton<TeacherHomeRepository>(() => TeacherHomeRepositoryImpl(sl<ApiClient>()))
    ..registerFactory(
      () => TeacherHomeBloc(
        repository: sl<TeacherHomeRepository>(),
        isModuleEnabled: (module) => sl<AuthBloc>().state.session?.tenant.isModuleEnabled(module) ?? false,
      ),
    );
}
