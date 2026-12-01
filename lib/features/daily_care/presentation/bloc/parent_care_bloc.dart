import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/care_entities.dart';
import '../../domain/usecases/daily_care_usecases.dart';

part 'parent_care_event.dart';
part 'parent_care_state.dart';

/// Sổ bé của phụ huynh: gộp sổ lớp + nhật ký riêng của con đang chọn.
///
/// NOTE: Hai nguồn tải song song và lỗi ĐỘC LẬP (một nguồn lỗi vẫn hiển thị
/// nguồn còn lại). Đổi con → hủy request cũ (Cancellation + restartable) và
/// bỏ qua response thuộc trẻ khác.
class ParentCareBloc extends Bloc<ParentCareEvent, ParentCareState> {
  ParentCareBloc({
    required GetClassCareReports getClassReports,
    required GetStudentDailyReports getDailyReports,
    DateTime Function()? now,
  }) : _getClassReports = getClassReports,
       _getDailyReports = getDailyReports,
       _now = now ?? DateTime.now,
       super(const ParentCareState()) {
    on<ParentCareStudentChanged>(_onStudentChanged, transformer: restartable());
    on<ParentCareRefreshed>(_onRefreshed, transformer: restartable());
    on<ParentCareFilterChanged>(_onFilterChanged);
  }

  final GetClassCareReports _getClassReports;
  final GetStudentDailyReports _getDailyReports;
  final DateTime Function() _now;
  Cancellation? _cancellation;
  int _generation = 0;

  Future<void> _onStudentChanged(ParentCareStudentChanged event, Emitter<ParentCareState> emit) async {
    if (event.studentId == state.studentId &&
        event.classroomId == state.classroomId &&
        state.status.hasContent &&
        !event.force) {
      return;
    }
    _generation++;
    _cancellation?.cancel();
    emit(ParentCareState(studentId: event.studentId, classroomId: event.classroomId, status: LoadStatus.loading));
    await _load(emit);
  }

  Future<void> _onRefreshed(ParentCareRefreshed event, Emitter<ParentCareState> emit) async {
    if (state.studentId == null) return;
    emit(state.copyWith(status: state.hasLoadedOnce ? LoadStatus.refreshing : LoadStatus.loading));
    await _load(emit);
  }

  void _onFilterChanged(ParentCareFilterChanged event, Emitter<ParentCareState> emit) {
    emit(state.copyWith(filterDateKey: () => event.dateKey));
  }

  Future<void> _load(Emitter<ParentCareState> emit) async {
    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final studentId = state.studentId;
    if (studentId == null) return;
    final classroomId = state.classroomId;
    final gen = ++_generation;
    final classFuture = classroomId == null || classroomId.isEmpty
        ? null
        : _getClassReports(classroomId, cancellation: cancellation);
    final dailyFuture = _getDailyReports(studentId, cancellation: cancellation);
    final classResult = classFuture == null ? null : await classFuture;
    final dailyResult = await dailyFuture;
    // NOTE: response của trẻ cũ (đã đổi con), request cũ hoặc khi BLoC đóng thì bỏ qua.
    final scopeChanged = state.studentId != studentId || state.classroomId != classroomId || _generation != gen;
    if (emit.isDone || isClosed || cancellation.isCancelled || scopeChanged) return;

    final classFailure = classResult?.failureOrNull;
    final dailyFailure = dailyResult.failureOrNull;
    if (classFailure is CancelledFailure || dailyFailure is CancelledFailure) return;
    final classReports = classResult == null
        ? const <ClassCareReport>[]
        : classResult.valueOrNull ?? state.classReports;
    final personal = dailyResult.valueOrNull ?? state.personalReports;
    final next = state.copyWith(
      classReports: classReports,
      personalReports: personal,
      classFailure: () => classFailure,
      personalFailure: () => dailyFailure,
      lastUpdated: (classFailure == null || dailyFailure == null) ? _now() : state.lastUpdated,
      hasLoadedOnce: true,
    );
    final allFailed = (classFuture == null || classFailure != null) && dailyFailure != null;
    emit(next.copyWith(status: _resolveStatus(next, allFailed)));
  }

  LoadStatus _resolveStatus(ParentCareState s, bool bothFailed) {
    if (bothFailed && s.classReports.isEmpty && s.personalReports.isEmpty) return LoadStatus.failure;
    if (s.timeline.isEmpty && s.classFailure == null && s.personalFailure == null) return LoadStatus.empty;
    return LoadStatus.success;
  }

  @override
  Future<void> close() {
    _generation++;
    _cancellation?.cancel();
    return super.close();
  }
}
