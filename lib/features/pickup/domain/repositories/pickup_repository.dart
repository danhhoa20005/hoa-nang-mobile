import '../entities/pickup_record.dart';

/// Hợp đồng kho dữ liệu nghiệp vụ Đón trẻ (`pickup`).
///
/// Tuân thủ hợp đồng API từ `/api/pickups` trên nhánh `feature/teacher-student-import`.
abstract interface class PickupRepository {
  /// Tải danh sách bản ghi đón trẻ theo bộ lọc tùy chọn (`GET /api/pickups`).
  Future<List<PickupRecord>> getPickupRecords({
    String? pickupDate,
    String? studentId,
    String? classroomId,
  });

  /// Phụ huynh tạo mới lịch đón trẻ (`POST /api/pickups`).
  Future<PickupRecord> createPickupRecord({
    required String studentId,
    required String pickerId,
    required String pickupDate,
    String expectedPickupTime = '',
    String note = '',
  });

  /// Phụ huynh hủy lịch đón đang ở trạng thái `scheduled` (`PATCH /api/pickups/:id/cancel`).
  Future<PickupRecord> cancelPickupRecord({
    required String pickupId,
    String reason = '',
  });

  /// Giáo viên xác nhận đã bàn giao trẻ cho người đón (`PATCH /api/pickups/:id/confirm`).
  Future<PickupRecord> confirmPickupRecord({
    required String pickupId,
    String confirmationNote = '',
    bool photoCompared = true,
    bool vehicleCompared = true,
  });
}
