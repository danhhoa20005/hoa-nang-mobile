import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/tuition/data/mappers/tuition_mapper.dart';
import 'package:school_mobile/features/tuition/data/repositories/tuition_repository_impl.dart';
import 'package:school_mobile/features/tuition/domain/entities/tuition_entities.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  group('TuitionMapper', () {
    test('invoiceFromJson đọc đủ khoản thu, additionalItems và tính remainingAmount', () {
      final inv = TuitionMapper.invoiceFromJson({
        '_id': 'inv-1',
        'studentId': {'_id': 'stu-1'},
        'studentName': 'Bé Gia Hân',
        'className': 'Lớp Mầm 1',
        'period': '11-2026',
        'tuitionBase': 3200000,
        'mealFee': 1100000,
        'busFee': 500000,
        'extraFee': 100000,
        'additionalItems': [
          {'name': 'Hoạt động ngoại khóa', 'amount': 200000},
        ],
        'discount': 100000,
        'totalAmount': 5000000,
        'paidAmount': 2000000,
        'status': 'partial',
        'dueDate': '2026-11-25T00:00:00.000Z',
        'note': 'Học phí tháng 11',
      });

      expect(inv.id, 'inv-1');
      expect(inv.studentId, 'stu-1');
      expect(inv.period, '11-2026');
      expect(inv.additionalItems, hasLength(1));
      expect(inv.additionalItems.first.name, 'Hoạt động ngoại khóa');
      expect(inv.additionalItems.first.amount, 200000);
      expect(inv.remainingAmount, 3000000);
      expect(inv.isOutstanding, isTrue);

      final cancelled = TuitionMapper.invoiceFromJson({
        '_id': 'inv-c',
        'studentId': 'stu-1',
        'totalAmount': 4000000,
        'paidAmount': 0,
        'status': 'cancelled',
      });
      expect(cancelled.remainingAmount, 0);
      expect(cancelled.isOutstanding, isFalse);
    });

    test('TuitionInvoice.isOverdue kiểm tra đúng dư nợ và ngày đến hạn theo giờ trường', () {
      // 2026-11-25 10:00 UTC → 2026-11-25 17:00 VN (cùng ngày hạn đóng)
      final onDueDay = DateTime.utc(2026, 11, 25, 10);
      // 2026-11-25 18:00 UTC → 2026-11-26 01:00 VN (đã qua ngày hạn đóng)
      final afterDueDay = DateTime.utc(2026, 11, 25, 18);

      final partial = TuitionInvoice(
        id: 'inv-1',
        studentId: 'stu-1',
        period: '11-2026',
        totalAmount: 4000000,
        paidAmount: 1000000,
        status: 'partial',
        dueDate: DateTime.utc(2026, 11, 25),
      );
      expect(partial.isOverdue(onDueDay), isFalse);
      expect(partial.isOverdue(afterDueDay), isTrue);

      final paid = TuitionInvoice(
        id: 'inv-2',
        studentId: 'stu-1',
        period: '11-2026',
        totalAmount: 4000000,
        paidAmount: 4000000,
        status: 'paid',
        dueDate: DateTime.utc(2026, 11, 25),
      );
      expect(paid.isOverdue(afterDueDay), isFalse);

      const noDueDate = TuitionInvoice(
        id: 'inv-3',
        studentId: 'stu-1',
        period: '11-2026',
        totalAmount: 4000000,
        paidAmount: 0,
        status: 'unpaid',
      );
      expect(noDueDate.isOverdue(afterDueDay), isFalse);
    });

    test('paymentFromJson, adjustmentFromJson và receiptFromJson xử lý null an toàn', () {
      final pay = TuitionMapper.paymentFromJson({
        '_id': 'pay-1',
        'invoiceId': 'inv-1',
        'receiptNumber': 'PT-202611-0001',
        'amount': 4300000,
        'method': 'bank_transfer',
        'paidAt': '2026-11-30T03:58:07.943Z',
        'txnRef': 'VCB-99887766',
      });
      expect(pay.id, 'pay-1');
      expect(pay.receiptNumber, 'PT-202611-0001');
      expect(pay.method, 'bank_transfer');

      final adj = TuitionMapper.adjustmentFromJson({
        '_id': 'adj-1',
        'invoiceId': 'inv-1',
        'type': 'discount',
        'amount': 300000,
        'reason': 'Miễn giảm anh chị em ruột',
        'recordedByName': 'Kế toán A',
      });
      expect(adj.type, 'discount');
      expect(adj.amount, 300000);

      final receipt = TuitionMapper.receiptFromJson({
        'receiptNumber': 'PT-202611-0001',
        'invoiceId': 'inv-1',
        'amount': 4300000,
        'method': 'bank_transfer',
        'studentName': 'Bé Gia Hân',
        'className': 'Lớp Mầm 1',
        'period': '11-2026',
        'totalAmount': 4300000,
        'paidAmount': 4300000,
      });
      expect(receipt.receiptNumber, 'PT-202611-0001');
      expect(receipt.studentName, 'Bé Gia Hân');
    });

    test('SECURITY (HN-014): dữ liệu số tiền sai định dạng hoặc thiếu báo MalformedResponseFailure thay vì 0', () {
      expect(
        () => TuitionMapper.invoiceFromJson({'_id': 'inv-bad', 'totalAmount': 'abc', 'paidAmount': 0}),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
      expect(
        () => TuitionMapper.invoiceFromJson({'_id': 'inv-missing', 'paidAmount': 0}),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
      expect(
        () => TuitionMapper.invoiceFromJson({
          '_id': 'inv-opt-bad',
          'totalAmount': 1000000,
          'paidAmount': 0,
          'discount': double.nan,
        }),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
      expect(
        () => TuitionMapper.paymentFromJson({'_id': 'p1', 'amount': 'invalid'}),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
      // P-09: Từ chối số tiền âm ở mọi đối tượng và giữ null cho totalAmount/paidAmount thiếu trên biên lai.
      expect(
        () => TuitionMapper.invoiceFromJson({'_id': 'inv-neg', 'totalAmount': -1000, 'paidAmount': 0}),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
      expect(
        () => TuitionMapper.receiptFromJson({'receiptNumber': 'PT-NEG', 'amount': 1000, 'totalAmount': -1}),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
      final partialMetaReceipt = TuitionMapper.receiptFromJson({
        'receiptNumber': 'PT-NULL',
        'invoiceId': 'inv-1',
        'amount': 2000000,
        'method': 'cash',
      });
      expect(partialMetaReceipt.totalAmount, isNull);
      expect(partialMetaReceipt.paidAmount, isNull);
    });
  });

  group('TuitionRepositoryImpl', () {
    late _MockApiClient client;
    late TuitionRepositoryImpl repository;

    setUp(() {
      client = _MockApiClient();
      repository = TuitionRepositoryImpl(client);
    });

    test('gọi đúng 4 endpoint finance chỉ đọc', () async {
      when(() => client.get(ApiEndpoints.tuitionByStudent('stu-1'), cancellation: any(named: 'cancellation')))
          .thenAnswer(
            (_) async => {
              'data': [
                {
                  '_id': 'inv-1',
                  'studentId': 'stu-1',
                  'period': '11-2026',
                  'totalAmount': 4300000,
                  'paidAmount': 4300000,
                  'status': 'paid',
                },
              ],
            },
          );
      when(() => client.get(ApiEndpoints.paymentsByInvoice('inv-1'), cancellation: any(named: 'cancellation')))
          .thenAnswer(
            (_) async => {
              'data': [
                {'_id': 'pay-1', 'invoiceId': 'inv-1', 'receiptNumber': 'PT-1', 'amount': 4300000, 'method': 'cash'},
              ],
            },
          );
      when(() => client.get(ApiEndpoints.invoiceAdjustments('inv-1'), cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => {'success': true, 'data': <Object?>[]});
      when(() => client.get(ApiEndpoints.receipt('pay-1'), cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'success': true,
          'data': {'receiptNumber': 'PT-1', 'invoiceId': 'inv-1', 'amount': 4300000, 'method': 'cash'},
        },
      );

      expect((await repository.getStudentInvoices('stu-1')).valueOrNull, hasLength(1));
      expect((await repository.getInvoicePayments('inv-1')).valueOrNull, hasLength(1));
      expect((await repository.getInvoiceAdjustments('inv-1')).valueOrNull, isEmpty);
      expect((await repository.getPaymentReceipt('pay-1')).valueOrNull?.receiptNumber, 'PT-1');
    });

    test('lỗi API chuyển thành Failure không trả danh sách rỗng giả', () async {
      when(() => client.get(ApiEndpoints.tuitionByStudent('stu-1'), cancellation: any(named: 'cancellation')))
          .thenThrow(const AppException(ForbiddenFailure()));

      final res = await repository.getStudentInvoices('stu-1');
      expect(res.failureOrNull, const ForbiddenFailure());
    });
  });
}
