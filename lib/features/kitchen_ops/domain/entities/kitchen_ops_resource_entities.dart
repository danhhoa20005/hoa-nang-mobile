import 'package:equatable/equatable.dart';

/// Nhà cung cấp thực phẩm & vật tư nhà bếp (`GET /nutrition/suppliers`).
class KitchenSupplier extends Equatable {
  const KitchenSupplier({
    required this.id,
    required this.name,
    required this.code,
    required this.phone,
    this.contactPerson = '',
    this.email = '',
    this.address = '',
    this.categories = const [],
    this.rating = 5,
    this.status = 'active',
    this.note = '',
  });

  final String id;
  final String name;
  final String code;
  final String contactPerson;
  final String phone;
  final String email;
  final String address;
  final List<String> categories;
  final int rating;
  final String status;
  final String note;

  /// Nhãn tiếng Việt cho trạng thái hợp tác nhà cung cấp.
  String get statusLabel => switch (status.toLowerCase().trim()) {
    'active' => 'Đang hợp tác',
    'inactive' => 'Ngừng hợp tác',
    'suspended' => 'Tạm ngưng',
    'blacklisted' => 'Cảnh báo',
    _ => 'Khác',
  };

  @override
  List<Object?> get props => [id, name, code, contactPerson, phone, email, address, categories, rating, status, note];
}

/// Nhật ký bảo dưỡng thiết bị nhà bếp.
class KitchenEquipmentMaintenanceLog extends Equatable {
  const KitchenEquipmentMaintenanceLog({
    required this.description,
    this.maintenanceDate,
    this.cost = 0,
    this.technician = '',
    this.notes = '',
  });

  final DateTime? maintenanceDate;
  final String description;
  final int cost;
  final String technician;
  final String notes;

  @override
  List<Object?> get props => [maintenanceDate, description, cost, technician, notes];
}

/// Thiết bị nhà bếp (`GET /nutrition/equipment`).
class KitchenEquipment extends Equatable {
  const KitchenEquipment({
    required this.id,
    required this.name,
    required this.code,
    required this.category,
    this.condition = 'good',
    this.location = 'Bếp ăn chính',
    this.notes = '',
    this.maintenanceLogs = const [],
  });

  final String id;
  final String name;
  final String code;
  final String category;
  final String condition;
  final String location;
  final String notes;
  final List<KitchenEquipmentMaintenanceLog> maintenanceLogs;

  static const List<String> categories = [
    'cooking',
    'cooling_freezer',
    'storage',
    'sanitization',
    'processing',
    'water_filter',
    'other',
  ];

  static const List<String> conditions = ['good', 'maintenance_needed', 'broken', 'repairing'];

  static String categoryLabel(String code) => switch (code) {
    'cooking' => 'Bếp nấu',
    'cooling_freezer' => 'Tủ mát / Đông',
    'storage' => 'Lưu trữ / Giá kệ',
    'sanitization' => 'Sấy / Khử khuẩn',
    'processing' => 'Sơ chế',
    'water_filter' => 'Lọc nước',
    _ => 'Khác',
  };

  static String conditionLabel(String value) => switch (value) {
    'good' => 'Hoạt động tốt',
    'maintenance_needed' => 'Cần bảo dưỡng',
    'broken' => 'Hư hỏng',
    'repairing' => 'Đang sửa chữa',
    _ => value,
  };

  @override
  List<Object?> get props => [id, name, code, category, condition, location, notes, maintenanceLogs];
}

/// Một hạng mục trong phiếu đề xuất nhà bếp (`KitchenRequest`).
class KitchenRequestItem extends Equatable {
  const KitchenRequestItem({
    required this.name,
    required this.quantity,
    required this.unit,
    this.estimatedCost = 0,
    this.notes = '',
  });

  final String name;
  final double quantity;
  final String unit;
  final int estimatedCost;
  final String notes;

  @override
  List<Object?> get props => [name, quantity, unit, estimatedCost, notes];
}

/// Phiếu đề xuất nhà bếp (`GET/POST /nutrition/requests`).
class KitchenRequest extends Equatable {
  const KitchenRequest({
    required this.id,
    required this.requestCode,
    required this.requestType,
    required this.title,
    this.requestedByName = '',
    this.items = const [],
    this.totalEstimatedCost = 0,
    this.priority = 'medium',
    this.neededByDate,
    this.status = 'pending',
    this.approvedByName = '',
    this.approvalNotes = '',
    this.createdAt,
  });

  final String id;
  final String requestCode;
  final String requestType;
  final String title;
  final String requestedByName;
  final List<KitchenRequestItem> items;
  final int totalEstimatedCost;
  final String priority;
  final DateTime? neededByDate;
  final String status;
  final String approvedByName;
  final String approvalNotes;
  final DateTime? createdAt;

  static String typeLabel(String value) => switch (value) {
    'ingredient_purchase' => 'Mua thực phẩm',
    'equipment_repair' => 'Sửa thiết bị',
    'equipment_new' => 'Mua thiết bị mới',
    'special_diet' => 'Chế độ ăn đặc biệt',
    'cleaning_supplies' => 'Vật tư vệ sinh',
    _ => value,
  };

  String get statusLabel => switch (status) {
    'pending' => 'Chờ duyệt',
    'approved' => 'Đã duyệt',
    'rejected' => 'Từ chối',
    'completed' => 'Hoàn tất',
    _ => status,
  };

  @override
  List<Object?> get props => [
    id,
    requestCode,
    requestType,
    title,
    requestedByName,
    items,
    totalEstimatedCost,
    priority,
    neededByDate,
    status,
    approvedByName,
    approvalNotes,
    createdAt,
  ];
}

/// Mặt hàng trong danh mục mua sắm chung (`GET /procurement/items`).
class ProcurementCatalogItem extends Equatable {
  const ProcurementCatalogItem({
    required this.id,
    required this.name,
    required this.category,
    required this.unit,
    this.defaultUnitPrice = 0,
  });

  final String id;
  final String name;
  final String category;
  final String unit;
  final int defaultUnitPrice;

  @override
  List<Object?> get props => [id, name, category, unit, defaultUnitPrice];
}

/// Hạng mục trong phiếu đề xuất mua sắm (`ProcurementRequest`).
class ProcurementRequestItem extends Equatable {
  const ProcurementRequestItem({
    required this.itemName,
    required this.quantity,
    required this.unit,
    this.itemId,
    this.estimatedPrice = 0,
    this.totalEstimated = 0,
    this.note = '',
  });

  final String? itemId;
  final String itemName;
  final double quantity;
  final String unit;
  final int estimatedPrice;
  final int totalEstimated;
  final String note;

  @override
  List<Object?> get props => [itemId, itemName, quantity, unit, estimatedPrice, totalEstimated, note];
}

/// Đề xuất mua sắm (`GET/POST /procurement/requests`).
class KitchenProcurementRequest extends Equatable {
  const KitchenProcurementRequest({
    required this.id,
    required this.category,
    required this.reason,
    this.requesterName = '',
    this.requesterDepartment = '',
    this.items = const [],
    this.totalEstimatedCost = 0,
    this.urgency = 'normal',
    this.status = 'pending',
    this.rejectionReason = '',
    this.createdAt,
  });

  final String id;
  final String category;
  final String reason;
  final String requesterName;
  final String requesterDepartment;
  final List<ProcurementRequestItem> items;
  final int totalEstimatedCost;
  final String urgency;
  final String status;
  final String rejectionReason;
  final DateTime? createdAt;

  String get statusLabel => switch (status) {
    'pending' => 'Chờ duyệt',
    'approved_l1' => 'Đã duyệt cấp 1',
    'approved_l2' => 'Đã duyệt cấp 2',
    'purchased' => 'Đã đặt hàng',
    'rejected' => 'Từ chối',
    _ => status,
  };

  @override
  List<Object?> get props => [
    id,
    category,
    reason,
    requesterName,
    requesterDepartment,
    items,
    totalEstimatedCost,
    urgency,
    status,
    rejectionReason,
    createdAt,
  ];
}
