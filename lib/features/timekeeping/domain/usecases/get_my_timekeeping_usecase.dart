import '../entities/timekeeping_record.dart';
import '../repositories/timekeeping_repository.dart';

/// Tác vụ nghiệp vụ: Tải bảng chấm công và đơn điều chỉnh cá nhân (`GET /api/timekeeping/me`).
class GetMyTimekeepingUseCase {
  const GetMyTimekeepingUseCase(this._repository);

  final TimekeepingRepository _repository;

  Future<MyTimekeepingOverview> call() {
    return _repository.getMyTimekeeping();
  }
}
