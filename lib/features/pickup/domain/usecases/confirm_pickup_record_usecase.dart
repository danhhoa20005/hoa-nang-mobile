import 'package:equatable/equatable.dart';
import '../entities/pickup_record.dart';
import '../repositories/pickup_repository.dart';

/// Tham số đầu vào khi giáo viên xác nhận bàn giao trẻ cho [ConfirmPickupRecordUseCase].
class ConfirmPickupRecordParams extends Equatable {
  const ConfirmPickupRecordParams({
    required this.pickupId,
    this.confirmationNote = '',
    this.photoCompared = true,
    this.vehicleCompared = true,
  });

  /// Định danh bản ghi đón trẻ cần xác nhận bàn giao.
  final String pickupId;

  /// Ghi chú xác nhận lúc bàn giao trẻ.
  final String confirmationNote;

  /// Cờ xác nhận đã đối chiếu ảnh/nhận diện người đón.
  final bool photoCompared;

  /// Cờ xác nhận đã đối chiếu phương tiện/biển số xe.
  final bool vehicleCompared;

  @override
  List<Object?> get props => [
    pickupId,
    confirmationNote,
    photoCompared,
    vehicleCompared,
  ];
}

/// Tác vụ nghiệp vụ: Giáo viên xác nhận bàn giao đón trẻ (`PATCH /api/pickups/:id/confirm`).
class ConfirmPickupRecordUseCase {
  const ConfirmPickupRecordUseCase(this._repository);

  final PickupRepository _repository;

  /// Thực thi xác nhận bàn giao trẻ theo [params].
  Future<PickupRecord> call(ConfirmPickupRecordParams params) {
    return _repository.confirmPickupRecord(
      pickupId: params.pickupId,
      confirmationNote: params.confirmationNote.trim(),
      photoCompared: params.photoCompared,
      vehicleCompared: params.vehicleCompared,
    );
  }
}
