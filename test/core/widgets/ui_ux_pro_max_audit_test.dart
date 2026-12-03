import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/assets/app_assets.dart';
import 'package:school_mobile/core/theme/app_colors.dart';
import 'package:school_mobile/core/widgets/app_inputs.dart';
import 'package:school_mobile/core/widgets/hn_icon_pod.dart';
import 'package:school_mobile/core/widgets/hn_tactile_button.dart';
import 'package:school_mobile/core/widgets/lucian_bottom_sheet.dart';
import 'package:school_mobile/core/widgets/lucian_unsaved_bar.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

Widget _app(Widget child, {Brightness brightness = Brightness.light}) => MaterialApp(
  theme: AppTheme.build(RoleTheme.parent, brightness),
  locale: const Locale('vi'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('UI/UX Pro Max: HnIconPod giữ tương phản sáng rõ cho icon PNG trong Dark Mode', (tester) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) =>
              HnIconPod.fromTone(asset: AppAssets.careMeal, tone: context.activityColors.meal, size: 48, iconSize: 31),
        ),
        brightness: Brightness.dark,
      ),
    );
    await tester.pumpAndSettle();

    final container = tester.widget<Container>(find.byType(Container).first);
    final decoration = container.decoration! as BoxDecoration;
    // Nền ánh trăng dịu giữ độ chói tương đối >= 0.50 (đạt tương phản >= 6.4:1 với mực #21365A, không chói mắt).
    expect(decoration.color!.computeLuminance(), greaterThan(0.50));
    expect(tester.takeException(), isNull);
  });

  testWidgets('UI/UX Pro Max: HnTactileButton không làm xê dịch layout (0px shift) khi nhận focus bàn phím', (
    tester,
  ) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      _app(
        SizedBox(
          width: 260,
          child: HnTactileButton(key: key, label: 'Lưu thay đổi', onPressed: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final beforeRect = tester.getRect(find.byKey(key));

    // Focus vào nút qua FocusScope
    final focusNode = tester.widget<FocusableActionDetector>(find.byType(FocusableActionDetector)).focusNode;
    if (focusNode != null) {
      focusNode.requestFocus();
    } else {
      FocusScope.of(tester.element(find.byKey(key))).nextFocus();
    }
    await tester.pumpAndSettle();

    final afterRect = tester.getRect(find.byKey(key));
    expect(afterRect, equals(beforeRect));
  });

  testWidgets('UI/UX Pro Max: LucianUnsavedBar đảm bảo vùng chạm nút Hủy/Lưu >= 48dp', (tester) async {
    await tester.pumpWidget(
      _app(
        LucianUnsavedBar(
          visible: true,
          label: 'Có thay đổi chưa lưu',
          discardLabel: 'Hủy',
          saveLabel: 'Lưu',
          onDiscard: () {},
          onSave: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final discardSize = tester.getSize(find.widgetWithText(TextButton, 'Hủy'));
    final saveSize = tester.getSize(find.widgetWithText(FilledButton, 'Lưu'));
    expect(discardSize.height, greaterThanOrEqualTo(48));
    expect(saveSize.height, greaterThanOrEqualTo(48));
    expect(discardSize.width, greaterThanOrEqualTo(48));
    expect(saveSize.width, greaterThanOrEqualTo(48));
  });

  testWidgets('UI/UX Pro Max: tay cầm LucianBottomSheet có Semantics rõ ràng và vùng chạm >= 48dp', (tester) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showLucianBottomSheet<void>(
              context,
              builder: (_) => const SizedBox(height: 120, child: Center(child: Text('Nội dung'))),
            ),
            child: const Text('Mở bảng'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mở bảng'));
    await tester.pumpAndSettle();

    final handleFinder = find.bySemanticsLabel('Mở rộng bảng');
    expect(handleFinder, findsOneWidget);
    expect(tester.getSize(handleFinder).height, greaterThanOrEqualTo(48));

    await tester.tap(handleFinder);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Thu gọn bảng'), findsOneWidget);
  });

  testWidgets('UI/UX Pro Max: AppSearchBar hiển thị nút xóa 48dp khi có chữ và xóa sạch khi chạm', (tester) async {
    final controller = TextEditingController(text: 'Minh Anh');
    addTearDown(controller.dispose);
    var latest = 'Minh Anh';

    await tester.pumpWidget(
      _app(
        Padding(
          padding: const EdgeInsets.all(16),
          child: AppSearchBar(controller: controller, onChanged: (v) => latest = v),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final clearBtn = find.byIcon(Icons.close_rounded);
    expect(clearBtn, findsOneWidget);
    expect(
      tester.getSize(find.ancestor(of: clearBtn, matching: find.byType(IconButton))).height,
      greaterThanOrEqualTo(48),
    );

    await tester.tap(clearBtn);
    await tester.pumpAndSettle();
    expect(controller.text, isEmpty);
    expect(latest, isEmpty);
  });
}
