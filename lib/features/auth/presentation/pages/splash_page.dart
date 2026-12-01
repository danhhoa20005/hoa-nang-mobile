import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/brand_mark.dart';

/// Màn khởi động: khôi phục phiên. Nếu mất mạng, cho thử lại thay vì đăng xuất.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: BlocBuilder<AuthBloc, AuthState>(
              buildWhen: (a, b) => a.restoreFailure != b.restoreFailure || a.status != b.status,
              builder: (context, state) {
                final offline = state.restoreFailure != null;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const BrandMark(size: 72),
                    const SizedBox(height: AppSpacing.lg),
                    Text(l10n.appName, style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: AppSpacing.md),
                    if (!offline) ...[
                      const SizedBox.square(dimension: 28, child: CircularProgressIndicator(strokeWidth: 3)),
                      const SizedBox(height: AppSpacing.sm),
                      Text(l10n.authSplashConnecting),
                    ] else ...[
                      Text(
                        state.restoreFailure is NetworkFailure
                            ? l10n.authSplashOffline
                            : failureMessage(l10n, state.restoreFailure!),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        alignment: WrapAlignment.center,
                        children: [
                          AppButton(
                            label: l10n.commonRetry,
                            icon: Icons.refresh,
                            expand: false,
                            onPressed: () => context.read<AuthBloc>().add(const AuthStarted()),
                          ),
                          AppButton(
                            label: l10n.authSwitchAccount,
                            variant: AppButtonVariant.outlined,
                            expand: false,
                            onPressed: () => context.read<AuthBloc>().add(const AuthSwitchAccountRequested()),
                          ),
                        ],
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
