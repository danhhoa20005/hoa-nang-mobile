import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/domain/usecases/student_usecases.dart';
import '../../domain/entities/pickup_entities.dart';
import '../../domain/usecases/pickup_usecases.dart';

part 'parent_pickup_event.dart';
part 'parent_pickup_state.dart';

/// Màn Đón trẻ của phụ huynh: danh sách người được ủy quyền + lịch đón theo con.
///
/// SECURITY: TUYỆT ĐỐI không optimistic update khi hủy lịch; chỉ cập nhật lại
/// danh sách sau khi server xác nhận thành công.
class ParentPickupBloc extends Bloc<ParentPickupEvent, ParentPickupState> {
  ParentPickupBloc({
    required GetStudentPickups getPickups,
    required GetStudentDetail getStudentDetail,
    required CancelPickup cancelPickup,
    String Function()? today,
    DateTime Function()? now,
  }) : _getPickups = getPickups,
       _getStudentDetail = getStudentDetail,
       _cancelPickup = cancelPickup,
       _today = today ?? SchoolTime.todayKey,
       _now = now ?? DateTime.now,
       super(const ParentPickupState()) {
    on<ParentPickupStudentChanged>(_onStudentChanged, transformer: restartable());
    on<ParentPickupDateChanged>(_onDateChanged, transformer: restartable());
    on<ParentPickupRefreshed>(_onRefreshed, transformer: restartable());
    on<ParentPickupCancelRequested>(_onCancelRequested, transformer: droppable());
  }

  final GetStudentPickups _getPickups;
  final GetStudentDetail _getStudentDetail;
  final CancelPickup _cancelPickup;
  final String Function() _today;
  final DateTime Function() _now;
  Cancellation? _cancellation;
  int _generation = 0;
  int _loadGeneration = 0;

  Future<void> _onStudentChanged(ParentPickupStudentChanged event, Emitter<ParentPickupState> emit) async {
    if (event.studentId == state.studentId &&
        event.pickupDate == state.selectedDate &&
        state.status.hasContent &&
        !event.force) {
      return;
    }
    _generation++;
    _cancellation?.cancel();
    emit(
      ParentPickupState(
        studentId: event.studentId,
        selectedDate: event.pickupDate,
        todayKey: _today(),
        status: LoadStatus.loading,
      ),
    );
    await _loadAll(emit);
  }

  Future<void> _onDateChanged(ParentPickupDateChanged event, Emitter<ParentPickupState> emit) async {
    if (state.studentId == null) return;
    _generation++;
    _cancellation?.cancel();
    emit(
      state.copyWith(
        selectedDate: () => event.pickupDate,
        todayKey: _today(),
        status: state.hasLoadedOnce ? LoadStatus.refreshing : LoadStatus.loading,
        cancelStatus: SubmitStatus.idle,
      ),
    );
    await _loadPickupsOnly(emit);
  }

  Future<void> _onRefreshed(ParentPickupRefreshed event, Emitter<ParentPickupState> emit) async {
    if (state.studentId == null) return;
    emit(state.copyWith(todayKey: _today(), status: state.hasLoadedOnce ? LoadStatus.refreshing : LoadStatus.loading));
    await _loadAll(emit);
  }

  Future<void> _loadAll(Emitter<ParentPickupState> emit) async {
    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final studentId = state.studentId;
    if (studentId == null) return;
    final selectedDate = state.selectedDate;
    final todayKey = state.todayKey.isNotEmpty ? state.todayKey : _today();
    final scopeGen = _generation;
    final loadGen = ++_loadGeneration;

    final detailFuture = _getStudentDetail(studentId, cancellation: cancellation);
    final pickupsFuture = _fetchRecords(
      studentId: studentId,
      selectedDate: selectedDate,
      todayKey: todayKey,
      cancellation: cancellation,
    );
    final detailResult = await detailFuture;
    final pickupsOutcome = await pickupsFuture;

    // NOTE: bỏ qua response của con cũ / ngày cũ / request cũ hoặc khi BLoC đã đóng.
    final scopeChanged =
        state.studentId != studentId ||
        state.selectedDate != selectedDate ||
        _generation != scopeGen ||
        _loadGeneration != loadGen;
    if (emit.isDone || isClosed || cancellation.isCancelled || scopeChanged) return;

    final pickersFailure = detailResult.failureOrNull;
    final recordsFailure = pickupsOutcome.failure;
    if (pickersFailure is CancelledFailure || pickupsOutcome.cancelled) return;

    final pickers = detailResult.valueOrNull?.authorizedPickers ?? state.authorizedPickers;
    final records = pickupsOutcome.records ?? state.records;
    final bothFailed = pickersFailure != null && recordsFailure != null;
    final wasUnknownCancel =
        state.cancelStatus == SubmitStatus.failure &&
        (state.cancelFailure is TimeoutFailure || state.cancelFailure is NetworkFailure);
    final clearUnknownCancel = wasUnknownCancel && !bothFailed;
    final next = state.copyWith(
      todayKey: _today(),
      authorizedPickers: pickers,
      records: records,
      pickersFailure: () => pickersFailure,
      recordsFailure: () => recordsFailure,
      cancelStatus: clearUnknownCancel ? SubmitStatus.idle : state.cancelStatus,
      cancelFailure: clearUnknownCancel ? () => null : null,
      lastUpdated: (!bothFailed) ? _now() : state.lastUpdated,
      hasLoadedOnce: true,
    );
    final status = (bothFailed && next.authorizedPickers.isEmpty && next.records.isEmpty)
        ? LoadStatus.failure
        : LoadStatus.success;
    emit(next.copyWith(status: status));
  }

  Future<void> _loadPickupsOnly(Emitter<ParentPickupState> emit) async {
    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final studentId = state.studentId;
    if (studentId == null) return;
    final selectedDate = state.selectedDate;
    final todayKey = state.todayKey.isNotEmpty ? state.todayKey : _today();
    final scopeGen = _generation;
    final loadGen = ++_loadGeneration;

    final outcome = await _fetchRecords(
      studentId: studentId,
      selectedDate: selectedDate,
      todayKey: todayKey,
      cancellation: cancellation,
    );
    final scopeChanged =
        state.studentId != studentId ||
        state.selectedDate != selectedDate ||
        _generation != scopeGen ||
        _loadGeneration != loadGen;
    if (emit.isDone || isClosed || cancellation.isCancelled || scopeChanged) return;
    if (outcome.cancelled) return;

    emit(
      state.copyWith(
        status: LoadStatus.success,
        records: outcome.records ?? state.records,
        recordsFailure: () => outcome.failure,
        lastUpdated: outcome.failure == null ? _now() : state.lastUpdated,
        hasLoadedOnce: true,
      ),
    );
  }

  /// Khi chưa lọc theo một ngày cụ thể (`selectedDate == null`), tải song song
  /// lịch đón của hôm nay và ngày mai để phụ huynh luôn thấy lịch vừa đăng ký
  /// cho ngày mai sau khi mở lại ứng dụng.
  Future<({List<PickupRecord>? records, Failure? failure, bool cancelled})> _fetchRecords({
    required String studentId,
    required String? selectedDate,
    required String todayKey,
    required Cancellation cancellation,
  }) async {
    if (selectedDate != null && selectedDate.isNotEmpty) {
      final result = await _getPickups(studentId: studentId, pickupDate: selectedDate, cancellation: cancellation);
      final failure = result.failureOrNull;
      if (failure is CancelledFailure) return (records: null, failure: null, cancelled: true);
      return (records: result.valueOrNull, failure: failure, cancelled: false);
    }

    final tomorrowKey = _tomorrowKey(todayKey);
    final todayFuture = _getPickups(studentId: studentId, pickupDate: todayKey, cancellation: cancellation);
    final tomorrowFuture = _getPickups(studentId: studentId, pickupDate: tomorrowKey, cancellation: cancellation);
    final todayResult = await todayFuture;
    final tomorrowResult = await tomorrowFuture;

    final todayFailure = todayResult.failureOrNull;
    final tomorrowFailure = tomorrowResult.failureOrNull;
    if (todayFailure is CancelledFailure || tomorrowFailure is CancelledFailure) {
      return (records: null, failure: null, cancelled: true);
    }
    if (todayFailure != null && tomorrowFailure != null) {
      return (records: null, failure: todayFailure, cancelled: false);
    }

    final byId = <String, PickupRecord>{};
    for (final rec in [...?todayResult.valueOrNull, ...?tomorrowResult.valueOrNull]) {
      byId[rec.id] = rec;
    }
    final merged = byId.values.toList(growable: false)
      ..sort((a, b) {
        final dateCmp = a.pickupDate.compareTo(b.pickupDate);
        if (dateCmp != 0) return dateCmp;
        return a.expectedPickupTime.compareTo(b.expectedPickupTime);
      });
    return (records: merged, failure: todayFailure ?? tomorrowFailure, cancelled: false);
  }

  String _tomorrowKey(String todayKey) {
    final parsed = SchoolTime.parseDateKey(todayKey);
    if (parsed == null) {
      final now = SchoolTime.now();
      return SchoolTime.dateKey(DateTime(now.year, now.month, now.day + 1));
    }
    return SchoolTime.dateKey(DateTime(parsed.year, parsed.month, parsed.day + 1));
  }

  Future<void> _onCancelRequested(ParentPickupCancelRequested event, Emitter<ParentPickupState> emit) async {
    if (state.cancelStatus == SubmitStatus.submitting) return;
    final studentId = state.studentId;
    final selectedDate = state.selectedDate;
    final scopeGen = _generation;

    emit(
      state.copyWith(
        cancelStatus: SubmitStatus.submitting,
        cancellingId: () => event.pickupId,
        cancelFailure: () => null,
        cancelMessage: () => null,
      ),
    );
    final result = await _cancelPickup(pickupId: event.pickupId, reason: event.reason);
    final scopeChanged = state.studentId != studentId || state.selectedDate != selectedDate || _generation != scopeGen;
    if (emit.isDone || isClosed || scopeChanged) return;

    result.fold(
      (failure) {
        emit(
          state.copyWith(cancelStatus: SubmitStatus.failure, cancellingId: () => null, cancelFailure: () => failure),
        );
        if (failure is ConflictFailure && !isClosed) {
          add(const ParentPickupRefreshed());
        }
      },
      (message) {
        emit(
          state.copyWith(cancelStatus: SubmitStatus.success, cancellingId: () => null, cancelMessage: () => message),
        );
        // NOTE: chỉ đồng bộ trạng thái hủy bằng dữ liệu thật tải lại từ server.
        if (!isClosed) add(const ParentPickupRefreshed());
      },
    );
  }

  @override
  Future<void> close() {
    _generation++;
    _loadGeneration++;
    _cancellation?.cancel();
    return super.close();
  }
}
