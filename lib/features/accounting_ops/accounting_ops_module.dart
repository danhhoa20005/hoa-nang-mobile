import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import '../../core/storage/pending_write_marker_tracker.dart';
import 'data/repositories/accounting_detail_repository_impl.dart';
import 'data/repositories/accounting_ops_repository_impl.dart';
import 'domain/repositories/accounting_detail_repository.dart';
import 'domain/repositories/accounting_ops_repository.dart';
import 'presentation/bloc/accountant_cashbook_bloc.dart';
import 'presentation/bloc/accountant_expenses_bloc.dart';
import 'presentation/bloc/accountant_invoice_detail_bloc.dart';
import 'presentation/bloc/accountant_overview_bloc.dart';
import 'presentation/bloc/accountant_pending_queue_bloc.dart';
import 'presentation/bloc/accountant_quick_report_bloc.dart';
import 'presentation/bloc/accountant_tuition_bloc.dart';

/// Đăng ký DI cho feature `accounting_ops` (Kế toán tài chính & Bảng lương).
void registerAccountingOpsModule(GetIt sl) {
  sl
    ..registerLazySingleton<AccountingOpsRepository>(() => AccountingOpsRepositoryImpl(sl<ApiClient>()))
    ..registerLazySingleton<AccountingDetailRepository>(() => AccountingDetailRepositoryImpl(sl<ApiClient>()))
    ..registerFactory<AccountantOverviewBloc>(() => AccountantOverviewBloc(sl<AccountingOpsRepository>()))
    ..registerFactory<AccountantTuitionBloc>(
      () => AccountantTuitionBloc(
        sl<AccountingOpsRepository>(),
        pendingWriteTracker: sl.isRegistered<ScopedPendingWriteTracker>() ? sl<ScopedPendingWriteTracker>() : null,
      ),
    )
    ..registerFactory<AccountantExpensesBloc>(
      () => AccountantExpensesBloc(
        sl<AccountingOpsRepository>(),
        pendingWriteTracker: sl.isRegistered<ScopedPendingWriteTracker>() ? sl<ScopedPendingWriteTracker>() : null,
      ),
    )
    ..registerFactory<AccountantCashbookBloc>(() => AccountantCashbookBloc(sl<AccountingOpsRepository>()))
    ..registerFactory<AccountantInvoiceDetailBloc>(
      () => AccountantInvoiceDetailBloc(sl<AccountingOpsRepository>(), sl<AccountingDetailRepository>()),
    )
    ..registerFactory<AccountantPendingQueueBloc>(() => AccountantPendingQueueBloc(sl<AccountingOpsRepository>()))
    ..registerFactory<AccountantQuickReportBloc>(
      () => AccountantQuickReportBloc(sl<AccountingOpsRepository>(), sl<AccountingDetailRepository>()),
    );
}
