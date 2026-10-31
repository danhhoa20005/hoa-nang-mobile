import '../entities/timekeeping_record.dart';

/// Hợp đồng trừu tượng của kho dữ liệu Chấm công nội bộ (`timekeeping` — `P2-02`).
abstract interface class TimekeepingRepository {
  /// Tải lịch sử chấm công và đơn điều chỉnh của bản thân (`GET /api/timekeeping/me`).
  Future<MyTimekeepingOverview> getMyTimekeeping();

  /// Thực hiện chấm công thủ công trong ngày (`POST /api/timekeeping/check-in`).
  Future<StaffAttendanceRecord> manualCheckIn({String note = ''});

  /// Gửi đơn chấm công bù / điều chỉnh giờ công (`POST /api/timekeeping/corrections`).
  Future<TimekeepingCorrection> createCorrectionRequest({
    required String workDate,
    required String reason,
    String? requestedCheckInTime,
    String? requestedCheckOutTime,
  });
}
