import 'package:equatable/equatable.dart';
import '../entities/pickup_record.dart';
import '../repositories/pickup_repository.dart';

/// Tham số truy vấn danh sách lịch đón trẻ cho [GetPickupRecordsUseCase].
class GetPickupRecordsParams extends Equatable {
  const GetPickupRecordsParams({
    this.pickupDate,
    this.studentId,
    this.classroomId,
  });

  /// Ngày đón trẻ dạng `YYYY-MM-DD`.
  final String? pickupDate;

  /// Mã định danh học sinh (khi Phụ huynh lọc theo con).
  final String? studentId;

  /// Mã định danh lớp học (khi Giáo viên lọc theo lớp).
  final String? classroomId;

  @override
  List<Object?> get props => [pickupDate, studentId, classroomId];
}

/// Tác vụ nghiệp vụ: Tải danh sách lịch đón trẻ (`GET /api/pickups`).
class GetPickupRecordsUseCase {
  const GetPickupRecordsUseCase(this._repository);

  final PickupRepository _repository;

  /// Thực thi truy vấn danh sách lịch đón theo [params].
  Future<List<PickupRecord>> call([
    GetPickupRecordsParams params = const GetPickupRecordsParams(),
  ]) {
    return _repository.getPickupRecords(
      pickupDate: params.pickupDate,
      studentId: params.studentId,
      classroomId: params.classroomId,
    );
  }
}
