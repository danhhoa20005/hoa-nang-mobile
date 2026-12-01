import 'package:equatable/equatable.dart';

/// Người đón đã che một phần SĐT/CCCD từ `GET /pickups/students-search`.
class PickupMaskedPicker extends Equatable {
  const PickupMaskedPicker({
    required this.id,
    required this.fullName,
    this.relationship = '',
    this.phoneLast4 = '',
    this.identityCardLast4 = '',
    this.photoUrl,
    this.vehicleType = '',
    this.vehiclePlate = '',
  });

  final String id;
  final String fullName;
  final String relationship;
  final String phoneLast4;
  final String identityCardLast4;
  final String? photoUrl;
  final String vehicleType;
  final String vehiclePlate;

  @override
  List<Object?> get props => [
    id,
    fullName,
    relationship,
    phoneLast4,
    identityCardLast4,
    photoUrl,
    vehicleType,
    vehiclePlate,
  ];
}

/// Một kết quả học sinh từ `GET /pickups/students-search?search=&page=`.
class PickupStudentSearchItem extends Equatable {
  const PickupStudentSearchItem({
    required this.id,
    required this.fullName,
    this.studentCode = '',
    this.classroomId = '',
    this.className = '',
    this.emergencyContactName = '',
    this.emergencyContactRelation = '',
    this.emergencyPhoneLast4 = '',
    this.authorizedPickers = const [],
  });

  final String id;
  final String fullName;
  final String studentCode;
  final String classroomId;
  final String className;
  final String emergencyContactName;
  final String emergencyContactRelation;
  final String emergencyPhoneLast4;
  final List<PickupMaskedPicker> authorizedPickers;

  @override
  List<Object?> get props => [
    id,
    fullName,
    studentCode,
    classroomId,
    className,
    emergencyContactName,
    emergencyContactRelation,
    emergencyPhoneLast4,
    authorizedPickers,
  ];
}

/// Trang kết quả tìm học sinh đón trẻ (`pagination: { page, limit: 10, total, totalPages }`).
class PickupStudentSearchPage extends Equatable {
  const PickupStudentSearchPage({required this.items, this.page = 1, this.total = 0, this.totalPages = 1});

  final List<PickupStudentSearchItem> items;
  final int page;
  final int total;
  final int totalPages;

  @override
  List<Object?> get props => [items, page, total, totalPages];
}

/// Tham số tạo yêu cầu OTP đón hộ (`POST /pickups/pickup-otp`).
class RequestPickupOtpParams extends Equatable {
  const RequestPickupOtpParams({
    required this.studentId,
    required this.fullName,
    required this.phone,
    this.relationship = '',
    this.identityCardLast4 = '',
    this.vehicleType = '',
    this.vehiclePlate = '',
  });

  final String studentId;
  final String fullName;
  final String phone;
  final String relationship;
  final String identityCardLast4;
  final String vehicleType;
  final String vehiclePlate;

  @override
  List<Object?> get props => [studentId, fullName, phone, relationship, identityCardLast4, vehicleType, vehiclePlate];
}

/// Phản hồi sau khi gửi mã OTP tới phụ huynh (`201 POST /pickups/pickup-otp`).
///
/// SECURITY: Backend không bao giờ trả mã OTP về cho giáo viên; chỉ trả
/// `challengeId`, `expiresAt` (10 phút) và `phoneLast4`.
class PickupOtpChallenge extends Equatable {
  const PickupOtpChallenge({required this.challengeId, this.expiresAt, this.phoneLast4 = '', this.message = ''});

  final String challengeId;
  final DateTime? expiresAt;
  final String phoneLast4;
  final String message;

  @override
  List<Object?> get props => [challengeId, expiresAt, phoneLast4, message];
}
