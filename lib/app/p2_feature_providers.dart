import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/network/api_client.dart';
import '../features/guard/data/datasources/guard_remote_data_source.dart';
import '../features/guard/data/repositories/guard_repository_impl.dart';
import '../features/guard/domain/usecases/checkout_guard_visitor_usecase.dart';
import '../features/guard/domain/usecases/create_guard_visitor_usecase.dart';
import '../features/guard/domain/usecases/create_security_incident_usecase.dart';
import '../features/guard/domain/usecases/get_guard_dashboard_usecase.dart';
import '../features/guard/domain/usecases/get_guard_visitors_usecase.dart';
import '../features/guard/domain/usecases/get_security_incidents_usecase.dart';
import '../features/nutrition/data/datasources/nutrition_remote_data_source.dart';
import '../features/nutrition/data/repositories/nutrition_repository_impl.dart';
import '../features/nutrition/domain/usecases/get_classroom_dietary_alerts_usecase.dart';
import '../features/nutrition/domain/usecases/get_menu_detail_usecase.dart';
import '../features/nutrition/domain/usecases/get_weekly_menus_usecase.dart';
import '../features/staff_hr/data/datasources/staff_hr_remote_data_source.dart';
import '../features/staff_hr/data/repositories/staff_hr_repository_impl.dart';
import '../features/staff_hr/domain/usecases/create_staff_leave_request_usecase.dart';
import '../features/staff_hr/domain/usecases/get_my_payroll_usecase.dart';
import '../features/staff_hr/domain/usecases/get_my_staff_leave_requests_usecase.dart';
import '../features/timekeeping/data/datasources/timekeeping_remote_data_source.dart';
import '../features/timekeeping/data/repositories/timekeeping_repository_impl.dart';
import '../features/timekeeping/domain/usecases/create_timekeeping_correction_usecase.dart';
import '../features/timekeeping/domain/usecases/get_my_timekeeping_usecase.dart';
import '../features/timekeeping/domain/usecases/manual_check_in_usecase.dart';

/// Nhóm khởi tạo các `RepositoryProvider` cho các phân hệ mở rộng giai đoạn P2 & P3
/// (`guard`, `timekeeping`, `nutrition`, `staff_hr`) nhằm giữ `AppDependencies` ngắn gọn.
abstract final class P2FeatureProviders {
  static List<RepositoryProvider<dynamic>> build(ApiClient apiClient) {
    final guardRepo = GuardRepositoryImpl(
      remoteDataSource: GuardRemoteDataSourceImpl(apiClient),
    );
    final timekeepingRepo = TimekeepingRepositoryImpl(
      remoteDataSource: TimekeepingRemoteDataSourceImpl(apiClient),
    );
    final nutritionRepo = NutritionRepositoryImpl(
      remoteDataSource: NutritionRemoteDataSourceImpl(apiClient),
    );
    final staffHrRepo = StaffHrRepositoryImpl(
      remoteDataSource: StaffHrRemoteDataSourceImpl(apiClient),
    );

    final providers = [
      RepositoryProvider.value(value: GetGuardDashboardUseCase(guardRepo)),
      RepositoryProvider.value(value: GetGuardVisitorsUseCase(guardRepo)),
      RepositoryProvider.value(value: CreateGuardVisitorUseCase(guardRepo)),
      RepositoryProvider.value(value: CheckoutGuardVisitorUseCase(guardRepo)),
      RepositoryProvider.value(value: GetSecurityIncidentsUseCase(guardRepo)),
      RepositoryProvider.value(value: CreateSecurityIncidentUseCase(guardRepo)),
      RepositoryProvider.value(value: GetMyTimekeepingUseCase(timekeepingRepo)),
      RepositoryProvider.value(value: ManualCheckInUseCase(timekeepingRepo)),
      RepositoryProvider.value(
        value: CreateTimekeepingCorrectionUseCase(timekeepingRepo),
      ),
      RepositoryProvider.value(value: GetWeeklyMenusUseCase(nutritionRepo)),
      RepositoryProvider.value(value: GetMenuDetailUseCase(nutritionRepo)),
      RepositoryProvider.value(
        value: GetClassroomDietaryAlertsUseCase(nutritionRepo),
      ),
      RepositoryProvider.value(
        value: GetMyStaffLeaveRequestsUseCase(staffHrRepo),
      ),
      RepositoryProvider.value(
        value: CreateStaffLeaveRequestUseCase(staffHrRepo),
      ),
      RepositoryProvider.value(value: GetMyPayrollUseCase(staffHrRepo)),
    ];
    return providers;
  }
}
