import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/settings/presentation/pages/account_page.dart';
import 'package:school_mobile/features/settings/presentation/pages/privacy_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState> implements SettingsBloc {}

const _tenant = Tenant(id: 't1', code: 'HOANANG-A', name: 'Mầm non Hoa Nắng A', status: 'active');
const _parentSession = AuthSession(
  user: AuthUser(
    id: 'p1',
    username: 'parent',
    role: UserRole.parent,
    rawRole: 'parent',
    fullName: 'Chị Trần Thị Ngọc',
    phone: '0901234567',
    email: 'ngoc@example.com',
  ),
  tenant: _tenant,
);
const _teacherSession = AuthSession(
  user: AuthUser(
    id: 't1',
    username: 'teacher',
    role: UserRole.teacher,
    rawRole: 'teacher',
    fullName: 'Cô Nguyễn Thị Mai',
    phone: '0907654321',
  ),
  tenant: _tenant,
);

void main() {
  late _MockAuthBloc authBloc;
  late _MockSettingsBloc settingsBloc;

  setUp(() {
    authBloc = _MockAuthBloc();
    settingsBloc = _MockSettingsBloc();
    when(() => settingsBloc.state).thenReturn(const SettingsState());
  });

  Widget wrap(Widget child, {ThemeData? theme, double textScale = 1.0, Size? size}) {
    final app = MaterialApp(
      theme: theme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('vi'),
      home: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<SettingsBloc>.value(value: settingsBloc),
        ],
        child: child,
      ),
    );
    if (size == null && textScale == 1.0) return app;
    return MediaQuery(
      data: MediaQueryData(size: size ?? const Size(390, 844), textScaler: TextScaler.linear(textScale)),
      child: app,
    );
  }

  testWidgets('AccountPage phụ huynh hiển thị thẻ hồ sơ, đúng mục phụ huynh, hỗ trợ và xác nhận đăng xuất', (
    tester,
  ) async {
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _parentSession));

    await tester.pumpWidget(wrap(const AccountPage()));
    await tester.pumpAndSettle();

    expect(find.text('Chị Trần Thị Ngọc'), findsOneWidget);
    expect(find.text('parent'), findsOneWidget);
    // SECURITY (Khoa 0d45b0d): SĐT và email mặc định che, bấm nút mắt để hiện.
    expect(find.text('090****567'), findsOneWidget);
    expect(find.text('ng***@example.com'), findsOneWidget);
    expect(find.text('0901234567'), findsNothing);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pumpAndSettle();
    expect(find.text('0901234567'), findsOneWidget);
    expect(find.text('ngoc@example.com'), findsOneWidget);
    expect(find.text('Mầm non Hoa Nắng A (HOANANG-A)'), findsOneWidget);

    expect(find.text('Hồ sơ bé'), findsOneWidget);
    expect(find.text('Sức khỏe'), findsOneWidget);
    expect(find.text('Yêu cầu cập nhật hồ sơ'), findsOneWidget);
    expect(find.text('Góp ý nhà trường'), findsOneWidget);
    expect(find.text('Học phí'), findsOneWidget);
    expect(find.text('Thông báo'), findsOneWidget);
    // Không hiện mục của giáo viên.
    expect(find.text('Chấm công'), findsNothing);
    expect(find.text('Phiếu lương'), findsNothing);

    // Đổi giao diện & ngôn ngữ qua bottom sheet.
    await tester.scrollUntilVisible(find.text('Giao diện'), 200);
    await tester.ensureVisible(find.text('Giao diện'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Giao diện'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tối'));
    await tester.pumpAndSettle();
    verify(() => settingsBloc.add(const SettingsThemeModeChanged(ThemeMode.dark))).called(1);

    await tester.ensureVisible(find.text('Ngôn ngữ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ngôn ngữ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    verify(() => settingsBloc.add(const SettingsLocaleChanged('en'))).called(1);

    // Chạm bật/tắt rung phản hồi.
    await tester.scrollUntilVisible(find.text('Rung phản hồi'), 200);
    await tester.ensureVisible(find.text('Rung phản hồi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rung phản hồi'));
    verify(() => settingsBloc.add(const SettingsHapticsToggled(false))).called(1);

    // Mở hộp thoại hỗ trợ.
    await tester.scrollUntilVisible(find.text('Hỗ trợ & liên hệ nhà trường'), 200);
    await tester.ensureVisible(find.text('Hỗ trợ & liên hệ nhà trường'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hỗ trợ & liên hệ nhà trường'));
    await tester.pumpAndSettle();
    expect(find.text('Đơn vị: Mầm non Hoa Nắng A (HOANANG-A)'), findsOneWidget);
    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();

    // Đăng xuất phải qua hộp thoại xác nhận.
    await tester.scrollUntilVisible(find.text('Phiên bản v0.1.0'), 200);
    await tester.ensureVisible(find.text('Đăng xuất'));
    await tester.pumpAndSettle();
    expect(find.text('Phiên bản v0.1.0'), findsOneWidget);
    await tester.tap(find.text('Đăng xuất'));
    await tester.pumpAndSettle();
    expect(find.text('Bạn có chắc muốn đăng xuất khỏi thiết bị này?'), findsOneWidget);
    verifyNever(() => authBloc.add(const AuthLogoutRequested()));

    await tester.tap(
      find.descendant(of: find.byType(AlertDialog), matching: find.widgetWithText(FilledButton, 'Đăng xuất')),
    );
    await tester.pumpAndSettle();
    verify(() => authBloc.add(const AuthLogoutRequested())).called(1);
  });

  testWidgets('AccountPage giáo viên hiển thị đúng danh sách mục công việc giáo viên', (tester) async {
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _teacherSession));

    await tester.pumpWidget(wrap(const AccountPage()));
    await tester.pumpAndSettle();

    expect(find.text('Cô Nguyễn Thị Mai'), findsOneWidget);
    expect(find.text('Chấm công'), findsOneWidget);
    expect(find.text('Lịch làm việc'), findsOneWidget);
    expect(find.text('Bảng công cần xác nhận'), findsOneWidget);
    expect(find.text('Phiếu lương'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Thông báo nội bộ'), 200);
    expect(find.text('Đơn nghỉ cá nhân'), findsOneWidget);
    expect(find.text('Thông báo nội bộ'), findsOneWidget);
    expect(find.text('Học phí'), findsNothing);
  });

  testWidgets('AccountPage chuẩn Facebook Menu hỗ trợ Xem thêm, Tìm kiếm tức thời, đóng mở nhóm và Dark 320dp/200%', (
    tester,
  ) async {
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _teacherSession));

    await tester.pumpWidget(wrap(const AccountPage(), theme: AppTheme.build(RoleTheme.teacher, Brightness.light)));
    await tester.pumpAndSettle();

    // Đầu trang Menu chuẩn Facebook + dải "Lối tắt của bạn" + "Tất cả lối tắt", đã gỡ mục thương hiệu thừa.
    expect(find.text('Menu'), findsOneWidget);
    expect(find.text('Lối tắt của bạn'), findsOneWidget);
    expect(find.text('Tất cả lối tắt'), findsOneWidget);
    expect(find.text('Giới thiệu Hoa Nắng School'), findsNothing);
    expect(find.text('Bộ nhận diện Hoa Nắng'), findsNothing);

    // Nút "Xem thêm" mở rộng các thẻ lớp học còn lại rồi thu gọn lại.
    expect(find.text('Thực đơn & Dị ứng lớp'), findsNothing);
    final moreFinder = find.textContaining('Xem thêm');
    await tester.scrollUntilVisible(moreFinder, 200);
    await tester.ensureVisible(moreFinder);
    await tester.pumpAndSettle();
    await tester.tap(moreFinder);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Thu gọn'), 200);
    expect(find.text('Thực đơn & Dị ứng lớp'), findsOneWidget);
    expect(find.text('Đón trả trẻ'), findsOneWidget);
    await tester.ensureVisible(find.text('Thu gọn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thu gọn'));
    await tester.pumpAndSettle();
    expect(find.text('Thực đơn & Dị ứng lớp'), findsNothing);

    // Tìm kiếm trực tiếp trên thanh đầu trang Menu.
    await tester.tap(find.byTooltip('Tìm trong Menu'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'thực đơn');
    await tester.pumpAndSettle();
    expect(find.text('Kết quả tìm kiếm (1)'), findsOneWidget);
    expect(find.text('Thực đơn & Dị ứng lớp'), findsOneWidget);
    await tester.tap(find.byTooltip('Đóng tìm kiếm'));
    await tester.pumpAndSettle();
    expect(find.text('Lối tắt của bạn'), findsOneWidget);

    // Đóng & mở lại nhóm cài đặt dạng accordion kiểu Facebook.
    final prefsFinder = find.text('Cài đặt ứng dụng');
    await tester.scrollUntilVisible(prefsFinder, 200);
    await tester.ensureVisible(prefsFinder);
    await tester.pumpAndSettle();
    expect(find.text('Giao diện'), findsOneWidget);
    await tester.tap(prefsFinder);
    await tester.pumpAndSettle();
    expect(find.text('Giao diện'), findsNothing);
    await tester.tap(prefsFinder);
    await tester.pumpAndSettle();
    expect(find.text('Giao diện'), findsOneWidget);

    // Dark Mode + 320dp + phóng chữ 200% không tràn khung.
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      wrap(
        const AccountPage(),
        theme: AppTheme.build(RoleTheme.teacher, Brightness.dark),
        textScale: 2.0,
        size: const Size(320, 800),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'AccountPage hiển thị đúng Lối tắt của bạn cho 5 vai trò vận hành (Hiệu trưởng, Bếp, Kế toán, HR, Bảo vệ)',
    (tester) async {
      final cases = <(UserRole, String, String, String)>[
        (UserRole.principal, 'principal', 'Phê duyệt', 'Giao việc các bộ phận'),
        (UserRole.chef, 'chef', 'Bếp hôm nay', 'Kho & ATTP'),
        (UserRole.accountant, 'accountant', 'Sổ quỹ', 'Chi & Lương'),
        (UserRole.hr, 'hr', 'Phân công', 'Lương & Tin'),
        (UserRole.guard, 'guard', 'Trực cổng', 'Sự cố & Ca'),
      ];
      for (final (role, rawRole, quickA, expectedB) in cases) {
        when(() => authBloc.state).thenReturn(
          AuthState(
            status: AuthStatus.authenticated,
            session: AuthSession(
              user: AuthUser(
                id: rawRole,
                username: rawRole,
                role: role,
                rawRole: rawRole,
                fullName: 'Nhân sự $rawRole',
              ),
              tenant: _tenant,
            ),
          ),
        );
        await tester.pumpWidget(
          wrap(AccountPage(key: ValueKey(rawRole)), theme: AppTheme.build(RoleTheme.teacher, Brightness.light)),
        );
        await tester.pumpAndSettle();
        expect(find.text(quickA), findsOneWidget);
        expect(find.text(expectedB), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('PrivacyPage hiển thị đầy đủ thông tin bảo mật trung thực', (tester) async {
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _parentSession));

    await tester.pumpWidget(wrap(const PrivacyPage()));
    await tester.pumpAndSettle();

    expect(find.text('Quyền riêng tư'), findsOneWidget);
    expect(find.text('Dữ liệu lưu trên thiết bị'), findsOneWidget);
    expect(find.text('Dữ liệu nhạy cảm không lưu xuống đĩa'), findsOneWidget);
    expect(find.text('Kiểm soát quyền truy cập'), findsOneWidget);
  });
}
