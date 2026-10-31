import 'package:equatable/equatable.dart';

/// Bản ghi ngày công của nhân sự (`AttendanceRecord` — `GET /api/timekeeping/me`).
class StaffAttendanceRecord extends Equatable {
  const StaffAttendanceRecord({
    required this.id,
    required this.workDate,
    this.checkInTime,
    this.checkOutTime,
    this.shiftName = '',
    this.lateMinutes,
    this.note = '',
    this.finalized = false,
  });

  final String id;
  final String workDate;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String shiftName;
  final int? lateMinutes;
  final String note;
  final bool finalized;

  bool get hasCheckedIn => checkInTime != null;

  @override
  List<Object?> get props => [
    id,
    workDate,
    checkInTime,
    checkOutTime,
    shiftName,
    lateMinutes,
    note,
    finalized,
  ];
}

/// Đơn đề xuất điều chỉnh / chấm công bù (`TimekeepingCorrectionRequest`).
class TimekeepingCorrection extends Equatable {
  const TimekeepingCorrection({
    required this.id,
    required this.workDate,
    required this.reason,
    required this.status,
    this.createdAt,
  });

  final String id;
  final String workDate;
  final String reason;
  final String status;
  final DateTime? createdAt;

  String get statusLabel => switch (status) {
    'approved' => 'Đã duyệt',
    'rejected' => 'Từ chối',
    _ => 'Chờ duyệt',
  };

  @override
  List<Object?> get props => [id, workDate, reason, status, createdAt];
}

/// Tổng hợp dữ liệu chấm công cá nhân (`GET /api/timekeeping/me`).
class MyTimekeepingOverview extends Equatable {
  const MyTimekeepingOverview({
    required this.records,
    required this.corrections,
  });

  final List<StaffAttendanceRecord> records;
  final List<TimekeepingCorrection> corrections;

  @override
  List<Object?> get props => [records, corrections];
}
