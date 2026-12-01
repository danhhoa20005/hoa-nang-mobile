import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/network_info.dart';
import 'package:school_mobile/core/widgets/app_offline_banner.dart';
import 'package:school_mobile/core/widgets/app_skeleton.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/core/widgets/status_presentation.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _FakeNetworkInfo implements NetworkInfo {
  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  void emit(bool online) => _controller.add(online);

  Future<void> dispose() => _controller.close();

  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<bool> get onStatusChanged => _controller.stream;
}

Widget _app(
  Widget child, {
  RoleTheme role = RoleTheme.parent,
  ThemeMode mode = ThemeMode.light,
  double scale = 1.0,
  bool reducedMotion = false,
}) {
  return MaterialApp(
    theme: AppTheme.build(role, Brightness.light),
    darkTheme: AppTheme.build(role, Brightness.dark),
    themeMode: mode,
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, w) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: reducedMotion),
      child: w!,
    ),
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('AppOfflineBanner hiện khi mất kết nối và ẩn khi có mạng', (tester) async {
    final net = _FakeNetworkInfo();
    addTearDown(net.dispose);

    await tester.pumpWidget(_app(AppOfflineBanner(networkInfo: net)));
    expect(find.textContaining('Mất kết nối mạng'), findsNothing);

    net.emit(false);
    await tester.pumpAndSettle();
    expect(find.textContaining('Mất kết nối mạng'), findsOneWidget);

    net.emit(true);
    await tester.pumpAndSettle();
    expect(find.textContaining('Mất kết nối mạng'), findsNothing);
  });

  testWidgets('AppSkeleton tôn trọng Reduced Motion và không gây lỗi trong Dark Mode', (tester) async {
    await tester.pumpWidget(
      _app(const SingleChildScrollView(child: AppSkeleton()), mode: ThemeMode.dark, reducedMotion: true),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(AppSkeleton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AppStatusChip + AppErrorState chịu được màn 320dp, font 200%, Dark Mode (Teacher)', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(
        SingleChildScrollView(
          child: Column(
            children: [
              Builder(builder: (ctx) => StatusPresentation.attendance(ctx, 'absent_permission').chip()),
              Builder(builder: (ctx) => StatusPresentation.request(ctx, 'unknown_enum_v2').chip()),
              AppErrorState(
                failure: const ForbiddenFailure(code: 'MODULE_DISABLED_BY_SUPERADMIN'),
                onRetry: () {},
              ),
              AppErrorState(failure: const TimeoutFailure(isMutation: true), onRetry: () {}),
            ],
          ),
        ),
        role: RoleTheme.teacher,
        mode: ThemeMode.dark,
        scale: 2.0,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nghỉ có phép'), findsOneWidget);
    expect(find.text('Không xác định'), findsOneWidget);
    // 403 module disabled không hiển thị nút thử lại vô nghĩa; timeout mutation có nút thử lại.
    expect(find.text('Thử lại'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
