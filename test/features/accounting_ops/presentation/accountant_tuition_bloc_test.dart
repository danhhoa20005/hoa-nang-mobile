import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_inputs.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/tuition_ops_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/repositories/accounting_ops_repository.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_tuition_bloc.dart';

class _MockAccountingRepo extends Mock implements AccountingOpsRepository {}

const _month = AccountingMonth(year: 2026, month: 12);
const _openPeriod = AccountingPeriodInfo(month: '2026-12', status: 'open');
const _classrooms = [FinanceClassroom(id: 'cls-1', name: 'Lớp Mầm 1')];

final _unpaidInvoice = AccountantInvoice(
  id: 'inv-1',
  studentId: 'stu-1',
  studentName: 'Bé Gia Hân',
  classroomId: 'cls-1',
  className: 'Lớp Mầm 1',
  period: '12-2026',
  tuitionBase: 3200000,
  mealFee: 1100000,
  busFee: 0,
  extraFee: 0,
  discount: 0,
  totalAmount: 4300000,
  paidAmount: 0,
  status: 'unpaid',
  dueDate: DateTime.utc(2026, 12, 1),
);

final _paidInvoice = AccountantInvoice(
  id: 'inv-1',
  studentId: 'stu-1',
  studentName: 'Bé Gia Hân',
  classroomId: 'cls-1',
  className: 'Lớp Mầm 1',
  period: '12-2026',
  tuitionBase: 3200000,
  mealFee: 1100000,
  busFee: 0,
  extraFee: 0,
  discount: 0,
  totalAmount: 4300000,
  paidAmount: 4300000,
  status: 'paid',
  dueDate: DateTime.utc(2026, 12, 1),
);

void main() {
  late _MockAccountingRepo repo;

  setUpAll(() {
    registerFallbackValue(const RecordPaymentInput(invoiceId: 'inv-1', amount: 1000, method: 'cash'));
    registerFallbackValue(
      const PayRefundInput(refundId: 'rf-1', paidDate: '2026-12-03', method: 'cash', documentNumber: 'PC-1'),
    );
  });

  setUp(() {
    repo = _MockAccountingRepo();
    when(
      () => repo.getAccountingPeriod('2026-12', cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success(_openPeriod));
    when(
      () => repo.getFinanceClassrooms(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success(_classrooms));
    when(
      () => repo.getInvoices(
        periodKey: any(named: 'periodKey'),
        classroomId: any(named: 'classroomId'),
        status: any(named: 'status'),
        search: any(named: 'search'),
        page: any(named: 'page'),
        limit: any(named: 'limit'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer(
      (_) async => Result.success(InvoicePageData(items: [_unpaidInvoice], page: 1, total: 1, totalPages: 1)),
    );
    when(
      () => repo.getDebtReport(
        periodKey: any(named: 'periodKey'),
        classroomId: any(named: 'classroomId'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer(
      (_) async => Result.success(
        DebtReportData(
          items: [DebtInvoiceItem(invoice: _unpaidInvoice, remainingAmount: 4300000, overdue: true)],
          totalInvoices: 1,
          totalDebt: 4300000,
          overdueDebt: 4300000,
        ),
      ),
    );
    when(
      () => repo.getFeeSchedules('12-2026', cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success([]));
    when(
      () => repo.getRefundRequests(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success([]));
  });

  blocTest<AccountantTuitionBloc, AccountantTuitionState>(
    'tải đầy đủ lớp, hóa đơn, công nợ, biểu phí và hoàn phí khi khởi động',
    build: () => AccountantTuitionBloc(repo, initialMonth: _month),
    act: (bloc) => bloc.add(const AccountantTuitionStarted(month: _month)),
    verify: (bloc) {
      expect(bloc.state.status, LoadStatus.success);
      expect(bloc.state.classrooms, _classrooms);
      expect(bloc.state.invoices, [_unpaidInvoice]);
      expect(bloc.state.debtReport?.totalDebt, 4300000);
    },
  );

  blocTest<AccountantTuitionBloc, AccountantTuitionState>(
    'ghi nhận thanh toán KHÔNG cập nhật lạc quan: chờ server xác nhận rồi mới tải lại số đã thu',
    build: () {
      var calls = 0;
      when(
        () => repo.getInvoices(
          periodKey: any(named: 'periodKey'),
          classroomId: any(named: 'classroomId'),
          status: any(named: 'status'),
          search: any(named: 'search'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => Result.success(InvoicePageData(items: [calls++ == 0 ? _unpaidInvoice : _paidInvoice])));
      when(() => repo.recordPayment(any())).thenAnswer((_) async => const Result.success(null));
      return AccountantTuitionBloc(repo, initialMonth: _month);
    },
    act: (bloc) async {
      bloc.add(const AccountantTuitionStarted(month: _month));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(
        const AccountantTuitionPaymentRecorded(RecordPaymentInput(invoiceId: 'inv-1', amount: 4300000, method: 'cash')),
      );
    },
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      verify(() => repo.recordPayment(any())).called(1);
      expect(bloc.state.invoices.single.paidAmount, 4300000);
      expect(bloc.state.invoices.single.status, 'paid');
      expect(bloc.state.submitStatus, SubmitStatus.idle);
    },
  );

  blocTest<AccountantTuitionBloc, AccountantTuitionState>(
    'khi server từ chối ghi thanh toán giữ nguyên số dư nợ cũ và báo submitFailure',
    build: () {
      when(
        () => repo.recordPayment(any()),
      ).thenAnswer((_) async => const Result.failure(ConflictFailure(message: 'Kỳ kế toán đã khóa')));
      return AccountantTuitionBloc(repo, initialMonth: _month);
    },
    act: (bloc) async {
      bloc.add(const AccountantTuitionStarted(month: _month));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(
        const AccountantTuitionPaymentRecorded(RecordPaymentInput(invoiceId: 'inv-1', amount: 4300000, method: 'cash')),
      );
    },
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.invoices.single.paidAmount, 0);
      expect(bloc.state.submitStatus, SubmitStatus.failure);
      expect(bloc.state.submitFailure?.message, 'Kỳ kế toán đã khóa');
      expect(bloc.state.writeRecoveryFailure, isA<ConflictFailure>());
    },
  );

  blocTest<AccountantTuitionBloc, AccountantTuitionState>(
    'lỗi TimeoutFailure giữ writeRecoveryFailure bền vững và xóa sạch khi tải lại trạng thái',
    build: () {
      when(
        () => repo.recordPayment(any()),
      ).thenAnswer((_) async => const Result.failure(TimeoutFailure(message: 'Quá hạn kết nối', isMutation: true)));
      return AccountantTuitionBloc(repo, initialMonth: _month);
    },
    act: (bloc) async {
      bloc.add(const AccountantTuitionStarted(month: _month));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(
        const AccountantTuitionPaymentRecorded(RecordPaymentInput(invoiceId: 'inv-1', amount: 4300000, method: 'cash')),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.writeRecoveryFailure, isA<TimeoutFailure>());
      bloc.add(const AccountantTuitionRefreshed());
    },
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.writeRecoveryFailure, isNull);
      expect(bloc.state.submitFailure, isNull);
    },
  );

  blocTest<AccountantTuitionBloc, AccountantTuitionState>(
    'AC02 phân trang hóa đơn: tải thêm trang 2 nối danh sách và cập nhật invoicePage/hasMoreInvoices',
    build: () {
      final secondInvoice = AccountantInvoice(
        id: 'inv-2',
        studentId: 'stu-2',
        studentName: 'Bé Minh Anh',
        classroomId: 'cls-1',
        className: 'Lớp Mầm 1',
        period: '12-2026',
        tuitionBase: 3200000,
        mealFee: 1100000,
        busFee: 0,
        extraFee: 0,
        discount: 0,
        totalAmount: 4300000,
        paidAmount: 4300000,
        status: 'paid',
        dueDate: DateTime.utc(2026, 12, 20),
      );
      when(
        () => repo.getInvoices(
          periodKey: any(named: 'periodKey'),
          classroomId: any(named: 'classroomId'),
          status: any(named: 'status'),
          search: any(named: 'search'),
          page: 1,
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async =>
            Result.success(InvoicePageData(items: [_unpaidInvoice], page: 1, limit: 1, total: 2, totalPages: 2)),
      );
      when(
        () => repo.getInvoices(
          periodKey: any(named: 'periodKey'),
          classroomId: any(named: 'classroomId'),
          status: any(named: 'status'),
          search: any(named: 'search'),
          page: 2,
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async =>
            Result.success(InvoicePageData(items: [secondInvoice], page: 2, limit: 1, total: 2, totalPages: 2)),
      );
      return AccountantTuitionBloc(repo, initialMonth: _month);
    },
    act: (bloc) async {
      bloc.add(const AccountantTuitionStarted(month: _month));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.hasMoreInvoices, isTrue);
      expect(bloc.state.invoiceTotal, 2);
      bloc.add(const AccountantTuitionRefreshed(loadMoreInvoices: true));
    },
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.invoices.map((e) => e.id).toList(), ['inv-1', 'inv-2']);
      expect(bloc.state.invoicePage, 2);
      expect(bloc.state.invoiceTotalPages, 2);
      expect(bloc.state.hasMoreInvoices, isFalse);
      expect(bloc.state.loadingMoreInvoices, isFalse);
    },
  );
}
