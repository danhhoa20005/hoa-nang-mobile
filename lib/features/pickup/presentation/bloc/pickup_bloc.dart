import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../core/utils/validators.dart';
import '../../../students/domain/usecases/get_student_detail_usecase.dart';
import '../../domain/entities/pickup_record.dart';
import '../../domain/usecases/cancel_pickup_record_usecase.dart';
import '../../domain/usecases/confirm_pickup_record_usecase.dart';
import '../../domain/usecases/create_pickup_record_usecase.dart';
import '../../domain/usecases/get_pickup_records_usecase.dart';
import 'pickup_event.dart';
import 'pickup_state.dart';

/// Bloc quản lý trạng thái và nghiệp vụ Đón trẻ (`pickup`).
class PickupBloc extends Bloc<PickupEvent, PickupState> {
  PickupBloc({
    required this.getPickupRecordsUseCase,
    required this.createPickupRecordUseCase,
    required this.cancelPickupRecordUseCase,
    required this.confirmPickupRecordUseCase,
    this.getStudentDetailUseCase,
    String? initialPickerId,
    String? initialPickupDate,
  }) : super(
         PickupState(
           selectedPickerId: initialPickerId ?? '',
           pickupDate: initialPickupDate ?? SchoolDateUtils.todayWorkDateKey(),
         ),
       ) {
    on<PickupRecordsRequested>(_onRecordsRequested);
    on<PickupPickerSelected>(_onPickerSelected);
    on<PickupDateChanged>(_onDateChanged);
    on<PickupExpectedTimeChanged>(_onTimeChanged);
    on<PickupNoteChanged>(_onNoteChanged);
    on<PickupCreateSubmitted>(_onCreateSubmitted);
    on<PickupCancelRequested>(_onCancelRequested);
    on<PickupConfirmRequested>(_onConfirmRequested);
  }

  final GetPickupRecordsUseCase getPickupRecordsUseCase;
  final CreatePickupRecordUseCase createPickupRecordUseCase;
  final CancelPickupRecordUseCase cancelPickupRecordUseCase;
  final ConfirmPickupRecordUseCase confirmPickupRecordUseCase;
  final GetStudentDetailUseCase? getStudentDetailUseCase;
  int _requestGeneration = 0;

  void _onPickerSelected(PickupPickerSelected e, Emitter<PickupState> emit) =>
      emit(state.copyWith(selectedPickerId: e.pickerId, clearError: true));

  void _onDateChanged(PickupDateChanged e, Emitter<PickupState> emit) =>
      emit(state.copyWith(pickupDate: e.pickupDate, clearError: true));

  void _onTimeChanged(PickupExpectedTimeChanged e, Emitter<PickupState> emit) =>
      emit(
        state.copyWith(
          expectedPickupTime: e.expectedPickupTime,
          clearError: true,
        ),
      );

  void _onNoteChanged(PickupNoteChanged e, Emitter<PickupState> emit) =>
      emit(state.copyWith(note: e.note, clearError: true));

  /// Tải danh sách bản ghi đón trẻ với cơ chế chống ghi đè kết quả cũ (`_requestGeneration`).
  Future<void> _onRecordsRequested(
    PickupRecordsRequested event,
    Emitter<PickupState> emit,
  ) async {
    final gen = ++_requestGeneration;
    final sid = event.studentId ?? state.activeStudentId;
    final cid = event.classroomId ?? state.activeClassroomId;
    final date = event.pickupDate ?? state.pickupDate;
    final changed =
        sid != state.activeStudentId || cid != state.activeClassroomId;
    emit(
      state.startLoadingScope(
        studentId: sid,
        classroomId: cid,
        date: date,
        changed: changed,
        generation: gen,
      ),
    );
    try {
      final d = date.isEmpty ? null : date;
      final items = await getPickupRecordsUseCase(
        GetPickupRecordsParams(pickupDate: d, studentId: sid, classroomId: cid),
      );
      final pickers = await _resolvePickers(changed, sid);
      if (emit.isDone || gen != _requestGeneration) return;
      final s = items.isEmpty
          ? PickupLoadStatus.empty
          : PickupLoadStatus.success;
      emit(
        state.copyWith(
          loadStatus: s,
          records: items,
          availablePickers: pickers,
        ),
      );
    } on AppException catch (e) {
      if (emit.isDone || gen != _requestGeneration) return;
      const fail = PickupLoadStatus.failure;
      emit(state.copyWith(loadStatus: fail, errorMessage: e.userMessage));
    }
  }

  Future<List<PickupPickerCandidate>> _resolvePickers(
    bool changed,
    String? id,
  ) async {
    final cur = changed
        ? const <PickupPickerCandidate>[]
        : state.availablePickers;
    if (cur.isNotEmpty ||
        getStudentDetailUseCase == null ||
        (id ?? '').isEmpty) {
      return cur;
    }
    try {
      final d = await getStudentDetailUseCase!(id!);
      return [
        for (final p in d.authorizedPickers)
          if (p.isActive && p.id.isNotEmpty)
            PickupPickerCandidate(
              id: p.id,
              fullName: p.fullName,
              phone: p.phone,
              relationship: p.relationship,
              vehiclePlate: p.vehiclePlate,
            ),
      ];
    } catch (_) {
      return const [];
    }
  }

  /// Xử lý tạo lịch đón trẻ mới, chặn gửi trùng và kiểm tra định dạng giờ đón `HH:mm`.
  Future<void> _onCreateSubmitted(
    PickupCreateSubmitted event,
    Emitter<PickupState> emit,
  ) async {
    if (state.isSubmitting) return;
    final err = state.selectedPickerId.trim().isEmpty
        ? 'Vui lòng chọn người được ủy quyền đón trẻ.'
        : Validators.validateExpectedPickupTime(state.expectedPickupTime);
    if (err != null) {
      const fail = PickupSubmissionStatus.failure;
      return emit(state.copyWith(submissionStatus: fail, errorMessage: err));
    }
    final p = CreatePickupRecordParams(
      studentId: event.studentId,
      pickerId: state.selectedPickerId,
      pickupDate: state.pickupDate,
      expectedPickupTime: state.expectedPickupTime,
      note: state.note,
    );
    await _runMutation(
      emit,
      'Đã đăng ký lịch đón trẻ thành công.',
      () => createPickupRecordUseCase(p),
      appendCreated: true,
    );
  }

  /// Xử lý hủy lịch đón trẻ đang ở trạng thái `scheduled`.
  Future<void> _onCancelRequested(
    PickupCancelRequested e,
    Emitter<PickupState> emit,
  ) => _runMutation(
    emit,
    'Đã hủy lịch đón trẻ.',
    () => cancelPickupRecordUseCase(
      CancelPickupRecordParams(pickupId: e.pickupId, reason: e.reason),
    ),
  );

  /// Xử lý xác nhận bàn giao trẻ dành cho Giáo viên.
  Future<void> _onConfirmRequested(
    PickupConfirmRequested e,
    Emitter<PickupState> emit,
  ) {
    final p = ConfirmPickupRecordParams(
      pickupId: e.pickupId,
      confirmationNote: e.confirmationNote,
      photoCompared: e.photoCompared,
      vehicleCompared: e.vehicleCompared,
    );
    return _runMutation(
      emit,
      'Đã xác nhận bàn giao trẻ thành công.',
      () => confirmPickupRecordUseCase(p),
    );
  }

  Future<void> _runMutation(
    Emitter<PickupState> emit,
    String msg,
    Future<PickupRecord> Function() execute, {
    bool appendCreated = false,
  }) async {
    if (state.isSubmitting) return;
    emit(state.startSubmitting());
    try {
      final rec = await execute();
      if (emit.isDone) return;
      final next = appendCreated
          ? [rec, ...state.records]
          : state.records.map((r) => r.id == rec.id ? rec : r).toList();
      const ok = PickupSubmissionStatus.success;
      emit(
        state.copyWith(submissionStatus: ok, records: next, actionMessage: msg),
      );
    } on AppException catch (e) {
      if (emit.isDone) return;
      const fail = PickupSubmissionStatus.failure;
      emit(state.copyWith(submissionStatus: fail, errorMessage: e.userMessage));
    }
  }
}
