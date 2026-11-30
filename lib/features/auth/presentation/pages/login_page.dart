import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/storage/preferences_storage.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/brand_mark.dart';
import '../widgets/login_form.dart';

/// Màn đăng nhập. Không có đăng ký công khai (backend đã vô hiệu hóa).
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Align(alignment: Alignment.centerLeft, child: BrandMark()),
                  const SizedBox(height: AppSpacing.lg),
                  Text(l10n.authLoginTitle, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    l10n.authLoginSubtitle,
                    style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const _SignedOutBanner(),
                  LoginForm(initialSchoolCode: sl<PreferencesStorage>().lastSchoolCode),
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
    );
  }
}

/// Thông báo ngữ cảnh: hết phiên / đã đăng xuất / đổi mật khẩu.
class _SignedOutBanner extends StatelessWidget {
  const _SignedOutBanner();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocSelector<AuthBloc, AuthState, SignedOutReason>(
      selector: (s) => s.signedOutReason,
      builder: (context, reason) {
        final text = switch (reason) {
          SignedOutReason.sessionExpired => l10n.authSessionExpired,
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
                  Expanded(child: Text(text)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
