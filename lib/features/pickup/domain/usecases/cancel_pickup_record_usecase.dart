import 'package:equatable/equatable.dart';
import '../entities/pickup_record.dart';
import '../repositories/pickup_repository.dart';

/// Tham số đầu vào khi hủy lịch đón trẻ cho [CancelPickupRecordUseCase].
class CancelPickupRecordParams extends Equatable {
  const CancelPickupRecordParams({required this.pickupId, this.reason = ''});

  /// Định danh bản ghi đón trẻ cần hủy (`status == 'scheduled'`).
  final String pickupId;

  /// Lý do hủy lịch đón (tùy chọn).
  final String reason;

  @override
  List<Object?> get props => [pickupId, reason];
}

/// Tác vụ nghiệp vụ: Phụ huynh hủy lịch đón trẻ (`PATCH /api/pickups/:id/cancel`).
class CancelPickupRecordUseCase {
  const CancelPickupRecordUseCase(this._repository);

  final PickupRepository _repository;

  /// Thực thi hủy bản ghi đón trẻ theo [params].
  Future<PickupRecord> call(CancelPickupRecordParams params) {
    return _repository.cancelPickupRecord(
      pickupId: params.pickupId,
      reason: params.reason.trim(),
    );
  }
}
