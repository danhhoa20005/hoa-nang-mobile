import 'package:equatable/equatable.dart';
import '../entities/pickup_record.dart';
import '../repositories/pickup_repository.dart';

/// Tham số đầu vào khi tạo lịch đón trẻ mới cho [CreatePickupRecordUseCase].
class CreatePickupRecordParams extends Equatable {
  const CreatePickupRecordParams({
    required this.studentId,
    required this.pickerId,
    required this.pickupDate,
    this.expectedPickupTime = '',
    this.note = '',
  });

  /// Định danh học sinh cần đăng ký đón.
  final String studentId;

  /// Định danh người được ủy quyền đón (`authorizedPickers[i].id`).
  final String pickerId;

  /// Ngày đón định dạng `YYYY-MM-DD`.
  final String pickupDate;

  /// Giờ đón dự kiến định dạng `HH:mm` (có thể để trống).
  final String expectedPickupTime;

  /// Ghi chú dặn dò thêm của phụ huynh (nếu có).
  final String note;

  @override
  List<Object?> get props => [
    studentId,
    pickerId,
    pickupDate,
    expectedPickupTime,
    note,
  ];
}

/// Tác vụ nghiệp vụ: Phụ huynh đăng ký lịch đón trẻ (`POST /api/pickups`).
class CreatePickupRecordUseCase {
  const CreatePickupRecordUseCase(this._repository);

  final PickupRepository _repository;

  /// Thực thi tạo bản ghi đón trẻ mới trên máy chủ.
  Future<PickupRecord> call(CreatePickupRecordParams params) {
    return _repository.createPickupRecord(
      studentId: params.studentId,
      pickerId: params.pickerId,
      pickupDate: params.pickupDate,
      expectedPickupTime: params.expectedPickupTime.trim(),
      note: params.note.trim(),
    );
  }
}
