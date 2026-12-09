import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/app_text_field.dart';
import 'package:school_mobile/core/widgets/lucian_slide_confirm.dart';
import 'package:school_mobile/features/accounting_ops/data/repositories/accounting_ops_repository_impl.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_inputs.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/tuition_ops_entities.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_tuition_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/pages/accountant_tuition_page.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/tuition_payment_sheets.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _Client extends Mock implements ApiClient {}

const _invoice = AccountantInvoice(
  id: 'synthetic-invoice',
  studentId: 'synthetic-student',
  studentName: 'Synthetic Student',
  classroomId: 'synthetic-class',
  className: 'Synthetic Class',
  period: '12-2026',
  tuitionBase: 1000000,
  mealFee: 0,
  busFee: 0,
  extraFee: 0,
  discount: 0,
  totalAmount: 1000000,
  paidAmount: 0,
  status: 'unpaid',
);

const _otherInvoice = AccountantInvoice(
  id: 'other-invoice',
  studentId: 'other-student',
  studentName: 'Other Student',
  classroomId: 'other-class',
  className: 'Other Class',
  period: '12-2026',
  tuitionBase: 1500000,
  mealFee: 0,
  busFee: 0,
  extraFee: 0,
  discount: 0,
  totalAmount: 1500000,
  paidAmount: 0,
  status: 'unpaid',
);

void main() {
  late _Client client;
  late AccountantTuitionBloc bloc;
  setUp(() {
    // Keep stream teardown in the real async zone, outside the widget clock.
    client = _Client();
    bloc = AccountantTuitionBloc(AccountingOpsRepositoryImpl(client));
  });

  testWidgets('BIZ-D02 real payment sheet -> Bloc -> repository freezes request after timeout', (tester) async {
    Future<void> settle() async {
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 5),
      );
    }

    final submitted = <Map<String, Object?>>[];
    final keys = <String>[];
    when(
      () => client.post(
        ApiEndpoints.financePayment,
        body: any(named: 'body'),
        headers: any(named: 'headers'),
      ),
    ).thenAnswer((invocation) async {
      submitted.add(Map<String, Object?>.from(invocation.namedArguments[#body] as Map));
      keys.add((invocation.namedArguments[#headers] as Map)['Idempotency-Key'] as String);
      throw const AppException(TimeoutFailure(isMutation: true));
    });
    when(() => client.get(ApiEndpoints.paymentsByInvoice(_invoice.id), cancellation: any(named: 'cancellation')))
        .thenAnswer((_) async => <String, dynamic>{'data': <Object>[]});
    try {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: [
                  ElevatedButton(
                    onPressed: () => showRecordPaymentSheet(context, invoice: _invoice, bloc: bloc),
                    child: const Text('Open synthetic payment'),
                  ),
                  ElevatedButton(
                    onPressed: () => showRecordPaymentSheet(context, invoice: _otherInvoice, bloc: bloc),
                    child: const Text('Open another invoice'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open synthetic payment'));
      await settle();
      await tester.tap(find.text('Tiền mặt'));
      await settle();
      final fields = find.byType(AppTextField);
      await tester.enterText(find.descendant(of: fields.at(0), matching: find.byType(TextField)), '100000');
      await tester.enterText(find.descendant(of: fields.at(1), matching: find.byType(TextField)), 'first note');
      final slide = find.byType(LucianSlideConfirm);
      await tester.ensureVisible(slide);
      await settle();
      await tester.drag(find.byIcon(Icons.double_arrow_rounded), const Offset(700, 0));
      await settle();
      expect(submitted, hasLength(1));
      expect(keys.single, isNotEmpty);
      expect(submitted.single['note'], 'first note');
      await settle();
      expect(bloc.state.writeRecoveryFailure, isA<TimeoutFailure>());
      expect(bloc.state.pendingPayment?.idempotencyKey, keys.single);
      expect(tester.widget<LucianSlideConfirm>(slide).enabled, isFalse);
      for (final field in tester.widgetList<AppTextField>(fields)) {
        expect(field.enabled, isFalse);
      }
      // Even a stale callback or direct event cannot bypass the presentation lock.
      tester.widget<LucianSlideConfirm>(slide).onConfirmed();
      bloc.add(
        const AccountantTuitionPaymentRecorded(
          RecordPaymentInput(
            invoiceId: 'synthetic-invoice',
            amount: 100000,
            method: 'cash',
            note: 'edited',
            idempotencyKey: 'new-key',
          ),
        ),
      );
      await settle();
      expect(submitted, hasLength(1));
      expect(bloc.state.pendingPayment?.note, 'first note');
      expect(bloc.state.pendingPayment?.idempotencyKey, keys.single);

      // Leaving the form must not release its lock or its original intent.
      await tester.binding.handlePopRoute();
      await settle();
      expect(slide, findsNothing);
      expect(bloc.state.canMutate, isFalse);
      expect(bloc.state.pendingPayment?.idempotencyKey, keys.single);

      // Opening another invoice resumes the frozen request, never a fresh form
      // prefilled from the other invoice or its stale remaining balance.
      await tester.tap(find.text('Open another invoice'));
      await settle();
      expect(find.byType(AppTextField), findsNothing);
      expect(find.textContaining('Other Student'), findsNothing);
      expect(find.text(Formatters.money(100000)), findsOneWidget);
      expect(find.textContaining('first note'), findsOneWidget);
      expect(find.textContaining(_invoice.id), findsOneWidget);
      await tester.binding.handlePopRoute();
      await settle();

      tester.view.physicalSize = const Size(320, 760);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        BlocProvider<AccountantTuitionBloc>.value(
          value: bloc,
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            ),
            home: const AccountantTuitionView(),
          ),
        ),
      );
      await settle();
      final retry = find.byKey(const ValueKey<String>('accounting.retryPendingPayment'));
      await tester.scrollUntilVisible(
        retry,
        200,
        scrollable: find.descendant(of: find.byType(AccountantTuitionView), matching: find.byType(Scrollable)).first,
      );
      expect(tester.widget<AppButton>(retry).onPressed, isNull);
      final reload = find.byKey(const ValueKey<String>('accounting.reloadPendingPayment'));
      await tester.ensureVisible(reload);
      await settle();
      await tester.tap(reload);
      await settle();
      expect(submitted, hasLength(1), reason: 'Reading the ledger must not automatically send a payment');
      expect(bloc.state.pendingPaymentReadSucceeded, isTrue);
      expect(bloc.state.canMutate, isFalse);
      await tester.ensureVisible(retry);
      await settle();
      await tester.tap(retry);
      await settle();
      expect(submitted, hasLength(2));
      expect(submitted.last, submitted.first);
      expect(keys.last, keys.first);
      expect(bloc.state.canMutate, isFalse);
      expect(tester.takeException(), isNull);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(() => bloc.close().timeout(const Duration(seconds: 5)));
    }
  });
}
