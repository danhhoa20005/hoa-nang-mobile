import 'package:equatable/equatable.dart';

export 'pickup_otp_entities.dart';
export 'pickup_params.dart';

/// Giới hạn độ dài ghi chú / lý do trong phân hệ đón trả trẻ (khớp backend).
const int kPickupNoteMaxLength = 500;

/// Thông tin người đón gắn trên bản ghi lịch đón.
///
/// SECURITY: cố ý KHÔNG chứa `pickupQrPayload` hay `pickupCode` vì ứng dụng
/// phụ huynh/giáo viên không phát sinh hay hiển thị QR/OTP đón trẻ.
class PickerInfo extends Equatable {
  const PickerInfo({
    this.pickerId = '',
    this.fullName = '',
    this.phone = '',
    this.relationship = '',
    this.hasPhoto = false,
    this.photoUrl,
    this.vehicleType = '',
    this.vehiclePlate = '',
  });

  final String pickerId;
  final String fullName;
  final String phone;
  final String relationship;

  /// Có ảnh người đón trên hồ sơ — backend yêu cầu tích `photoCompared` khi true.
  final bool hasPhoto;

  /// URL ảnh người đón hợp lệ (`http://` hoặc `https://`) để giáo viên đối chiếu trực tiếp.
  final String? photoUrl;
  final String vehicleType;

  /// Có biển số trên hồ sơ — backend yêu cầu tích `vehicleCompared` khi khác rỗng.
  final String vehiclePlate;

  bool get hasVehicle => vehiclePlate.trim().isNotEmpty || vehicleType.trim().isNotEmpty;

  @override
  List<Object?> get props => [pickerId, fullName, phone, relationship, hasPhoto, photoUrl, vehicleType, vehiclePlate];
}

/// Một bản ghi lịch đón / bàn giao trẻ (`PickupRecord`).
class PickupRecord extends Equatable {
  const PickupRecord({
    required this.id,
    required this.studentId,
    required this.pickupDate,
    required this.picker,
    required this.status,
    this.studentName = '',
    this.className = '',
    this.expectedPickupTime = '',
    this.note = '',
    this.confirmationNote = '',
    this.confirmedByName = '',
    this.confirmedAt,
    this.cancellationReason = '',
    this.authorizationMethod = 'registered',
  });

  final String id;
  final String studentId;
  final String studentName;
  final String className;

  /// Ngày nghiệp vụ `yyyy-MM-dd`.
  final String pickupDate;

  /// Giờ dự kiến `HH:mm` (có thể rỗng).
  final String expectedPickupTime;
  final PickerInfo picker;

  /// `scheduled | confirmed | cancelled` (giữ chuỗi gốc nếu backend thêm trạng thái mới).
  final String status;
  final String note;

  /// Ghi chú xác nhận bàn giao từ server (`''` khi rỗng).
  final String confirmationNote;
  final String confirmedByName;
  final DateTime? confirmedAt;
  final String cancellationReason;
  final String authorizationMethod;

  bool get isScheduled => status == 'scheduled';
  bool get isConfirmed => status == 'confirmed';
  bool get isCancelled => status == 'cancelled';

  @override
  List<Object?> get props => [
    id,
    studentId,
    studentName,
    className,
    pickupDate,
    expectedPickupTime,
    picker,
    status,
    note,
    confirmationNote,
    confirmedByName,
    confirmedAt,
    cancellationReason,
    authorizationMethod,
  ];
}

/// Người đón gợi ý trên danh sách trả trẻ lớp (từ `authorizedPickers` + `parents`).
class PickupOption extends Equatable {
  const PickupOption({
    required this.key,
    required this.fullName,
    this.pickerId = '',
    this.phone = '',
    this.relationship = '',
  });

  /// Khóa duy nhất trên backend (`picker._id` hoặc `parent-<idx>-...`).
  final String key;

  /// ObjectId nếu là người ủy quyền; rỗng nếu là phụ huynh lấy từ `student.parents`.
  final String pickerId;
  final String fullName;
  final String phone;
  final String relationship;

  @override
  List<Object?> get props => [key, pickerId, fullName, phone, relationship];
}

/// Thống kê tổng quan trả trẻ trong ngày của lớp.
class PickupRosterSummary extends Equatable {
  const PickupRosterSummary({
    this.totalStudents = 0,
    this.presentCount = 0,
    this.departedCount = 0,
    this.waitingCount = 0,
  });

  final int totalStudents;
  final int presentCount;
  final int departedCount;
  final int waitingCount;

  @override
  List<Object?> get props => [totalStudents, presentCount, departedCount, waitingCount];
}

/// Một học sinh trên danh sách bàn giao trả trẻ của lớp.
class PickupRosterItem extends Equatable {
  const PickupRosterItem({
    required this.studentId,
    required this.fullName,
    this.studentCode = '',
    this.className = '',
    this.attendanceStatus = 'unmarked',
    this.isPresentToday = false,
    this.checkInTime,
    this.pickerOptions = const [],
    this.scheduledPickup,
    this.confirmedPickup,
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

  /// `present | late | absent | absent_permission | absent_no_permission | unmarked`.
  final String attendanceStatus;
  final bool isPresentToday;
  final DateTime? checkInTime;
  final List<PickupOption> pickerOptions;
  final PickupRecord? scheduledPickup;
  final PickupRecord? confirmedPickup;
  final String? confirmedPickupId;
  final bool departed;
  final DateTime? departedAt;
  final String departedPickerName;
  final String departedRelationship;
  final String departedConfirmedBy;

  /// Đã điểm danh có mặt hoặc đi muộn hôm nay (HN-R06).
  bool get isPresent => isPresentToday || attendanceStatus == 'present' || attendanceStatus == 'late';

  bool get isAbsent =>
      attendanceStatus == 'absent' ||
      attendanceStatus == 'absent_permission' ||
      attendanceStatus == 'absent_no_permission';

  /// Chưa có bản ghi điểm danh (hoặc trạng thái lạ ngoài có mặt/vắng).
  bool get isUnmarked => !isPresent && !isAbsent;

  bool get hasActiveSchedule => scheduledPickup != null && scheduledPickup!.isScheduled;

  /// Chỉ cho hoàn tác khi trẻ đã về VÀ có `confirmedPickupId` để gửi `undo-handover`.
  bool get canUndo => departed && (confirmedPickupId?.isNotEmpty ?? false);

  @override
  List<Object?> get props => [
    studentId,
    studentCode,
    fullName,
    className,
    attendanceStatus,
    isPresentToday,
    checkInTime,
    pickerOptions,
    scheduledPickup,
    confirmedPickup,
    confirmedPickupId,
    departed,
    departedAt,
    departedPickerName,
    departedRelationship,
    departedConfirmedBy,
  ];
}

/// Toàn bộ dữ liệu roster trả trẻ trong ngày của một lớp.
class PickupClassRoster extends Equatable {
  const PickupClassRoster({
    required this.classroomId,
    required this.pickupDate,
    required this.summary,
    required this.roster,
    this.classroomName = '',
  });

  final String classroomId;
  final String classroomName;
  final String pickupDate;
  final PickupRosterSummary summary;
  final List<PickupRosterItem> roster;

  @override
  List<Object?> get props => [classroomId, classroomName, pickupDate, summary, roster];
}
