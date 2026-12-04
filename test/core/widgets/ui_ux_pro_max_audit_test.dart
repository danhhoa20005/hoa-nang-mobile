import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/assets/app_assets.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/theme/app_colors.dart';
import 'package:school_mobile/core/widgets/app_inputs.dart';
import 'package:school_mobile/core/widgets/hn_icon_pod.dart';
import 'package:school_mobile/core/widgets/hn_tactile_button.dart';
import 'package:school_mobile/core/widgets/lucian_bottom_sheet.dart';
import 'package:school_mobile/core/widgets/lucian_unsaved_bar.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/settings/presentation/widgets/facebook_menu_header.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockPrefs extends Mock implements PreferencesStorage {}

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

  testWidgets(
    'AppSearchBar căn chữ tìm kiếm đúng giữa dọc với kính lúp và tự hỗ trợ nút xóa khi không truyền controller',
    (tester) async {
      var latest = '';
      await tester.pumpWidget(
        _app(
          Padding(
            padding: const EdgeInsets.all(16),
            child: AppSearchBar(hint: 'Tìm học sinh', onChanged: (v) => latest = v),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(AppSearchBar), 'Minh Khôi');
      await tester.pumpAndSettle();
      expect(latest, 'Minh Khôi');

      final barCenterY = tester.getCenter(find.byType(AppSearchBar)).dy;
      final textCenterY = tester.getCenter(find.byType(EditableText)).dy;
      final iconCenterY = tester.getCenter(find.byIcon(Icons.search_rounded)).dy;
      final closeCenterY = tester.getCenter(find.byIcon(Icons.close_rounded)).dy;

      expect((textCenterY - barCenterY).abs(), lessThanOrEqualTo(1.5));
      expect((iconCenterY - barCenterY).abs(), lessThanOrEqualTo(1.5));
      expect((closeCenterY - barCenterY).abs(), lessThanOrEqualTo(1.5));

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(latest, isEmpty);
    },
  );

  testWidgets('FacebookMenuTopBar căn giữa dọc chữ trong ô tìm kiếm và nút xóa phản hồi tức thì', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var latest = '';

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: FacebookMenuTopBar(
            title: 'Menu',
            searchOpen: true,
            searchController: controller,
            onToggleSearch: () {},
            onQueryChanged: (v) => latest = v,
            onOpenQuickMenu: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Điểm danh');
    await tester.pumpAndSettle();
    expect(latest, 'Điểm danh');

    final fieldCenterY = tester.getCenter(find.byType(TextField)).dy;
    final textCenterY = tester.getCenter(find.byType(EditableText)).dy;
    expect((textCenterY - fieldCenterY).abs(), lessThanOrEqualTo(2.0));
    expect(find.byIcon(Icons.cancel_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.cancel_rounded));
    await tester.pumpAndSettle();
    expect(controller.text, isEmpty);
    expect(latest, isEmpty);
  });

  test('Giao diện mặc định ban đầu luôn là chế độ Sáng (ThemeMode.light) khi chưa lưu cài đặt', () {
    expect(const SettingsState().themeMode, ThemeMode.light);

    final prefs = _MockPrefs();
    when(() => prefs.themeMode).thenReturn(null);
    when(() => prefs.localeCode).thenReturn(null);
    when(() => prefs.textScale).thenReturn(null);
    when(() => prefs.hapticsEnabled).thenReturn(true);

    final state = SettingsState.fromPrefs(prefs);
    expect(state.themeMode, ThemeMode.light);
  });
}
