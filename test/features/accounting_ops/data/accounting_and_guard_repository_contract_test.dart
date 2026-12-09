import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/features/accounting_ops/data/datasources/accounting_tuition_datasource.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_inputs.dart';
import 'package:school_mobile/features/guard_ops/data/repositories/guard_ops_repository_impl.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_dashboard_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_logs_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_params.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient api;

  setUp(() {
    api = _MockApiClient();
  });

  group('AccountingTuitionDatasource — Hợp đồng API, Idempotency-Key & Chống lệch phạm vi hóa đơn', () {
    test('getInvoices lọc status hợp lệ, recordPayment/payRefundRequest gắn Idempotency-Key & scope guard', () async {
      final ds = AccountingTuitionDatasource(api, idempotencyKeyGenerator: () => 'generated-idem-key-12345');

      // 1) getInvoices chỉ truyền status hợp lệ ('overdue' là lọc client -> query status=null)
      when(
        () => api.get(
          '/finance/invoices',
          query: {'period': '12-2026', 'classroomId': 'c1', 'status': null, 'search': 'An', 'page': 1, 'limit': 50},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'inv1', 'studentName': 'Bé An', 'totalAmount': 2500000, 'paidAmount': 0, 'status': 'unpaid'},
          ],
          'pagination': {'page': 1, 'limit': 50, 'total': 1, 'totalPages': 1},
        },
      );
      final page = await ds.getInvoices(periodKey: '12-2026', classroomId: 'c1', status: 'overdue', search: ' An ');
      expect(page.items.single.id, 'inv1');

      // 2) recordPayment dùng pinnedKey hoặc generated key
      when(
        () => api.post(
          '/finance/payment',
          headers: {'Idempotency-Key': 'generated-idem-key-12345'},
          body: {'invoiceId': 'inv1', 'amount': 1500000, 'method': 'bank_transfer', 'txnRef': 'VCB-999'},
        ),
      ).thenAnswer((_) async => {'success': true});
      await ds.recordPayment(
        const RecordPaymentInput(invoiceId: 'inv1', amount: 1500000, method: 'bank_transfer', txnRef: ' VCB-999 '),
      );

      // 3) adjustInvoice
      when(
        () => api.post(
          '/finance/tuition/inv1/adjustments',
          body: {'type': 'discount', 'amount': 200000, 'reason': 'Anh chị em ruột'},
        ),
      ).thenAnswer((_) async => {'success': true});
      await ds.adjustInvoice(
        const InvoiceAdjustmentInput(invoiceId: 'inv1', type: 'discount', amount: 200000, reason: ' Anh chị em ruột '),
      );

      // 4) getInvoicePayments: chặn id rỗng và chặn lệch invoiceId (INVOICE_SCOPE_MISMATCH)
      await expectLater(
        () => ds.getInvoicePayments('   '),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<ValidationFailure>())),
      );

      when(() => api.get('/finance/payment/invoice/inv1', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'pay1', 'invoiceId': 'inv-OTHER', 'amount': 500000, 'receiptNumber': 'BL-01'},
          ],
        },
      );
      await expectLater(
        () => ds.getInvoicePayments('inv1'),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<ForbiddenFailure>())),
      );

      when(() => api.get('/finance/payment/invoice/inv1', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'pay1', 'invoiceId': 'inv1', 'amount': 500000, 'receiptNumber': 'BL-01'},
          ],
        },
      );
      expect((await ds.getInvoicePayments('inv1')).single.id, 'pay1');

      // 5) getPaymentReceipt: chặn id rỗng và chặn thiếu receiptNumber / invoiceId
      await expectLater(
        () => ds.getPaymentReceipt(' '),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<ValidationFailure>())),
      );

      when(() => api.get('/finance/receipt/pay-bad', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': {'amount': 500000, 'invoiceId': 'inv1', 'receiptNumber': ''},
        },
      );
      await expectLater(
        () => ds.getPaymentReceipt('pay-bad'),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );

      when(() => api.get('/finance/receipt/pay1', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': {'amount': 500000, 'invoiceId': 'inv1', 'receiptNumber': 'BL-01'},
        },
      );
      expect((await ds.getPaymentReceipt('pay1')).receiptNumber, 'BL-01');

      // 6) Bulk tuition preview & create, debt report & reminders, fee schedules & refunds
      const bulkInput = BulkTuitionInput(
        classroomId: 'c1',
        period: '12-2026',
        tuitionBase: 2000000,
        mealFee: 600000,
        busFee: 0,
        extraFee: 100000,
        discount: 0,
        dueDateKey: '2026-12-15',
      );
      when(() => api.post('/finance/tuition/bulk/preview', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'period': '12-2026', 'perStudent': 2700000, 'studentCount': 20, 'totalAmount': 54000000},
        },
      );
      expect((await ds.previewBulkTuition(bulkInput)).totalAmount, 54000000);

      when(
        () => api.post('/finance/tuition/bulk', body: any(named: 'body')),
      ).thenAnswer((_) async => {'message': 'Đã tạo 20 hóa đơn'});
      expect((await ds.createBulkTuition(bulkInput)).isNotEmpty, isTrue);

      when(
        () => api.get(
          '/finance/debts',
          query: {'period': '12-2026', 'classroomId': 'c1', 'page': 1, 'limit': 50},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'inv1', 'totalAmount': 2500000, 'remainingAmount': 1000000, 'overdue': true},
          ],
          'summary': {'invoices': 1, 'totalDebt': 1000000, 'overdueDebt': 1000000},
        },
      );
      expect((await ds.getDebtReport(periodKey: '12-2026', classroomId: 'c1')).overdueDebt, 1000000);

      when(
        () => api.post('/finance/debts/remind', body: {'period': '12-2026', 'classroomId': 'c1', 'overdueOnly': true}),
      ).thenAnswer(
        (_) async => {
          'data': {'invoices': 3, 'notifications': 3},
          'message': 'Đã nhắc 3 phụ huynh',
        },
      );
      expect((await ds.sendDebtReminders(periodKey: '12-2026', classroomId: 'c1', overdueOnly: true)).invoices, 3);

      when(
        () => api.get(
          '/finance/fee-schedules',
          query: {'period': '12-2026'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'fs1', 'period': '12-2026', 'tuitionBase': 2000000},
          ],
        },
      );
      expect((await ds.getFeeSchedules('12-2026')).single.id, 'fs1');

      when(() => api.put('/finance/fee-schedules', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'fs1', 'period': '12-2026', 'tuitionBase': 2100000},
        },
      );
      expect(
        (await ds.saveFeeSchedule(
          const FeeScheduleInput(
            classroomId: 'c1',
            period: '12-2026',
            tuitionBase: 2100000,
            mealFee: 600000,
            busFee: 0,
            extraFee: 0,
            discount: 0,
            dueDateKey: '2026-12-10',
          ),
        )).tuitionBase,
        2100000,
      );

      when(() => api.delete('/finance/fee-schedules/fs1')).thenAnswer((_) async => {'success': true});
      await ds.deleteFeeSchedule('fs1');

      when(
        () => api.get(
          '/finance/refund-requests',
          query: {'invoiceId': 'inv1'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'rf1', 'invoiceId': 'inv1', 'amount': 500000, 'reason': 'Chuyển trường'},
          ],
        },
      );
      expect((await ds.getRefundRequests(invoiceId: 'inv1')).single.id, 'rf1');

      when(
        () => api.post(
          '/finance/refund-requests',
          body: {'invoiceId': 'inv1', 'amount': 500000, 'reason': 'Chuyển trường'},
        ),
      ).thenAnswer((_) async => {'success': true});
      await ds.createRefundRequest(
        const CreateRefundInput(invoiceId: 'inv1', amount: 500000, reason: ' Chuyển trường '),
      );

      when(
        () => api.post(
          '/finance/refund-requests/rf1/pay',
          headers: {'Idempotency-Key': 'pinned-refund-key'},
          body: {
            'paidDate': '2026-12-08',
            'method': 'bank_transfer',
            'documentNumber': 'PC-01',
            'transactionRef': 'TX-88',
          },
        ),
      ).thenAnswer((_) async => {'success': true});
      await ds.payRefundRequest(
        const PayRefundInput(
          refundId: 'rf1',
          paidDate: '2026-12-08',
          method: 'bank_transfer',
          documentNumber: ' PC-01 ',
          transactionRef: ' TX-88 ',
          idempotencyKey: 'pinned-refund-key',
        ),
      );
    });
  });

  group('GuardOpsRepositoryImpl (GuardLogsSafetyOpsMixin) — Sổ khách, Giao hàng, Sự cố & Ca trực', () {
    test('emergencyMode, dashboard, liveScanEvents, visitors, deliveries, incidents & handovers', () async {
      final guardRepo = GuardOpsRepositoryImpl(api, clock: () => DateTime.utc(2026, 12, 8, 8, 0), random: Random(42));

      when(() => api.post('/guard/emergency-mode', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {
            '_id': 'em1',
            'level': 'fire',
            'title': 'Cảnh báo khói bếp',
            'instructions': 'Sơ tán ra sân trước',
            'status': 'active',
          },
        },
      );
      final em = await guardRepo.activateEmergencyMode(
        const ActivateGuardEmergencyParams(
          level: GuardEmergencyLevel.fire,
          title: ' Cảnh báo khói bếp ',
          instructions: ' Sơ tán ra sân trước ',
        ),
      );
      expect(em.valueOrNull?.level, GuardEmergencyLevel.fire);
      expect(em.valueOrNull?.level.label.isNotEmpty, isTrue);

      when(
        () => api.get(
          '/guard/dashboard',
          query: {'date': '2026-12-08'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'arrivalsCount': 50, 'visitorsInsideCount': 1},
        },
      );
      expect((await guardRepo.getDashboard(dateKey: '2026-12-08')).isSuccess, isTrue);

      when(
        () => api.get(
          '/timekeeping/live-events',
          query: {'limit': 12},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'ev1', 'personName': 'Cô Lan', 'direction': 'in'},
          ],
        },
      );
      expect((await guardRepo.getLiveScanEvents()).valueOrNull?.length, 1);

      // Visitors
      when(
        () => api.get(
          '/guard/visitors',
          query: {'date': '2026-12-08'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {
              '_id': 'v1',
              'fullName': 'Anh Bình',
              'purpose': 'Bảo trì điều hòa',
              'hostName': 'Phòng HC',
              'status': 'inside',
            },
          ],
        },
      );
      expect((await guardRepo.getVisitors(dateKey: '2026-12-08')).valueOrNull?.single.isInside, isTrue);

      when(() => api.post('/guard/visitors', body: any(named: 'body'))).thenAnswer((inv) async {
        final body = inv.namedArguments[#body]! as Map<String, Object?>;
        expect((body['clientEventId']! as String).startsWith('visitor-'), isTrue);
        expect(body['vehiclePlate'], '51A-12345');
        expect(body['badgeNumber'], 'THE-09');
        return {
          'data': {'_id': 'v2', 'fullName': 'Chị Thu', 'purpose': 'Tham quan', 'hostName': 'BGH', 'status': 'inside'},
        };
      });
      expect(
        (await guardRepo.createVisitor(
          const CreateGuardVisitorParams(
            fullName: ' Chị Thu ',
            purpose: 'Tham quan',
            hostName: 'BGH',
            vehiclePlate: '51a-12345',
            badgeNumber: 'the-09',
          ),
        )).valueOrNull?.id,
        'v2',
      );

      when(() => api.patch('/guard/visitors/v2/check-out')).thenAnswer(
        (_) async => {
          'data': {'_id': 'v2', 'fullName': 'Chị Thu', 'status': 'checked_out'},
        },
      );
      expect((await guardRepo.checkoutVisitor('v2')).valueOrNull?.isInside, isFalse);

      // Deliveries
      when(() => api.get('/guard/deliveries/expected-orders', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'po1', 'orderCode': 'PO-101', 'supplierName': 'Sữa Việt'},
          ],
        },
      );
      expect((await guardRepo.getExpectedOrders()).valueOrNull?.length, 1);

      when(
        () => api.get(
          '/guard/deliveries',
          query: {'date': '2026-12-08'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': const <Object?>[]});
      expect((await guardRepo.getDeliveries(dateKey: '2026-12-08')).isSuccess, isTrue);

      when(() => api.post('/guard/deliveries', body: any(named: 'body'))).thenAnswer((inv) async {
        final body = inv.namedArguments[#body]! as Map<String, Object?>;
        expect((body['clientEventId']! as String).startsWith('delivery-'), isTrue);
        expect(body['purchaseOrderId'], isNull);
        expect((body['allowedArea']! as String).isNotEmpty, isTrue);
        return {
          'data': {'_id': 'del1', 'supplierName': 'Sữa Việt', 'driverName': 'Anh Tài', 'status': 'inside'},
        };
      });
      expect(
        (await guardRepo.createDelivery(
          const CreateGuardDeliveryParams(
            supplierName: 'Sữa Việt',
            driverName: 'Anh Tài',
            itemsDescription: '10 thùng sữa',
            recipientName: 'Bếp trưởng',
          ),
        )).valueOrNull?.id,
        'del1',
      );

      when(() => api.patch('/guard/deliveries/del1/check-out')).thenAnswer(
        (_) async => {
          'data': {'_id': 'del1', 'supplierName': 'Sữa Việt', 'status': 'checked_out'},
        },
      );
      expect((await guardRepo.checkoutDelivery('del1')).isSuccess, isTrue);

      // Incidents & Handovers
      when(
        () => api.get(
          '/guard/incidents',
          query: {'status': 'open'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': const <Object?>[]});
      expect((await guardRepo.getIncidents(status: 'open')).isSuccess, isTrue);

      when(() => api.post('/guard/incidents', body: any(named: 'body'))).thenAnswer((inv) async {
        final body = inv.namedArguments[#body]! as Map<String, Object?>;
        expect((body['clientEventId']! as String).startsWith('incident-'), isTrue);
        return {
          'data': {
            '_id': 'inc1',
            'category': 'gate_security',
            'severity': 'medium',
            'location': 'Cổng trước',
            'description': 'Xe đậu chắn lối ra',
            'status': 'open',
          },
        };
      });
      expect(
        (await guardRepo.createIncident(
          const CreateGuardIncidentParams(
            category: 'gate_security',
            severity: 'medium',
            location: 'Cổng trước',
            description: 'Xe đậu chắn lối ra',
          ),
        )).valueOrNull?.id,
        'inc1',
      );

      when(
        () => api.patch(
          '/guard/incidents/inc1',
          body: {'status': 'handed_over', 'resolutionNote': 'Đã bàn giao ca chiều'},
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'_id': 'inc1', 'status': 'handed_over'},
        },
      );
      expect(GuardIncidentUpdateStatus.handedOver.label.isNotEmpty, isTrue);
      expect(
        (await guardRepo.updateIncidentStatus(
          incidentId: 'inc1',
          status: GuardIncidentUpdateStatus.handedOver,
          resolutionNote: ' Đã bàn giao ca chiều ',
        )).isSuccess,
        isTrue,
      );

      when(
        () => api.get(
          '/guard/handovers',
          query: {'date': '2026-12-08'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': const <Object?>[]});
      expect((await guardRepo.getHandovers(dateKey: '2026-12-08')).isSuccess, isTrue);

      when(() => api.get('/guard/receivers', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'g2', 'fullName': 'Chú Sơn', 'role': 'guard'},
          ],
        },
      );
      expect((await guardRepo.getReceivers()).valueOrNull?.single.id, 'g2');

      when(() => api.post('/guard/handovers', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'ho1', 'shiftName': 'morning', 'status': 'pending'},
        },
      );
      expect(GuardShiftName.morning.label.isNotEmpty, isTrue);
      expect(
        (await guardRepo.createHandover(
          const CreateGuardHandoverParams(
            shiftName: GuardShiftName.morning,
            receiverId: 'g2',
            keysAndEquipment: 'Đủ 3 chùm chìa khóa + 2 bộ đàm',
          ),
        )).valueOrNull?.id,
        'ho1',
      );

      when(() => api.patch('/guard/handovers/ho1/accept', body: {'acceptanceNote': 'Đã kiểm đủ'})).thenAnswer(
        (_) async => {
          'data': {'_id': 'ho1', 'shiftName': 'morning', 'status': 'accepted'},
        },
      );
      expect((await guardRepo.acceptHandover(handoverId: 'ho1', acceptanceNote: ' Đã kiểm đủ ')).isSuccess, isTrue);
    });
  });
}
