import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/app_exception.dart';
import '../../domain/entities/invoice_adjustment.dart';
import '../../domain/entities/payment_record.dart';
import '../../domain/usecases/get_invoice_adjustments_usecase.dart';
import '../../domain/usecases/get_invoice_payments_usecase.dart';
import '../../domain/usecases/get_payment_receipt_usecase.dart';
import '../../domain/usecases/get_student_tuition_usecase.dart';
import 'tuition_event.dart';
import 'tuition_state.dart';

/// Bloc quản lý toàn bộ trạng thái tra cứu Học phí chỉ đọc (`tuition`) và Biên lai điện tử.
///
/// Áp dụng cơ chế `_requestGeneration` để chống rò rỉ dữ liệu học phí giữa các con.
class TuitionBloc extends Bloc<TuitionEvent, TuitionState> {
  TuitionBloc({
    required this.getStudentTuitionUseCase,
    required this.getInvoicePaymentsUseCase,
    required this.getInvoiceAdjustmentsUseCase,
    this.getPaymentReceiptUseCase,
  }) : super(const TuitionState()) {
    on<StudentTuitionRequested>(_onStudentTuitionRequested);
    on<InvoiceDetailRequested>(_onInvoiceDetailRequested);
    on<PaymentReceiptRequested>(_onPaymentReceiptRequested);
  }

  final GetStudentTuitionUseCase getStudentTuitionUseCase;
  final GetInvoicePaymentsUseCase getInvoicePaymentsUseCase;
  final GetInvoiceAdjustmentsUseCase getInvoiceAdjustmentsUseCase;
  final GetPaymentReceiptUseCase? getPaymentReceiptUseCase;
  int _requestGeneration = 0;

  /// Xử lý tải danh sách hóa đơn của học sinh, xóa dữ liệu cũ nếu đổi `studentId`.
  Future<void> _onStudentTuitionRequested(
    StudentTuitionRequested event,
    Emitter<TuitionState> emit,
  ) async {
    final currentGeneration = ++_requestGeneration;
    final studentChanged = event.studentId != state.activeStudentId;

    emit(
      state.copyWith(
        loadStatus: TuitionLoadStatus.loading,
        activeStudentId: event.studentId,
        invoices: studentChanged ? const [] : state.invoices,
        requestGeneration: currentGeneration,
        clearReceipt: true,
        clearError: true,
      ),
    );

    try {
      final invoices = await getStudentTuitionUseCase(event.studentId);
      if (emit.isDone || currentGeneration != _requestGeneration) return;
      emit(
        state.copyWith(
          loadStatus: invoices.isEmpty
              ? TuitionLoadStatus.empty
              : TuitionLoadStatus.success,
          invoices: invoices,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone || currentGeneration != _requestGeneration) return;
      emit(
        state.copyWith(
          loadStatus: TuitionLoadStatus.failure,
          errorMessage: error.userMessage,
        ),
      );
    }
  }

  /// Xử lý tải lịch sử đóng tiền và điều chỉnh của một hóa đơn cụ thể.
  Future<void> _onInvoiceDetailRequested(
    InvoiceDetailRequested event,
    Emitter<TuitionState> emit,
  ) async {
    final currentGeneration = ++_requestGeneration;
    final invoiceChanged = event.invoiceId != state.activeInvoiceId;

    emit(
      state.copyWith(
        detailStatus: TuitionLoadStatus.loading,
        activeInvoiceId: event.invoiceId,
        payments: invoiceChanged ? const [] : state.payments,
        adjustments: invoiceChanged ? const [] : state.adjustments,
        requestGeneration: currentGeneration,
        clearReceipt: true,
        clearError: true,
      ),
    );

    try {
      final results = await Future.wait<Object>([
        getInvoicePaymentsUseCase(event.invoiceId),
        getInvoiceAdjustmentsUseCase(event.invoiceId),
      ]);
      if (emit.isDone || currentGeneration != _requestGeneration) return;
      final payments = results[0] as List<PaymentRecord>;
      final adjustments = results[1] as List<InvoiceAdjustment>;
      final isEmpty = payments.isEmpty && adjustments.isEmpty;

      emit(
        state.copyWith(
          detailStatus: isEmpty
              ? TuitionLoadStatus.empty
              : TuitionLoadStatus.success,
          payments: payments,
          adjustments: adjustments,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone || currentGeneration != _requestGeneration) return;
      emit(
        state.copyWith(
          detailStatus: TuitionLoadStatus.failure,
          errorMessage: error.userMessage,
        ),
      );
    }
  }

  /// Xử lý tải biên lai thanh toán điện tử khi phụ huynh chạm vào một giao dịch.
  Future<void> _onPaymentReceiptRequested(
    PaymentReceiptRequested event,
    Emitter<TuitionState> emit,
  ) async {
    final receiptUseCase = getPaymentReceiptUseCase;
    if (receiptUseCase == null || state.isReceiptLoading) return;

    emit(
      state.copyWith(
        isReceiptLoading: true,
        clearReceipt: true,
        clearError: true,
      ),
    );

    try {
      final receipt = await receiptUseCase(event.paymentId);
      if (emit.isDone) return;
      emit(state.copyWith(isReceiptLoading: false, activeReceipt: receipt));
    } on AppException catch (error) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          isReceiptLoading: false,
          errorMessage: error.userMessage,
        ),
      );
    }
  }
}
