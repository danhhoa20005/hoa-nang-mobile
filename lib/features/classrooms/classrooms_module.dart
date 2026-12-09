import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import 'data/repositories/classroom_repository_impl.dart';
import 'domain/repositories/classroom_repository.dart';
import 'presentation/bloc/class_selector_bloc.dart';
import 'presentation/bloc/class_students_bloc.dart';
import 'presentation/bloc/student_detail_bloc.dart';
import 'presentation/bloc/student_monthly_attendance_bloc.dart';
import 'presentation/bloc/teacher_student_form_bloc.dart';

void registerClassroomsModule(GetIt sl) {
  sl
    ..registerLazySingleton<ClassroomRepository>(() => ClassroomRepositoryImpl(sl<ApiClient>()))
    ..registerLazySingleton(() => GetMyClassrooms(sl()))
    ..registerLazySingleton(() => GetClassroomDietaryAlertMap(sl()))
    ..registerFactory(() => ClassSelectorBloc(sl()))
    ..registerFactory(() => ClassStudentsBloc(getClassStudents: sl(), getClassAttendance: sl(), getDietaryAlerts: sl()))
    ..registerFactory(
      () => StudentDetailBloc(
        getStudentDetail: sl(),
        getStudentAttendance: sl(),
        getTransferHistory: sl(),
        upsertGrowthRecord: sl(),
        deleteGrowthRecord: sl(),
        addVaccination: sl(),
        deleteVaccination: sl(),
      ),
    )
    ..registerFactory(
      () => TeacherStudentFormBloc(
        createStudent: sl(),
        updateStudent: sl(),
        getStudentDetail: sl(),
        getClassStudents: sl(),
      ),
    )
    ..registerFactory(() => StudentMonthlyAttendanceBloc(getStudentAttendance: sl()));
}
