import '../../domain/entities/timekeeping_record.dart';

/// Mô hình dữ liệu giải mã JSON cho bản ghi chấm công và đơn điều chỉnh (`timekeeping`).
class TimekeepingRecordModel {
  const TimekeepingRecordModel._();

  static StaffAttendanceRecord parseRecord(Map<String, dynamic> json) {
    final shift = json['shift'];
    String shiftName = '';
    if (shift is Map<String, dynamic>) {
      final name = (shift['name'] ?? '').toString();
      final start = (shift['startTime'] ?? '').toString();
      final end = (shift['endTime'] ?? '').toString();
      shiftName = start.isNotEmpty && end.isNotEmpty
          ? '$name ($start - $end)'
          : name;
    }

    return StaffAttendanceRecord(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      workDate: (json['workDate'] ?? '').toString(),
      checkInTime: json['checkInTime'] != null
          ? DateTime.tryParse(json['checkInTime'].toString())
          : null,
      checkOutTime: json['checkOutTime'] != null
          ? DateTime.tryParse(json['checkOutTime'].toString())
          : null,
      shiftName: shiftName,
      lateMinutes: (json['lateMinutes'] as num?)?.toInt(),
      note: (json['note'] ?? '').toString(),
      finalized: json['finalized'] == true,
    );
  }

  static TimekeepingCorrection parseCorrection(Map<String, dynamic> json) {
    return TimekeepingCorrection(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      workDate: (json['workDate'] ?? '').toString(),
      reason: (json['reason'] ?? '').toString(),
      status: (json['status'] ?? 'pending').toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}
