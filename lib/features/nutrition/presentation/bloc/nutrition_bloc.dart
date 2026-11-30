import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/nutrition_entities.dart';
import '../../domain/usecases/nutrition_usecases.dart';

part 'nutrition_event.dart';
part 'nutrition_meal_serving_part.dart';
part 'nutrition_state.dart';

/// BLoC thực đơn tuần (dùng chung cho phụ huynh & giáo viên), cảnh báo dị ứng
/// và xác nhận nhận suất ăn trong ngày (giáo viên).
///
/// NOTE: Giáo viên lọc thực đơn theo lớp đang chọn, tải thêm `dietary-alerts` và
/// `servings/operations` độc lập (lỗi suất ăn không xóa thực đơn); phụ huynh ưu tiên
/// thực đơn khớp lớp của con đang chọn, hoặc hiển thị tất cả thực đơn công bố nếu
/// không có thực đơn nào khớp trực tiếp `classroomId`.
class NutritionBloc extends Bloc<NutritionEvent, NutritionState> {
  NutritionBloc({
    required GetWeeklyMenus getWeeklyMenus,
    required GetClassroomDietaryAlerts getDietaryAlerts,
    GetMealServings? getMealServings,
    ConfirmMealReceived? confirmMealReceived,
    DateTime Function()? clock,
  }) : _getWeeklyMenus = getWeeklyMenus,
       _getDietaryAlerts = getDietaryAlerts,
       _getMealServings = getMealServings,
       _confirmMealReceived = confirmMealReceived,
       _clock = clock ?? DateTime.now,
       super(const NutritionState()) {
    on<NutritionRequested>(_onLoad, transformer: restartable());
    on<NutritionRefreshed>(_onRefresh, transformer: restartable());
    on<NutritionMenuSelected>(_onMenuSelected);
    on<NutritionMealServingRefreshed>(_onMealServingRefreshed, transformer: restartable());
    on<NutritionMealReceiptSubmitted>(_onMealReceiptSubmitted, transformer: droppable());
    on<NutritionMealReceiptStatusCleared>(_onMealReceiptStatusCleared);
  }

  final GetWeeklyMenus _getWeeklyMenus;
  final GetClassroomDietaryAlerts _getDietaryAlerts;
  final GetMealServings? _getMealServings;
  final ConfirmMealReceived? _confirmMealReceived;
  final DateTime Function() _clock;
  Cancellation? _activeCancellation;
  Cancellation? _servingCancellation;
  int _generation = 0;

  Future<void> _onLoad(NutritionRequested event, Emitter<NutritionState> emit) {
    return _fetch(classroomId: event.classroomId, isTeacher: event.isTeacher, isRefresh: false, emit: emit);
  }

  Future<void> _onRefresh(NutritionRefreshed event, Emitter<NutritionState> emit) {
    return _fetch(classroomId: event.classroomId, isTeacher: event.isTeacher, isRefresh: true, emit: emit);
  }

  void _onMenuSelected(NutritionMenuSelected event, Emitter<NutritionState> emit) {
    if (!state.menus.any((m) => m.id == event.menuId)) return;
    emit(state.copyWith(selectedMenuId: event.menuId, clearFailure: true));
  }

  void _onMealReceiptStatusCleared(NutritionMealReceiptStatusCleared event, Emitter<NutritionState> emit) {
    emit(state.copyWith(submitStatus: SubmitStatus.idle, clearSubmitFailure: true));
  }

  Future<void> _fetch({
    required String? classroomId,
    required bool isTeacher,
    required bool isRefresh,
    required Emitter<NutritionState> emit,
  }) async {
    _activeCancellation?.cancel();
    _servingCancellation?.cancel();
    final cancellation = _activeCancellation = Cancellation();
    final generation = ++_generation;

    final sameScope = state.classroomId == classroomId && state.isTeacher == isTeacher;
    final hasContent =
        sameScope && (state.menus.isNotEmpty || state.dietaryAlerts != null || state.mealServing != null);
    final shouldFetchServing = isTeacher && classroomId != null && classroomId.isNotEmpty && _getMealServings != null;
    final todayKey = SchoolTime.todayKey(_clock());

    if (isRefresh && hasContent) {
      emit(state.copyWith(status: LoadStatus.refreshing, clearFailure: true));
    } else {
      emit(
        NutritionState(
          status: LoadStatus.loading,
          classroomId: classroomId,
          isTeacher: isTeacher,
          servingStatus: shouldFetchServing ? LoadStatus.loading : LoadStatus.initial,
          servingDateKey: shouldFetchServing ? todayKey : null,
        ),
      );
    }

    final menusFuture = _getWeeklyMenus(cancellation: cancellation);
    final Future<Result<ClassroomDietaryAlerts>>? alertsFuture =
        (isTeacher && classroomId != null && classroomId.isNotEmpty)
        ? _getDietaryAlerts(classroomId, cancellation: cancellation)
        : null;
    final Future<Result<List<MealServingRecord>>>? servingsFuture = shouldFetchServing
        ? _getMealServings(dateKey: todayKey, cancellation: cancellation)
        : null;

    final menusResult = await menusFuture;
    final alertsResult = alertsFuture == null ? null : await alertsFuture;
    final servingsResult = servingsFuture == null ? null : await servingsFuture;
    if (emit.isDone || cancellation.isCancelled || generation != _generation) return;

    ClassroomDietaryAlerts? alerts;
    Failure? alertsFailure;
    if (alertsResult != null) {
      alertsResult.fold((f) {
        if (f is! CancelledFailure) alertsFailure = f;
      }, (data) => alerts = data);
    }

    var servingStatus = LoadStatus.initial;
    MealServingRecord? serving;
    Failure? servingFailure;
    if (servingsResult != null) {
      servingsResult.fold(
        (f) {
          if (f is! CancelledFailure) {
            servingFailure = f;
            if (isRefresh && sameScope && state.mealServing != null) {
              serving = state.mealServing;
              servingStatus = LoadStatus.success;
            } else {
              servingStatus = LoadStatus.failure;
            }
          }
        },
        (records) {
          serving = records.where((r) => r.classroomId == classroomId).firstOrNull;
          servingStatus = serving == null ? LoadStatus.empty : LoadStatus.success;
        },
      );
    }

    menusResult.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        if (isRefresh && hasContent) {
          emit(
            state.copyWith(
              status: LoadStatus.success,
              failure: failure,
              dietaryAlerts: alerts ?? state.dietaryAlerts,
              dietaryAlertsFailure: alertsFailure,
              servingStatus: shouldFetchServing ? servingStatus : state.servingStatus,
              mealServing: shouldFetchServing ? serving : state.mealServing,
              clearMealServing: shouldFetchServing && serving == null,
              servingFailure: shouldFetchServing ? servingFailure : state.servingFailure,
              clearServingFailure: shouldFetchServing && servingFailure == null,
              servingDateKey: shouldFetchServing ? todayKey : state.servingDateKey,
            ),
          );
        } else {
          emit(
            NutritionState(
              status: LoadStatus.failure,
              classroomId: classroomId,
              isTeacher: isTeacher,
              dietaryAlerts: alerts,
              dietaryAlertsFailure: alertsFailure,
              servingStatus: servingStatus,
              mealServing: serving,
              servingFailure: servingFailure,
              servingDateKey: shouldFetchServing ? todayKey : null,
              failure: failure,
            ),
          );
        }
      },
      (allMenus) {
        final filtered = _filterMenus(allMenus, classroomId: classroomId, isTeacher: isTeacher);
        if (filtered.isEmpty) {
          // NOTE: Với giáo viên, vẫn giữ dietaryAlerts và mealServing ngay cả khi lớp chưa có thực đơn.
          emit(
            NutritionState(
              status: LoadStatus.empty,
              classroomId: classroomId,
              isTeacher: isTeacher,
              menus: const [],
              dietaryAlerts: alerts,
              dietaryAlertsFailure: alertsFailure,
              servingStatus: servingStatus,
              mealServing: serving,
              servingFailure: servingFailure,
              servingDateKey: shouldFetchServing ? todayKey : null,
              lastUpdated: _clock(),
            ),
          );
          return;
        }
        final selectedId = _pickInitialMenuId(filtered, previousId: sameScope ? state.selectedMenuId : null);
        emit(
          NutritionState(
            status: LoadStatus.success,
            classroomId: classroomId,
            isTeacher: isTeacher,
            menus: filtered,
            selectedMenuId: selectedId,
            dietaryAlerts: alerts,
            dietaryAlertsFailure: alertsFailure,
            servingStatus: servingStatus,
            mealServing: serving,
            servingFailure: servingFailure,
            servingDateKey: shouldFetchServing ? todayKey : null,
            lastUpdated: _clock(),
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _activeCancellation?.cancel();
    _servingCancellation?.cancel();
    return super.close();
  }
}
