import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../bloc/auth_bloc.dart';

/// Form đăng nhập. Ô mã trường hiện khi server trả `SCHOOL_CODE_REQUIRED`
/// hoặc khi người dùng chủ động mở.
///
/// NOTE: TextEditingController/FocusNode là UI state cục bộ → StatefulWidget.
class LoginForm extends StatefulWidget {
  const LoginForm({super.key, this.initialSchoolCode});

  final String? initialSchoolCode;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  late final _schoolCode = TextEditingController(text: widget.initialSchoolCode ?? '');
  final _passwordFocus = FocusNode();
  bool _showSchoolCode = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _schoolCode.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(
      AuthLoginRequested(
        username: _username.text,
        password: _password.text,
        schoolCode: _showSchoolCode || context.read<AuthBloc>().state.requiresSchoolCode ? _schoolCode.text : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (a, b) => a.loginStatus != b.loginStatus && b.loginStatus == SubmitStatus.failure,
      listener: (context, state) => HapticFeedback.lightImpact(),
      buildWhen: (a, b) =>
          a.loginStatus != b.loginStatus ||
          a.loginFailure != b.loginFailure ||
          a.requiresSchoolCode != b.requiresSchoolCode,
      builder: (context, state) {
        final needsCode = state.requiresSchoolCode || _showSchoolCode;
        final submitting = state.loginStatus == SubmitStatus.submitting;
        return AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: l10n.authUsername,
                controller: _username,
                prefixIcon: Icons.person_outline,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                onSubmitted: (_) => _passwordFocus.requestFocus(),
                enabled: !submitting,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                label: l10n.authPassword,
                controller: _password,
                focusNode: _passwordFocus,
                obscure: true,
                prefixIcon: Icons.lock_outline,
                textInputAction: needsCode ? TextInputAction.next : TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) => needsCode ? null : _submit(),
                enabled: !submitting,
              ),
              AnimatedSize(
                duration: AppDurations.medium,
                child: needsCode
                    ? Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: AppTextField(
                          label: l10n.authSchoolCode,
                          hint: l10n.authSchoolCodeHint,
                          controller: _schoolCode,
                          prefixIcon: Icons.school_outlined,
                          textCapitalization: TextCapitalization.characters,
                          helperText: state.requiresSchoolCode ? l10n.authSchoolCodeRequired : null,
                          onSubmitted: (_) => _submit(),
                          enabled: !submitting,
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              if (state.loginFailure != null) _ErrorText(message: _loginError(l10n, state.loginFailure!)),
              const SizedBox(height: AppSpacing.lg),
              AppButton(label: l10n.authSubmit, onPressed: _submit, loading: submitting),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  TextButton(onPressed: () => _showForgotPassword(context, l10n), child: Text(l10n.authForgotPassword)),
                  if (!needsCode)
                    TextButton(
                      onPressed: () => setState(() => _showSchoolCode = true),
                      child: Text(l10n.authSchoolCode),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// Thông điệp lỗi đăng nhập theo mã backend (đồng bộ `schoolAuthController.js`).
  static String _loginError(AppLocalizations l10n, Failure failure) => switch (failure.code) {
    'SCHOOL_CODE_REQUIRED' => l10n.authSchoolCodeRequired,
    'ACCOUNT_LOCKED' => l10n.authAccountLocked,
    'TENANT_SUSPENDED' => l10n.authTenantSuspended,
    'MAINTENANCE_MODE' => failure.message ?? l10n.errorMaintenance,
    'BOT_DETECTED' => l10n.errorForbidden,
    'EMPTY_CREDENTIALS' => l10n.authEmptyCredentials,
    _ when failure is UnauthorizedFailure => failure.message ?? l10n.authInvalidCredentials,
    _ => failureMessage(l10n, failure),
  };

  void _showForgotPassword(BuildContext context, AppLocalizations l10n) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.authForgotPassword),
        content: Text(l10n.authForgotPasswordMessage),
        actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l10n.commonClose))],
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Semantics(
        liveRegion: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline, color: color, size: AppSizes.iconSm),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(message, style: TextStyle(color: color)),
            ),
          ],
        ),
      ),
    );
  }
}
