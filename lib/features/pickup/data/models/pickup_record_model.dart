import '../../domain/entities/pickup_record.dart';

/// Mô hình dữ liệu JSON cho bản ghi đón trẻ (`PickupRecordModel`).
class PickupRecordModel {
  const PickupRecordModel({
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

  static Map<String, dynamic>? _asMap(dynamic value) =>
      value is Map<String, dynamic> ? value : null;

  static String _str(dynamic value) => (value ?? '').toString();

  /// Giải mã đối tượng JSON từ máy chủ thành [PickupRecordModel].
  factory PickupRecordModel.fromJson(Map<String, dynamic> json) {
    final studentObj = _asMap(json['studentId']) ?? _asMap(json['student']);
    final classroomObj =
        _asMap(json['classroomId']) ?? _asMap(json['classroom']);
    final pickerObj = _asMap(json['picker']);
    final confirmedByObj = _asMap(json['confirmedBy']);

    return PickupRecordModel(
      id: _str(json['_id'] ?? json['id']),
      studentId: _str(
        studentObj?['_id'] ??
            studentObj?['id'] ??
            (json['studentId'] is String ? json['studentId'] : null),
      ),
      studentName: _str(json['studentName'] ?? studentObj?['fullName']),
      classroomId: _str(
        classroomObj?['_id'] ??
            classroomObj?['id'] ??
            (json['classroomId'] is String ? json['classroomId'] : null) ??
            studentObj?['classroomId'],
      ),
      className: _str(
        json['className'] ?? classroomObj?['name'] ?? studentObj?['className'],
      ),
      pickupDate: _str(json['pickupDate']),
      expectedPickupTime: _str(json['expectedPickupTime']),
      status: _str(json['status'] ?? 'scheduled'),
      pickerId: _str(json['pickerId'] ?? pickerObj?['_id'] ?? pickerObj?['id']),
      pickerFullName: _str(
        json['pickerFullName'] ?? json['pickerName'] ?? pickerObj?['fullName'],
      ),
      pickerPhone: _str(json['pickerPhone'] ?? pickerObj?['phone']),
      pickerRelationship: _str(
        json['pickerRelationship'] ?? pickerObj?['relationship'],
      ),
      vehiclePlate: _str(json['vehiclePlate'] ?? pickerObj?['vehiclePlate']),
      note: _str(json['note']),
      pickupQrPayload: _str(json['pickupQrPayload'] ?? json['qrPayload']),
      confirmedByName: _str(
        json['confirmedByName'] ??
            confirmedByObj?['fullName'] ??
            confirmedByObj?['username'],
      ),
      confirmedAt: json['confirmedAt'] != null
          ? DateTime.tryParse(json['confirmedAt'].toString())
          : null,
    );
  }

  /// Chuyển đổi sang thực thể miền [PickupRecord].
  PickupRecord toEntity() => PickupRecord(
    id: id,
    studentId: studentId,
    studentName: studentName,
    classroomId: classroomId,
    className: className,
    pickupDate: pickupDate,
    expectedPickupTime: expectedPickupTime,
    status: status,
    pickerId: pickerId,
    pickerFullName: pickerFullName,
    pickerPhone: pickerPhone,
    pickerRelationship: pickerRelationship,
    vehiclePlate: vehiclePlate,
    note: note,
    pickupQrPayload: pickupQrPayload,
    confirmedByName: confirmedByName,
    confirmedAt: confirmedAt,
  );
}
