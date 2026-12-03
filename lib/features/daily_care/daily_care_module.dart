import 'package:get_it/get_it.dart';

import '../../core/formatting/formatters.dart';
import '../../core/network/api_client.dart';
import '../nutrition/domain/usecases/nutrition_usecases.dart';
import 'data/repositories/daily_care_repository_impl.dart';
import 'domain/repositories/daily_care_repository.dart';
import 'domain/usecases/daily_care_usecases.dart';
import 'presentation/bloc/parent_care_bloc.dart';
import 'presentation/bloc/student_daily_report_bloc.dart';
import 'presentation/bloc/teacher_care_bloc.dart';

/// Đăng ký phụ thuộc của feature `daily_care`.
void registerDailyCareModule(GetIt sl) {
  sl
    ..registerLazySingleton<DailyCareRepository>(() => DailyCareRepositoryImpl(sl<ApiClient>()))
    ..registerLazySingleton(() => GetClassCareReports(sl()))
    ..registerLazySingleton(() => GetStudentDailyReports(sl()))
    ..registerLazySingleton(() => SaveClassCareReport(sl(), today: SchoolTime.todayKey))
    ..registerLazySingleton(() => SaveStudentDailyReport(sl()))
    ..registerFactory(() => ParentCareBloc(getClassReports: sl(), getDailyReports: sl()))
    ..registerFactory(
      () => TeacherCareBloc(
        getReports: sl(),
        saveReport: sl(),
        getStudents: sl(),
        getDietaryAlerts: sl<GetClassroomDietaryAlerts>(),
      ),
    )
    ..registerFactory(() => StudentDailyReportBloc(getReports: sl(), saveReport: sl()));
}
