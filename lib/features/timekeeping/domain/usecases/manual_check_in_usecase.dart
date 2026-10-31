import '../entities/timekeeping_record.dart';
import '../repositories/timekeeping_repository.dart';

/// Tác vụ nghiệp vụ: Chấm công vào ca làm việc (`POST /api/timekeeping/check-in`).
class ManualCheckInUseCase {
  const ManualCheckInUseCase(this._repository);

  final TimekeepingRepository _repository;

  Future<StaffAttendanceRecord> call({String note = ''}) {
    return _repository.manualCheckIn(note: note);
  }
}
