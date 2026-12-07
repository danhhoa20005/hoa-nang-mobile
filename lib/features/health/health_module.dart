import 'package:get_it/get_it.dart';

import '../auth/presentation/bloc/auth_bloc.dart';
import '../daily_care/domain/usecases/daily_care_usecases.dart';
import '../students/domain/usecases/student_usecases.dart';
import 'presentation/bloc/student_health_bloc.dart';

/// Đăng ký phụ thuộc của feature `health`.
void registerHealthModule(GetIt sl) {
  sl.registerFactory(
    () => StudentHealthBloc(
      sl<GetStudentDetail>(),
      getTransferHistory: sl<GetStudentTransferHistory>(),
      getDailyReports: sl<GetStudentDailyReports>(),
      isModuleEnabled: (module) => sl<AuthBloc>().state.session?.tenant.isModuleEnabled(module) ?? true,
    ),
  );
}
