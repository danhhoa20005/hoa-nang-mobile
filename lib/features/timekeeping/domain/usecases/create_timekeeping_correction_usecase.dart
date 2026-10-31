import 'package:equatable/equatable.dart';
import '../entities/timekeeping_record.dart';
import '../repositories/timekeeping_repository.dart';

/// Tham số gửi đơn điều chỉnh chấm công [CreateTimekeepingCorrectionUseCase].
class CreateTimekeepingCorrectionParams extends Equatable {
  const CreateTimekeepingCorrectionParams({
    required this.workDate,
    required this.reason,
    this.requestedCheckInTime,
    this.requestedCheckOutTime,
  });

  final String workDate;
  final String reason;
  final String? requestedCheckInTime;
  final String? requestedCheckOutTime;

  @override
  List<Object?> get props => [
    workDate,
    reason,
    requestedCheckInTime,
    requestedCheckOutTime,
  ];
}

/// Tác vụ nghiệp vụ: Gửi đơn chấm công bù / điều chỉnh giờ công (`POST /api/timekeeping/corrections`).
class CreateTimekeepingCorrectionUseCase {
  const CreateTimekeepingCorrectionUseCase(this._repository);

  final TimekeepingRepository _repository;

  Future<TimekeepingCorrection> call(CreateTimekeepingCorrectionParams params) {
    return _repository.createCorrectionRequest(
      workDate: params.workDate,
      reason: params.reason,
      requestedCheckInTime: params.requestedCheckInTime,
      requestedCheckOutTime: params.requestedCheckOutTime,
    );
  }
}
