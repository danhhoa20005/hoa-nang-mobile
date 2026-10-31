import '../../domain/entities/guard_visitor.dart';

/// Mô hình dữ liệu giải mã JSON của lượt khách cổng trường (`SchoolVisitor`).
class GuardVisitorModel {
  const GuardVisitorModel({
    required this.id,
    required this.fullName,
    required this.purpose,
    required this.hostName,
    required this.status,
    required this.visitDate,
    this.phone = '',
    this.organization = '',
    this.vehiclePlate = '',
    this.checkInAt,
    this.checkOutAt,
  });

  final String id;
  final String fullName;
  final String phone;
  final String organization;
  final String purpose;
  final String hostName;
  final String vehiclePlate;
  final String status;
  final String visitDate;
  final DateTime? checkInAt;
  final DateTime? checkOutAt;

  factory GuardVisitorModel.fromJson(Map<String, dynamic> json) {
    return GuardVisitorModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      fullName: (json['fullName'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      organization: (json['organization'] ?? '').toString(),
      purpose: (json['purpose'] ?? '').toString(),
      hostName: (json['hostName'] ?? '').toString(),
      vehiclePlate: (json['vehiclePlate'] ?? '').toString(),
      status: (json['status'] ?? 'inside').toString(),
      visitDate: (json['visitDate'] ?? '').toString(),
      checkInAt: json['checkInAt'] != null
          ? DateTime.tryParse(json['checkInAt'].toString())
          : null,
      checkOutAt: json['checkOutAt'] != null
          ? DateTime.tryParse(json['checkOutAt'].toString())
          : null,
    );
  }

  GuardVisitor toEntity() {
    return GuardVisitor(
      id: id,
      fullName: fullName,
      phone: phone,
      organization: organization,
      purpose: purpose,
      hostName: hostName,
      vehiclePlate: vehiclePlate,
      status: status,
      visitDate: visitDate,
      checkInAt: checkInAt,
      checkOutAt: checkOutAt,
    );
  }
}
