import 'package:equatable/equatable.dart';

import 'guard_dashboard_entities.dart';

/// Tham số xác nhận bàn giao theo lịch đón đã đăng ký (`PATCH /pickups/:id/confirm`).
///
/// SECURITY (`pickupController.js:764-766`):
/// - [identityVerified] luôn bắt buộc `true` với bảo vệ.
/// - [photoCompared] bắt buộc `true` khi người đón có `photoURL`.
/// - [vehicleCompared] bắt buộc `true` khi người đón có `vehiclePlate`.
class ConfirmGuardPickupParams extends Equatable {
  const ConfirmGuardPickupParams({
    required this.pickupId,
    required this.identityVerified,
    this.photoCompared = false,
    this.vehicleCompared = false,
    this.confirmationNote = '',
    this.forceAbsentHandover = false,
  });

  final String pickupId;
  final bool identityVerified;
  final bool photoCompared;
  final bool vehicleCompared;
  final String confirmationNote;
  final bool forceAbsentHandover;

  @override
  List<Object?> get props => [
    pickupId,
    identityVerified,
    photoCompared,
    vehicleCompared,
    confirmationNote,
    forceAbsentHandover,
  ];
}

/// Tham số bàn giao trả trẻ trực tiếp tại cổng/lớp (`POST /pickups/direct-handover`).
///
/// SECURITY: Áp dụng cùng quy tắc đối chiếu nghiêm ngặt (`identityVerified`,
/// `photoCompared`, `vehicleCompared`) và không bao giờ cập nhật lạc quan.
class GuardDirectHandoverParams extends Equatable {
  const GuardDirectHandoverParams({
    required this.studentId,
    required this.pickupDate,
    required this.identityVerified,
    this.pickerKey = '',
    this.pickerId = '',
    this.pickerFullName = '',
    this.pickerPhone = '',
    this.pickerRelationship = '',
    this.photoCompared = false,
    this.vehicleCompared = false,
    this.otpId = '',
    this.note = '',
    this.forceAbsentHandover = false,
  });

  final String studentId;
  final String pickupDate;
  final bool identityVerified;
  final String pickerKey;
  final String pickerId;
  final String pickerFullName;
  final String pickerPhone;
  final String pickerRelationship;
  final bool photoCompared;
  final bool vehicleCompared;
  final String otpId;
  final String note;
  final bool forceAbsentHandover;

  @override
  List<Object?> get props => [
    studentId,
    pickupDate,
    identityVerified,
    pickerKey,
    pickerId,
    pickerFullName,
    pickerPhone,
    pickerRelationship,
    photoCompared,
    vehicleCompared,
    otpId,
    note,
    forceAbsentHandover,
  ];
}

/// Tham số gửi yêu cầu OTP đón hộ tới phụ huynh (`POST /pickups/pickup-otp`).
class GuardRequestOtpParams extends Equatable {
  const GuardRequestOtpParams({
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

/// Tham số ghi nhận khách vào trường (`POST /guard/visitors`).
class CreateGuardVisitorParams extends Equatable {
  const CreateGuardVisitorParams({
    required this.fullName,
    required this.purpose,
    required this.hostName,
    this.phone = '',
    this.organization = '',
    this.allowedArea = '',
    this.identityLast4 = '',
    this.vehiclePlate = '',
    this.badgeNumber = '',
    this.note = '',
  });

  final String fullName;
  final String purpose;
  final String hostName;
  final String phone;
  final String organization;
  final String allowedArea;
  final String identityLast4;
  final String vehiclePlate;
  final String badgeNumber;
  final String note;

  @override
  List<Object?> get props => [
    fullName,
    purpose,
    hostName,
    phone,
    organization,
    allowedArea,
    identityLast4,
    vehiclePlate,
    badgeNumber,
    note,
  ];
}

/// Tham số ghi nhận xe giao hàng nhà cung cấp vào cổng (`POST /guard/deliveries`).
class CreateGuardDeliveryParams extends Equatable {
  const CreateGuardDeliveryParams({
    required this.supplierName,
    required this.driverName,
    required this.itemsDescription,
    required this.recipientName,
    this.purchaseOrderId = '',
    this.phone = '',
    this.vehiclePlate = '',
    this.allowedArea = 'Khu vực giao nhận',
    this.note = '',
  });

  final String purchaseOrderId;
  final String supplierName;
  final String driverName;
  final String phone;
  final String vehiclePlate;
  final String itemsDescription;
  final String recipientName;
  final String allowedArea;
  final String note;

  @override
  List<Object?> get props => [
    purchaseOrderId,
    supplierName,
    driverName,
    phone,
    vehiclePlate,
    itemsDescription,
    recipientName,
    allowedArea,
    note,
  ];
}

/// Tham số báo cáo sự cố an ninh mới (`POST /guard/incidents`).
class CreateGuardIncidentParams extends Equatable {
  const CreateGuardIncidentParams({
    required this.category,
    required this.severity,
    required this.location,
    required this.description,
    this.actionTaken = '',
    this.studentId = '',
  });

  final String category;
  final String severity;
  final String location;
  final String description;
  final String actionTaken;
  final String studentId;

  @override
  List<Object?> get props => [category, severity, location, description, actionTaken, studentId];
}

/// Tham số tạo biên bản bàn giao ca trực (`POST /guard/handovers`).
class CreateGuardHandoverParams extends Equatable {
  const CreateGuardHandoverParams({
    required this.shiftName,
    required this.receiverId,
    this.keysAndEquipment = '',
    this.notes = '',
  });

  final GuardShiftName shiftName;
  final String receiverId;
  final String keysAndEquipment;
  final String notes;

  @override
  List<Object?> get props => [shiftName, receiverId, keysAndEquipment, notes];
}

/// Tham số kích hoạt chế độ khẩn cấp (`POST /guard/emergency-mode`).
class ActivateGuardEmergencyParams extends Equatable {
  const ActivateGuardEmergencyParams({required this.level, required this.title, required this.instructions});

  final GuardEmergencyLevel level;
  final String title;
  final String instructions;

  @override
  List<Object?> get props => [level, title, instructions];
}
