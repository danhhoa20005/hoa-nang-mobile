import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/features/tuition/domain/entities/invoice_adjustment.dart';
import 'package:hoa_nang_mobile/features/tuition/domain/entities/payment_receipt.dart';
import 'package:hoa_nang_mobile/features/tuition/domain/entities/payment_record.dart';
import 'package:hoa_nang_mobile/features/tuition/domain/entities/tuition_invoice.dart';
import 'package:hoa_nang_mobile/features/tuition/domain/repositories/tuition_repository.dart';
import 'package:hoa_nang_mobile/features/tuition/domain/usecases/get_invoice_adjustments_usecase.dart';
import 'package:hoa_nang_mobile/features/tuition/domain/usecases/get_invoice_payments_usecase.dart';
import 'package:hoa_nang_mobile/features/tuition/domain/usecases/get_payment_receipt_usecase.dart';
import 'package:hoa_nang_mobile/features/tuition/domain/usecases/get_student_tuition_usecase.dart';
import 'package:hoa_nang_mobile/features/tuition/presentation/bloc/tuition_bloc.dart';
import 'package:hoa_nang_mobile/features/tuition/presentation/bloc/tuition_event.dart';
import 'package:hoa_nang_mobile/features/tuition/presentation/bloc/tuition_state.dart';

class _FakeTuitionRepository implements TuitionRepository {
  @override
  Future<List<TuitionInvoice>> getStudentTuition(String studentId) async {
    return const [
      TuitionInvoice(
        id: 'inv_10_2026',
        studentId: 'st_01',
        period: '10-2026',
        totalAmount: 3500000,
        paidAmount: 2000000,
        status: 'partial',
      ),
    ];
  }

  @override
  Future<List<PaymentRecord>> getInvoicePayments(String invoiceId) async {
    return const [
      PaymentRecord(
        id: 'pay_01',
        invoiceId: 'inv_10_2026',
        amount: 2000000,
        paymentMethod: 'transfer',
      ),
    ];
  }

  @override
  Future<List<InvoiceAdjustment>> getInvoiceAdjustments(
    String invoiceId,
  ) async {
    return const [];
  }

  @override
  Future<PaymentReceipt> getPaymentReceipt(String paymentId) async {
    return PaymentReceipt(
      paymentId: paymentId,
      receiptNumber: 'BL-2026-0001',
      amount: 2000000,
      studentName: 'Bé Nguyễn An Nhiên',
      period: '10-2026',
      paymentMethod: 'bank_transfer',
    );
  }
}

void main() {
  group('TuitionBloc — Học phí chỉ đọc & tổng hợp công nợ (M2-05)', () {
    late _FakeTuitionRepository repo;
    late TuitionBloc bloc;

    setUp(() {
      repo = _FakeTuitionRepository();
      bloc = TuitionBloc(
        getStudentTuitionUseCase: GetStudentTuitionUseCase(repo),
        getInvoicePaymentsUseCase: GetInvoicePaymentsUseCase(repo),
        getInvoiceAdjustmentsUseCase: GetInvoiceAdjustmentsUseCase(repo),
        getPaymentReceiptUseCase: GetPaymentReceiptUseCase(repo),
      );
    });

    tearDown(() => bloc.close());

    blocTest<TuitionBloc, TuitionState>(
      'tính đúng tổng phải thu, đã đóng và còn nợ max(0, total - paid)',
      build: () => bloc,
      act: (b) => b.add(const StudentTuitionRequested('st_01')),
      verify: (b) {
        expect(b.state.loadStatus, TuitionLoadStatus.success);
        expect(b.state.totalAmountSum, 3500000);
        expect(b.state.paidAmountSum, 2000000);
        expect(b.state.remainingAmountSum, 1500000);
      },
    );

    blocTest<TuitionBloc, TuitionState>(
      'nạp lịch sử thanh toán chi tiết của hóa đơn',
      build: () => bloc,
      act: (b) => b.add(const InvoiceDetailRequested('inv_10_2026')),
      verify: (b) {
        expect(b.state.detailStatus, TuitionLoadStatus.success);
        expect(b.state.payments.length, 1);
        expect(b.state.payments.first.amount, 2000000);
      },
    );

    blocTest<TuitionBloc, TuitionState>(
      'tải biên lai thanh toán điện tử khi phát PaymentReceiptRequested',
      build: () => bloc,
      act: (b) => b.add(const PaymentReceiptRequested('pay_01')),
      verify: (b) {
        expect(b.state.isReceiptLoading, isFalse);
        expect(b.state.activeReceipt?.receiptNumber, 'BL-2026-0001');
        expect(b.state.activeReceipt?.amount, 2000000);
      },
    );
  });
}
