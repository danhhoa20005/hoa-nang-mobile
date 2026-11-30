import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import '../features/app_update/presentation/bloc/app_update_bloc.dart';
import '../features/app_update/presentation/widgets/app_update_dialog.dart';
import '../features/auth/domain/entities/auth_entities.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/widgets/brand_mark.dart';
import '../features/settings/presentation/bloc/settings_bloc.dart';
import '../l10n/gen/app_localizations.dart';
import 'di/injector.dart';
import 'router/app_router.dart';
import 'shell/session_scope.dart';
import 'theme/app_theme.dart';
import 'theme/app_tokens.dart';

/// Widget gốc: theme theo vai trò, bản địa hóa, router theo phiên,
/// kiểm tra lại phiên khi resume và màn che quyền riêng tư khi vào nền.
class SchoolApp extends StatefulWidget {
  const SchoolApp({super.key});

  @override
  State<SchoolApp> createState() => _SchoolAppState();
}

class _SchoolAppState extends State<SchoolApp> {
  static const Duration _revalidateThrottle = Duration(seconds: 30);

  final AuthBloc _authBloc = sl<AuthBloc>();
  final AppUpdateBloc? _updateBloc = sl.isRegistered<AppUpdateBloc>() ? sl<AppUpdateBloc>() : null;
  late final StreamListenable _routerRefresh = StreamListenable(_authBloc.stream);
  late final GoRouter _router = createRouter(_authBloc, refreshListenable: _routerRefresh);
  late final AppLifecycleListener _lifecycle;
  DateTime? _lastRevalidateAt;
  bool _obscureForPrivacy = false;

  @override
  void initState() {
    super.initState();
    _authBloc.add(const AuthStarted());
    _updateBloc?.add(const AppUpdateStartupChecked());
    _lifecycle = AppLifecycleListener(onResume: _onAppResumed, onStateChange: _onLifecycleChanged);
  }

  /// SECURITY: xác thực lại phiên + `enabledModules` sau khi người dùng mở lại
  /// ứng dụng từ nền (có giới hạn tần suất 30 giây tránh gọi dồn dập).
  void _onAppResumed() {
    if (_authBloc.state.status != AuthStatus.authenticated) return;
    final now = DateTime.now();
    if (_lastRevalidateAt != null && now.difference(_lastRevalidateAt!) < _revalidateThrottle) {
      return;
    }
    _lastRevalidateAt = now;
    _authBloc.add(const AuthSessionRevalidated());
  }

  /// SECURITY (G4): che dữ liệu học sinh/y tế/lương trên màn hình ứng dụng gần
  /// đây (Recents / App Switcher) khi ứng dụng rời trạng thái hoạt động.
  void _onLifecycleChanged(AppLifecycleState state) {
    final shouldObscure = state != AppLifecycleState.resumed;
    if (shouldObscure == _obscureForPrivacy || !mounted) return;
    setState(() => _obscureForPrivacy = shouldObscure);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _router.dispose();
    _routerRefresh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<SettingsBloc>.value(value: sl<SettingsBloc>()),
        if (_updateBloc != null) BlocProvider<AppUpdateBloc>.value(value: _updateBloc),
      ],
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, settings) {
          final role = context.select<AuthBloc, UserRole?>((b) => b.state.role);
          final isAuthenticated = context.select<AuthBloc, bool>((b) => b.state.status == AuthStatus.authenticated);
          final roleTheme = switch (role) {
            UserRole.teacher => RoleTheme.teacher,
            UserRole.parent => RoleTheme.parent,
            _ => RoleTheme.neutral,
          };
          final app = MaterialApp.router(
            onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.build(roleTheme, Brightness.light),
            darkTheme: AppTheme.build(roleTheme, Brightness.dark),
            themeMode: settings.themeMode,
            locale: settings.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: _router,
            // NOTE: BLoC ngữ cảnh (con/lớp đang chọn) gắn theo phiên, nằm trên
            // Navigator để cả màn trong shell và màn toàn màn hình dùng chung.
            builder: (context, child) => Stack(
              children: [
                SessionScope(child: child ?? const SizedBox.shrink()),
                if (_obscureForPrivacy && isAuthenticated) const _PrivacyShieldOverlay(),
              ],
            ),
          );
          if (_updateBloc == null) return app;
          return AppUpdateListener(navigatorKey: rootNavigatorKey, child: app);
        },
      ),
    );
  }
}

class _PrivacyShieldOverlay extends StatelessWidget {
  const _PrivacyShieldOverlay();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Positioned.fill(
      child: Material(
        color: theme.colorScheme.surface,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandMark(size: 64),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.appName, style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.privacyShieldHint,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
