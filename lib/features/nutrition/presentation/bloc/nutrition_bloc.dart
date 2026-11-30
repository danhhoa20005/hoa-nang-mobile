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
part 'nutrition_state.dart';

/// BLoC thực đơn tuần (dùng chung cho phụ huynh & giáo viên) và cảnh báo dị ứng (giáo viên).
///
/// NOTE: Giáo viên lọc thực đơn theo lớp đang chọn và tải thêm `dietary-alerts`;
/// phụ huynh ưu tiên thực đơn khớp lớp của con đang chọn, hoặc hiển thị tất cả
/// thực đơn công bố nếu không có thực đơn nào khớp trực tiếp `classroomId`.
class NutritionBloc extends Bloc<NutritionEvent, NutritionState> {
  NutritionBloc({
    required GetWeeklyMenus getWeeklyMenus,
    required GetClassroomDietaryAlerts getDietaryAlerts,
    DateTime Function()? clock,
  }) : _getWeeklyMenus = getWeeklyMenus,
       _getDietaryAlerts = getDietaryAlerts,
       _clock = clock ?? DateTime.now,
       super(const NutritionState()) {
    on<NutritionRequested>(_onLoad, transformer: restartable());
    on<NutritionRefreshed>(_onRefresh, transformer: restartable());
    on<NutritionMenuSelected>(_onMenuSelected);
  }

  final GetWeeklyMenus _getWeeklyMenus;
  final GetClassroomDietaryAlerts _getDietaryAlerts;
  final DateTime Function() _clock;
  Cancellation? _activeCancellation;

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

  Future<void> _fetch({
    required String? classroomId,
    required bool isTeacher,
    required bool isRefresh,
    required Emitter<NutritionState> emit,
  }) async {
    _activeCancellation?.cancel();
    final cancellation = Cancellation();
    _activeCancellation = cancellation;

    final sameScope = state.classroomId == classroomId && state.isTeacher == isTeacher;
    final hasContent = sameScope && (state.menus.isNotEmpty || state.dietaryAlerts != null);
    if (isRefresh && hasContent) {
      emit(state.copyWith(status: LoadStatus.refreshing, clearFailure: true));
    } else {
      emit(NutritionState(status: LoadStatus.loading, classroomId: classroomId, isTeacher: isTeacher));
    }

    final menusFuture = _getWeeklyMenus(cancellation: cancellation);
    final Future<Result<ClassroomDietaryAlerts>>? alertsFuture =
        (isTeacher && classroomId != null && classroomId.isNotEmpty)
        ? _getDietaryAlerts(classroomId, cancellation: cancellation)
        : null;

    final menusResult = await menusFuture;
    final alertsResult = alertsFuture == null ? null : await alertsFuture;
    if (cancellation.isCancelled) return;

    ClassroomDietaryAlerts? alerts;
    Failure? alertsFailure;
    if (alertsResult != null) {
      alertsResult.fold((f) {
        if (f is! CancelledFailure) alertsFailure = f;
      }, (data) => alerts = data);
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
              failure: failure,
            ),
          );
        }
      },
      (allMenus) {
        final filtered = _filterMenus(allMenus, classroomId: classroomId, isTeacher: isTeacher);
        if (filtered.isEmpty) {
          // NOTE: Với giáo viên, vẫn giữ dietaryAlerts để hiển thị ngay cả khi lớp chưa có thực đơn.
          emit(
            NutritionState(
              status: LoadStatus.empty,
              classroomId: classroomId,
              isTeacher: isTeacher,
              menus: const [],
              dietaryAlerts: alerts,
              dietaryAlertsFailure: alertsFailure,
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
            lastUpdated: _clock(),
          ),
        );
      },
    );
  }

  List<WeeklyMenu> _filterMenus(List<WeeklyMenu> allMenus, {required String? classroomId, required bool isTeacher}) {
    if (classroomId == null || classroomId.isEmpty) return allMenus;
    final matched = allMenus.where((m) => m.classroomId == classroomId).toList(growable: false);
    if (isTeacher) return matched;
    // NOTE: Theo hợp đồng, phụ huynh fallback sang tất cả thực đơn công bố nếu không khớp lớp.
    return matched.isNotEmpty ? matched : allMenus;
  }

  String _pickInitialMenuId(List<WeeklyMenu> menus, {String? previousId}) {
    if (previousId != null && menus.any((m) => m.id == previousId)) return previousId;
    final today = SchoolTime.now(_clock());
    final todayDay = DateTime(today.year, today.month, today.day);
    for (final menu in menus) {
      if (menu.startDate != null && menu.endDate != null) {
        final s = SchoolTime.toSchool(menu.startDate!);
        final e = SchoolTime.toSchool(menu.endDate!);
        final startDay = DateTime(s.year, s.month, s.day);
        final endDay = DateTime(e.year, e.month, e.day);
        if (!todayDay.isBefore(startDay) && !todayDay.isAfter(endDay)) return menu.id;
      }
    }
    return menus.first.id;
  }

  @override
  Future<void> close() {
    _activeCancellation?.cancel();
    return super.close();
  }
}
