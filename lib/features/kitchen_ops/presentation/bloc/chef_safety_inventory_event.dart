part of 'chef_safety_inventory_bloc.dart';

sealed class ChefSafetyInventoryEvent extends Equatable {
  const ChefSafetyInventoryEvent();

  @override
  List<Object?> get props => [];
}

final class ChefSafetyInventoryLoaded extends ChefSafetyInventoryEvent {
  const ChefSafetyInventoryLoaded({this.dateKey});

  final String? dateKey;

  @override
  List<Object?> get props => [dateKey];
}

final class ChefSafetyInventoryRefreshed extends ChefSafetyInventoryEvent {
  const ChefSafetyInventoryRefreshed();
}

/// Nhóm sự kiện ghi nhận kiểm thực ATTP 3 bước & lưu/hủy mẫu thức ăn 24h (`droppable` chung).
sealed class ChefSafetySampleWriteEvent extends ChefSafetyInventoryEvent {
  const ChefSafetySampleWriteEvent();
}

final class ChefSafetyStepSubmitted extends ChefSafetySampleWriteEvent {
  const ChefSafetyStepSubmitted({required this.mealType, required this.step, required this.checks, this.note = ''});

  final KitchenMealSlot mealType;
  final int step;
  final Map<String, Object?> checks;
  final String note;

  @override
  List<Object?> get props => [mealType, step, checks, note];
}

final class ChefFoodSampleCreated extends ChefSafetySampleWriteEvent {
  const ChefFoodSampleCreated({
    required this.sampleCode,
    required this.mealType,
    required this.dishName,
    this.dishCategory,
    required this.sampleWeightGram,
    this.sampleUnit = 'g',
    required this.storageTemperature,
    required this.storageFridge,
    this.notes = '',
  });

  final String sampleCode;
  final KitchenMealSlot mealType;
  final String dishName;
  final String? dishCategory;
  final double sampleWeightGram;
  final String sampleUnit;
  final double storageTemperature;
  final String storageFridge;
  final String notes;

  @override
  List<Object?> get props => [
    sampleCode,
    mealType,
    dishName,
    dishCategory,
    sampleWeightGram,
    sampleUnit,
    storageTemperature,
    storageFridge,
    notes,
  ];
}

final class ChefFoodSampleDisposed extends ChefSafetySampleWriteEvent {
  const ChefFoodSampleDisposed({required this.sampleId, required this.status, this.notes = ''});

  final String sampleId;
  final String status;
  final String notes;

  @override
  List<Object?> get props => [sampleId, status, notes];
}

/// Nhóm sự kiện quản lý nguyên liệu và nhập/xuất/hoàn/hủy lô kho FEFO (`droppable` chung).
sealed class ChefInventoryStockWriteEvent extends ChefSafetyInventoryEvent {
  const ChefInventoryStockWriteEvent();
}

final class ChefIngredientCreated extends ChefInventoryStockWriteEvent {
  const ChefIngredientCreated({
    required this.name,
    required this.category,
    required this.unit,
    this.minStockAlert = 5,
    this.description = '',
  });

  final String name;
  final String category;
  final String unit;
  final double minStockAlert;
  final String description;

  @override
  List<Object?> get props => [name, category, unit, minStockAlert, description];
}

final class ChefInventoryImported extends ChefInventoryStockWriteEvent {
  const ChefInventoryImported({
    required this.ingredientId,
    required this.quantity,
    required this.unit,
    required this.costPerUnit,
    required this.expiryDateKey,
    required this.supplierName,
    required this.storageLocation,
    this.supplierId,
    this.batchNumber,
  });

  final String ingredientId;
  final double quantity;
  final String unit;
  final int costPerUnit;
  final String expiryDateKey;
  final String supplierName;
  final String storageLocation;
  final String? supplierId;
  final String? batchNumber;

  @override
  List<Object?> get props => [
    ingredientId,
    quantity,
    unit,
    costPerUnit,
    expiryDateKey,
    supplierName,
    storageLocation,
    supplierId,
    batchNumber,
  ];
}

final class ChefInventoryExported extends ChefInventoryStockWriteEvent {
  const ChefInventoryExported({
    required this.ingredientId,
    required this.quantity,
    this.mealType = 'lunch',
    this.reason = '',
  });

  final String ingredientId;
  final double quantity;
  final String mealType;
  final String reason;

  @override
  List<Object?> get props => [ingredientId, quantity, mealType, reason];
}

final class ChefInventoryReturned extends ChefInventoryStockWriteEvent {
  const ChefInventoryReturned({
    required this.lotId,
    required this.quantity,
    required this.sourceExportTransactionId,
    this.reason = '',
  });

  final String lotId;
  final double quantity;
  final String sourceExportTransactionId;
  final String reason;

  @override
  List<Object?> get props => [lotId, quantity, sourceExportTransactionId, reason];
}

final class ChefInventoryDisposed extends ChefInventoryStockWriteEvent {
  const ChefInventoryDisposed({required this.lotId, required this.reason});

  final String lotId;
  final String reason;

  @override
  List<Object?> get props => [lotId, reason];
}

/// Nhóm sự kiện tạo đề xuất bếp, mua sắm, nhà cung cấp & thiết bị/bảo trì (`droppable` chung).
sealed class ChefResourceRequestWriteEvent extends ChefSafetyInventoryEvent {
  const ChefResourceRequestWriteEvent();
}

final class ChefKitchenRequestCreated extends ChefResourceRequestWriteEvent {
  const ChefKitchenRequestCreated({
    required this.requestCode,
    required this.requestType,
    required this.title,
    required this.items,
    this.priority = 'medium',
    this.neededByDateKey,
  });

  final String requestCode;
  final String requestType;
  final String title;
  final List<KitchenRequestItem> items;
  final String priority;
  final String? neededByDateKey;

  @override
  List<Object?> get props => [requestCode, requestType, title, items, priority, neededByDateKey];
}

final class ChefProcurementRequestCreated extends ChefResourceRequestWriteEvent {
  const ChefProcurementRequestCreated({
    required this.category,
    required this.reason,
    required this.items,
    this.urgency = 'normal',
  });

  final String category;
  final String reason;
  final List<ProcurementRequestItem> items;
  final String urgency;

  @override
  List<Object?> get props => [category, reason, items, urgency];
}

final class ChefSupplierCreated extends ChefResourceRequestWriteEvent {
  const ChefSupplierCreated({
    required this.name,
    required this.code,
    required this.phone,
    this.contactPerson = '',
    this.address = '',
    this.categories = const [],
    this.note = '',
  });

  final String name;
  final String code;
  final String phone;
  final String contactPerson;
  final String address;
  final List<String> categories;
  final String note;

  @override
  List<Object?> get props => [name, code, phone, contactPerson, address, categories, note];
}

final class ChefEquipmentCreated extends ChefResourceRequestWriteEvent {
  const ChefEquipmentCreated({
    required this.name,
    required this.code,
    required this.category,
    this.condition = 'good',
    this.location,
    this.notes = '',
  });

  final String name;
  final String code;
  final String category;
  final String condition;
  final String? location;
  final String notes;

  @override
  List<Object?> get props => [name, code, category, condition, location, notes];
}

final class ChefEquipmentMaintenanceLogged extends ChefResourceRequestWriteEvent {
  const ChefEquipmentMaintenanceLogged({
    required this.equipmentId,
    required this.description,
    this.cost = 0,
    this.technician = '',
    this.notes = '',
    this.newCondition,
  });

  final String equipmentId;
  final String description;
  final int cost;
  final String technician;
  final String notes;
  final String? newCondition;

  @override
  List<Object?> get props => [equipmentId, description, cost, technician, notes, newCondition];
}

final class ChefSafetyInventoryFeedbackCleared extends ChefSafetyInventoryEvent {
  const ChefSafetyInventoryFeedbackCleared();
}
