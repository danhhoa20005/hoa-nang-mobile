import 'package:equatable/equatable.dart';

import '../../../../l10n/gen/pure_l10n.dart';

/// Nguyên liệu chuẩn trong kho (`GET /nutrition/ingredients`).
class KitchenIngredient extends Equatable {
  const KitchenIngredient({
    required this.id,
    required this.name,
    required this.code,
    required this.category,
    required this.unit,
    this.minStockAlert = 0,
    this.standardPrice = 0,
    this.description = '',
  });

  final String id;
  final String name;
  final String code;
  final String category;
  final String unit;
  final double minStockAlert;
  final int standardPrice;
  final String description;

  static const List<String> categories = [
    'meat',
    'seafood',
    'vegetable',
    'fruit',
    'dry_grain',
    'dairy',
    'spice',
    'other',
  ];

  static const List<String> units = ['kg', 'g', 'l', 'ml', 'piece', 'box', 'can', 'pack'];

  static String categoryLabel(String code) => switch (code) {
    'meat' => PureL10n.pKitchIngCatMeat(),
    'seafood' => PureL10n.pKitchIngCatSeafood(),
    'vegetable' => PureL10n.pKitchIngCatVegetable(),
    'fruit' => PureL10n.pKitchIngCatFruit(),
    'dry_grain' => PureL10n.pKitchIngCatDryGrain(),
    'dairy' => PureL10n.pKitchIngCatDairy(),
    'spice' => PureL10n.pKitchIngCatSpice(),
    'equipment' => PureL10n.pKitchIngCatEquipment(),
    _ => PureL10n.pKitchOther(),
  };

  static String unitLabel(String unit) => switch (unit) {
    'piece' => PureL10n.pKitchUnitPiece(),
    'box' => PureL10n.pKitchUnitBox(),
    'can' => PureL10n.pKitchUnitCan(),
    'pack' => PureL10n.pKitchUnitPack(),
    _ => unit,
  };

  @override
  List<Object?> get props => [id, name, code, category, unit, minStockAlert, standardPrice, description];
}

/// Một lô hàng tồn kho FEFO (`GET /nutrition/inventory`).
class KitchenInventoryLot extends Equatable {
  const KitchenInventoryLot({
    required this.id,
    required this.ingredientId,
    required this.ingredientName,
    required this.batchNumber,
    required this.quantity,
    required this.unit,
    this.costPerUnit = 0,
    this.expiryDate,
    this.supplierId,
    this.supplierName = '',
    this.storageLocation = '',
    this.status = 'available',
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String ingredientId;
  final String ingredientName;
  final String batchNumber;
  final double quantity;
  final String unit;
  final int costPerUnit;
  final DateTime? expiryDate;
  final String? supplierId;
  final String supplierName;
  final String storageLocation;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get canDispose => quantity > 0 && status != 'disposed' && status != 'depleted';
  bool get canReturn => status != 'disposed' && status != 'expired';

  String get statusLabel => switch (status) {
    'available' => PureL10n.pKitchLotAvailable(),
    'near_expiry' => PureL10n.pKitchLotNearExpiry(),
    'expired' => PureL10n.pKitchLotExpired(),
    'depleted' => PureL10n.pKitchLotDepleted(),
    'disposed' => PureL10n.pKitchLotDisposed(),
    'unknown' => PureL10n.pKitchUnknown(),
    _ => status,
  };

  @override
  List<Object?> get props => [
    id,
    ingredientId,
    ingredientName,
    batchNumber,
    quantity,
    unit,
    costPerUnit,
    expiryDate,
    supplierId,
    supplierName,
    storageLocation,
    status,
    createdAt,
    updatedAt,
  ];
}

/// Cảnh báo nguyên liệu tồn kho thấp hơn ngưỡng `minStockAlert`.
class KitchenLowStockAlert extends Equatable {
  const KitchenLowStockAlert({
    required this.ingredientId,
    required this.name,
    required this.unit,
    this.code = '',
    this.currentStock = 0,
    this.minStockAlert = 0,
  });

  final String ingredientId;
  final String name;
  final String code;
  final String unit;
  final double currentStock;
  final double minStockAlert;

  @override
  List<Object?> get props => [ingredientId, name, code, unit, currentStock, minStockAlert];
}

/// Tổng hợp cảnh báo kho FEFO (`GET /nutrition/inventory/alerts`).
class KitchenInventoryAlerts extends Equatable {
  const KitchenInventoryAlerts({
    this.expiredItems = const [],
    this.expiringItems = const [],
    this.lowStockAlerts = const [],
  });

  final List<KitchenInventoryLot> expiredItems;
  final List<KitchenInventoryLot> expiringItems;
  final List<KitchenLowStockAlert> lowStockAlerts;

  int get totalCount => expiredItems.length + expiringItems.length + lowStockAlerts.length;

  @override
  List<Object?> get props => [expiredItems, expiringItems, lowStockAlerts];
}

/// Phân bổ theo lô của một phiếu nhập/xuất kho.
class KitchenLotAllocation extends Equatable {
  const KitchenLotAllocation({
    required this.inventoryId,
    required this.batchNumber,
    required this.quantity,
    required this.unit,
  });

  final String inventoryId;
  final String batchNumber;
  final double quantity;
  final String unit;

  @override
  List<Object?> get props => [inventoryId, batchNumber, quantity, unit];
}

/// Giao dịch nhập / xuất / hoàn trả / hủy kho (`GET /nutrition/inventory/transactions`).
class KitchenInventoryTransaction extends Equatable {
  const KitchenInventoryTransaction({
    required this.id,
    required this.type,
    required this.ingredientId,
    required this.ingredientName,
    required this.quantity,
    required this.unit,
    this.batchNumber = '',
    this.totalAmount = 0,
    this.supplierName = '',
    this.storageLocation = '',
    this.mealType = 'general',
    this.reason = '',
    this.performedByName = '',
    this.lotAllocations = const [],
    this.createdAt,
  });

  final String id;
  final String type;
  final String ingredientId;
  final String ingredientName;
  final String batchNumber;
  final double quantity;
  final String unit;
  final int totalAmount;
  final String supplierName;
  final String storageLocation;
  final String mealType;
  final String reason;
  final String performedByName;
  final List<KitchenLotAllocation> lotAllocations;
  final DateTime? createdAt;

  String get typeLabel => switch (type) {
    'import' => PureL10n.pKitchTxImport(),
    'export' => PureL10n.pKitchTxExport(),
    'return' => PureL10n.pKitchTxReturn(),
    'spoilage' => PureL10n.pKitchTxSpoilage(),
    'adjustment' => PureL10n.pKitchTxAdjustment(),
    _ => type,
  };

  @override
  List<Object?> get props => [
    id,
    type,
    ingredientId,
    ingredientName,
    batchNumber,
    quantity,
    unit,
    totalAmount,
    supplierName,
    storageLocation,
    mealType,
    reason,
    performedByName,
    lotAllocations,
    createdAt,
  ];
}
