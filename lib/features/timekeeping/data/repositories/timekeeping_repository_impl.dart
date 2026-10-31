import '../../domain/entities/timekeeping_record.dart';
import '../../domain/repositories/timekeeping_repository.dart';
import '../datasources/timekeeping_remote_data_source.dart';

/// Triển khai [TimekeepingRepository] kết nối với [TimekeepingRemoteDataSource].
class TimekeepingRepositoryImpl implements TimekeepingRepository {
  const TimekeepingRepositoryImpl({required this.remoteDataSource});

  final TimekeepingRemoteDataSource remoteDataSource;

  @override
  Future<MyTimekeepingOverview> getMyTimekeeping() {
    return remoteDataSource.getMyTimekeeping();
  }

  @override
  Future<StaffAttendanceRecord> manualCheckIn({String note = ''}) {
    return remoteDataSource.manualCheckIn(note: note);
  }

  @override
  Future<TimekeepingCorrection> createCorrectionRequest({
    required String workDate,
    required String reason,
    String? requestedCheckInTime,
    String? requestedCheckOutTime,
  }) {
    return remoteDataSource.createCorrectionRequest(
      workDate: workDate,
      reason: reason,
      requestedCheckInTime: requestedCheckInTime,
      requestedCheckOutTime: requestedCheckOutTime,
    );
  }
}
