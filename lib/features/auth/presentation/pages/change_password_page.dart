import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/change_password_bloc.dart';

/// Đổi mật khẩu. Thành công → buộc đăng nhập lại (authVersion tăng).
class ChangePasswordPage extends StatelessWidget {
  const ChangePasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ChangePasswordBloc>(),
      child: Scaffold(
        appBar: AppBar(title: Text(context.l10n.passwordTitle)),
        body: const SafeArea(child: _ChangePasswordForm()),
      ),
    );
  }
}

class _ChangePasswordForm extends StatefulWidget {
  const _ChangePasswordForm();

  @override
  State<_ChangePasswordForm> createState() => _ChangePasswordFormState();
}

class _ChangePasswordFormState extends State<_ChangePasswordForm> {
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String? _error(AppLocalizations l10n, Failure? f) => switch (f) {
    null => null,
    ValidationFailure(code: 'PASSWORD_MISMATCH') => l10n.passwordMismatch,
    ValidationFailure(code: 'PASSWORD_LENGTH') => l10n.passwordLength,
    ValidationFailure(code: 'PASSWORD_SAME') => l10n.passwordSame,
    ValidationFailure(code: 'CURRENT_REQUIRED') => l10n.commonRequiredField,
    BadRequestFailure() => l10n.passwordWrongCurrent,
    _ => failureMessage(l10n, f),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<ChangePasswordBloc, ChangePasswordState>(
      listenWhen: (a, b) => b.status == SubmitStatus.success && a.status != b.status,
      listener: (context, _) => context.read<AuthBloc>().add(const AuthPasswordChanged()),
      builder: (context, state) {
        final busy = state.status == SubmitStatus.submitting;
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text(l10n.passwordRule, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: l10n.passwordCurrent,
              controller: _current,
              obscure: true,
              enabled: !busy,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              label: l10n.passwordNew,
              controller: _new,
              obscure: true,
              enabled: !busy,
              maxLength: 72,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.passwordConfirm,
              controller: _confirm,
              obscure: true,
              enabled: !busy,
              errorText: state.status == SubmitStatus.failure ? _error(l10n, state.failure) : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: l10n.passwordSubmit,
              loading: busy,
              onPressed: () => context.read<ChangePasswordBloc>().add(
                ChangePasswordSubmitted(
                  currentPassword: _current.text,
                  newPassword: _new.text,
                  confirmPassword: _confirm.text,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
