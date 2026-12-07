part of 'chef_daily_bloc.dart';

class ChefDailyState extends Equatable {
  const ChefDailyState({
    this.status = LoadStatus.initial,
    this.dateKey = '',
    this.servingPlan,
    this.operationsByClass = const {},
    this.operationsFailure,
    this.reconciliation,
    this.allergyByClass = const {},
    this.failedAllergyClassroomIds = const [],
    this.failedAllergyClassroomNames = const [],
    this.activeMenu,
    this.todayMenuDay,
    this.failure,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.writeRecoveryFailure,
    this.feedbackMessage,
    this.lastUpdated,
  });

  final LoadStatus status;
  final String dateKey;
  final DailyServingPlan? servingPlan;
  final Map<String, MealServingOperation> operationsByClass;
  final Failure? operationsFailure;
  final KitchenReconciliationReport? reconciliation;
  final Map<String, ClassroomAllergySummary> allergyByClass;
  final List<String> failedAllergyClassroomIds;
  final List<String> failedAllergyClassroomNames;
  final KitchenWeeklyMenu? activeMenu;
  final KitchenMenuDay? todayMenuDay;
  final Failure? failure;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final Failure? writeRecoveryFailure;
  final String? feedbackMessage;
  final DateTime? lastUpdated;

  int get totalPlanned => reconciliation?.totalPlanned ?? servingPlan?.totalRecommendedServings ?? 0;
  int get totalCooked =>
      reconciliation?.totalCooked ?? operationsByClass.values.fold(0, (sum, op) => sum + op.cookedCount);
  int get totalDelivered =>
      reconciliation?.totalDelivered ?? operationsByClass.values.fold(0, (sum, op) => sum + (op.deliveredCount ?? 0));
  int get totalReceived =>
      reconciliation?.totalReceived ?? operationsByClass.values.fold(0, (sum, op) => sum + (op.receivedCount ?? 0));
  int get totalAllergyStudents => allergyByClass.values.fold(0, (sum, item) => sum + item.count);
  int get confirmedServings => servingPlan?.confirmedServings ?? 0;
  int get projectedServings => servingPlan?.projectedServings ?? 0;
  bool get isClosed => reconciliation?.isClosed ?? false;
  bool get allergyLoadFailed => failedAllergyClassroomIds.isNotEmpty;
  bool get operationsLoadFailed => operationsFailure != null;

  bool isAllergyLoadFailedFor(String classroomId) => failedAllergyClassroomIds.contains(classroomId);

  /// Số suất đặc biệt (dị ứng có mặt) của lớp; trả `null` nếu lớp đó chưa tải được dữ liệu dị ứng.
  int? presentSpecialDietCountFor(ClassroomServingPlan plan) {
    if (isAllergyLoadFailedFor(plan.classroomId)) return null;
    final summary = allergyByClass[plan.classroomId];
    if (summary == null) return null;
    return plan.presentSpecialDietCount(summary);
  }

  ChefDailyState copyWith({
    LoadStatus? status,
    String? dateKey,
    DailyServingPlan? servingPlan,
    bool clearServingPlan = false,
    Map<String, MealServingOperation>? operationsByClass,
    Failure? operationsFailure,
    bool clearOperationsFailure = false,
    KitchenReconciliationReport? reconciliation,
    bool clearReconciliation = false,
    Map<String, ClassroomAllergySummary>? allergyByClass,
    List<String>? failedAllergyClassroomIds,
    List<String>? failedAllergyClassroomNames,
    KitchenWeeklyMenu? activeMenu,
    KitchenMenuDay? todayMenuDay,
    bool clearTodayMenu = false,
    Failure? failure,
    bool clearFailure = false,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    Failure? writeRecoveryFailure,
    bool clearWriteRecoveryFailure = false,
    String? feedbackMessage,
    bool clearFeedback = false,
    DateTime? lastUpdated,
  }) => ChefDailyState(
    status: status ?? this.status,
    dateKey: dateKey ?? this.dateKey,
    servingPlan: clearServingPlan ? null : (servingPlan ?? this.servingPlan),
    operationsByClass: operationsByClass ?? this.operationsByClass,
    operationsFailure: clearOperationsFailure ? null : (operationsFailure ?? this.operationsFailure),
    reconciliation: clearReconciliation ? null : (reconciliation ?? this.reconciliation),
    allergyByClass: allergyByClass ?? this.allergyByClass,
    failedAllergyClassroomIds: failedAllergyClassroomIds ?? this.failedAllergyClassroomIds,
    failedAllergyClassroomNames: failedAllergyClassroomNames ?? this.failedAllergyClassroomNames,
    activeMenu: clearTodayMenu ? null : (activeMenu ?? this.activeMenu),
    todayMenuDay: clearTodayMenu ? null : (todayMenuDay ?? this.todayMenuDay),
    failure: clearFailure ? null : (failure ?? this.failure),
    submitStatus: submitStatus ?? this.submitStatus,
    submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
    writeRecoveryFailure: clearWriteRecoveryFailure ? null : (writeRecoveryFailure ?? this.writeRecoveryFailure),
    feedbackMessage: clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );

  @override
  List<Object?> get props => [
    status,
    dateKey,
    servingPlan,
    operationsByClass,
    operationsFailure,
    reconciliation,
    allergyByClass,
    failedAllergyClassroomIds,
    failedAllergyClassroomNames,
    activeMenu,
    todayMenuDay,
    failure,
    submitStatus,
    submitFailure,
    writeRecoveryFailure,
    feedbackMessage,
    lastUpdated,
  ];
}
