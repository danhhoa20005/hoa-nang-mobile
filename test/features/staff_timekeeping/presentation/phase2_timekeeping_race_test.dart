import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/entities/staff_timekeeping_entities.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/repositories/staff_timekeeping_repository.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/usecases/staff_timekeeping_usecases.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/internal_notices_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_timekeeping_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/widgets/correction_request_sheet.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockRepo extends Mock implements StaffTimekeepingRepository {}

void main() {
  late _MockRepo repo;

  setUpAll(() {
    registerFallbackValue(
      const CorrectionRequestInput(
        workDate: '2026-11-30',
        adjustmentType: 'MISSING_CHECK_IN',
        requestedTime: '07:30',
        reason: 'Quên chấm công',
      ),
    );
  });

  setUp(() {
    repo = _MockRepo();
    when(
      () => repo.getMyTimekeeping(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success(MyTimekeepingData()));
  });

  test('P1-10: InternalNoticesBloc bỏ qua LoadMore khi đang refreshing và khử trùng ID', () async {
    final refreshGate = Completer<Result<InternalNoticesPage>>();
    var calls = 0;
    when(
      () => repo.getMyInternalNotices(
        page: any(named: 'page'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((inv) {
      calls++;
      final page = inv.namedArguments[#page] as int;
      if (calls == 1 && page == 1) {
        return Future.value(
          const Result.success(
            InternalNoticesPage(
              items: [InternalNotice(id: 'n1', title: 'TB 1', message: 'A')],
              page: 1,
              hasMore: true,
              total: 2,
            ),
          ),
        );
      }
      if (calls == 2 && page == 1) return refreshGate.future;
      return Future.value(
        const Result.success(
          InternalNoticesPage(
            items: [
              InternalNotice(id: 'n1', title: 'TB 1', message: 'A'),
              InternalNotice(id: 'n2', title: 'TB 2', message: 'B'),
            ],
            page: 2,
            hasMore: false,
            total: 2,
          ),
        ),
      );
    });

    final bloc = InternalNoticesBloc(GetMyInternalNotices(repo));
    bloc.add(const InternalNoticesLoaded());
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.status, LoadStatus.success);

    // Bắt đầu refresh → status là refreshing; bấm loadMore lúc này phải bị chặn!
    bloc.add(const InternalNoticesRefreshed());
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(bloc.state.status, LoadStatus.refreshing);
    bloc.add(const InternalNoticesLoadMore());
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(calls, 2);

    refreshGate.complete(
      const Result.success(
        InternalNoticesPage(
          items: [InternalNotice(id: 'n1', title: 'TB 1 mới', message: 'A')],
          page: 1,
          hasMore: true,
          total: 2,
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.status, LoadStatus.success);

    // LoadMore hợp lệ sau khi refresh xong → khử trùng n1, chỉ thêm n2.
    bloc.add(const InternalNoticesLoadMore());
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.items.map((e) => e.id).toList(), ['n1', 'n2']);
    await bloc.close();
  });

  testWidgets('P2-19: CorrectionRequestSheet giữ mở và giữ dữ liệu nhập khi gửi lỗi', (tester) async {
    when(
      () => repo.submitCorrection(any(), cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.failure(ConflictFailure(message: 'Đã có phiếu điều chỉnh ngày này')));
    final bloc = MyTimekeepingBloc(
      getMyTimekeeping: GetMyTimekeeping(repo),
      submitCorrection: SubmitTimekeepingCorrection(repo),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<MyTimekeepingBloc>(
          create: (_) => bloc,
          child: Builder(
            builder: (ctx) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showCorrectionRequestSheet(ctx, bloc: bloc),
                child: const Text('Mở phiếu'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở phiếu'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Quên quẹt thẻ sáng');
    await tester.ensureVisible(find.text('Gửi'));
    await tester.tap(find.text('Gửi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Sheet vẫn mở, hiển thị lỗi server và giữ nguyên lý do đã nhập!
    expect(find.text('Đã có phiếu điều chỉnh ngày này'), findsOneWidget);
    expect(find.text('Quên quẹt thẻ sáng'), findsOneWidget);
  });
}
