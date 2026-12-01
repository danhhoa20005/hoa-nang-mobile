import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_states.dart';
import '../bloc/auth_bloc.dart';

/// Vai trò không phải parent/teacher: không cho vào app, hướng dẫn dùng web.
class UnsupportedRolePage extends StatelessWidget {
  const UnsupportedRolePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final role = context.select<AuthBloc, String>((b) => b.state.session?.user.rawRole ?? '');
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: AppEmptyState(
            icon: Icons.desktop_windows_outlined,
            title: l10n.authUnsupportedRoleTitle,
            message: l10n.authUnsupportedRoleMessage(role),
            action: AppButton(
              label: l10n.authLogout,
              icon: Icons.logout,
              expand: false,
              onPressed: () => context.read<AuthBloc>().add(const AuthLogoutRequested()),
            ),
          ),
        ),
      ),
    );
  }
}
