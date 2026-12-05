import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/leave_request.dart';
import '../../domain/usecases/leave_request_usecases.dart';

part 'leave_request_form_event.dart';
part 'leave_request_form_state.dart';

/// Gửi đơn xin nghỉ mới. Dùng `droppable()` để chặn bấm đúp gửi trùng.
class LeaveRequestFormBloc extends Bloc<LeaveRequestFormEvent, LeaveRequestFormState> {
  LeaveRequestFormBloc(this._submit) : super(const LeaveRequestFormState()) {
    on<LeaveRequestSubmitted>(_onSubmitted, transformer: droppable());
    on<LeaveRequestFormUnknownWriteCleared>((_, emit) => emit(const LeaveRequestFormState()));
  }

  final SubmitLeaveRequest _submit;

  Future<void> _onSubmitted(LeaveRequestSubmitted event, Emitter<LeaveRequestFormState> emit) async {
    if (state.status == SubmitStatus.submitting || state.status == SubmitStatus.success) return;
    emit(const LeaveRequestFormState(status: SubmitStatus.submitting));
    final result = await _submit(event.draft);
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(LeaveRequestFormState(status: SubmitStatus.failure, failure: failure)),
      (_) => emit(const LeaveRequestFormState(status: SubmitStatus.success)),
    );
  }
}
