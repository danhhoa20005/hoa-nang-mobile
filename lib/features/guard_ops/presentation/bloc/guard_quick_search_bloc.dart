import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../../domain/repositories/guard_ops_repository.dart';

part 'guard_quick_search_event.dart';
part 'guard_quick_search_state.dart';

/// BLoC tra cứu nhanh toàn trường **G10** (`GET /guard/students?search=&page=`).
///
/// SECURITY:
/// - Chỉ hiển thị trường che nhạy cảm (`phoneLast4`, `identityCardLast4`, `emergencyPhoneLast4`).
/// - Chỉ hỗ trợ ghi nhận chiều **đến cổng** (`recordStudentArrival`), không bàn giao trực tiếp.
class GuardQuickSearchBloc extends Bloc<GuardQuickSearchEvent, GuardQuickSearchState> {
  GuardQuickSearchBloc(this._repo, {Duration searchDebounce = const Duration(milliseconds: 280)})
    : _searchDebounce = searchDebounce,
      super(const GuardQuickSearchState()) {
    on<GuardQuickSearchStarted>(_onStarted, transformer: restartable());
    on<GuardQuickSearchQueryChanged>(_onQueryChanged, transformer: restartable());
    on<GuardQuickSearchNextPageRequested>(_onNextPage, transformer: droppable());
    on<GuardQuickSearchArrivalRecorded>(_onArrivalRecorded, transformer: droppable());
  }

  static const int _pageSize = 10;

  final GuardOpsRepository _repo;
  final Duration _searchDebounce;
  int _loadEpoch = 0;
  Cancellation? _loadCancel;
  Cancellation? _nextPageCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    _nextPageCancel?.cancel();
    return super.close();
  }

  Future<void> _onStarted(GuardQuickSearchStarted event, Emitter<GuardQuickSearchState> emit) async {
    await _loadPageOne(emit, query: event.initialQuery);
  }

  Future<void> _onQueryChanged(GuardQuickSearchQueryChanged event, Emitter<GuardQuickSearchState> emit) async {
    if (_searchDebounce > Duration.zero) {
      final debounceEpoch = ++_loadEpoch;
      await Future<void>.delayed(_searchDebounce);
      if (emit.isDone || debounceEpoch != _loadEpoch) return;
    }
    await _loadPageOne(emit, query: event.query);
  }

  Future<void> _loadPageOne(Emitter<GuardQuickSearchState> emit, {required String query}) async {
    final epoch = ++_loadEpoch;
    _loadCancel?.cancel();
    _nextPageCancel?.cancel();
    final cancellation = _loadCancel = Cancellation();
    emit(state.copyWith(status: LoadStatus.loading, query: query, page: 1, loadingMore: false, clearFailure: true));
    final res = await _repo.searchGuardStudents(search: query, page: 1, cancellation: cancellation);
    if (emit.isDone || epoch != _loadEpoch) return;

    res.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(state.copyWith(status: LoadStatus.failure, failure: f));
      },
      (items) => emit(
        state.copyWith(
          status: LoadStatus.success,
          students: List.unmodifiable(items),
          page: 1,
          hasMore: items.length >= _pageSize,
          clearFailure: true,
        ),
      ),
    );
  }

  Future<void> _onNextPage(GuardQuickSearchNextPageRequested event, Emitter<GuardQuickSearchState> emit) async {
    if (!state.hasMore || state.loadingMore) return;
    final nextPage = state.page + 1;
    final epoch = _loadEpoch;
    _nextPageCancel?.cancel();
    final cancellation = _nextPageCancel = Cancellation();
    emit(state.copyWith(loadingMore: true, clearFailure: true));

    final res = await _repo.searchGuardStudents(search: state.query, page: nextPage, cancellation: cancellation);
    if (emit.isDone || epoch != _loadEpoch) return;

    res.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(state.copyWith(loadingMore: false, submitStatus: SubmitStatus.failure, submitFailure: f));
      },
      (nextItems) {
        final seen = <String>{for (final s in state.students) s.id};
        final merged = [...state.students, ...nextItems.where((s) => seen.add(s.id))];
        emit(
          state.copyWith(
            students: List.unmodifiable(merged),
            page: nextPage,
            hasMore: nextItems.length >= _pageSize,
            loadingMore: false,
          ),
        );
      },
    );
  }

  Future<void> _onArrivalRecorded(GuardQuickSearchArrivalRecorded event, Emitter<GuardQuickSearchState> emit) async {
    emit(
      state.copyWith(
        submitStatus: SubmitStatus.submitting,
        submittingStudentId: event.studentId,
        clearSubmitFailure: true,
        clearFeedback: true,
      ),
    );
    final res = await _repo.recordStudentArrival(studentId: event.studentId);
    if (emit.isDone) return;

    res.fold(
      (f) => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f, clearSubmittingStudentId: true)),
      (_) => emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          feedbackMessage: PureL10n.pGuardFeedbackArrivalRecorded(event.studentName),
          clearSubmittingStudentId: true,
        ),
      ),
    );
    if (!emit.isDone) emit(state.copyWith(submitStatus: SubmitStatus.idle));
  }
}
