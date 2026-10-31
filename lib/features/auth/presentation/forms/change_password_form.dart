import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/session/session_bloc.dart';
import '../../../../app/session/session_event.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../bloc/change_password/change_password_bloc.dart';
import '../bloc/change_password/change_password_event.dart';
import '../bloc/change_password/change_password_state.dart';

/// Biểu mẫu Đổi mật khẩu kết nối với [ChangePasswordBloc].
///
/// Sau khi đổi mật khẩu thành công, máy chủ tăng `authVersion` làm vô hiệu
/// token cũ, biểu mẫu sẽ tự động phát [SessionLogoutRequested] để đăng nhập lại.
class ChangePasswordForm extends StatelessWidget {
  const ChangePasswordForm({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChangePasswordBloc, ChangePasswordState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == ChangePasswordStatus.submitted) {
          Navigator.of(context).popUntil((route) => route.isFirst);
          context.read<SessionBloc>().add(
            SessionLogoutRequested(
              reason:
                  state.message ??
                  'Đã đổi mật khẩu. Vui lòng đăng nhập lại bằng mật khẩu mới.',
            ),
          );
        }
      },
      builder: (context, state) {
        final isSubmitting = state.isSubmitting;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.status == ChangePasswordStatus.failure &&
                  state.message != null) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.dangerBg,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    border: Border.all(color: AppColors.danger),
                  ),
                  child: Text(
                    state.message!,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              TextField(
                enabled: !isSubmitting,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Mật khẩu hiện tại',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                onChanged: (value) {
                  context.read<ChangePasswordBloc>().add(
                    CurrentPasswordChanged(value),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                enabled: !isSubmitting,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Mật khẩu mới (8 - 72 ký tự)',
                  prefixIcon: Icon(Icons.vpn_key_outlined),
                ),
                onChanged: (value) {
                  context.read<ChangePasswordBloc>().add(
                    NewPasswordChanged(value),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                enabled: !isSubmitting,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Nhập lại mật khẩu mới',
                  prefixIcon: Icon(Icons.check_circle_outline),
                ),
                onChanged: (value) {
                  context.read<ChangePasswordBloc>().add(
                    ConfirmPasswordChanged(value),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: 'Cập nhật mật khẩu',
                loadingLabel: 'Đang cập nhật...',
                icon: Icons.key_outlined,
                isLoading: isSubmitting,
                onPressed: () {
                  context.read<ChangePasswordBloc>().add(
                    const ChangePasswordSubmitted(),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
