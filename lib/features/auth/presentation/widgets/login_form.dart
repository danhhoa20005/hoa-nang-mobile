import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_auth_motion.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../bloc/auth_bloc.dart';

/// Form đăng nhập chuẩn Green & Sunshine (Spec §6.2 & §11.1).
/// Ô mã trường hiện khi server trả `SCHOOL_CODE_REQUIRED` hoặc người dùng chủ động mở;
/// không clear dữ liệu khi thất bại, không shake mạnh gây khó chịu (inline text + haptic nhẹ).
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
  late bool _showSchoolCode = (widget.initialSchoolCode ?? '').trim().isNotEmpty;
  int _shakeTick = 0;
  String? _usernameError;
  String? _passwordError;
  String? _schoolCodeError;

  @override
  void didUpdateWidget(covariant LoginForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final incoming = (widget.initialSchoolCode ?? '').trim();
    if (incoming.isNotEmpty && incoming != (oldWidget.initialSchoolCode ?? '').trim()) {
      if (_schoolCode.text.trim().isEmpty) {
        _schoolCode.text = incoming;
      }
      if (!_showSchoolCode) {
        setState(() => _showSchoolCode = true);
      }
    }
  }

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
    final l10n = context.l10n;
    final bloc = context.read<AuthBloc>();
    final requiresCode = bloc.state.requiresSchoolCode;
    final usernameErr = _username.text.trim().isEmpty ? l10n.authUsernameRequired : null;
    final passwordErr = _password.text.trim().isEmpty ? l10n.authPasswordRequired : null;
    final schoolCodeErr = (requiresCode && _schoolCode.text.trim().isEmpty) ? l10n.authSchoolCodeRequired : null;
    if (usernameErr != null || passwordErr != null || schoolCodeErr != null) {
      AppHaptics.light();
      setState(() {
        _usernameError = usernameErr;
        _passwordError = passwordErr;
        _schoolCodeError = schoolCodeErr;
        _shakeTick++;
      });
      return;
    }
    if (_usernameError != null || _passwordError != null || _schoolCodeError != null) {
      setState(() {
        _usernameError = null;
        _passwordError = null;
        _schoolCodeError = null;
      });
    }
    bloc.add(
      AuthLoginRequested(
        username: _username.text,
        password: _password.text,
        schoolCode: _showSchoolCode || requiresCode ? _schoolCode.text : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (a, b) => a.loginStatus != b.loginStatus && b.loginStatus == SubmitStatus.failure,
      listener: (context, state) {
        AppHaptics.light();
        setState(() => _shakeTick++);
      },
      buildWhen: (a, b) =>
          a.loginStatus != b.loginStatus ||
          a.loginFailure != b.loginFailure ||
          a.requiresSchoolCode != b.requiresSchoolCode,
      builder: (context, state) {
        final needsCode = state.requiresSchoolCode || _showSchoolCode;
        final submitting = state.loginStatus == SubmitStatus.submitting;
        return LucianErrorShake(
          shakeTrigger: _shakeTick,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: l10n.authUsername,
                  controller: _username,
                  errorText: _usernameError,
                  prefixIcon: Icons.person_outline_rounded,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.username],
                  onChanged: (_) {
                    if (_usernameError != null) setState(() => _usernameError = null);
                  },
                  onSubmitted: (_) => _passwordFocus.requestFocus(),
                  enabled: !submitting,
                ),
                const SizedBox(height: AppSpacing.sm + 2),
                AppTextField(
                  label: l10n.authPassword,
                  controller: _password,
                  errorText: _passwordError,
                  focusNode: _passwordFocus,
                  obscure: true,
                  prefixIcon: Icons.lock_outline_rounded,
                  textInputAction: needsCode ? TextInputAction.next : TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onChanged: (_) {
                    if (_passwordError != null) setState(() => _passwordError = null);
                  },
                  onSubmitted: (_) => needsCode ? null : _submit(),
                  enabled: !submitting,
                ),
                AnimatedSize(
                  duration: reducedMotion ? AppDurations.reducedMotion : AppDurations.standard,
                  curve: Curves.easeOut,
                  child: needsCode
                      ? Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm + 2),
                          child: AppTextField(
                            label: l10n.authSchoolCode,
                            hint: l10n.authSchoolCodeHint,
                            controller: _schoolCode,
                            errorText: _schoolCodeError,
                            prefixIcon: Icons.school_outlined,
                            textCapitalization: TextCapitalization.characters,
                            helperText: state.requiresSchoolCode ? l10n.authSchoolCodeRequired : null,
                            onChanged: (_) {
                              if (_schoolCodeError != null) setState(() => _schoolCodeError = null);
                            },
                            onSubmitted: (_) => _submit(),
                            enabled: !submitting,
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
                if (state.loginFailure != null) _ErrorBanner(message: _loginError(l10n, state.loginFailure!)),
                const SizedBox(height: AppSpacing.lg),
                AppButton(label: l10n.authSubmit, onPressed: _submit, loading: submitting),
                const SizedBox(height: AppSpacing.xxs + 2),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => _showForgotPassword(context, l10n),
                      child: Text(l10n.authForgotPassword),
                    ),
                    if (!needsCode)
                      TextButton(
                        onPressed: () => setState(() => _showSchoolCode = true),
                        child: Text(l10n.authSchoolCode),
                      ),
                  ],
                ),
              ],
            ),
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
    'MAINTENANCE_MODE' => AppLocale.serverMessageOr(failure.message, l10n.errorMaintenance, locale: l10n.localeName),
    'BOT_DETECTED' => l10n.errorForbidden,
    'EMPTY_CREDENTIALS' => l10n.authEmptyCredentials,
    _ when failure is UnauthorizedFailure => AppLocale.serverMessageOr(
      failure.message,
      l10n.authInvalidCredentials,
      locale: l10n.localeName,
    ),
    _ => failureMessage(l10n, failure),
  };

  void _showForgotPassword(BuildContext context, AppLocalizations l10n) {
    showAppInfoDialog(
      context,
      title: l10n.authForgotPassword,
      message: l10n.authForgotPasswordMessage,
      actionLabel: l10n.commonClose,
      icon: Icons.lock_reset_rounded,
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs + 2),
          decoration: BoxDecoration(
            color: semantic.dangerContainer,
            borderRadius: AppRadius.input,
            border: Border.all(color: semantic.danger.withValues(alpha: 0.45), width: AppSizes.borderWidth),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline_rounded, color: semantic.danger, size: 20),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: semantic.danger, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
