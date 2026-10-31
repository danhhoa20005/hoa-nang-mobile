import '../entities/guard_dashboard.dart';
import '../repositories/guard_repository.dart';

/// Tác vụ nghiệp vụ: Tải tổng quan trực cổng của Bảo vệ (`GET /api/guard/dashboard`).
class GetGuardDashboardUseCase {
  const GetGuardDashboardUseCase(this._repository);

  final GuardRepository _repository;

  Future<GuardDashboardData> call({String? date}) {
    return _repository.getDashboard(date: date);
  }
}
