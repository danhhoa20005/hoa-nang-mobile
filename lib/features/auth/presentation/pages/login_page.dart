import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/hn_motion.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/auth_entities.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/brand_mark.dart';
import '../widgets/login_form.dart';
import '../widgets/login_legal_footer.dart';

/// Màn đăng nhập Hoa Nắng School chuẩn **Hoa Nắng Mầm Non v6.0** (`Hoa_Nang_App_Asset_Kit`):
/// nền đồng cỏ minh họa dịu (`light_soft` / `dark_soft`), logo 3D vòng tròn hoàn chỉnh tương tác,
/// lockup `Hoa Nắng School` + 3 tia nắng + pill `Mầm Non` và thẻ đăng nhập trắng đặt cân đối
/// ngay khoảng trời thoáng phía trên đồi xanh (giữ nguyên kỷ luật không tự đăng ký / không OAuth giả).
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tactile = context.tactile;
    final lastSchoolCode = context.select<AuthBloc, String?>((b) => b.state.lastSchoolCode);
    final size = MediaQuery.sizeOf(context);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 80;
    final compact = size.width < AppBreakpoints.compactMax;
    final horizontalPad = compact ? AppSpacing.md : AppSpacing.lg;
    final mascotHaloSize = compact ? 100.0 : 114.0;
    final bgAsset = isDark ? HoaNangBrandAssets.bgDarkSoft : HoaNangBrandAssets.bgLightSoft;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: isDark ? AppPalette.darkBackground : AppPalette.background,
        body: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              child: Image.asset(
                bgAsset,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Chừa khoảng thở đáy bằng chiều cao dải đồi cỏ + sách dưới nền để toàn khối đăng nhập
                  // nằm cân tâm quang học trong vùng nền kem sáng, không chạm đồi cỏ phía dưới.
                  final topPad = keyboardOpen ? AppSpacing.sm : (constraints.maxHeight * 0.03).clamp(16.0, 28.0);
                  final bottomPad = keyboardOpen ? AppSpacing.md : (constraints.maxHeight * 0.09).clamp(36.0, 76.0);
                  return SingleChildScrollView(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(horizontalPad, topPad, horizontalPad, bottomPad),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - topPad - bottomPad).clamp(0.0, double.infinity),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AnimatedSize(
                                duration: MediaQuery.disableAnimationsOf(context)
                                    ? AppDurations.reducedMotion
                                    : AppDurations.standard,
                                curve: Curves.easeOutCubic,
                                child: keyboardOpen
                                    ? const SizedBox(height: AppSpacing.xs)
                                    : HnStaggerReveal(
                                        index: 0,
                                        slideY: 14,
                                        child: Padding(
                                          padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
                                          child: Center(
                                            child: Container(
                                              width: mascotHaloSize,
                                              height: mascotHaloSize,
                                              decoration: BoxDecoration(
                                                color: isDark ? AppPalette.darkSurface : Colors.white,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: isDark
                                                      ? AppPalette.sproutLime.withValues(alpha: 0.45)
                                                      : Colors.white,
                                                  width: 4,
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: AppPalette.sproutGreen.withValues(alpha: 0.24),
                                                    blurRadius: 26,
                                                    offset: const Offset(0, 6),
                                                  ),
                                                  BoxShadow(
                                                    color: tactile.cardShadow,
                                                    blurRadius: 16,
                                                    offset: const Offset(0, 8),
                                                    spreadRadius: -4,
                                                  ),
                                                ],
                                              ),
                                              alignment: Alignment.center,
                                              child: BrandMark(
                                                size: mascotHaloSize - 8,
                                                variant: BrandMarkVariant.glass,
                                                interactive: true,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                              ),
                              HnStaggerReveal(
                                index: 1,
                                slideY: 12,
                                child: Column(
                                  children: [
                                    const HoaNangLogoLockup(),
                                    const SizedBox(height: AppSpacing.xs + 2),
                                    Text(
                                      l10n.authLoginSubtitle,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        color: theme.colorScheme.onSurfaceVariant,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg + 4),
                              HnStaggerReveal(
                                index: 2,
                                slideY: 18,
                                child: AppCard(
                                  padding: const EdgeInsets.fromLTRB(
                                    AppSpacing.lg,
                                    AppSpacing.lg,
                                    AppSpacing.lg,
                                    AppSpacing.sm + 2,
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      const _SignedOutBanner(),
                                      LoginForm(initialSchoolCode: lastSchoolCode),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md + 2),
                              HnStaggerReveal(
                                index: 3,
                                slideY: 10,
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(maxWidth: 292),
                                    child: Text(
                                      l10n.authNoRegistration,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.onSurfaceVariant,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              const HnStaggerReveal(index: 4, slideY: 8, child: LoginLegalFooter()),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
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
        final semantic = context.semantic;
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
            ? semantic.dangerContainer
            : (isWarning ? semantic.warningContainer : semantic.infoContainer);
        final fgColor = isError ? semantic.danger : (isWarning ? semantic.warning : semantic.info);
        final icon = isError ? Icons.error_outline : (isWarning ? Icons.warning_amber_rounded : Icons.info_outline);
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Semantics(
            liveRegion: true,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.sm + 2),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: AppRadius.input,
                border: Border.all(color: fgColor.withValues(alpha: 0.35), width: 1.2),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: fgColor, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      text,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: fgColor, fontWeight: FontWeight.w600),
                    ),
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
