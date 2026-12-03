import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/features/accounting_ops/data/mappers/accounting_overview_mapper.dart';
import 'package:school_mobile/features/accounting_ops/data/mappers/cashbook_audit_mapper.dart';
import 'package:school_mobile/features/accounting_ops/data/mappers/expense_payroll_mapper.dart';
import 'package:school_mobile/features/accounting_ops/data/mappers/tuition_ops_mapper.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';

void main() {
  group('AccountingMonth', () {
    test('định dạng đúng monthKey, periodKey, biên ngày và bước tháng', () {
      const dec = AccountingMonth(year: 2026, month: 12);
      expect(dec.monthKey, '2026-12');
      expect(dec.periodKey, '12-2026');
      expect(dec.displayLabel, 'Tháng 12/2026');
      expect(dec.fromDateKey, '2026-12-01');
      expect(dec.toDateKey, '2026-12-31');
      expect(dec.next(), const AccountingMonth(year: 2027, month: 1));
      expect(dec.previous(), const AccountingMonth(year: 2026, month: 11));

      const febLeap = AccountingMonth(year: 2028, month: 2);
      expect(febLeap.toDateKey, '2028-02-29');
    });
  });

  group('TuitionOpsMapper', () {
    test('map đầy đủ hóa đơn, thanh toán, biên lai, biểu phí, bulk preview và hoàn phí', () {
      final inv = TuitionOpsMapper.invoiceFromJson({
        '_id': 'inv-1',
        'studentId': {'_id': 'stu-1'},
        'studentName': 'Bé Minh Khang',
        'classroomId': {'_id': 'cls-1'},
        'className': 'Lớp Chồi 1',
        'period': '12-2026',
        'tuitionBase': 3200000,
        'mealFee': 1100000,
        'busFee': 300000,
        'extraFee': 100000,
        'additionalItems': [
          {'name': 'Ngoại khóa', 'amount': 200000},
        ],
        'discount': 100000,
        'totalAmount': 4800000,
        'paidAmount': 2000000,
        'status': 'partial',
        'dueDate': '2026-12-20T00:00:00.000Z',
      });
      expect(inv.id, 'inv-1');
      expect(inv.remainingAmount, 2800000);
      expect(inv.canCollect, isTrue);
      expect(inv.additionalItems.single.amount, 200000);

      final pay = TuitionOpsMapper.paymentFromJson({
        '_id': 'pay-1',
        'invoiceId': 'inv-1',
        'receiptNumber': 'PT-20261201-ABCD',
        'amount': 2000000,
        'method': 'bank_transfer',
        'txnRef': 'VCB-12345',
      });
      expect(pay.receiptNumber, 'PT-20261201-ABCD');
      expect(pay.amount, 2000000);

      final sched = TuitionOpsMapper.feeScheduleFromJson({
        '_id': 'fs-1',
        'period': '12-2026',
        'classroomId': 'cls-1',
        'classroomName': 'Lớp Chồi 1',
        'tuitionBase': 3200000,
        'mealFee': 1100000,
        'discount': 100000,
        'dueDate': '2026-12-25T00:00:00.000Z',
      });
      expect(sched.totalAmount, 4200000);

      final refund = TuitionOpsMapper.refundFromJson({
        '_id': 'rf-1',
        'invoiceId': 'inv-1',
        'amount': 500000,
        'reason': 'Chuyển trường giữa tháng',
        'status': 'approved',
        'requestedByName': 'Kế toán Lan',
        'invoice': {
          'studentName': 'Bé Minh Khang',
          'className': 'Lớp Chồi 1',
          'period': '12-2026',
          'paidAmount': 2000000,
        },
      });
      expect(refund.canPay, isTrue);
      expect(refund.studentName, 'Bé Minh Khang');
    });

    test('SECURITY (HN-014): ném MalformedResponseFailure khi trường tiền bị thiếu hoặc sai kiểu', () {
      expect(
        () => TuitionOpsMapper.invoiceFromJson({'_id': 'inv-bad', 'totalAmount': 'not-a-number'}),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
      expect(
        () => TuitionOpsMapper.refundFromJson({'_id': 'rf-bad', 'amount': null}),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
    });
  });

  group('ExpensePayrollMapper', () {
    test('map đơn mua sắm, chi mua sắm, chi vận hành và bảng lương tháng', () {
      final order = ExpensePayrollMapper.expenseOrderFromJson({
        '_id': 'po-1',
        'orderCode': 'PO-001',
        'supplierName': 'Thực phẩm Sạch',
        'totalAmount': 5000000,
        'paidAmount': 2000000,
        'status': 'delivered',
      });
      expect(order.remainingAmount, 3000000);

      final opReq = ExpensePayrollMapper.operatingRequestFromJson({
        '_id': 'op-1',
        'category': 'utilities',
        'payee': 'EVN HCM',
        'description': 'Tiền điện tháng 12',
        'amount': 3500000,
        'status': 'approved',
        'requestedByName': 'Kế toán Lan',
      });
      expect(opReq.canDisburse, isTrue);

      final payrollSummary = ExpensePayrollMapper.payrollMonthSummaryFromJson({
        'payrolls': [
          {
            '_id': 'pr-1',
            'employeeId': {'_id': 'emp-1', 'employeeCode': 'GV01', 'fullName': 'Cô Mai'},
            'employeeCode': 'GV01',
            'employeeName': 'Cô Mai',
            'month': 12,
            'year': 2026,
            'baseSalary': 10000000,
            'standardWorkDays': 26,
            'actualWorkDays': 25,
            'allowances': {'position': 500000, 'lunch': 700000, 'other': 200000},
            'deductions': {'insurance': 1050000, 'advancePayment': 0, 'other': 0},
            'insuranceConfirmed': true,
            'insuranceBasisNote': 'Theo HĐLĐ 2026',
            'grossSalary': 11015385,
            'netSalary': 9965385,
            'status': 'confirmed',
          },
        ],
        'summary': {'totalEmployees': 1, 'totalNet': 9965385},
      });
      expect(payrollSummary.payrolls, hasLength(1));
      expect(payrollSummary.payrolls.single.canMarkPaid, isTrue);
      expect(payrollSummary.payrolls.single.canEditAdjustments, isFalse);
      expect(payrollSummary.totalNet, 9965385);
    });
  });

  group('CashbookAuditMapper & AccountingOverviewMapper', () {
    test('map sổ quỹ, đối soát ngày, nhật ký lương và báo cáo tổng hợp', () {
      final cashbook = CashbookAuditMapper.cashbookSnapshotFromJson({
        'data': [
          {
            'id': 'row-1',
            'source': 'tuition',
            'direction': 'in',
            'amount': 4300000,
            'method': 'bank_transfer',
            'reference': 'VCB-999',
            'documentNumber': 'PT-01',
            'party': 'Bé Gia Hân · Lớp Mầm 1',
          },
        ],
        'daily': [
          {
            'workDate': '2026-12-03',
            'cashIn': 0,
            'cashOut': 0,
            'bankIn': 4300000,
            'bankOut': 0,
            'walletIn': 0,
            'walletOut': 0,
            'count': 1,
            'reconciliation': {
              '_id': 'rec-1',
              'actual': {'cashIn': 0, 'cashOut': 0, 'bankIn': 4300000, 'bankOut': 0, 'walletIn': 0, 'walletOut': 0},
              'bookSnapshot': {
                'cashIn': 0,
                'cashOut': 0,
                'bankIn': 4300000,
                'bankOut': 0,
                'walletIn': 0,
                'walletOut': 0,
              },
              'evidenceReference': 'SK-VCB-0312',
              'revision': 1,
              'recordedByName': 'Kế toán Lan',
              'status': 'matched',
            },
          },
        ],
        'overall': {
          'cashIn': 0,
          'cashOut': 0,
          'bankIn': 4300000,
          'bankOut': 0,
          'walletIn': 0,
          'walletOut': 0,
          'count': 1,
        },
        'pagination': {'page': 1, 'total': 1, 'totalPages': 1},
      });
      expect(cashbook.entries.single.isInflow, isTrue);
      expect(cashbook.overall.netBank, 4300000);
      expect(cashbook.daily.single.reconciliationStatus, 'matched');

      final audits = CashbookAuditMapper.auditListFromJson({
        'rows': [
          {
            '_id': 'aud-1',
            'source': 'payroll',
            'category': 'payroll',
            'operation': 'change',
            'actorName': 'Kế toán Lan',
            'actorRole': 'accountant',
            'action': 'paid',
            'changes': ['status', 'paidAt'],
          },
        ],
      });
      expect(audits.single.category, 'payroll');
      expect(audits.single.changes, ['status', 'paidAt']);

      final period = AccountingOverviewMapper.periodFromJson({'month': '2026-12', 'status': 'closed', 'revision': 2});
      expect(period.isClosed, isTrue);
    });
  });
}
