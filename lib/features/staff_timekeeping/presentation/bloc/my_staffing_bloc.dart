import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/staff_timekeeping_entities.dart';
import '../../domain/usecases/staff_timekeeping_usecases.dart';

part 'my_staffing_event.dart';
part 'my_staffing_state.dart';

/// BLoC lịch phân công cá nhân (`GET /hr/my-staffing?date=YYYY-MM-DD`) kèm thông báo nội bộ.
class MyStaffingBloc extends Bloc<MyStaffingEvent, MyStaffingState> {
  MyStaffingBloc(this._getMyStaffing, {GetMyInternalNotices? getInternalNotices, DateTime Function()? clock})
    : _getInternalNotices = getInternalNotices,
      _clock = clock ?? DateTime.now,
      super(MyStaffingState(selectedDate: SchoolTime.now((clock ?? DateTime.now)()))) {
    on<MyStaffingLoaded>(_onLoad, transformer: restartable());
    on<MyStaffingRefreshed>(_onRefresh, transformer: restartable());
  }

  final GetMyStaffing _getMyStaffing;
  final GetMyInternalNotices? _getInternalNotices;
  final DateTime Function() _clock;
  Cancellation? _activeCancellation;

  Future<void> _onLoad(MyStaffingLoaded event, Emitter<MyStaffingState> emit) {
    return _fetch(event.date, isRefresh: false, emit: emit);
  }

  Future<void> _onRefresh(MyStaffingRefreshed event, Emitter<MyStaffingState> emit) {
    return _fetch(state.selectedDate, isRefresh: true, emit: emit);
  }

  Future<void> _fetch(DateTime date, {required bool isRefresh, required Emitter<MyStaffingState> emit}) async {
    _activeCancellation?.cancel();
    final cancellation = Cancellation();
    _activeCancellation = cancellation;

    final dateKey = SchoolTime.dateKey(date);
    final sameDate = SchoolTime.dateKey(state.selectedDate) == dateKey;
    final hasContent = sameDate && state.data != null && !state.data!.isEmpty;
    emit(
      state.copyWith(
        selectedDate: date,
        status: isRefresh && hasContent ? LoadStatus.refreshing : LoadStatus.loading,
        clearData: !sameDate,
        clearFailure: true,
      ),
    );

    final shouldFetchNotices = _getInternalNotices != null && (state.notices.isEmpty || isRefresh);
    final staffingFuture = _getMyStaffing(date: dateKey, cancellation: cancellation);
    final noticesFuture = shouldFetchNotices ? _getInternalNotices(page: 1, cancellation: cancellation) : null;

    final result = await staffingFuture;
    final noticesResult = noticesFuture == null ? null : await noticesFuture;
    if (emit.isDone || cancellation.isCancelled || SchoolTime.dateKey(state.selectedDate) != dateKey) return;

    final resolvedNotices = _resolveNotices(noticesResult, fallback: state.notices);
    final Failure? resolvedNoticesFailure = noticesResult == null
        ? state.noticesFailure
        : noticesResult.fold((f) => f is CancelledFailure ? state.noticesFailure : f, (_) => null);
    final clearNoticesFailure = noticesResult != null && resolvedNoticesFailure == null;

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        if (isRefresh && hasContent) {
          emit(
            state.copyWith(
              status: LoadStatus.success,
              notices: resolvedNotices,
              noticesFailure: resolvedNoticesFailure,
              clearNoticesFailure: clearNoticesFailure,
              failure: failure,
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: LoadStatus.failure,
              notices: resolvedNotices,
              noticesFailure: resolvedNoticesFailure,
              clearNoticesFailure: clearNoticesFailure,
              failure: failure,
            ),
          );
        }
      },
      (data) {
        emit(
          state.copyWith(
            status: data.isEmpty ? LoadStatus.empty : LoadStatus.success,
            data: data,
            notices: resolvedNotices,
            noticesFailure: resolvedNoticesFailure,
            clearNoticesFailure: clearNoticesFailure,
            clearFailure: true,
            lastUpdated: _clock(),
          ),
        );
      },
    );
  }

  List<InternalNotice> _resolveNotices(
    Result<InternalNoticesPage>? noticesResult, {
    required List<InternalNotice> fallback,
  }) {
    if (noticesResult == null) return fallback;
    return noticesResult.fold((_) => fallback, (page) => page.items);
  }

  @override
  Future<void> close() {
    _activeCancellation?.cancel();
    return super.close();
  }
}
