import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/accounting_detail_entities.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../../domain/repositories/accounting_detail_repository.dart';
import '../../domain/repositories/accounting_ops_repository.dart';

part 'accountant_invoice_detail_event.dart';
part 'accountant_invoice_detail_state.dart';

/// BLoC tải chi tiết điều chỉnh & lịch sử thu của 1 hóa đơn (`AC04`) và hồ sơ học phí trẻ (`AC03`).
class AccountantInvoiceDetailBloc extends Bloc<AccountantInvoiceDetailEvent, AccountantInvoiceDetailState> {
  AccountantInvoiceDetailBloc(this._opsRepo, this._detailRepo) : super(const AccountantInvoiceDetailState()) {
    on<AccountantInvoiceDetailLoaded>(_onInvoiceDetailLoaded, transformer: restartable());
    on<AccountantStudentTuitionLoaded>(_onStudentTuitionLoaded, transformer: restartable());
  }

  final AccountingOpsRepository _opsRepo;
  final AccountingDetailRepository _detailRepo;
  Cancellation? _detailCancel;
  Cancellation? _studentCancel;

  @override
  Future<void> close() {
    _detailCancel?.cancel();
    _studentCancel?.cancel();
    return super.close();
  }

  Future<void> _onInvoiceDetailLoaded(
    AccountantInvoiceDetailLoaded event,
    Emitter<AccountantInvoiceDetailState> emit,
  ) async {
    emit(
      state.copyWith(
        detailStatus: LoadStatus.loading,
        adjustments: const [],
        payments: const [],
        clearAdjustmentsFailure: true,
        clearPaymentsFailure: true,
      ),
    );
    _detailCancel?.cancel();
    final c = _detailCancel = Cancellation();
    final (adjRes, payRes) = await (
      _detailRepo.getInvoiceAdjustments(event.invoiceId, cancellation: c),
      _opsRepo.getInvoicePayments(event.invoiceId, cancellation: c),
    ).wait;
    if (emit.isDone) return;

    if (adjRes.failureOrNull is CancelledFailure || payRes.failureOrNull is CancelledFailure) return;
    final allFailed = !adjRes.isSuccess && !payRes.isSuccess;
    emit(
      state.copyWith(
        detailStatus: allFailed ? LoadStatus.failure : LoadStatus.success,
        adjustments: adjRes.valueOrNull ?? const [],
        payments: payRes.valueOrNull ?? const [],
        adjustmentsFailure: adjRes.failureOrNull,
        clearAdjustmentsFailure: adjRes.isSuccess,
        paymentsFailure: payRes.failureOrNull,
        clearPaymentsFailure: payRes.isSuccess,
      ),
    );
  }

  Future<void> _onStudentTuitionLoaded(
    AccountantStudentTuitionLoaded event,
    Emitter<AccountantInvoiceDetailState> emit,
  ) async {
    emit(state.copyWith(studentStatus: LoadStatus.loading, studentInvoices: const [], clearStudentFailure: true));
    _studentCancel?.cancel();
    final c = _studentCancel = Cancellation();
    final res = await _detailRepo.getStudentTuition(event.studentId, cancellation: c);
    if (emit.isDone) return;
    res.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(state.copyWith(studentStatus: LoadStatus.failure, studentFailure: f));
      },
      (items) => emit(
        state.copyWith(
          studentStatus: items.isEmpty ? LoadStatus.empty : LoadStatus.success,
          studentInvoices: List.unmodifiable(items),
          clearStudentFailure: true,
        ),
      ),
    );
  }
}
