import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import 'data/repositories/staff_payroll_repository_impl.dart';
import 'domain/repositories/staff_payroll_repository.dart';
import 'domain/usecases/staff_payroll_usecases.dart';
import 'presentation/bloc/my_payroll_bloc.dart';
import 'presentation/bloc/staff_leave_form_bloc.dart';
import 'presentation/bloc/staff_leave_list_bloc.dart';

/// Đăng ký phụ thuộc của feature `staff_payroll`.
void registerStaffPayrollModule(GetIt sl) {
  sl
    ..registerLazySingleton<StaffPayrollRepository>(() => StaffPayrollRepositoryImpl(sl<ApiClient>()))
    ..registerLazySingleton(() => GetMyPayroll(sl()))
    ..registerLazySingleton(() => GetMyStaffLeaveRequests(sl()))
    ..registerLazySingleton(() => CreateStaffLeaveRequest(sl()))
    ..registerFactory(() => MyPayrollBloc(sl()))
    ..registerFactory(() => StaffLeaveListBloc(sl()))
    ..registerFactory(() => StaffLeaveFormBloc(getMyLeaveRequests: sl(), createLeaveRequest: sl()));
}
