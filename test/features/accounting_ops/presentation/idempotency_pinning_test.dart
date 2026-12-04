import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/accounting_ops/data/repositories/accounting_ops_repository_impl.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_inputs.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/tuition_ops_entities.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_expenses_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_tuition_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/operating_expense_sheets.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/tuition_payment_sheets.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/tuition_refund_sheets.dart';
import 'package:school_mobile/features/hr_ops/data/repositories/hr_ops_repository_impl.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_staffing_entities.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_staffing_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_student_transfer_tab.dart';
import 'package:school_mobile/features/principal_ops/data/repositories/principal_ops_repository_impl.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_operations_entities.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_operations_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/ops_student_sheets.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockTuitionBloc extends MockBloc<AccountantTuitionEvent, AccountantTuitionState>
    implements AccountantTuitionBloc {}

class _MockExpensesBloc extends MockBloc<AccountantExpensesEvent, AccountantExpensesState>
    implements AccountantExpensesBloc {}

class _MockPrincipalOpsBloc extends MockBloc<PrincipalOperationsEvent, PrincipalOperationsState>
    implements PrincipalOperationsBloc {}

class _MockHrStaffingBloc extends MockBloc<HrStaffingEvent, HrStaffingState> implements HrStaffingBloc {}

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: Scaffold(body: child),
);

const _sampleInvoice = AccountantInvoice(
  id: 'inv-1',
  studentId: 'stu-1',
  studentName: 'Bé Gia Hân',
  classroomId: 'cls-1',
  className: 'Lớp Mầm 1',
  period: '12-2026',
  tuitionBase: 3000000,
  mealFee: 1000000,
  busFee: 0,
  extraFee: 0,
  discount: 0,
  totalAmount: 4000000,
  paidAmount: 1000000,
  status: 'partial',
);

const _sampleRefund = TuitionRefundEntry(
  id: 'rf-1',
  invoiceId: 'inv-1',
  studentName: 'Bé Gia Hân',
  className: 'Lớp Mầm 1',
  period: '12-2026',
  amount: 500000,
  invoicePaidAmount: 1000000,
  reason: 'Nghỉ dài ngày',
  status: 'approved',
  requestedByName: 'KT Lan',
);

void main() {
  setUpAll(() {
    registerFallbackValue(
      const AccountantTuitionPaymentRecorded(RecordPaymentInput(invoiceId: 'i', amount: 1, method: 'cash')),
    );
    registerFallbackValue(
      const AccountantOperatingRequestCreated(
        CreateOperatingRequestInput(category: 'utilities', payee: 'EVN', description: 'Điện', amount: 1000),
      ),
    );
    registerFallbackValue(const StudentTransferred(studentId: 's', toClassroomId: 'c', reason: 'r'));
    registerFallbackValue(const HrStudentTransferred(studentId: 's', toClassroomId: 'c', reason: 'r'));
  });

  group('HN-012 Datasource/Repository pinned Idempotency-Key forwarding', () {
    const pinnedKey = '12345678-1234-4123-8123-123456789abc';

    test('4 endpoint tài chính và chuyển lớp gửi chính xác Idempotency-Key đã ghim', () async {
      final client = _MockApiClient();
      when(
        () => client.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => {'success': true, 'message': 'OK'});

      final accountingRepo = AccountingOpsRepositoryImpl(client, idempotencyKeyGenerator: () => 'fallback-key-gen');
      final principalRepo = PrincipalOpsRepositoryImpl(client);
      final hrRepo = HrOpsRepositoryImpl(client);

      await accountingRepo.recordPayment(
        const RecordPaymentInput(invoiceId: 'inv-1', amount: 1000000, method: 'cash', idempotencyKey: pinnedKey),
      );
      await accountingRepo.payRefundRequest(
        const PayRefundInput(
          refundId: 'rf-1',
          paidDate: '2026-12-04',
          method: 'cash',
          documentNumber: 'PC-01',
          idempotencyKey: pinnedKey,
        ),
      );
      await accountingRepo.createOperatingExpenseRequest(
        const CreateOperatingRequestInput(
          category: 'utilities',
          payee: 'EVN',
          description: 'Tiền điện',
          amount: 2000000,
          idempotencyKey: pinnedKey,
        ),
      );
      await principalRepo.transferStudent(
        studentId: 'stu-1',
        toClassroomId: 'cls-2',
        reason: 'Phù hợp độ tuổi',
        idempotencyKey: pinnedKey,
      );
      await hrRepo.transferStudent(
        'stu-2',
        toClassroomId: 'cls-3',
        reason: 'Sĩ số lớp cân bằng',
        idempotencyKey: pinnedKey,
      );

      for (final endpoint in [
        ApiEndpoints.financePayment,
        ApiEndpoints.refundRequestPay('rf-1'),
        ApiEndpoints.operatingExpenseRequests,
        ApiEndpoints.studentTransfer('stu-1'),
        ApiEndpoints.studentTransfer('stu-2'),
      ]) {
        verify(
          () => client.post(
            endpoint,
            headers: {'Idempotency-Key': pinnedKey},
            body: any(named: 'body'),
          ),
        ).called(1);
      }
    });
  });

  group('HN-012 Modal-scoped Idempotency-Key pinning across retry', () {
    testWidgets('1. showRecordPaymentSheet giữ nguyên Idempotency-Key qua retry sau TimeoutFailure', (tester) async {
      final bloc = _MockTuitionBloc();
      final ctrl = StreamController<AccountantTuitionState>.broadcast();
      when(() => bloc.stream).thenAnswer((_) => ctrl.stream);
      when(() => bloc.state).thenReturn(AccountantTuitionState(status: LoadStatus.success));
      final sentKeys = <String?>[];
      when(() => bloc.add(any())).thenAnswer((inv) {
        final ev = inv.positionalArguments.first;
        if (ev is AccountantTuitionPaymentRecorded) sentKeys.add(ev.input.idempotencyKey);
      });

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showRecordPaymentSheet(ctx, invoice: _sampleInvoice, bloc: bloc),
              child: const Text('Mở Thu học phí'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Mở Thu học phí'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tiền mặt'));
      await tester.pumpAndSettle();

      final thumb1 = find.byIcon(Icons.double_arrow_rounded);
      await tester.ensureVisible(thumb1);
      await tester.drag(thumb1, const Offset(700, 0));
      await tester.pumpAndSettle();
      expect(sentKeys, hasLength(1));
      expect(sentKeys.first, isNotEmpty);

      // Lỗi timeout → modal giữ mở, retry gửi CÙNG khóa chống trùng.
      ctrl.add(
        AccountantTuitionState(
          status: LoadStatus.success,
          submitStatus: SubmitStatus.failure,
          submitFailure: const TimeoutFailure(),
        ),
      );
      await tester.pumpAndSettle();

      final thumb2 = find.byIcon(Icons.double_arrow_rounded);
      await tester.ensureVisible(thumb2);
      await tester.drag(thumb2, const Offset(700, 0));
      await tester.pumpAndSettle();
      expect(sentKeys, hasLength(2));
      expect(sentKeys[1], equals(sentKeys[0]));

      ctrl.add(AccountantTuitionState(status: LoadStatus.success, submitStatus: SubmitStatus.success));
      await tester.pumpAndSettle();
      expect(find.text('Ghi nhận thanh toán'), findsNothing);
      await ctrl.close();
    });

    testWidgets('2. showPayRefundSheet giữ nguyên Idempotency-Key qua retry sau TimeoutFailure', (tester) async {
      final bloc = _MockTuitionBloc();
      final ctrl = StreamController<AccountantTuitionState>.broadcast();
      when(() => bloc.stream).thenAnswer((_) => ctrl.stream);
      when(() => bloc.state).thenReturn(AccountantTuitionState(status: LoadStatus.success));
      final sentKeys = <String?>[];
      when(() => bloc.add(any())).thenAnswer((inv) {
        final ev = inv.positionalArguments.first;
        if (ev is AccountantTuitionRefundPaid) sentKeys.add(ev.input.idempotencyKey);
      });

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showPayRefundSheet(ctx, refund: _sampleRefund, bloc: bloc),
              child: const Text('Mở Hoàn phí'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Mở Hoàn phí'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tiền mặt'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Số chứng từ chi *'), 'PC-HP-1');
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byIcon(Icons.double_arrow_rounded));
      await tester.drag(find.byIcon(Icons.double_arrow_rounded), const Offset(700, 0));
      await tester.pumpAndSettle();
      expect(sentKeys, hasLength(1));

      ctrl.add(
        AccountantTuitionState(
          status: LoadStatus.success,
          submitStatus: SubmitStatus.failure,
          submitFailure: const TimeoutFailure(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byIcon(Icons.double_arrow_rounded));
      await tester.drag(find.byIcon(Icons.double_arrow_rounded), const Offset(700, 0));
      await tester.pumpAndSettle();
      expect(sentKeys, hasLength(2));
      expect(sentKeys[1], equals(sentKeys[0]));

      ctrl.add(AccountantTuitionState(status: LoadStatus.success, submitStatus: SubmitStatus.success));
      await tester.pumpAndSettle();
      expect(find.text('Chi trả hoàn học phí'), findsNothing);
      await ctrl.close();
    });

    testWidgets('3. showCreateOperatingRequestSheet giữ nguyên Idempotency-Key qua retry', (tester) async {
      final bloc = _MockExpensesBloc();
      final ctrl = StreamController<AccountantExpensesState>.broadcast();
      when(() => bloc.stream).thenAnswer((_) => ctrl.stream);
      when(() => bloc.state).thenReturn(AccountantExpensesState(status: LoadStatus.success));
      final sentKeys = <String?>[];
      when(() => bloc.add(any())).thenAnswer((inv) {
        final ev = inv.positionalArguments.first;
        if (ev is AccountantOperatingRequestCreated) sentKeys.add(ev.input.idempotencyKey);
      });

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showCreateOperatingRequestSheet(ctx, bloc: bloc),
              child: const Text('Mở Đề xuất vận hành'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Mở Đề xuất vận hành'));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Đơn vị / người nhận tiền *'), 'EVN HCM');
      await tester.enterText(find.widgetWithText(TextField, 'Nội dung khoản chi *'), 'Tiền điện T12');
      await tester.enterText(find.widgetWithText(TextField, 'Số tiền đề xuất (VNĐ) *'), '2500000');
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Gửi đề xuất chờ duyệt'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gửi đề xuất chờ duyệt'));
      await tester.pumpAndSettle();
      expect(sentKeys, hasLength(1));

      ctrl.add(
        AccountantExpensesState(
          status: LoadStatus.success,
          submitStatus: SubmitStatus.failure,
          submitFailure: const TimeoutFailure(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Gửi đề xuất chờ duyệt'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gửi đề xuất chờ duyệt'));
      await tester.pumpAndSettle();
      expect(sentKeys, hasLength(2));
      expect(sentKeys[1], equals(sentKeys[0]));

      ctrl.add(AccountantExpensesState(status: LoadStatus.success, submitStatus: SubmitStatus.success));
      await tester.pumpAndSettle();
      expect(find.text('Tạo đề xuất chi vận hành'), findsNothing);
      await ctrl.close();
    });

    testWidgets('4a. Principal showTransferStudentSheet giữ nguyên Idempotency-Key qua retry', (tester) async {
      final bloc = _MockPrincipalOpsBloc();
      final ctrl = StreamController<PrincipalOperationsState>.broadcast();
      when(() => bloc.stream).thenAnswer((_) => ctrl.stream);
      when(() => bloc.state).thenReturn(const PrincipalOperationsState(status: LoadStatus.success));
      final sentKeys = <String?>[];
      when(() => bloc.add(any())).thenAnswer((inv) {
        final ev = inv.positionalArguments.first;
        if (ev is StudentTransferred) sentKeys.add(ev.idempotencyKey);
      });

      const student = PrincipalStudent(
        id: 'stu-1',
        studentCode: 'HS01',
        fullName: 'Bé Gia Hân',
        classroomId: 'cls-1',
        className: 'Mầm 1',
        status: 'enrolled',
      );
      const classrooms = [
        PrincipalClassroom(
          id: 'cls-1',
          name: 'Mầm 1',
          fullName: 'Lớp Mầm 1',
          ageGroup: '3-4',
          campus: 'Cơ sở A',
          maxSize: 25,
          currentStudents: 20,
          schoolYear: '2026-2027',
          status: 'active',
        ),
        PrincipalClassroom(
          id: 'cls-2',
          name: 'Chồi 1',
          fullName: 'Lớp Chồi 1',
          ageGroup: '4-5',
          campus: 'Cơ sở A',
          maxSize: 25,
          currentStudents: 18,
          schoolYear: '2026-2027',
          status: 'active',
        ),
      ];

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showTransferStudentSheet(ctx, bloc: bloc, student: student, classrooms: classrooms),
              child: const Text('Mở Chuyển lớp BGH'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Mở Chuyển lớp BGH'));
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Chồi 1'));
      await tester.enterText(find.widgetWithText(TextField, 'Lý do chuyển lớp *'), 'Đúng độ tuổi');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Xác nhận chuyển lớp'));
      await tester.pumpAndSettle();
      expect(sentKeys, hasLength(1));

      ctrl.add(
        const PrincipalOperationsState(
          status: LoadStatus.success,
          submitStatus: SubmitStatus.failure,
          submitFailure: TimeoutFailure(),
          actionTick: 1,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Xác nhận chuyển lớp'));
      await tester.pumpAndSettle();
      expect(sentKeys, hasLength(2));
      expect(sentKeys[1], equals(sentKeys[0]));

      ctrl.add(
        const PrincipalOperationsState(status: LoadStatus.success, submitStatus: SubmitStatus.success, actionTick: 2),
      );
      await tester.pumpAndSettle();
      expect(find.text('Xác nhận chuyển lớp'), findsNothing);
      await ctrl.close();
    });

    testWidgets('4b. HR showHrTransferStudentSheet giữ nguyên Idempotency-Key qua retry', (tester) async {
      final bloc = _MockHrStaffingBloc();
      final ctrl = StreamController<HrStaffingState>.broadcast();
      final baseState = HrStaffingState(date: DateTime(2026, 12, 4), status: LoadStatus.success);
      when(() => bloc.stream).thenAnswer((_) => ctrl.stream);
      when(() => bloc.state).thenReturn(baseState);
      final sentKeys = <String?>[];
      when(() => bloc.add(any())).thenAnswer((inv) {
        final ev = inv.positionalArguments.first;
        if (ev is HrStudentTransferred) sentKeys.add(ev.idempotencyKey);
      });

      const student = HrStudentItem(
        id: 'stu-9',
        studentCode: 'HS09',
        fullName: 'Bé Minh Khôi',
        classroomId: 'cls-1',
        className: 'Mầm 1',
        status: 'enrolled',
      );
      const targetClasses = [
        ClassroomOption(id: 'cls-2', name: 'Chồi 2', currentStudents: 15, maxSize: 25, schoolYear: '2026-2027'),
      ];

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showHrTransferStudentSheet(ctx, bloc: bloc, student: student, classrooms: targetClasses),
              child: const Text('Mở Chuyển lớp HR'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Mở Chuyển lớp HR'));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Lý do chuyển lớp *'), 'Cân đối sĩ số');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Xác nhận chuyển lớp'));
      await tester.pumpAndSettle();
      expect(sentKeys, hasLength(1));

      ctrl.add(baseState.copyWith(submitStatus: SubmitStatus.failure, actionFailure: const TimeoutFailure()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Xác nhận chuyển lớp'));
      await tester.pumpAndSettle();
      expect(sentKeys, hasLength(2));
      expect(sentKeys[1], equals(sentKeys[0]));

      ctrl.add(baseState.copyWith(submitStatus: SubmitStatus.success));
      await tester.pumpAndSettle();
      expect(find.text('Xác nhận chuyển lớp'), findsNothing);
      await ctrl.close();
    });
  });
}
