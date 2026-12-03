import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import 'data/repositories/principal_ops_repository_impl.dart';
import 'domain/repositories/principal_ops_repository.dart';
import 'presentation/bloc/principal_approvals_bloc.dart';
import 'presentation/bloc/principal_dashboard_bloc.dart';
import 'presentation/bloc/principal_operations_bloc.dart';
import 'presentation/bloc/principal_reports_bloc.dart';

/// Đăng ký DI cho phân hệ Ban Giám hiệu (`principal_ops`).
void registerPrincipalOpsModule(GetIt sl) {
  sl
    ..registerLazySingleton<PrincipalOpsRepository>(() => PrincipalOpsRepositoryImpl(sl<ApiClient>()))
    ..registerFactory<PrincipalDashboardBloc>(() => PrincipalDashboardBloc(sl<PrincipalOpsRepository>()))
    ..registerFactory<PrincipalApprovalsBloc>(() => PrincipalApprovalsBloc(sl<PrincipalOpsRepository>()))
    ..registerFactory<PrincipalOperationsBloc>(() => PrincipalOperationsBloc(sl<PrincipalOpsRepository>()))
    ..registerFactory<PrincipalReportsBloc>(() => PrincipalReportsBloc(sl<PrincipalOpsRepository>()));
}
