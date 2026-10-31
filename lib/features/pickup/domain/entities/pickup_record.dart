import 'package:equatable/equatable.dart';

/// Thực thể thông tin người đón được ủy quyền dùng để chọn khi đăng ký đón trẻ.
class PickupPickerCandidate extends Equatable {
  const PickupPickerCandidate({
    required this.id,
    required this.fullName,
    this.phone = '',
    this.relationship = '',
    this.vehiclePlate = '',
  });

  /// Định danh người đón (`_id` trong `authorizedPickers` của hồ sơ học sinh).
  final String id;

  /// Họ và tên người được ủy quyền đón trẻ.
  final String fullName;

  /// Số điện thoại liên hệ của người đón.
  final String phone;

  /// Mối quan hệ với học sinh (Bố, Mẹ, Ông, Bà...).
  final String relationship;

  /// Biển số xe đăng ký (nếu có).
  final String vehiclePlate;

  @override
  List<Object?> get props => [id, fullName, phone, relationship, vehiclePlate];
}

/// Thực thể bản ghi đăng ký đón trẻ tại trường Mầm non Hoa Nắng.
class PickupRecord extends Equatable {
  const PickupRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    this.classroomId = '',
    this.className = '',
    required this.pickupDate,
    this.expectedPickupTime = '',
    this.status = 'scheduled',
    this.pickerId = '',
    required this.pickerFullName,
    this.pickerPhone = '',
    this.pickerRelationship = '',
    this.vehiclePlate = '',
    this.note = '',
    this.pickupQrPayload = '',
    this.confirmedByName = '',
    this.confirmedAt,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String classroomId;
  final String className;
  final String pickupDate;
  final String expectedPickupTime;
  final String status;
  final String pickerId;
  final String pickerFullName;
  final String pickerPhone;
  final String pickerRelationship;
  final String vehiclePlate;
  final String note;
  final String pickupQrPayload;
  final String confirmedByName;
  final DateTime? confirmedAt;

  /// Kiểm tra lịch đón có đang ở trạng thái chờ đón (`scheduled`) hay không.
  bool get isScheduled => status == 'scheduled';

  /// Nhãn tiếng Việt hiển thị trạng thái lịch đón trẻ.
  String get statusLabel {
    switch (status) {
      case 'scheduled':
        return 'Đã lên lịch';
      case 'confirmed':
        return 'Đã bàn giao';
      case 'cancelled':
        return 'Đã hủy';
      case 'expired':
        return 'Hết hạn';
      default:
        return status;
    }
  }

  @override
  List<Object?> get props => [
    id,
    studentId,
    studentName,
    classroomId,
    className,
    pickupDate,
    expectedPickupTime,
    status,
    pickerId,
    pickerFullName,
    pickerPhone,
    pickerRelationship,
    vehiclePlate,
    note,
    pickupQrPayload,
    confirmedByName,
    confirmedAt,
  ];
}
