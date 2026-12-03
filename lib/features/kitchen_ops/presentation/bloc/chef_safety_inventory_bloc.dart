import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/kitchen_inventory_entities.dart';
import '../../domain/entities/kitchen_ops_resource_entities.dart';
import '../../domain/entities/kitchen_safety_entities.dart';
import '../../domain/repositories/kitchen_ops_repository.dart';

part 'chef_safety_inventory_event.dart';
part 'chef_safety_inventory_state.dart';

/// BLoC quản lý Tab 3 **Kho FEFO, ATTP 3 bước, Lưu mẫu 24h & Đề xuất/Thiết bị** (`/chef/inventory`).
class ChefSafetyInventoryBloc extends Bloc<ChefSafetyInventoryEvent, ChefSafetyInventoryState> {
  ChefSafetyInventoryBloc(this._repo, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const ChefSafetyInventoryState()) {
    on<ChefSafetyInventoryLoaded>(_onLoaded, transformer: restartable());
    on<ChefSafetyInventoryRefreshed>(_onRefreshed, transformer: droppable());
    on<ChefSafetyStepSubmitted>(_onSafetyStep, transformer: droppable());
    on<ChefFoodSampleCreated>(_onFoodSampleCreated, transformer: droppable());
    on<ChefFoodSampleDisposed>(_onFoodSampleDisposed, transformer: droppable());
    on<ChefIngredientCreated>(_onIngredientCreated, transformer: droppable());
    on<ChefInventoryImported>(_onInventoryImported, transformer: droppable());
    on<ChefInventoryExported>(_onInventoryExported, transformer: droppable());
    on<ChefInventoryReturned>(_onInventoryReturned, transformer: droppable());
    on<ChefInventoryDisposed>(_onInventoryDisposed, transformer: droppable());
    on<ChefKitchenRequestCreated>(_onKitchenRequestCreated, transformer: droppable());
    on<ChefProcurementRequestCreated>(_onProcurementRequestCreated, transformer: droppable());
    on<ChefSupplierCreated>(_onSupplierCreated, transformer: droppable());
    on<ChefEquipmentCreated>(_onEquipmentCreated, transformer: droppable());
    on<ChefEquipmentMaintenanceLogged>(_onEquipmentMaintenanceLogged, transformer: droppable());
    on<ChefSafetyInventoryFeedbackCleared>(
      (_, emit) => emit(state.copyWith(submitStatus: SubmitStatus.idle, clearSubmitFailure: true, clearFeedback: true)),
    );
  }

  final KitchenOpsRepository _repo;
  final DateTime Function() _clock;
  int _loadEpoch = 0;

  Future<void> _onLoaded(ChefSafetyInventoryLoaded event, Emitter<ChefSafetyInventoryState> emit) async {
    final targetDate = event.dateKey?.isNotEmpty == true ? event.dateKey! : SchoolTime.todayKey(_clock());
    emit(state.copyWith(status: LoadStatus.loading, dateKey: targetDate, clearFailure: true));
    await _fetchAll(emit, targetDate);
  }

  Future<void> _onRefreshed(ChefSafetyInventoryRefreshed event, Emitter<ChefSafetyInventoryState> emit) async {
    final targetDate = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    if (state.status.hasContent) emit(state.copyWith(status: LoadStatus.refreshing, clearFailure: true));
    await _fetchAll(emit, targetDate);
  }

  Future<void> _fetchAll(Emitter<ChefSafetyInventoryState> emit, String dateKey) async {
    final epoch = ++_loadEpoch;
    final data = await _fetchSafetyInventoryBundle(_repo, dateKey, Cancellation());
    if (emit.isDone || epoch != _loadEpoch) return;

    final primaryFail = data.safetyRes.failureOrNull ?? data.lotsRes.failureOrNull;
    if (data.safetyRes.valueOrNull == null && data.lotsRes.valueOrNull == null) {
      if (primaryFail is CancelledFailure) return;
      emit(state.copyWith(status: LoadStatus.failure, failure: primaryFail ?? const UnknownFailure()));
      return;
    }

    final procFail = data.procReqRes.failureOrNull ?? data.procItemsRes.failureOrNull;
    final procurementAvailable =
        procFail == null ||
        (procFail is! ForbiddenFailure && procFail is! ModuleUnavailableFailure && procFail is! NotFoundFailure);

    emit(
      state.copyWith(
        status: LoadStatus.success,
        dateKey: dateKey,
        safetyDay: data.safetyRes.valueOrNull ?? state.safetyDay,
        foodSamples: data.samplesRes.valueOrNull ?? state.foodSamples,
        inventoryAlerts: data.alertsRes.valueOrNull ?? state.inventoryAlerts,
        inventoryLots: data.lotsRes.valueOrNull ?? state.inventoryLots,
        transactions: data.txRes.valueOrNull ?? state.transactions,
        ingredients: data.ingRes.valueOrNull ?? state.ingredients,
        kitchenRequests: data.reqRes.valueOrNull ?? state.kitchenRequests,
        procurementItems: data.procItemsRes.valueOrNull ?? const [],
        procurementRequests: data.procReqRes.valueOrNull ?? const [],
        procurementAvailable: procurementAvailable,
        suppliers: data.supRes.valueOrNull ?? state.suppliers,
        equipments: data.eqRes.valueOrNull ?? state.equipments,
        partialLoadErrors: List.unmodifiable(_collectInventoryPartialErrors(data)),
        lastUpdated: _clock(),
        clearFailure: true,
      ),
    );
  }

  Future<void> _runWrite<T>(
    Emitter<ChefSafetyInventoryState> emit,
    Future<Result<T>> Function() action,
    String successMessage,
  ) async {
    final dateKey = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await action();
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f)), (_) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, feedbackMessage: successMessage));
      await _fetchAll(emit, dateKey);
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }

  Future<void> _onSafetyStep(ChefSafetyStepSubmitted e, Emitter<ChefSafetyInventoryState> emit) => _runWrite(
    emit,
    () => _repo.recordSafetyStep(
      dateKey: state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock()),
      mealType: e.mealType,
      step: e.step,
      checks: e.checks,
      note: e.note,
    ),
    'Đã lưu kiểm thực Bước ${e.step} (${e.mealType.label}).',
  );

  Future<void> _onFoodSampleCreated(ChefFoodSampleCreated e, Emitter<ChefSafetyInventoryState> emit) => _runWrite(
    emit,
    () => _repo.createFoodSample(
      sampleCode: e.sampleCode,
      mealDateKey: state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock()),
      mealType: e.mealType,
      dishName: e.dishName,
      dishCategory: e.dishCategory,
      sampleWeightGram: e.sampleWeightGram,
      sampleUnit: e.sampleUnit,
      storageTemperature: e.storageTemperature,
      storageFridge: e.storageFridge,
      notes: e.notes,
    ),
    'Đã lưu mẫu thức ăn ${e.dishName} (24h).',
  );

  Future<void> _onFoodSampleDisposed(ChefFoodSampleDisposed e, Emitter<ChefSafetyInventoryState> emit) => _runWrite(
    emit,
    () => _repo.disposeFoodSample(sampleId: e.sampleId, status: e.status, notes: e.notes),
    e.status == 'disposed_normal'
        ? 'Đã hủy mẫu lưu an toàn sau 24h.'
        : 'Đã cập nhật trạng thái niêm phong/xét nghiệm mẫu.',
  );

  Future<void> _onIngredientCreated(ChefIngredientCreated e, Emitter<ChefSafetyInventoryState> emit) => _runWrite(
    emit,
    () => _repo.createIngredient(
      name: e.name,
      category: e.category,
      unit: e.unit,
      minStockAlert: e.minStockAlert,
      description: e.description,
    ),
    'Đã thêm nguyên liệu ${e.name}.',
  );

  Future<void> _onInventoryImported(ChefInventoryImported e, Emitter<ChefSafetyInventoryState> emit) => _runWrite(
    emit,
    () => _repo.importInventory(
      ingredientId: e.ingredientId,
      quantity: e.quantity,
      unit: e.unit,
      costPerUnit: e.costPerUnit,
      expiryDateKey: e.expiryDateKey,
      supplierName: e.supplierName,
      storageLocation: e.storageLocation,
      supplierId: e.supplierId,
      batchNumber: e.batchNumber,
    ),
    'Đã nhập kho lô hàng mới.',
  );

  Future<void> _onInventoryExported(ChefInventoryExported e, Emitter<ChefSafetyInventoryState> emit) => _runWrite(
    emit,
    () => _repo.exportInventoryFefo(
      ingredientId: e.ingredientId,
      quantity: e.quantity,
      mealDateKey: state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock()),
      mealType: e.mealType,
      reason: e.reason,
    ),
    'Đã xuất bếp theo nguyên tắc FEFO.',
  );

  Future<void> _onInventoryReturned(ChefInventoryReturned e, Emitter<ChefSafetyInventoryState> emit) => _runWrite(
    emit,
    () => _repo.returnInventoryLot(
      lotId: e.lotId,
      quantity: e.quantity,
      sourceExportTransactionId: e.sourceExportTransactionId,
      reason: e.reason,
    ),
    'Đã hoàn trả nguyên liệu chưa dùng về kho.',
  );

  Future<void> _onInventoryDisposed(ChefInventoryDisposed e, Emitter<ChefSafetyInventoryState> emit) => _runWrite(
    emit,
    () => _repo.disposeInventoryLot(lotId: e.lotId, reason: e.reason),
    'Đã lập biên bản hủy lô hàng.',
  );

  Future<void> _onKitchenRequestCreated(ChefKitchenRequestCreated e, Emitter<ChefSafetyInventoryState> emit) =>
      _runWrite(
        emit,
        () => _repo.createKitchenRequest(
          requestCode: e.requestCode,
          requestType: e.requestType,
          title: e.title,
          items: e.items,
          priority: e.priority,
          neededByDateKey: e.neededByDateKey,
        ),
        'Đã gửi phiếu đề xuất nhà bếp.',
      );

  Future<void> _onProcurementRequestCreated(ChefProcurementRequestCreated e, Emitter<ChefSafetyInventoryState> emit) =>
      _runWrite(
        emit,
        () =>
            _repo.createProcurementRequest(category: e.category, reason: e.reason, items: e.items, urgency: e.urgency),
        'Đã gửi đề xuất mua sắm.',
      );

  Future<void> _onSupplierCreated(ChefSupplierCreated e, Emitter<ChefSafetyInventoryState> emit) => _runWrite(
    emit,
    () => _repo.createSupplier(
      name: e.name,
      code: e.code,
      phone: e.phone,
      contactPerson: e.contactPerson,
      address: e.address,
      categories: e.categories,
      note: e.note,
    ),
    'Đã thêm nhà cung cấp ${e.name}.',
  );

  Future<void> _onEquipmentCreated(ChefEquipmentCreated e, Emitter<ChefSafetyInventoryState> emit) => _runWrite(
    emit,
    () => _repo.createEquipment(
      name: e.name,
      code: e.code,
      category: e.category,
      condition: e.condition,
      location: e.location,
      notes: e.notes,
    ),
    'Đã thêm thiết bị bếp ${e.name}.',
  );

  Future<void> _onEquipmentMaintenanceLogged(
    ChefEquipmentMaintenanceLogged e,
    Emitter<ChefSafetyInventoryState> emit,
  ) => _runWrite(
    emit,
    () => _repo.logEquipmentMaintenance(
      equipmentId: e.equipmentId,
      description: e.description,
      cost: e.cost,
      technician: e.technician,
      notes: e.notes,
      newCondition: e.newCondition,
    ),
    'Đã ghi nhận nhật ký bảo dưỡng thiết bị.',
  );
}

typedef _SafetyInventoryBundle = ({
  Result<KitchenSafetyDayReport> safetyRes,
  Result<List<KitchenFoodSample>> samplesRes,
  Result<KitchenInventoryAlerts> alertsRes,
  Result<List<KitchenInventoryLot>> lotsRes,
  Result<List<KitchenInventoryTransaction>> txRes,
  Result<List<KitchenIngredient>> ingRes,
  Result<List<KitchenRequest>> reqRes,
  Result<List<ProcurementCatalogItem>> procItemsRes,
  Result<List<KitchenProcurementRequest>> procReqRes,
  Result<List<KitchenSupplier>> supRes,
  Result<List<KitchenEquipment>> eqRes,
});

Future<_SafetyInventoryBundle> _fetchSafetyInventoryBundle(
  KitchenOpsRepository repo,
  String dateKey,
  Cancellation c,
) async {
  final safetyF = repo.getSafetyDay(dateKey: dateKey, cancellation: c);
  final samplesF = repo.getFoodSamples(cancellation: c);
  final alertsF = repo.getInventoryAlerts(cancellation: c);
  final lotsF = repo.getInventory(cancellation: c);
  final txF = repo.getInventoryTransactions(cancellation: c);
  final ingF = repo.getIngredients(cancellation: c);
  final reqF = repo.getKitchenRequests(cancellation: c);
  final procItemsF = repo.getProcurementItems(cancellation: c);
  final procReqF = repo.getProcurementRequests(cancellation: c);
  final supF = repo.getSuppliers(cancellation: c);
  final eqF = repo.getEquipments(cancellation: c);
  return (
    safetyRes: await safetyF,
    samplesRes: await samplesF,
    alertsRes: await alertsF,
    lotsRes: await lotsF,
    txRes: await txF,
    ingRes: await ingF,
    reqRes: await reqF,
    procItemsRes: await procItemsF,
    procReqRes: await procReqF,
    supRes: await supF,
    eqRes: await eqF,
  );
}

List<String> _collectInventoryPartialErrors(_SafetyInventoryBundle data) {
  final checks = <(String, Failure?)>[
    ('Kiểm thực 3 bước', data.safetyRes.failureOrNull),
    ('Sổ lưu mẫu 24h', data.samplesRes.failureOrNull),
    ('Cảnh báo kho FEFO', data.alertsRes.failureOrNull),
    ('Danh sách lô kho', data.lotsRes.failureOrNull),
    ('Giao dịch kho', data.txRes.failureOrNull),
    ('Danh mục nguyên liệu', data.ingRes.failureOrNull),
    ('Đề xuất bếp', data.reqRes.failureOrNull),
    ('Nhà cung cấp', data.supRes.failureOrNull),
    ('Thiết bị bếp', data.eqRes.failureOrNull),
  ];
  return [
    for (final (label, failure) in checks)
      if (failure != null && failure is! CancelledFailure) label,
  ];
}
