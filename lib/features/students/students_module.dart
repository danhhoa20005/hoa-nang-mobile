import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import 'data/repositories/student_repository_impl.dart';
import 'domain/repositories/student_repository.dart';
import 'domain/usecases/student_usecases.dart';
import 'presentation/bloc/child_selector_bloc.dart';

void registerStudentsModule(GetIt sl) {
  sl
    ..registerLazySingleton<StudentRepository>(() => StudentRepositoryImpl(sl<ApiClient>()))
    ..registerLazySingleton(() => GetMyChildren(sl()))
    ..registerLazySingleton(() => GetClassStudents(sl()))
    ..registerLazySingleton(() => GetStudentDetail(sl()))
    ..registerFactory(() => ChildSelectorBloc(sl()));
}
