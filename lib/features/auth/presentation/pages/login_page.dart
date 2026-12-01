import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/brand_mark.dart';
import '../widgets/login_form.dart';

/// Màn đăng nhập Hoa Nắng School với header bầu trời – ngôi trường đồng bộ trang chủ.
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

    return Scaffold(
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          children: [
            // Dải minh họa bầu trời – ngôi trường Hoa Nắng phía trên form đăng nhập.
            Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: gradient,
                        stops: const [0.0, 0.72, 1.0],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: isDark ? 0.28 : 0.88,
                      child: Image.asset(
                        AppAssets.heroSchoolScene,
                        fit: BoxFit.cover,
                        alignment: Alignment.bottomRight,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            gradient[0].withValues(alpha: isDark ? 0.82 : 0.64),
                            gradient[1].withValues(alpha: isDark ? 0.50 : 0.20),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.xl),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const BrandMark(size: 56),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Hoa Nắng',
                                        style: theme.textTheme.headlineSmall?.copyWith(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w800,
                                          height: 1.05,
                                        ),
                                      ),
                                      Text(
                                        'School',
                                        style: theme.textTheme.titleSmall?.copyWith(
                                          color: theme.colorScheme.onSurfaceVariant,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 210),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(l10n.authLoginTitle, style: theme.textTheme.headlineSmall),
                                  const SizedBox(height: AppSpacing.xxs),
                                  Text(
                                    l10n.authLoginSubtitle,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _SignedOutBanner(),
                        LoginForm(initialSchoolCode: lastSchoolCode),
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

/// Thông báo ngữ cảnh: hết phiên / khóa trường / đã đăng xuất / đổi mật khẩu.
class _SignedOutBanner extends StatelessWidget {
  const _SignedOutBanner();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocSelector<AuthBloc, AuthState, (SignedOutReason, Failure?)>(
      selector: (s) => (s.signedOutReason, s.sessionExpiredFailure),
      builder: (context, data) {
        final (reason, expiredFailure) = data;
        final text = switch (reason) {
          SignedOutReason.sessionExpired =>
            expiredFailure != null && expiredFailure is ForbiddenFailure
                ? failureMessage(l10n, expiredFailure)
                : l10n.authSessionExpired,
          SignedOutReason.passwordChanged => l10n.authPasswordChangedRelogin,
          SignedOutReason.loggedOut => l10n.authLoggedOut,
          SignedOutReason.none => null,
        };
        if (text == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Semantics(
            liveRegion: true,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: AppRadius.input,
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Theme.of(context).colorScheme.onPrimaryContainer),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(text, style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
