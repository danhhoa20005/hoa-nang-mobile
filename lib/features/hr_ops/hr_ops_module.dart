import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import 'data/repositories/hr_ops_repository_impl.dart';
import 'domain/repositories/hr_ops_repository.dart';
import 'presentation/bloc/hr_attendance_bloc.dart';
import 'presentation/bloc/hr_directory_bloc.dart';
import 'presentation/bloc/hr_payroll_comms_bloc.dart';
import 'presentation/bloc/hr_staffing_bloc.dart';

/// Đăng ký DI cho feature `hr_ops` (Nhân sự, Phân công, Chấm công, Sinh trắc học & Lương).
void registerHrOpsModule(GetIt sl) {
  sl
    ..registerLazySingleton<HrOpsRepository>(() => HrOpsRepositoryImpl(sl<ApiClient>()))
    ..registerFactory<HrDirectoryBloc>(() => HrDirectoryBloc(sl<HrOpsRepository>()))
    ..registerFactory<HrStaffingBloc>(() => HrStaffingBloc(sl<HrOpsRepository>()))
    ..registerFactory<HrAttendanceBloc>(() => HrAttendanceBloc(sl<HrOpsRepository>()))
    ..registerFactory<HrPayrollCommsBloc>(() => HrPayrollCommsBloc(sl<HrOpsRepository>()));
}
