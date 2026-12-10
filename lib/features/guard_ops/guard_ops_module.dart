import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import '../../core/storage/pending_write_marker_tracker.dart';
import 'data/repositories/guard_ops_repository_impl.dart';
import 'domain/repositories/guard_ops_repository.dart';
import 'presentation/bloc/guard_dashboard_bloc.dart';
import 'presentation/bloc/guard_gate_log_bloc.dart';
import 'presentation/bloc/guard_gate_pickup_bloc.dart';
import 'presentation/bloc/guard_logs_bloc.dart';
import 'presentation/bloc/guard_quick_search_bloc.dart';
import 'presentation/bloc/guard_safety_bloc.dart';

/// Đăng ký DI cho phân hệ Bảo vệ cổng & Nhân viên hỗ trợ (`guard_ops`).
void registerGuardOpsModule(GetIt sl) {
  sl
    ..registerLazySingleton<GuardOpsRepository>(() => GuardOpsRepositoryImpl(sl<ApiClient>()))
    ..registerFactory<GuardDashboardBloc>(() => GuardDashboardBloc(sl<GuardOpsRepository>()))
    ..registerFactory<GuardGatePickupBloc>(
      () => GuardGatePickupBloc(
        sl<GuardOpsRepository>(),
        pendingWriteTracker: sl.isRegistered<ScopedPendingWriteTracker>() ? sl<ScopedPendingWriteTracker>() : null,
      ),
    )
    ..registerFactory<GuardGateLogBloc>(() => GuardGateLogBloc(sl<GuardOpsRepository>()))
    ..registerFactory<GuardQuickSearchBloc>(() => GuardQuickSearchBloc(sl<GuardOpsRepository>()))
    ..registerFactory<GuardLogsBloc>(() => GuardLogsBloc(sl<GuardOpsRepository>()))
    ..registerFactory<GuardSafetyBloc>(() => GuardSafetyBloc(sl<GuardOpsRepository>()));
}
