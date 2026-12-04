import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/app/theme/app_tokens.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/core/network/auth_interceptor.dart';
import 'package:school_mobile/core/network/redacted_log_interceptor.dart';
import 'package:school_mobile/core/storage/token_storage.dart';
import 'package:school_mobile/core/widgets/app_dialogs.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/core/widgets/async_content.dart';
import 'package:school_mobile/core/widgets/hn_segmented_tabs.dart';
import 'package:school_mobile/core/widgets/lucian_bell_button.dart';
import 'package:school_mobile/core/widgets/lucian_rolling_banner.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

sealed class _DummyEvent {}

final class _StartBusy extends _DummyEvent {}

final class _EndBusy extends _DummyEvent {}

final class _NoOp extends _DummyEvent {}

class _DummyBloc extends Bloc<_DummyEvent, LoadStatus> {
  _DummyBloc() : super(LoadStatus.success) {
    on<_StartBusy>((_, emit) => emit(LoadStatus.refreshing));
    on<_EndBusy>((_, emit) => emit(LoadStatus.success));
    on<_NoOp>((_, _) {});
  }
}

class _FakeTokenStorage implements TokenStorage {
  _FakeTokenStorage(this.token);
  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> writeToken(String token) async => this.token = token;

  @override
  Future<void> clear() async => token = null;
}

Widget _wrapApp(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.parent, Brightness.light),
  locale: const Locale('vi'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  group('DATA-01: SchoolTime.parseDateKey', () {
    test('từ chối ngày tràn tháng như 2026-02-31, 2026-04-31, 2026-13-01', () {
      expect(SchoolTime.parseDateKey('2026-02-31'), isNull);
      expect(SchoolTime.parseDateKey('2026-02-29'), isNull);
      expect(SchoolTime.parseDateKey('2026-04-31'), isNull);
      expect(SchoolTime.parseDateKey('2026-13-01'), isNull);
      expect(SchoolTime.parseDateKey('2024-02-29'), DateTime(2024, 2, 29));
      expect(SchoolTime.parseDateKey('2026-02-28'), DateTime(2026, 2, 28));
    });

    test('chuyển ISO UTC timestamp sang ngày theo múi giờ trường UTC+7', () {
      // 2026-12-03T17:00:00.000Z == 2026-12-04 00:00:00 ICT (UTC+7)
      expect(SchoolTime.parseDateKey('2026-12-03T17:00:00.000Z'), DateTime(2026, 12, 4));
      expect(SchoolTime.parseDateKey('2026-12-03T16:59:59.000Z'), DateTime(2026, 12, 3));
    });
  });

  group('STATE-07: awaitBlocIdle', () {
    test('kết thúc nhanh khi refresh no-op (không treo vô hạn)', () async {
      final bloc = _DummyBloc();
      final sw = Stopwatch()..start();
      bloc.add(_NoOp());
      await awaitBlocIdle(
        bloc,
        (s) => s.isBusy,
        settleDelay: const Duration(milliseconds: 20),
        timeout: const Duration(seconds: 1),
      );
      sw.stop();
      expect(sw.elapsedMilliseconds, lessThan(500));
      await bloc.close();
    });

    test('chờ BLoC chuyển từ busy sang idle và tôn trọng timeout có giới hạn', () async {
      final bloc = _DummyBloc();
      bloc.add(_StartBusy());
      await Future<void>.delayed(Duration.zero);

      final waiter = awaitBlocIdle(bloc, (s) => s.isBusy, timeout: const Duration(milliseconds: 500));
      Timer(const Duration(milliseconds: 20), () => bloc.add(_EndBusy()));
      await waiter;
      expect(bloc.state, LoadStatus.success);

      // Kẹt busy lâu hơn timeout → tự trả về theo timeout thay vì treo.
      bloc.add(_StartBusy());
      await Future<void>.delayed(Duration.zero);
      await awaitBlocIdle(bloc, (s) => s.isBusy, timeout: const Duration(milliseconds: 30));
      await bloc.close();
    });
  });

  group('Network & logging hardening', () {
    test('AuthInterceptor xóa Authorization header cũ khi token null hoặc rỗng', () async {
      final storage = _FakeTokenStorage(null);
      final interceptor = AuthInterceptor(tokenStorage: storage, apiUri: Uri.parse('https://api.hoanang.vn/api'));
      final options = RequestOptions(
        path: '/students',
        baseUrl: 'https://api.hoanang.vn/api',
        headers: {'Authorization': 'Bearer stale-jwt'},
      );
      final completer = Completer<RequestOptions>();
      final handler = _CaptureRequestHandler(completer);

      await interceptor.onRequest(options, handler);
      final forwarded = await completer.future;
      expect(forwarded.headers.containsKey('Authorization'), isFalse);

      storage.token = '';
      final options2 = RequestOptions(
        path: '/students',
        baseUrl: 'https://api.hoanang.vn/api',
        headers: {'Authorization': 'Bearer stale-jwt-2'},
      );
      final completer2 = Completer<RequestOptions>();
      await interceptor.onRequest(options2, _CaptureRequestHandler(completer2));
      expect((await completer2.future).headers.containsKey('Authorization'), isFalse);
    });

    test('RedactedLogInterceptor.redactPath che cả ObjectId hoa/thường và UUID', () {
      expect(RedactedLogInterceptor.redactPath('/students/507F1F77BCF86CD799439011/profile'), '/students/:id/profile');
      expect(
        RedactedLogInterceptor.redactPath('/chat/550E8400-E29B-41D4-A716-446655440000/messages'),
        '/chat/:id/messages',
      );
      expect(
        RedactedLogInterceptor.redactPath('/chat/550e8400-e29b-41d4-a716-446655440000/messages'),
        '/chat/:id/messages',
      );
    });
  });

  group('Core widget regressions', () {
    testWidgets('AsyncContent render AppErrorState ngay cả khi status=failure và failure=null', (tester) async {
      var retried = false;
      await tester.pumpWidget(
        _wrapApp(
          AsyncContent(
            status: LoadStatus.failure,
            failure: null,
            onRetry: () => retried = true,
            builder: (_) => const Text('NEVER'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppErrorState), findsOneWidget);
      expect(find.text('NEVER'), findsNothing);
      await tester.tap(find.text('Thử lại'));
      await tester.pump();
      expect(retried, isTrue);
    });

    testWidgets('FormGuardScope khóa back khi saving=true kể cả khi isDirty=false', (tester) async {
      await tester.pumpWidget(_wrapApp(const FormGuardScope(isDirty: false, saving: true, child: Text('SAVING_FORM'))));
      final popScope = tester.widget<PopScope<Object?>>(find.byWidgetPredicate((w) => w is PopScope).first);
      expect(popScope.canPop, isFalse);
    });

    testWidgets('LucianBellButton gắn số chưa đọc vào Semantics và ẩn badge Text tránh đọc lặp', (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          _wrapApp(LucianBellButton(unreadCount: 5, tooltip: 'Thông báo', semanticLabel: 'Thông báo', onTap: () {})),
        );
        await tester.pump();
        final node = tester.getSemantics(find.byType(LucianBellButton));
        expect(node.label, contains('5'));
        expect(node.label, contains('Thông báo'));
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('HnSegmentedTabs giữ chiều cao chạm tối thiểu >= 48dp (AppSizes.minTouch)', (tester) async {
      await tester.pumpWidget(
        _wrapApp(
          Center(
            child: HnSegmentedTabs<int>(
              options: const [
                HnSegmentOption(value: 0, label: 'Tab 1'),
                HnSegmentOption(value: 1, label: 'Tab 2'),
              ],
              selected: 0,
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();
      final inkSize = tester.getSize(find.byType(InkWell).first);
      expect(inkSize.height, greaterThanOrEqualTo(AppSizes.minTouch));
    });

    testWidgets('LucianRollingBanner tạm dừng autoRotate khi app paused và tiếp tục khi resumed', (tester) async {
      await tester.pumpWidget(
        _wrapApp(
          const LucianRollingBanner(
            autoRotate: true,
            messages: [
              LucianBannerMessage(title: 'MSG_1', subtitle: 'Sub 1'),
              LucianBannerMessage(title: 'MSG_2', subtitle: 'Sub 2'),
            ],
          ),
        ),
      );
      await tester.pump();
      expect(find.text('MSG_1'), findsOneWidget);

      // Chuyển sang paused theo đúng vòng đời Flutter: inactive -> hidden -> paused.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('MSG_1'), findsOneWidget);
      expect(find.text('MSG_2'), findsNothing);

      // Quay lại resumed theo đúng vòng đời Flutter: hidden -> inactive -> resumed.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(milliseconds: 4500));
      await tester.pumpAndSettle();
      expect(find.text('MSG_2'), findsOneWidget);
    });
  });
}

class _CaptureRequestHandler extends RequestInterceptorHandler {
  _CaptureRequestHandler(this._completer);
  final Completer<RequestOptions> _completer;

  @override
  void next(RequestOptions requestOptions) {
    if (!_completer.isCompleted) _completer.complete(requestOptions);
  }
}
