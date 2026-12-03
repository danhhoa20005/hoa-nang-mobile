import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/announcement.dart';
import '../../domain/usecases/announcements_usecases.dart';

part 'announcements_event.dart';
part 'announcements_state.dart';

/// Danh sách thông báo lớp (phụ huynh xem tất cả lớp của con; giáo viên lọc theo lớp đang chọn).
class AnnouncementsBloc extends Bloc<AnnouncementsEvent, AnnouncementsState> {
  AnnouncementsBloc(this._getAnnouncements) : super(const AnnouncementsState()) {
    on<AnnouncementsStarted>(_onStarted, transformer: restartable());
    on<AnnouncementsClassroomChanged>(_onClassroomChanged, transformer: restartable());
    on<AnnouncementsRefreshed>(_onRefreshed, transformer: restartable());
  }

  final GetAnnouncements _getAnnouncements;
  Cancellation? _cancellation;

  Future<void> _onStarted(AnnouncementsStarted event, Emitter<AnnouncementsState> emit) =>
      _fetch(classroomId: event.classroomId, emit: emit, keepCurrentOnError: false);

  Future<void> _onClassroomChanged(AnnouncementsClassroomChanged event, Emitter<AnnouncementsState> emit) async {
    if (event.classroomId == state.classroomId && state.status != LoadStatus.initial) return;
    emit(
      state.copyWith(
        classroomId: event.classroomId,
        clearClassroomId: event.classroomId == null,
        items: const [],
        clearFailure: true,
      ),
    );
    await _fetch(classroomId: event.classroomId, emit: emit, keepCurrentOnError: false);
  }

  Future<void> _onRefreshed(AnnouncementsRefreshed event, Emitter<AnnouncementsState> emit) =>
      _fetch(classroomId: state.classroomId, emit: emit, keepCurrentOnError: state.items.isNotEmpty);

  Future<void> _fetch({
    required String? classroomId,
    required Emitter<AnnouncementsState> emit,
    required bool keepCurrentOnError,
  }) async {
    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final expectedScope = ScopeKey([classroomId]);

    emit(
      state.copyWith(
        status: keepCurrentOnError ? LoadStatus.refreshing : LoadStatus.loading,
        classroomId: classroomId,
        clearClassroomId: classroomId == null,
        clearFailure: true,
      ),
    );

    final result = await _getAnnouncements(classroomId: classroomId, cancellation: cancellation);
    // SECURITY/RACE: Chặn response của lớp cũ ghi đè lớp vừa chuyển.
    if (emit.isDone || cancellation.isCancelled || state.scope != expectedScope) return;

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(status: keepCurrentOnError ? LoadStatus.success : LoadStatus.failure, failure: failure));
      },
      (items) => emit(
        state.copyWith(
          status: items.isEmpty ? LoadStatus.empty : LoadStatus.success,
          items: items,
          lastUpdated: DateTime.now(),
          clearFailure: true,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
