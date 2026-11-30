import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/pickup_entities.dart';

/// Hợp đồng truy cập nghiệp vụ đón trả trẻ (phụ huynh & giáo viên).
///
/// SECURITY: mọi thao tác ghi (đăng ký, hủy, xác nhận bàn giao, bàn giao trực
/// tiếp, hoàn tác) không retry tự động và chỉ cập nhật UI sau khi server OK.
abstract interface class PickupRepository {
  Future<Result<List<PickupRecord>>> getPickups({
    required String studentId,
    String? pickupDate,
    Cancellation? cancellation,
  });

  Future<Result<PickupRecord>> createPickup(CreatePickupParams params);

  Future<Result<String?>> cancelPickup({required String pickupId, required String reason});

  Future<Result<PickupClassRoster>> getClassRoster({
    required String classroomId,
    required String pickupDate,
    Cancellation? cancellation,
  });

  Future<Result<String?>> confirmPickup(ConfirmPickupParams params);

  Future<Result<String?>> directHandover(DirectHandoverParams params);

  Future<Result<String?>> undoHandover({required String pickupId, required String reason});
}
