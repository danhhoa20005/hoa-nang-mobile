import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import 'data/repositories/accounting_ops_repository_impl.dart';
import 'domain/repositories/accounting_ops_repository.dart';
import 'presentation/bloc/accountant_cashbook_bloc.dart';
import 'presentation/bloc/accountant_expenses_bloc.dart';
import 'presentation/bloc/accountant_overview_bloc.dart';
import 'presentation/bloc/accountant_tuition_bloc.dart';

/// Đăng ký DI cho feature `accounting_ops` (Kế toán tài chính & Bảng lương).
void registerAccountingOpsModule(GetIt sl) {
  sl
    ..registerLazySingleton<AccountingOpsRepository>(() => AccountingOpsRepositoryImpl(sl<ApiClient>()))
    ..registerFactory<AccountantOverviewBloc>(() => AccountantOverviewBloc(sl<AccountingOpsRepository>()))
    ..registerFactory<AccountantTuitionBloc>(() => AccountantTuitionBloc(sl<AccountingOpsRepository>()))
    ..registerFactory<AccountantExpensesBloc>(() => AccountantExpensesBloc(sl<AccountingOpsRepository>()))
    ..registerFactory<AccountantCashbookBloc>(() => AccountantCashbookBloc(sl<AccountingOpsRepository>()));
}
