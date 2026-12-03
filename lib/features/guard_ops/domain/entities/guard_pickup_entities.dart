import 'package:equatable/equatable.dart';

/// Thông tin người đón gắn trên lịch đón (`PickupRecord.picker`).
class GuardPickupPicker extends Equatable {
  const GuardPickupPicker({
    this.pickerId = '',
    this.fullName = '',
    this.phone = '',
    this.relationship = '',
    this.identityCardLast4 = '',
    this.photoUrl = '',
    this.vehicleType = '',
    this.vehiclePlate = '',
  });

  final String pickerId;
  final String fullName;
  final String phone;
  final String relationship;
  final String identityCardLast4;
  final String photoUrl;
  final String vehicleType;
  final String vehiclePlate;

  /// Backend bắt buộc `photoCompared: true` khi `photoURL` khác rỗng (`pickupController.js:765`).
  bool get requiresPhotoComparison => photoUrl.trim().isNotEmpty;

  /// Backend bắt buộc `vehicleCompared: true` khi `vehiclePlate` khác rỗng (`pickupController.js:766`).
  bool get requiresVehicleComparison => vehiclePlate.trim().isNotEmpty;

  @override
  List<Object?> get props => [
    pickerId,
    fullName,
    phone,
    relationship,
    identityCardLast4,
    photoUrl,
    vehicleType,
    vehiclePlate,
  ];
}

/// Bản ghi lịch đón / bàn giao trẻ (`GET /pickups`, `PATCH /pickups/:id/confirm`).
class GuardPickupRecord extends Equatable {
  const GuardPickupRecord({
    required this.id,
    required this.studentId,
    required this.pickupDate,
    required this.picker,
    required this.status,
    this.studentName = '',
    this.classroomId = '',
    this.className = '',
    this.expectedPickupTime = '',
    this.authorizationMethod = 'registered',
    this.note = '',
    this.confirmedByName = '',
    this.confirmedAt,
    this.isStudentAbsent = false,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String classroomId;
  final String className;
  final String pickupDate;
  final String expectedPickupTime;
  final GuardPickupPicker picker;
  final String authorizationMethod;
  final String status;
  final String note;
  final String confirmedByName;
  final DateTime? confirmedAt;
  final bool isStudentAbsent;

  bool get isScheduled => status == 'scheduled';
  bool get isConfirmed => status == 'confirmed';
  bool get isOtp => authorizationMethod == 'otp';

  /// Trường hợp cần bảo vệ xác minh kỹ (OTP / ảnh / biển số / bé đang điểm danh vắng).
  bool get requiresExtraVerification =>
      isOtp || picker.requiresPhotoComparison || picker.requiresVehicleComparison || isStudentAbsent;

  @override
  List<Object?> get props => [
    id,
    studentId,
    studentName,
    classroomId,
    className,
    pickupDate,
    expectedPickupTime,
    picker,
    authorizationMethod,
    status,
    note,
    confirmedByName,
    confirmedAt,
    isStudentAbsent,
  ];
}

/// Gợi ý người đón trong danh sách trả trẻ theo lớp (`roster[].pickerOptions`).
class GuardPickerOption extends Equatable {
  const GuardPickerOption({
    required this.key,
    required this.fullName,
    this.pickerId = '',
    this.phone = '',
    this.relationship = '',
    this.photoUrl = '',
    this.vehicleType = '',
    this.vehiclePlate = '',
  });

  final String key;
  final String pickerId;
  final String fullName;
  final String phone;
  final String relationship;
  final String photoUrl;
  final String vehicleType;
  final String vehiclePlate;

  bool get requiresPhotoComparison => photoUrl.trim().isNotEmpty;
  bool get requiresVehicleComparison => vehiclePlate.trim().isNotEmpty;

  @override
  List<Object?> get props => [key, pickerId, fullName, phone, relationship, photoUrl, vehicleType, vehiclePlate];
}

/// Một học sinh trên roster đón trả lớp (`GET /pickups/class-roster/:classroomId`).
class GuardPickupRosterItem extends Equatable {
  const GuardPickupRosterItem({
    required this.studentId,
    required this.fullName,
    this.studentCode = '',
    this.className = '',
    this.attendanceStatus = 'unmarked',
    this.isPresentToday = false,
    this.pickerOptions = const [],
    this.scheduledPickup,
    this.confirmedPickupId,
    this.departed = false,
    this.departedAt,
    this.departedPickerName = '',
    this.departedRelationship = '',
    this.departedConfirmedBy = '',
  });

  final String studentId;
  final String studentCode;
  final String fullName;
  final String className;
  final String attendanceStatus;
  final bool isPresentToday;
  final List<GuardPickerOption> pickerOptions;
  final GuardPickupRecord? scheduledPickup;
  final String? confirmedPickupId;
  final bool departed;
  final DateTime? departedAt;
  final String departedPickerName;
  final String departedRelationship;
  final String departedConfirmedBy;

  bool get isAbsent =>
      attendanceStatus == 'absent' ||
      attendanceStatus == 'absent_permission' ||
      attendanceStatus == 'absent_no_permission';

  bool get hasScheduledPickup => scheduledPickup != null && scheduledPickup!.isScheduled;
  bool get canUndo => departed && (confirmedPickupId?.isNotEmpty ?? false);

  @override
  List<Object?> get props => [
    studentId,
    studentCode,
    fullName,
    className,
    attendanceStatus,
    isPresentToday,
    pickerOptions,
    scheduledPickup,
    confirmedPickupId,
    departed,
    departedAt,
    departedPickerName,
    departedRelationship,
    departedConfirmedBy,
  ];
}

/// Toàn bộ danh sách đón trả theo lớp (`GET /pickups/class-roster/:classroomId`).
class GuardPickupRoster extends Equatable {
  const GuardPickupRoster({
    required this.classroomId,
    required this.classroomName,
    required this.pickupDate,
    this.totalStudents = 0,
    this.presentCount = 0,
    this.departedCount = 0,
    this.waitingCount = 0,
    this.items = const [],
  });

  final String classroomId;
  final String classroomName;
  final String pickupDate;
  final int totalStudents;
  final int presentCount;
  final int departedCount;
  final int waitingCount;
  final List<GuardPickupRosterItem> items;

  @override
  List<Object?> get props => [
    classroomId,
    classroomName,
    pickupDate,
    totalStudents,
    presentCount,
    departedCount,
    waitingCount,
    items,
  ];
}
