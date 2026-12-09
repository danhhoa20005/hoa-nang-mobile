import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/accounting_ops/data/repositories/accounting_detail_repository_impl.dart';
import 'package:school_mobile/features/accounting_ops/data/repositories/accounting_ops_repository_impl.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_inputs.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient client;
  late AccountingOpsRepositoryImpl repository;
  const fixedKey = '11111111-2222-4333-8444-555555555555';

  setUp(() {
    client = _MockApiClient();
    repository = AccountingOpsRepositoryImpl(client, idempotencyKeyGenerator: () => fixedKey);
  });

  group('SECURITY: Mandatory Idempotency-Key trên 5 endpoint ghi tiền tệ', () {
    test('POST /finance/payment gửi header Idempotency-Key', () async {
      when(
        () => client.post(
          ApiEndpoints.financePayment,
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => {'data': <String, Object?>{}});

      final res = await repository.recordPayment(
        const RecordPaymentInput(invoiceId: 'inv-1', amount: 2000000, method: 'bank_transfer', txnRef: 'VCB-01'),
      );
      expect(res.isSuccess, isTrue);
      verify(
        () => client.post(
          ApiEndpoints.financePayment,
          headers: {'Idempotency-Key': fixedKey},
          body: {'invoiceId': 'inv-1', 'amount': 2000000, 'method': 'bank_transfer', 'txnRef': 'VCB-01'},
        ),
      ).called(1);
    });

    test('POST /finance/expenses gửi header Idempotency-Key', () async {
      when(
        () => client.post(
          ApiEndpoints.financeExpenses,
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => {'success': true});

      final res = await repository.recordPurchaseExpense(
        const RecordPurchaseExpenseInput(
          orderId: 'po-1',
          amount: 1500000,
          paidAt: '2026-12-03',
          method: 'cash',
          documentNumber: 'PC-001',
        ),
      );
      expect(res.isSuccess, isTrue);
      verify(
        () => client.post(
          ApiEndpoints.financeExpenses,
          headers: {'Idempotency-Key': fixedKey},
          body: {
            'orderId': 'po-1',
            'amount': 1500000,
            'paidAt': '2026-12-03',
            'method': 'cash',
            'documentNumber': 'PC-001',
          },
        ),
      ).called(1);
    });

    test('POST /finance/operating-expense-requests gửi header Idempotency-Key', () async {
      when(
        () => client.post(
          ApiEndpoints.operatingExpenseRequests,
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => {'success': true});

      final res = await repository.createOperatingExpenseRequest(
        const CreateOperatingRequestInput(
          category: 'utilities',
          payee: 'EVN',
          description: 'Tiền điện T12',
          amount: 3000000,
        ),
      );
      expect(res.isSuccess, isTrue);
      verify(
        () => client.post(
          ApiEndpoints.operatingExpenseRequests,
          headers: {'Idempotency-Key': fixedKey},
          body: {'category': 'utilities', 'payee': 'EVN', 'description': 'Tiền điện T12', 'amount': 3000000},
        ),
      ).called(1);
    });

    test('POST /finance/operating-expenses gửi header Idempotency-Key', () async {
      when(
        () => client.post(
          ApiEndpoints.operatingExpenses,
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => {'success': true});

      final res = await repository.recordOperatingExpense(
        const RecordOperatingExpenseInput(
          requestId: 'req-1',
          paidAt: '2026-12-03',
          method: 'bank_transfer',
          documentNumber: 'PC-VH-01',
          transactionRef: 'FT-1122',
        ),
      );
      expect(res.isSuccess, isTrue);
      verify(
        () => client.post(
          ApiEndpoints.operatingExpenses,
          headers: {'Idempotency-Key': fixedKey},
          body: {
            'requestId': 'req-1',
            'paidAt': '2026-12-03',
            'method': 'bank_transfer',
            'documentNumber': 'PC-VH-01',
            'transactionRef': 'FT-1122',
          },
        ),
      ).called(1);
    });

    test('POST /finance/refund-requests/:id/pay gửi header Idempotency-Key', () async {
      when(
        () => client.post(
          ApiEndpoints.refundRequestPay('rf-1'),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => {'success': true});

      final res = await repository.payRefundRequest(
        const PayRefundInput(refundId: 'rf-1', paidDate: '2026-12-03', method: 'cash', documentNumber: 'PC-HP-01'),
      );
      expect(res.isSuccess, isTrue);
      verify(
        () => client.post(
          ApiEndpoints.refundRequestPay('rf-1'),
          headers: {'Idempotency-Key': fixedKey},
          body: {'paidDate': '2026-12-03', 'method': 'cash', 'documentNumber': 'PC-HP-01'},
        ),
      ).called(1);
    });
  });

  group('SECURITY: Accountant route & scope rules', () {
    test('GET /hr/audit LUÔN truyền category=payroll', () async {
      when(
        () => client.get(
          ApiEndpoints.hrAudit,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'rows': <Object?>[]},
        },
      );

      final res = await repository.getPayrollAuditLogs(page: 2);
      expect(res.isSuccess, isTrue);
      verify(
        () => client.get(
          ApiEndpoints.hrAudit,
          query: {'category': 'payroll', 'page': 2},
          cancellation: any(named: 'cancellation'),
        ),
      ).called(1);
    });

    test('dùng đúng /finance/classrooms, /finance/expense-orders và /finance/procurement-overview', () async {
      when(() => client.get(ApiEndpoints.financeClassrooms, cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'success': true,
          'data': [
            {'_id': 'c1', 'name': 'Mầm 1'},
          ],
        },
      );
      when(() => client.get(ApiEndpoints.financeExpenseOrders, cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => {'success': true, 'data': <Object?>[]});
      when(
        () => client.get(
          ApiEndpoints.financeProcurementOverview,
          query: {'period': '12-2026'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'success': true,
          'data': {
            'period': '12-2026',
            'requests': <Object?>[],
            'orders': <Object?>[],
            'pendingEstimate': 0,
            'orderedCommitment': 0,
          },
        },
      );

      expect((await repository.getFinanceClassrooms()).valueOrNull, hasLength(1));
      expect((await repository.getExpenseOrders()).valueOrNull, isEmpty);
      expect((await repository.getProcurementOverview('12-2026')).valueOrNull?.period, '12-2026');
    });

    test('lỗi 403 không bị nuốt thành danh sách rỗng giả', () async {
      when(() => client.get(ApiEndpoints.financeClassrooms, cancellation: any(named: 'cancellation')))
          .thenThrow(const AppException(ForbiddenFailure()));

      final res = await repository.getFinanceClassrooms();
      expect(res.failureOrNull, const ForbiddenFailure());
    });

    test('AC06 ghim Idempotency-Key từ modal session không sinh mới khi retry', () async {
      const pinnedKey = 'aaaaaaaa-bbbb-4ccc-8ddd-eeeeeeeeeeee';
      when(
        () => client.post(
          ApiEndpoints.financeExpenses,
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => {'success': true});
      when(
        () => client.post(
          ApiEndpoints.operatingExpenses,
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => {'success': true});

      await repository.recordPurchaseExpense(
        const RecordPurchaseExpenseInput(
          orderId: 'po-1',
          amount: 1000000,
          paidAt: '2026-12-03',
          method: 'cash',
          documentNumber: 'PC-1',
          idempotencyKey: pinnedKey,
        ),
      );
      await repository.recordOperatingExpense(
        const RecordOperatingExpenseInput(
          requestId: 'op-1',
          paidAt: '2026-12-03',
          method: 'cash',
          documentNumber: 'PC-2',
          idempotencyKey: pinnedKey,
        ),
      );

      verify(
        () => client.post(
          ApiEndpoints.financeExpenses,
          headers: {'Idempotency-Key': pinnedKey},
          body: any(named: 'body'),
        ),
      ).called(1);
      verify(
        () => client.post(
          ApiEndpoints.operatingExpenses,
          headers: {'Idempotency-Key': pinnedKey},
          body: any(named: 'body'),
        ),
      ).called(1);
    });

    test('AC03/AC04/AC12 AccountingDetailRepository gọi đúng endpoint chuẩn và không nuốt 403', () async {
      final detailRepo = AccountingDetailRepositoryImpl(client);
      when(() => client.get(ApiEndpoints.tuitionByStudent('stu-1'), cancellation: any(named: 'cancellation')))
          .thenAnswer(
            (_) async => {
              'data': [
                {
                  '_id': 'inv-1',
                  'studentId': 'stu-1',
                  'studentName': 'Bé Gia Hân',
                  'classroomId': 'cls-1',
                  'className': 'Mầm 1',
                  'period': '12-2026',
                  'totalAmount': 4300000,
                  'paidAmount': 0,
                  'status': 'unpaid',
                },
              ],
            },
          );
      when(
        () => client.get(ApiEndpoints.invoiceAdjustments('inv-1'), cancellation: any(named: 'cancellation')),
      ).thenAnswer(
        (_) async => {
          'success': true,
          'data': [
            {'_id': 'adj-1', 'invoiceId': 'inv-1', 'type': 'discount', 'amount': 300000, 'reason': 'Ưu đãi học phí'},
          ],
        },
      );
      when(
        () => client.get(
          ApiEndpoints.reports,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {
              '_id': 'rep-1',
              'reportType': 'finance',
              'period': 'monthly',
              'periodValue': '12-2026',
              'generatedByName': 'KT Lan',
              'status': 'draft',
              'data': <String, Object?>{},
            },
          ],
        },
      );
      when(() => client.get(ApiEndpoints.report('rep-1'), cancellation: any(named: 'cancellation')))
          .thenThrow(const AppException(ForbiddenFailure()));

      expect((await detailRepo.getStudentTuition('stu-1')).valueOrNull, hasLength(1));
      expect((await detailRepo.getInvoiceAdjustments('inv-1')).valueOrNull?.single.amount, 300000);
      expect((await detailRepo.getSavedReports()).valueOrNull?.single.id, 'rep-1');
      expect((await detailRepo.getSavedReportDetail('rep-1')).failureOrNull, const ForbiddenFailure());
    });
  });
}
