import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/tuition/domain/entities/tuition_entities.dart';
import 'package:school_mobile/features/tuition/domain/repositories/tuition_repository.dart';
import 'package:school_mobile/features/tuition/domain/usecases/tuition_usecases.dart';
import 'package:school_mobile/features/tuition/presentation/bloc/tuition_detail_bloc.dart';
import 'package:school_mobile/features/tuition/presentation/bloc/tuition_list_bloc.dart';
import 'package:school_mobile/features/tuition/presentation/bloc/tuition_receipt_bloc.dart';

class _MockTuitionRepo extends Mock implements TuitionRepository {}

final _fixedNow = DateTime.utc(2026, 11, 30, 4);

const _inv1 = TuitionInvoice(
  id: 'inv-1',
  studentId: 'stu-1',
  period: '11-2026',
  tuitionBase: 3200000,
  mealFee: 1100000,
  totalAmount: 4300000,
  paidAmount: 2000000,
  status: 'partial',
);

const _inv2 = TuitionInvoice(
  id: 'inv-2',
  studentId: 'stu-2',
  period: '11-2026',
  totalAmount: 4000000,
  paidAmount: 4000000,
  status: 'paid',
);

const _payment = TuitionPayment(
  id: 'pay-1',
  invoiceId: 'inv-1',
  receiptNumber: 'PT-202611-0001',
  amount: 2000000,
  method: 'bank_transfer',
);

const _receipt = TuitionReceipt(
  receiptNumber: 'PT-202611-0001',
  amount: 2000000,
  method: 'bank_transfer',
  studentName: 'Bé Gia Hân',
  period: '11-2026',
);

void main() {
  late _MockTuitionRepo repo;

  setUp(() => repo = _MockTuitionRepo());

  group('TuitionListBloc', () {
    TuitionListBloc build() => TuitionListBloc(GetStudentInvoices(repo), clock: () => _fixedNow);

    blocTest<TuitionListBloc, TuitionListState>(
      'tải danh sách hóa đơn thành công và tính đúng totalRemaining',
      setUp: () => when(
        () => repo.getStudentInvoices('stu-1', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([_inv1])),
      build: build,
      act: (b) => b.add(const TuitionListStarted('stu-1')),
      expect: () => [
        const TuitionListState(status: LoadStatus.loading, studentId: 'stu-1'),
        TuitionListState(
          status: LoadStatus.success,
          studentId: 'stu-1',
          invoices: const [_inv1],
          selectedPeriod: '11-2026',
          lastUpdated: _fixedNow,
        ),
      ],
      verify: (b) {
        expect(b.state.totalRemaining, 2300000);
        expect(b.state.unpaidCount, 1);
      },
    );

    blocTest<TuitionListBloc, TuitionListState>(
      'đổi con hủy request cũ (restartable + Cancellation)',
      setUp: () {
        final slow = Completer<Result<List<TuitionInvoice>>>();
        Cancellation? firstCancel;
        when(() => repo.getStudentInvoices('stu-1', cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
          firstCancel = inv.namedArguments[#cancellation] as Cancellation?;
          return slow.future;
        });
        when(() => repo.getStudentInvoices('stu-2', cancellation: any(named: 'cancellation'))).thenAnswer((_) async {
          expect(firstCancel?.isCancelled, isTrue);
          if (!slow.isCompleted) slow.complete(const Result.success([_inv1]));
          return const Result.success([_inv2]);
        });
      },
      build: build,
      act: (b) async {
        b.add(const TuitionListStarted('stu-1'));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        b.add(const TuitionListStarted('stu-2'));
      },
      wait: const Duration(milliseconds: 40),
      expect: () => [
        const TuitionListState(status: LoadStatus.loading, studentId: 'stu-1'),
        const TuitionListState(status: LoadStatus.loading, studentId: 'stu-2'),
        TuitionListState(
          status: LoadStatus.success,
          studentId: 'stu-2',
          invoices: const [_inv2],
          selectedPeriod: '11-2026',
          lastUpdated: _fixedNow,
        ),
      ],
    );

    blocTest<TuitionListBloc, TuitionListState>(
      'STT 30: lọc kết hợp selectedPeriod + statusFilter và tính đủ 3 tổng tiền',
      build: build,
      seed: () => TuitionListState(
        status: LoadStatus.success,
        studentId: 'stu-1',
        invoices: const [
          _inv1,
          TuitionInvoice(
            id: 'inv-oct',
            studentId: 'stu-1',
            period: '10-2026',
            totalAmount: 4000000,
            paidAmount: 4000000,
            status: 'paid',
          ),
        ],
        lastUpdated: _fixedNow,
      ),
      act: (b) {
        b
          ..add(const TuitionPeriodSelected('11-2026'))
          ..add(const TuitionStatusFilterChanged(TuitionStatusFilter.unpaid));
      },
      verify: (b) {
        expect(b.state.availablePeriods, ['11-2026', '10-2026']);
        expect(b.state.selectedPeriod, '11-2026');
        expect(b.state.statusFilter, TuitionStatusFilter.unpaid);
        expect(b.state.filteredInvoices, [_inv1]);
        expect(b.state.totalAmount, 8300000);
        expect(b.state.totalPaid, 6000000);
        expect(b.state.totalRemaining, 2300000);
      },
    );

    blocTest<TuitionListBloc, TuitionListState>(
      'P-09: mặc định chọn kỳ quá hạn/chưa đóng đầu tiên thay vì kỳ mới nhất đã thanh toán',
      setUp: () => when(() => repo.getStudentInvoices('stu-1', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success([
          TuitionInvoice(
            id: 'inv-dec',
            studentId: 'stu-1',
            period: '2026-12',
            totalAmount: 4000000,
            paidAmount: 4000000,
            status: 'paid',
          ),
          TuitionInvoice(
            id: 'inv-oct',
            studentId: 'stu-1',
            period: '2026-10',
            totalAmount: 4200000,
            paidAmount: 1000000,
            status: 'partial',
          ),
        ]),
      ),
      build: build,
      act: (b) => b.add(const TuitionListStarted('stu-1')),
      verify: (b) {
        expect(b.state.selectedPeriod, '2026-10');
      },
    );
  });

  group('TuitionDetailBloc', () {
    TuitionDetailBloc build() => TuitionDetailBloc(
      getStudentInvoices: GetStudentInvoices(repo),
      getInvoicePayments: GetInvoicePayments(repo),
      getInvoiceAdjustments: GetInvoiceAdjustments(repo),
      clock: () => _fixedNow,
    );

    blocTest<TuitionDetailBloc, TuitionDetailState>(
      'có initialInvoice từ extra → không cần gọi lại danh sách hóa đơn, chỉ tải payment & adjustments',
      setUp: () {
        when(
          () => repo.getInvoicePayments('inv-1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([_payment]));
        when(
          () => repo.getInvoiceAdjustments('inv-1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([]));
      },
      build: build,
      act: (b) => b.add(const TuitionDetailStarted(invoiceId: 'inv-1', initialInvoice: _inv1, studentId: 'stu-1')),
      expect: () => [
        const TuitionDetailState(
          status: LoadStatus.success,
          invoiceId: 'inv-1',
          studentId: 'stu-1',
          invoice: _inv1,
          paymentsStatus: LoadStatus.loading,
          adjustmentsStatus: LoadStatus.loading,
        ),
        TuitionDetailState(
          status: LoadStatus.success,
          invoiceId: 'inv-1',
          studentId: 'stu-1',
          invoice: _inv1,
          paymentsStatus: LoadStatus.success,
          payments: const [_payment],
          adjustmentsStatus: LoadStatus.empty,
          lastUpdated: _fixedNow,
        ),
      ],
      verify: (_) => verifyNever(() => repo.getStudentInvoices(any(), cancellation: any(named: 'cancellation'))),
    );

    blocTest<TuitionDetailBloc, TuitionDetailState>(
      'fallback tải lại GET /finance/tuition/student/:studentId khi không có extra',
      setUp: () {
        when(
          () => repo.getStudentInvoices('stu-1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([_inv1]));
        when(
          () => repo.getInvoicePayments('inv-1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([_payment]));
        when(
          () => repo.getInvoiceAdjustments('inv-1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      },
      build: build,
      act: (b) => b.add(const TuitionDetailStarted(invoiceId: 'inv-1', studentId: 'stu-1')),
      expect: () => [
        const TuitionDetailState(
          status: LoadStatus.loading,
          invoiceId: 'inv-1',
          studentId: 'stu-1',
          paymentsStatus: LoadStatus.loading,
          adjustmentsStatus: LoadStatus.loading,
        ),
        TuitionDetailState(
          status: LoadStatus.success,
          invoiceId: 'inv-1',
          studentId: 'stu-1',
          invoice: _inv1,
          paymentsStatus: LoadStatus.success,
          payments: const [_payment],
          adjustmentsStatus: LoadStatus.failure,
          adjustmentsFailure: const NetworkFailure(),
          lastUpdated: _fixedNow,
        ),
      ],
    );

    blocTest<TuitionDetailBloc, TuitionDetailState>(
      'refresh hóa đơn đã bị xóa trên server → xóa invoice cũ và trả NotFoundFailure',
      setUp: () {
        when(
          () => repo.getStudentInvoices('stu-1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([]));
      },
      build: build,
      seed: () =>
          const TuitionDetailState(status: LoadStatus.success, invoiceId: 'inv-1', studentId: 'stu-1', invoice: _inv1),
      act: (b) => b.add(const TuitionDetailRefreshed()),
      verify: (b) {
        expect(b.state.status, LoadStatus.failure);
        expect(b.state.failure, isA<NotFoundFailure>());
        expect(b.state.invoice, isNull);
      },
    );
  });

  group('TuitionReceiptBloc', () {
    TuitionReceiptBloc build() => TuitionReceiptBloc(GetPaymentReceipt(repo));

    blocTest<TuitionReceiptBloc, TuitionReceiptState>(
      'tải biên lai thành công',
      setUp: () => when(
        () => repo.getPaymentReceipt('pay-1', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(_receipt)),
      build: build,
      act: (b) => b.add(const TuitionReceiptStarted('pay-1')),
      expect: () => [
        const TuitionReceiptState(status: LoadStatus.loading, paymentId: 'pay-1'),
        const TuitionReceiptState(status: LoadStatus.success, paymentId: 'pay-1', receipt: _receipt),
      ],
    );
  });
}
