import 'package:equatable/equatable.dart';

import '../../../../l10n/gen/pure_l10n.dart';

/// Khách ra vào trường (`GET /guard/visitors`, `POST /guard/visitors`).
class GuardVisitor extends Equatable {
  const GuardVisitor({
    required this.id,
    required this.fullName,
    required this.purpose,
    required this.hostName,
    required this.visitDate,
    required this.status,
    this.phone = '',
    this.organization = '',
    this.allowedArea = '',
    this.identityLast4 = '',
    this.vehiclePlate = '',
    this.badgeNumber = '',
    this.note = '',
    this.checkInAt,
    this.checkOutAt,
    this.recordedByName = '',
    this.checkedOutByName = '',
  });

  final String id;
  final String fullName;
  final String phone;
  final String organization;
  final String purpose;
  final String hostName;
  final String allowedArea;
  final String identityLast4;
  final String vehiclePlate;
  final String badgeNumber;
  final String visitDate;
  final String status;
  final String note;
  final DateTime? checkInAt;
  final DateTime? checkOutAt;
  final String recordedByName;
  final String checkedOutByName;

  bool get isInside => status == 'inside';
  bool get isCheckedOut => status == 'checked_out';

  @override
  List<Object?> get props => [
    id,
    fullName,
    phone,
    organization,
    purpose,
    hostName,
    allowedArea,
    identityLast4,
    vehiclePlate,
    badgeNumber,
    visitDate,
    status,
    note,
    checkInAt,
    checkOutAt,
    recordedByName,
    checkedOutByName,
  ];
}

/// Đơn mua hàng đã duyệt đang chờ giao (`GET /guard/deliveries/expected-orders`).
class GuardExpectedOrder extends Equatable {
  const GuardExpectedOrder({
    required this.id,
    required this.orderCode,
    required this.supplierName,
    this.expectedDelivery,
    this.itemsSummary = '',
  });

  final String id;
  final String orderCode;
  final String supplierName;
  final DateTime? expectedDelivery;
  final String itemsSummary;

  @override
  List<Object?> get props => [id, orderCode, supplierName, expectedDelivery, itemsSummary];
}

/// Lượt xe giao hàng nhà cung cấp (`GET /guard/deliveries`, `POST /guard/deliveries`).
class GuardSupplierDelivery extends Equatable {
  const GuardSupplierDelivery({
    required this.id,
    required this.deliveryDate,
    required this.supplierName,
    required this.driverName,
    required this.itemsDescription,
    required this.recipientName,
    required this.status,
    this.purchaseOrderId = '',
    this.orderCode = '',
    this.phone = '',
    this.vehiclePlate = '',
    this.allowedArea = '',
    this.note = '',
    this.checkInAt,
    this.checkOutAt,
    this.recordedByName = '',
    this.checkedOutByName = '',
  });

  final String id;
  final String deliveryDate;
  final String purchaseOrderId;
  final String orderCode;
  final String supplierName;
  final String driverName;
  final String phone;
  final String vehiclePlate;
  final String itemsDescription;
  final String recipientName;
  final String allowedArea;
  final String status;
  final String note;
  final DateTime? checkInAt;
  final DateTime? checkOutAt;
  final String recordedByName;
  final String checkedOutByName;

  bool get isInside => status == 'inside';
  bool get isCompleted => status == 'completed';

  @override
  List<Object?> get props => [
    id,
    deliveryDate,
    purchaseOrderId,
    orderCode,
    supplierName,
    driverName,
    phone,
    vehiclePlate,
    itemsDescription,
    recipientName,
    allowedArea,
    status,
    note,
    checkInAt,
    checkOutAt,
    recordedByName,
    checkedOutByName,
  ];
}

/// Trạng thái hợp lệ mà bảo vệ được phép cập nhật lên sự cố (`guardController.js:526`).
///
/// SECURITY: Cố ý KHÔNG có `'closed'` — bảo vệ chỉ được chuyển sang `'in_progress'`
/// hoặc `'handed_over'` (gửi `'closed'` bị server chặn 403).
enum GuardIncidentUpdateStatus {
  inProgress('in_progress'),
  handedOver('handed_over');

  const GuardIncidentUpdateStatus(this.apiValue);

  final String apiValue;

  String get label => switch (this) {
    GuardIncidentUpdateStatus.inProgress => PureL10n.pGuardIncidentStatusInProgress(),
    GuardIncidentUpdateStatus.handedOver => PureL10n.pGuardIncidentStatusHandedOver(),
  };
}

/// Chỉ đạo từ Ban Giám hiệu gắn trên sự cố an ninh (chỉ đọc đối với bảo vệ).
class GuardManagementNote extends Equatable {
  const GuardManagementNote({required this.authorName, required this.note, this.authorRole = '', this.createdAt});

  final String authorName;
  final String authorRole;
  final String note;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [authorName, authorRole, note, createdAt];
}

/// Sự cố an ninh tại cổng / khuôn viên trường (`GET /guard/incidents`).
class GuardIncident extends Equatable {
  const GuardIncident({
    required this.id,
    required this.incidentDate,
    required this.category,
    required this.severity,
    required this.location,
    required this.description,
    required this.status,
    this.actionTaken = '',
    this.studentName = '',
    this.occurredAt,
    this.reportedAt,
    this.reportedByName = '',
    this.resolutionNote = '',
    this.acknowledgedAt,
    this.acknowledgedByName = '',
    this.managementNotes = const [],
  });

  final String id;
  final String incidentDate;
  final String category;
  final String severity;
  final String location;
  final String description;
  final String actionTaken;
  final String studentName;
  final DateTime? occurredAt;
  final DateTime? reportedAt;
  final String status;
  final String reportedByName;
  final String resolutionNote;
  final DateTime? acknowledgedAt;
  final String acknowledgedByName;
  final List<GuardManagementNote> managementNotes;

  bool get isOpen => status == 'open';
  bool get isInProgress => status == 'in_progress';
  bool get isHandedOver => status == 'handed_over';
  bool get isClosed => status == 'closed';

  /// Mốc thời gian lập báo cáo sự cố (ưu tiên `createdAt`, fallback `occurredAt`).
  DateTime? get effectiveReportedAt => reportedAt ?? occurredAt;

  /// Trọng số ưu tiên mức độ sự cố (`emergency` = 0 -> `serious` = 1 -> `normal` = 2).
  int get severityRank => switch (severity) {
    'emergency' => 0,
    'serious' => 1,
    _ => 2,
  };

  /// Quy tắc backend (`guardController.js:531-532`): bảo vệ chỉ được sửa khi chưa `handed_over` / `closed`.
  bool get canGuardUpdate => !isHandedOver && !isClosed;

  bool get isHighPriority => severity == 'serious' || severity == 'emergency';

  /// Sự cố thuộc diện cảnh báo xác minh người đón / người lạ tại cổng (G11).
  bool get isVerificationAlert => !isClosed && (category == 'invalid_picker' || category == 'unauthorized_person');

  @override
  List<Object?> get props => [
    id,
    incidentDate,
    category,
    severity,
    location,
    description,
    actionTaken,
    studentName,
    occurredAt,
    reportedAt,
    status,
    reportedByName,
    resolutionNote,
    acknowledgedAt,
    acknowledgedByName,
    managementNotes,
  ];
}
