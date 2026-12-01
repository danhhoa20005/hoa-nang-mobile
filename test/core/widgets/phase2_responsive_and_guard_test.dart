import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/network/network_info.dart';
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/app_card.dart';
import 'package:school_mobile/core/widgets/app_dialogs.dart';
import 'package:school_mobile/core/widgets/app_offline_banner.dart';
import 'package:school_mobile/core/widgets/app_status_chip.dart';
import 'package:school_mobile/core/widgets/domain_cards.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _FakeNetworkInfo implements NetworkInfo {
  final _ctrl = StreamController<bool>.broadcast();
  bool current = true;

  void emit(bool online) {
    current = online;
    _ctrl.add(online);
  }

  @override
  Future<bool> get isConnected async => current;

  @override
  Stream<bool> get onStatusChanged => _ctrl.stream;

  Future<void> dispose() => _ctrl.close();
}

Widget _wrap(Widget home, {Brightness brightness = Brightness.light, double textScale = 1.0}) {
  return MaterialApp(
    theme: AppTheme.build(RoleTheme.teacher, brightness),
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: home,
  );
}

void main() {
  testWidgets('P1-15: StudentCard xếp nút trailing xuống dưới ở 320dp + 200% font, không tràn', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: StudentCard(
              name: 'Bé Nguyễn Trần Gia Hân Bảo Ngọc',
              subtitle: 'Lớp Mầm 1 · Đã đăng ký đón',
              trailing: AppButton(label: 'Bàn giao', expand: false, onPressed: () {}),
            ),
          ),
        ),
        textScale: 2.0,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Bé Nguyễn Trần Gia Hân Bảo Ngọc'), findsOneWidget);
    expect(find.text('Bàn giao'), findsOneWidget);
  });

  testWidgets('P2-21 & P2-26: AppCardHeader và AppAvatar không tràn ở 320dp + Dark Mode 200% font', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _wrap(
        const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                AppCard(
                  child: AppCardHeader(
                    title: Text('Hóa đơn học phí tháng 11/2026'),
                    subtitle: Text('Hạn thanh toán 15/11/2026'),
                    trailing: AppStatusChip(label: 'Thanh toán một phần', tone: StatusTone.warning),
                  ),
                ),
                SizedBox(height: 12),
                AppAvatar(name: 'Bé Trần Gia Hân'),
              ],
            ),
          ),
        ),
        brightness: Brightness.dark,
        textScale: 2.0,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('P1-14: AppOfflineBanner chiếm 0 chiều cao khi online và hiện banner khi offline', (tester) async {
    final net = _FakeNetworkInfo();
    addTearDown(net.dispose);

    await tester.pumpWidget(_wrap(Scaffold(body: AppOfflineBanner(networkInfo: net))));
    expect(tester.getSize(find.byType(AppOfflineBanner)).height, 0);

    net.emit(false);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(AppOfflineBanner)).height, greaterThan(20));
    expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
  });

  testWidgets('P2-18: FormGuardScope chặn pop và hỏi xác nhận khi isDirty=true', (tester) async {
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => FormGuardScope(
                    isDirty: true,
                    child: Scaffold(appBar: AppBar(title: const Text('Form'))),
                  ),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Form'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Bỏ thay đổi chưa lưu?'), findsOneWidget);

    await tester.tap(find.text('Bỏ thay đổi'));
    await tester.pumpAndSettle();
    expect(find.text('Open'), findsOneWidget);
  });
}
