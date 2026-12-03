import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../../domain/repositories/kitchen_ops_repository.dart';

part 'chef_daily_event.dart';
part 'chef_daily_state.dart';

/// BLoC điều phối màn hình **Bếp hôm nay** (`/chef/home`).
///
/// Tải song song kế hoạch suất ăn, vận hành nấu/giao/nhận, đối soát cuối ngày
/// và cảnh báo dị ứng theo từng lớp (`GET /nutrition/classrooms/:id/dietary-alerts`).
class ChefDailyBloc extends Bloc<ChefDailyEvent, ChefDailyState> {
  ChefDailyBloc(this._repo, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const ChefDailyState()) {
    on<ChefDailyLoaded>(_onLoaded, transformer: restartable());
    on<ChefDailyRefreshed>(_onRefreshed, transformer: droppable());
    on<ChefDailyCookedRecorded>(_onCooked, transformer: droppable());
    on<ChefDailyDeliveredRecorded>(_onDelivered, transformer: droppable());
    on<ChefDailyReconciliationClosed>(_onCloseReconciliation, transformer: droppable());
    on<ChefDailyFeedbackCleared>(
      (_, emit) => emit(state.copyWith(submitStatus: SubmitStatus.idle, clearSubmitFailure: true, clearFeedback: true)),
    );
  }

  final KitchenOpsRepository _repo;
  final DateTime Function() _clock;
  int _loadEpoch = 0;

  Future<void> _onLoaded(ChefDailyLoaded event, Emitter<ChefDailyState> emit) async {
    final targetDate = event.dateKey?.isNotEmpty == true ? event.dateKey! : SchoolTime.todayKey(_clock());
    emit(state.copyWith(status: LoadStatus.loading, dateKey: targetDate, clearFailure: true));
    await _fetchAll(emit, targetDate);
  }

  Future<void> _onRefreshed(ChefDailyRefreshed event, Emitter<ChefDailyState> emit) async {
    final targetDate = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    if (state.status.hasContent) {
      emit(state.copyWith(status: LoadStatus.refreshing, clearFailure: true));
    }
    await _fetchAll(emit, targetDate);
  }

  Future<void> _fetchAll(Emitter<ChefDailyState> emit, String dateKey) async {
    final epoch = ++_loadEpoch;
    final cancellation = Cancellation();

    final planFuture = _repo.getDailyServingPlan(dateKey: dateKey, cancellation: cancellation);
    final opsFuture = _repo.getServingOperations(dateKey: dateKey, cancellation: cancellation);
    final recFuture = _repo.getReconciliation(dateKey: dateKey, cancellation: cancellation);

    final planRes = await planFuture;
    final opsRes = await opsFuture;
    final recRes = await recFuture;
    if (emit.isDone || epoch != _loadEpoch) return;

    final primaryFailure = planRes.failureOrNull ?? opsRes.failureOrNull ?? recRes.failureOrNull;
    final plan = planRes.valueOrNull;
    if (plan == null) {
      if (primaryFailure is CancelledFailure) return;
      emit(
        state.copyWith(
          status: state.servingPlan == null ? LoadStatus.failure : LoadStatus.success,
          failure: primaryFailure ?? const UnknownFailure(message: 'Không thể tải dữ liệu bếp hôm nay'),
        ),
      );
      return;
    }

    final opsMap = <String, MealServingOperation>{
      for (final op in opsRes.valueOrNull ?? const <MealServingOperation>[]) op.classroomId: op,
    };

    final allergyMap = <String, ClassroomAllergySummary>{};
    if (plan.classBreakdown.isNotEmpty) {
      final results = await Future.wait(
        plan.classBreakdown.map(
          (cls) => _repo.getClassroomDietaryAlerts(classroomId: cls.classroomId, cancellation: cancellation),
        ),
      );
      if (emit.isDone || epoch != _loadEpoch) return;
      for (final res in results) {
        final summary = res.valueOrNull;
        if (summary != null) allergyMap[summary.classroomId] = summary;
      }
    }

    emit(
      state.copyWith(
        status: plan.classBreakdown.isEmpty ? LoadStatus.empty : LoadStatus.success,
        dateKey: dateKey,
        servingPlan: plan,
        operationsByClass: Map.unmodifiable(opsMap),
        reconciliation: recRes.valueOrNull,
        allergyByClass: Map.unmodifiable(allergyMap),
        lastUpdated: _clock(),
        clearFailure: true,
      ),
    );
  }

  Future<void> _onCooked(ChefDailyCookedRecorded event, Emitter<ChefDailyState> emit) async {
    final dateKey = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.recordCooked(
      classroomId: event.classroomId,
      dateKey: dateKey,
      count: event.count,
      note: event.note,
    );
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f)), (_) async {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          feedbackMessage: 'Đã ghi nhận nấu xong ${event.count} suất.',
        ),
      );
      await _fetchAll(emit, dateKey);
      if (!emit.isDone) emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }

  Future<void> _onDelivered(ChefDailyDeliveredRecorded event, Emitter<ChefDailyState> emit) async {
    final dateKey = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.recordDelivered(
      classroomId: event.classroomId,
      dateKey: dateKey,
      count: event.count,
      note: event.note,
    );
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f)), (_) async {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          feedbackMessage: 'Đã ghi nhận giao lớp ${event.count} suất.',
        ),
      );
      await _fetchAll(emit, dateKey);
      if (!emit.isDone) emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }

  Future<void> _onCloseReconciliation(ChefDailyReconciliationClosed event, Emitter<ChefDailyState> emit) async {
    final dateKey = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.closeReconciliation(
      dateKey: dateKey,
      leftoverCookedCount: event.leftoverCookedCount,
      disposedCookedCount: event.disposedCookedCount,
      note: event.note,
    );
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f)), (_) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, feedbackMessage: 'Đã chốt đối soát suất ăn cuối ngày.'));
      await _fetchAll(emit, dateKey);
      if (!emit.isDone) emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }
}
