import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/auth_entities.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/brand_mark.dart';
import '../widgets/login_form.dart';

/// Màn đăng nhập Hoa Nắng School phong cách 3D Clay Cartoon × Web Khoa:
/// ngôi trường mầm non 3D trên đồi xanh phía trên, thẻ đăng nhập nổi bo tròn mềm ở giữa.
/// Không có đăng ký công khai (backend đã vô hiệu hóa).
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final lastSchoolCode = context.select<AuthBloc, String?>((b) => b.state.lastSchoolCode);
    final gradient = isDark ? AppPalette.parentHeroGradientDark : AppPalette.parentHeroGradientLight;
    final topPad = MediaQuery.paddingOf(context).top;
    final heroHeight = 276.0 + topPad;

    return Scaffold(
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Stack(
          children: [
            // Cảnh ngôi trường mầm non 3D clay tràn viền trên cùng, bo cong mềm ở đáy.
            SizedBox(
              height: heroHeight,
              width: double.infinity,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(bottom: Radius.elliptical(420, 44)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: gradient,
                        ),
                      ),
                    ),
                    IgnorePointer(
                      child: Opacity(
                        opacity: isDark ? 0.42 : 1.0,
                        child: Image.asset(
                          AppAssets.heroSchoolScene,
                          fit: BoxFit.cover,
                          alignment: const Alignment(0.56, 0.90),
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                    if (isDark)
                      IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppPalette.darkBackground.withValues(alpha: 0.22),
                                AppPalette.darkBackground.withValues(alpha: 0.72),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // Thẻ đăng nhập nổi chồng mềm lên mép đồi cỏ phía dưới ngôi trường.
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 232, AppSpacing.lg, AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(AppRadius.sheet),
                            border: Border.all(
                              color: theme.colorScheme.outlineVariant.withValues(alpha: isDark ? 0.9 : 0.75),
                            ),
                            boxShadow: isDark
                                ? null
                                : const [
                                    BoxShadow(color: AppPalette.dockShadow, blurRadius: 28, offset: Offset(0, 12)),
                                  ],
                          ),
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.lg,
                            AppSpacing.lg,
                            AppSpacing.md,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Center(child: BrandMark(size: 62)),
                              const SizedBox(height: AppSpacing.xs + 2),
                              Text(
                                'Hoa Nắng School',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.4,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                l10n.authLoginSubtitle,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              const _SignedOutBanner(),
                              LoginForm(initialSchoolCode: lastSchoolCode),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          l10n.authNoRegistration,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Thông báo ngữ cảnh: hết phiên / khóa trường / trạng thái đăng xuất trung thực / đổi mật khẩu.
class _SignedOutBanner extends StatelessWidget {
  const _SignedOutBanner();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocSelector<AuthBloc, AuthState, (SignedOutReason, Failure?, LogoutOutcome?)>(
      selector: (s) => (s.signedOutReason, s.sessionExpiredFailure, s.lastLogoutOutcome),
      builder: (context, data) {
        final (reason, expiredFailure, logoutOutcome) = data;
        final scheme = Theme.of(context).colorScheme;
        final (String? text, bool isWarning, bool isError) = switch (reason) {
          SignedOutReason.sessionExpired => (
            expiredFailure != null && expiredFailure is ForbiddenFailure
                ? failureMessage(l10n, expiredFailure)
                : l10n.authSessionExpired,
            true,
            false,
          ),
          SignedOutReason.passwordChanged => (l10n.authPasswordChangedRelogin, false, false),
          SignedOutReason.loggedOut => _logoutBanner(l10n, logoutOutcome),
          SignedOutReason.none => (null, false, false),
        };
        if (text == null) return const SizedBox.shrink();
        final bgColor = isError
            ? scheme.errorContainer
            : (isWarning ? scheme.tertiaryContainer : scheme.primaryContainer);
        final fgColor = isError
            ? scheme.onErrorContainer
            : (isWarning ? scheme.onTertiaryContainer : scheme.onPrimaryContainer);
        final icon = isError ? Icons.error_outline : (isWarning ? Icons.warning_amber_rounded : Icons.info_outline);
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Semantics(
            liveRegion: true,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(color: bgColor, borderRadius: AppRadius.input),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: fgColor),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(text, style: TextStyle(color: fgColor)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// SECURITY (HN-R02): Không bao giờ khẳng định đã thu hồi tất cả thiết bị
  /// trừ khi server trả xác nhận thành công và bộ nhớ cục bộ đã xóa sạch.
  static (String, bool, bool) _logoutBanner(AppLocalizations l10n, LogoutOutcome? outcome) {
    if (outcome == null) return (l10n.authLoggedOut, false, false);
    if (!outcome.localSessionCleared) {
      return (l10n.authLogoutLocalClearFailed, false, true);
    }
    if (outcome.allDevices) {
      return switch (outcome.remoteRevocation) {
        RemoteRevocationStatus.confirmed => (l10n.authLogoutAllConfirmed, false, false),
        RemoteRevocationStatus.unconfirmed => (l10n.authLogoutAllUnconfirmed, true, false),
        RemoteRevocationStatus.failed => (l10n.authLogoutAllFailed, false, true),
        RemoteRevocationStatus.notRequested => (l10n.authLogoutLocalOnly, true, false),
      };
    }
    if (outcome.remoteRevocation == RemoteRevocationStatus.unconfirmed ||
        outcome.remoteRevocation == RemoteRevocationStatus.failed) {
      return (l10n.authLogoutLocalOnly, true, false);
    }
    return (l10n.authLoggedOut, false, false);
  }
}
