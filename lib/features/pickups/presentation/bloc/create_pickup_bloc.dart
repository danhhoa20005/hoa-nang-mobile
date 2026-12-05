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

part 'create_pickup_event.dart';
part 'create_pickup_state.dart';

/// Biểu mẫu phụ huynh đăng ký người đón (`/parent/pickups/new`).
class CreatePickupBloc extends Bloc<CreatePickupEvent, CreatePickupState> {
  CreatePickupBloc({
    required GetStudentDetail getStudentDetail,
    required CreatePickup createPickup,
    String Function()? today,
  }) : _getStudentDetail = getStudentDetail,
       _createPickup = createPickup,
       _today = today ?? SchoolTime.todayKey,
       super(const CreatePickupState()) {
    on<CreatePickupStarted>(_onStarted, transformer: restartable());
    on<CreatePickupReset>(_onReset);
    on<CreatePickupPickerSelected>(_onPickerSelected);
    on<CreatePickupDateChanged>(_onDateChanged);
    on<CreatePickupTimeChanged>(_onTimeChanged);
    on<CreatePickupNoteChanged>(_onNoteChanged);
    on<CreatePickupSubmitted>(_onSubmitted, transformer: droppable());
  }

  final GetStudentDetail _getStudentDetail;
  final CreatePickup _createPickup;
  final String Function() _today;
  Cancellation? _cancellation;
  int _generation = 0;

  void _onReset(CreatePickupReset event, Emitter<CreatePickupState> emit) {
    _cancellation?.cancel();
    _generation++;
    emit(const CreatePickupState());
  }

  Future<void> _onStarted(CreatePickupStarted event, Emitter<CreatePickupState> emit) async {
    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final gen = ++_generation;
    final today = _today();
    final keepDraft = event.preserveDraft && state.studentId == event.studentId;
    final date = keepDraft && state.pickupDate.compareTo(today) >= 0
        ? state.pickupDate
        : ((event.initialDate != null && event.initialDate!.compareTo(today) >= 0) ? event.initialDate! : today);
    final preservedPickerId = keepDraft ? state.selectedPickerId : null;
    final preservedTime = keepDraft ? state.expectedPickupTime : null;
    final preservedNote = keepDraft ? state.note : '';

    emit(
      CreatePickupState(
        studentId: event.studentId,
        pickupDate: date,
        initialDate: keepDraft && state.initialDate.isNotEmpty ? state.initialDate : date,
        selectedPickerId: preservedPickerId,
        initialPickerId: keepDraft ? state.initialPickerId : null,
        expectedPickupTime: preservedTime,
        note: preservedNote,
        pickers: keepDraft ? state.pickers : const [],
        loadStatus: keepDraft && state.pickers.isNotEmpty ? LoadStatus.refreshing : LoadStatus.loading,
      ),
    );
    final result = await _getStudentDetail(event.studentId, cancellation: cancellation);
    final scopeChanged = state.studentId != event.studentId || _generation != gen;
    if (emit.isDone || isClosed || cancellation.isCancelled || scopeChanged) return;
    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(
          state.copyWith(
            loadStatus: keepDraft && state.pickers.isNotEmpty ? LoadStatus.success : LoadStatus.failure,
            loadFailure: () => failure,
          ),
        );
      },
      (detail) {
        final active = detail.authorizedPickers.where((p) => p.isActive).toList(growable: false);
        final defaultPicker = active.length == 1 ? active.first.id : null;
        final resolvedPicker = keepDraft && preservedPickerId != null && active.any((p) => p.id == preservedPickerId)
            ? preservedPickerId
            : defaultPicker;
        emit(
          state.copyWith(
            loadStatus: active.isEmpty ? LoadStatus.empty : LoadStatus.success,
            pickers: active,
            selectedPickerId: () => resolvedPicker,
            initialPickerId: () => defaultPicker,
            loadFailure: () => null,
            submitStatus: SubmitStatus.idle,
            submitFailure: () => null,
          ),
        );
      },
    );
  }

  void _onPickerSelected(CreatePickupPickerSelected event, Emitter<CreatePickupState> emit) {
    if (state.submitStatus == SubmitStatus.submitting) return;
    emit(state.copyWith(selectedPickerId: () => event.pickerId, submitStatus: SubmitStatus.idle));
  }

  void _onDateChanged(CreatePickupDateChanged event, Emitter<CreatePickupState> emit) {
    if (state.submitStatus == SubmitStatus.submitting) return;
    if (event.dateKey.compareTo(_today()) < 0) return;
    emit(state.copyWith(pickupDate: event.dateKey, submitStatus: SubmitStatus.idle));
  }

  void _onTimeChanged(CreatePickupTimeChanged event, Emitter<CreatePickupState> emit) {
    if (state.submitStatus == SubmitStatus.submitting) return;
    emit(state.copyWith(expectedPickupTime: () => event.timeHm, submitStatus: SubmitStatus.idle));
  }

  void _onNoteChanged(CreatePickupNoteChanged event, Emitter<CreatePickupState> emit) {
    if (state.submitStatus == SubmitStatus.submitting) return;
    emit(state.copyWith(note: event.note, submitStatus: SubmitStatus.idle));
  }

  Future<void> _onSubmitted(CreatePickupSubmitted event, Emitter<CreatePickupState> emit) async {
    final studentId = state.studentId;
    if (state.submitStatus == SubmitStatus.submitting ||
        state.submitStatus == SubmitStatus.success ||
        studentId == null) {
      return;
    }
    final pickupDate = state.pickupDate;
    final gen = _generation;

    emit(state.copyWith(submitStatus: SubmitStatus.submitting, submitFailure: () => null));
    final result = await _createPickup(
      CreatePickupParams(
        studentId: studentId,
        pickerId: state.selectedPickerId ?? '',
        pickupDate: pickupDate,
        expectedPickupTime: state.expectedPickupTime ?? '',
        note: state.note,
      ),
    );
    final scopeChanged = state.studentId != studentId || state.pickupDate != pickupDate || _generation != gen;
    if (emit.isDone || isClosed || scopeChanged) return;

    result.fold(
      (failure) => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: () => failure)),
      (record) => emit(state.copyWith(submitStatus: SubmitStatus.success, createdRecord: () => record)),
    );
  }

  @override
  Future<void> close() {
    _generation++;
    _cancellation?.cancel();
    return super.close();
  }
}
