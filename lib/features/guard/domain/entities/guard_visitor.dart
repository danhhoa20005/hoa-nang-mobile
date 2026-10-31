import 'package:equatable/equatable.dart';

/// Thực thể khách đến liên hệ công tác tại cổng trường (`SchoolVisitor` — `GET / POST /api/guard/visitors`).
class GuardVisitor extends Equatable {
  const GuardVisitor({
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

  bool get isInside => status == 'inside';

  String get statusLabel => isInside ? 'Đang trong trường' : 'Đã rời trường';

  @override
  List<Object?> get props => [
    id,
    fullName,
    phone,
    organization,
    purpose,
    hostName,
    vehiclePlate,
    status,
    visitDate,
    checkInAt,
    checkOutAt,
  ];
}
