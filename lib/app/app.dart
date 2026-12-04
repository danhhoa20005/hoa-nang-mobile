import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import '../core/errors/failure.dart';
import '../core/localization/app_locale.dart';
import '../core/localization/l10n.dart';
import '../core/network/network_info.dart';
import '../core/platform/native_privacy_shield.dart';
import '../core/storage/preferences_storage.dart';
import '../core/theme/app_text_scale.dart';
import '../core/widgets/app_card.dart';
import '../core/widgets/app_offline_banner.dart';
import '../core/widgets/app_readable_text.dart';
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

/// Xác định có cần dựng lớp che Flutter toàn màn hình theo vòng đời ứng dụng hay không.
///
/// UX + SECURITY:
/// - Trên Android (`FLAG_SECURE`) và iOS (`NativePrivacyShieldManager`), hệ điều hành
///   đã tự bảo vệ ảnh chụp Recents/App Switcher ở tầng native.
/// - Không dựng lớp che Flutter ở trạng thái tạm `AppLifecycleState.inactive` vì Android
///   bắn `inactive` ngay lúc vừa đăng nhập (hộp thoại "Lưu mật khẩu"/Autofill, cập nhật
///   `FLAG_SECURE`, kéo thanh thông báo), gây nháy màn "Nội dung được ẩn..." rất xấu.
/// - Chỉ dựng lớp che Flutter khi ứng dụng thực sự rời foreground (`hidden` / `paused`).
bool shouldObscureAppForLifecycle(AppLifecycleState state) =>
    state == AppLifecycleState.hidden || state == AppLifecycleState.paused;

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
  final NativePrivacyShield _privacyShield = NativePrivacyShield();
  late final ValueNotifier<bool> _needsOnboarding = ValueNotifier<bool>(
    sl.isRegistered<PreferencesStorage>() ? !sl<PreferencesStorage>().onboardingSeen : false,
  );
  late final StreamListenable _authRefresh = StreamListenable(_authBloc.stream);
  late final Listenable _routerRefresh = Listenable.merge([_authRefresh, _needsOnboarding]);
  late final GoRouter _router = createRouter(
    _authBloc,
    refreshListenable: _routerRefresh,
    needsOnboarding: () => _needsOnboarding.value,
    onOnboardingCompleted: _completeOnboarding,
  );
  late final AppLifecycleListener _lifecycle;
  final ValueNotifier<int> _resumeTick = ValueNotifier<int>(0);
  DateTime? _lastRevalidateAt;
  bool _obscureForPrivacy = false;

  void _completeOnboarding() {
    if (!_needsOnboarding.value) return;
    _needsOnboarding.value = false;
    if (sl.isRegistered<PreferencesStorage>()) {
      unawaited(sl<PreferencesStorage>().setOnboardingSeen(true));
    }
  }

  @override
  void initState() {
    super.initState();
    // Khôi phục phiên ngay sau khung hình đầu tiên, không chèn độ trễ giả (HN-022).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _authBloc.add(const AuthStarted());
    });
    unawaited(_privacyShield.setProtected(_authBloc.state.status == AuthStatus.authenticated));
    _lifecycle = AppLifecycleListener(onResume: _onAppResumed, onStateChange: _onLifecycleChanged);
  }

  /// SECURITY: xác thực lại phiên + `enabledModules` và làm mới số chưa đọc khi mở lại
  /// ứng dụng từ nền (có giới hạn tần suất 30 giây tránh gọi dồn dập).
  void _onAppResumed() {
    if (_authBloc.state.status != AuthStatus.authenticated) return;
    final now = DateTime.now();
    if (_lastRevalidateAt != null && now.difference(_lastRevalidateAt!) < _revalidateThrottle) {
      return;
    }
    _lastRevalidateAt = now;
    _authBloc.add(const AuthSessionRevalidated());
    _resumeTick.value++;
  }

  /// SECURITY (G4): che dữ liệu học sinh/y tế/lương khi ứng dụng thực sự đi vào nền
  /// (`hidden`/`paused`), tránh nháy lớp che ở các trạng thái `inactive` tạm lúc đăng nhập.
  void _onLifecycleChanged(AppLifecycleState state) {
    final shouldObscure = shouldObscureAppForLifecycle(state);
    if (shouldObscure == _obscureForPrivacy || !mounted) return;
    setState(() => _obscureForPrivacy = shouldObscure);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _router.dispose();
    _authRefresh.dispose();
    _needsOnboarding.dispose();
    _resumeTick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<SettingsBloc>.value(value: sl<SettingsBloc>()),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        listenWhen: (a, b) => (a.status == AuthStatus.authenticated) != (b.status == AuthStatus.authenticated),
        listener: (_, state) {
          final authed = state.status == AuthStatus.authenticated;
          unawaited(_privacyShield.setProtected(authed));
          if (!authed) {
            // SECURITY (HN-010): Xóa sạch cache ảnh trong RAM khi đăng xuất / đổi phiên.
            PaintingBinding.instance.imageCache
              ..clear()
              ..clearLiveImages();
            AppAvatar.clearMemoryCache();
          } else if (_obscureForPrivacy && mounted) {
            final current = WidgetsBinding.instance.lifecycleState;
            if (current == null || !shouldObscureAppForLifecycle(current)) {
              setState(() => _obscureForPrivacy = false);
            }
          }
        },
        child: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, settings) {
            AppLocale.setLanguageCode(settings.locale.languageCode);
            final role = context.select<AuthBloc, UserRole?>((b) => b.state.role);
            final isAuthenticated = context.select<AuthBloc, bool>((b) => b.state.status == AuthStatus.authenticated);
            final maintenance = context.select<AuthBloc, Failure?>((b) => b.state.maintenanceFailure);
            final roleTheme = switch (role) {
              UserRole.parent => RoleTheme.parent,
              final r? when r.isInternalStaff => RoleTheme.teacher,
              _ => RoleTheme.neutral,
            };
            return MaterialApp.router(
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
              // Navigator để cả màn trong shell và màn toàn màn hình dùng chung;
              // AppOfflineBanner đặt toàn cục để cả ~130 route (gồm màn push) đều hiển thị khi mất mạng.
              builder: (context, child) {
                final shell = Stack(
                  children: [
                    Column(
                      children: [
                        if (sl.isRegistered<NetworkInfo>())
                          Material(
                            type: MaterialType.transparency,
                            child: AppOfflineBanner(networkInfo: sl<NetworkInfo>()),
                          ),
                        Expanded(
                          child: SessionScope(resumeListenable: _resumeTick, child: child ?? const SizedBox.shrink()),
                        ),
                      ],
                    ),
                    if (maintenance != null && isAuthenticated) _MaintenanceOverlayBanner(failure: maintenance),
                    if (_obscureForPrivacy && isAuthenticated) const _PrivacyShieldOverlay(),
                  ],
                );
                if (settings.textScale == AppTextScale.medium) return shell;
                return _AppTextScaleScope(factor: settings.textScale.factor, child: shell);
              },
            );
          },
        ),
      ),
    );
  }
}

class _AppTextScaleScope extends StatelessWidget {
  const _AppTextScaleScope({required this.factor, required this.child});

  final double factor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final effective = TextScaler.linear((media.textScaler.scale(14) / 14 * factor).clamp(0.75, 2.6));
    return MediaQuery(
      data: media.copyWith(textScaler: effective),
      child: child,
    );
  }
}

class _MaintenanceOverlayBanner extends StatelessWidget {
  const _MaintenanceOverlayBanner({required this.failure});

  final Failure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Material(
        color: scheme.errorContainer,
        elevation: 0,
        shape: Border(
          bottom: BorderSide(color: scheme.error, width: AppSizes.borderWidth),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
            child: Row(
              children: [
                Icon(Icons.engineering_outlined, color: scheme.onErrorContainer, size: AppSizes.icon),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: AppReadableText(
                    failureMessage(l10n, failure),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onErrorContainer),
                    preferSingleLine: false,
                  ),
                ),
                TextButton(
                  onPressed: () => context.read<AuthBloc>().add(const AuthSessionRevalidated()),
                  child: Text(l10n.commonRetry),
                ),
                IconButton(
                  tooltip: l10n.commonClose,
                  icon: Icon(Icons.close, color: scheme.onErrorContainer, size: AppSizes.iconSm),
                  onPressed: () => context.read<AuthBloc>().add(const AuthMaintenanceDismissed()),
                ),
              ],
            ),
          ),
        ),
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
