import 'package:equatable/equatable.dart';

import 'guard_pickup_entities.dart';

export 'guard_pickup_entities.dart';

/// Lớp học hoạt động dùng riêng cho luồng trả trẻ (`GET /pickups/classrooms`).
///
/// SECURITY: Bảo vệ không bao giờ gọi `GET /classrooms` (403).
class GuardClassroom extends Equatable {
  const GuardClassroom({required this.id, required this.name, this.campus = '', this.ageGroup = ''});

  final String id;
  final String name;
  final String campus;
  final String ageGroup;

  @override
  List<Object?> get props => [id, name, campus, ageGroup];
}

/// Người đón đã che một phần SĐT/CCCD từ `GET /guard/students` hoặc `/pickups/students-search`.
class GuardMaskedPicker extends Equatable {
  const GuardMaskedPicker({
    required this.id,
    required this.fullName,
    this.relationship = '',
    this.phoneLast4 = '',
    this.identityCardLast4 = '',
    this.photoUrl = '',
    this.vehicleType = '',
    this.vehiclePlate = '',
  });

  final String id;
  final String fullName;
  final String relationship;
  final String phoneLast4;
  final String identityCardLast4;
  final String photoUrl;
  final String vehicleType;
  final String vehiclePlate;

  bool get hasPhoto => photoUrl.trim().isNotEmpty;
  bool get hasVehiclePlate => vehiclePlate.trim().isNotEmpty;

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

/// Hồ sơ học sinh rút gọn tại cổng (`GET /guard/students`, `GET /pickups/students-search`).
class GuardStudentSummary extends Equatable {
  const GuardStudentSummary({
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
  final List<GuardMaskedPicker> authorizedPickers;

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

/// Một lượt qua cổng học sinh (`GET /guard/gate-events`).
class GuardGateEvent extends Equatable {
  const GuardGateEvent({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.gateDate,
    required this.direction,
    this.studentCode = '',
    this.className = '',
    this.occurredAt,
    this.method = 'manual',
    this.note = '',
    this.recordedByName = '',
  });

  final String id;
  final String studentId;
  final String studentName;
  final String studentCode;
  final String className;
  final String gateDate;
  final String direction;
  final DateTime? occurredAt;
  final String method;
  final String note;
  final String recordedByName;

  bool get isArrival => direction == 'arrival';
  bool get isDeparture => direction == 'departure';

  @override
  List<Object?> get props => [
    id,
    studentId,
    studentName,
    studentCode,
    className,
    gateDate,
    direction,
    occurredAt,
    method,
    note,
    recordedByName,
  ];
}

/// Kết quả giải mã QR tại cổng (`POST /guard/qr/resolve`).
class GuardQrResolveResult extends Equatable {
  const GuardQrResolveResult({
    required this.type,
    this.pickup,
    this.studentId = '',
    this.studentName = '',
    this.studentCode = '',
    this.className = '',
    this.gateStatus = 'not_recorded',
  });

  /// `'pickup'` hoặc `'student'`.
  final String type;
  final GuardPickupRecord? pickup;
  final String studentId;
  final String studentName;
  final String studentCode;
  final String className;
  final String gateStatus;

  bool get isPickup => type == 'pickup' && pickup != null;
  bool get isStudent => type == 'student' && studentId.isNotEmpty;

  @override
  List<Object?> get props => [type, pickup, studentId, studentName, studentCode, className, gateStatus];
}

/// Phản hồi sau khi gửi mã OTP đón hộ cho phụ huynh (`POST /pickups/pickup-otp`).
class GuardPickupOtpChallenge extends Equatable {
  const GuardPickupOtpChallenge({required this.challengeId, this.expiresAt, this.phoneLast4 = '', this.message = ''});

  final String challengeId;
  final DateTime? expiresAt;
  final String phoneLast4;
  final String message;

  @override
  List<Object?> get props => [challengeId, expiresAt, phoneLast4, message];
}
