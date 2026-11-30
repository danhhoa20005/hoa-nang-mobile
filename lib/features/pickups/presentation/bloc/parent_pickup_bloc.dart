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

  Future<void> _onStudentChanged(ParentPickupStudentChanged event, Emitter<ParentPickupState> emit) async {
    if (event.studentId == state.studentId &&
        event.pickupDate == state.selectedDate &&
        state.status.hasContent &&
        !event.force) {
      return;
    }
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
    final studentId = state.studentId!;
    final selectedDate = state.selectedDate;
    final detailFuture = _getStudentDetail(studentId, cancellation: cancellation);
    final pickupsFuture = _getPickups(studentId: studentId, pickupDate: selectedDate, cancellation: cancellation);
    final detailResult = await detailFuture;
    final pickupsResult = await pickupsFuture;
    // NOTE: bỏ qua response của con cũ / ngày cũ khi phụ huynh đã đổi lựa chọn.
    if (cancellation.isCancelled || state.studentId != studentId || state.selectedDate != selectedDate) return;

    final pickersFailure = detailResult.failureOrNull;
    final recordsFailure = pickupsResult.failureOrNull;
    if (pickersFailure is CancelledFailure || recordsFailure is CancelledFailure) return;

    final pickers = detailResult.valueOrNull?.authorizedPickers ?? state.authorizedPickers;
    final records = pickupsResult.valueOrNull ?? state.records;
    final bothFailed = pickersFailure != null && recordsFailure != null;
    final next = state.copyWith(
      todayKey: _today(),
      authorizedPickers: pickers,
      records: records,
      pickersFailure: () => pickersFailure,
      recordsFailure: () => recordsFailure,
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
    final studentId = state.studentId!;
    final selectedDate = state.selectedDate;
    final result = await _getPickups(studentId: studentId, pickupDate: selectedDate, cancellation: cancellation);
    if (cancellation.isCancelled || state.studentId != studentId || state.selectedDate != selectedDate) return;
    final failure = result.failureOrNull;
    if (failure is CancelledFailure) return;

    emit(
      state.copyWith(
        status: LoadStatus.success,
        records: result.valueOrNull ?? state.records,
        recordsFailure: () => failure,
        lastUpdated: failure == null ? _now() : state.lastUpdated,
        hasLoadedOnce: true,
      ),
    );
  }

  Future<void> _onCancelRequested(ParentPickupCancelRequested event, Emitter<ParentPickupState> emit) async {
    if (state.cancelStatus == SubmitStatus.submitting) return;
    emit(
      state.copyWith(
        cancelStatus: SubmitStatus.submitting,
        cancellingId: () => event.pickupId,
        cancelFailure: () => null,
        cancelMessage: () => null,
      ),
    );
    final result = await _cancelPickup(pickupId: event.pickupId, reason: event.reason);
    result.fold(
      (failure) => emit(
        state.copyWith(cancelStatus: SubmitStatus.failure, cancellingId: () => null, cancelFailure: () => failure),
      ),
      (message) {
        emit(
          state.copyWith(cancelStatus: SubmitStatus.success, cancellingId: () => null, cancelMessage: () => message),
        );
        // NOTE: chỉ đồng bộ trạng thái hủy bằng dữ liệu thật tải lại từ server.
        add(const ParentPickupRefreshed());
      },
    );
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
