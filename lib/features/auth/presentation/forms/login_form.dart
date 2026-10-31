import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/session/session_bloc.dart';
import '../../../../app/session/session_event.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../bloc/login/login_bloc.dart';
import '../bloc/login/login_state.dart';
import '../widgets/demo_quick_login_bar.dart';
import '../widgets/login_header_logo.dart';
import '../widgets/login_submit_button.dart';
import '../widgets/password_input_field.dart';
import '../widgets/username_input_field.dart';

/// Biểu mẫu Đăng nhập chính của ứng dụng (`Page` + `Form` Pattern).
///
/// Lắng nghe trạng thái từ [LoginBloc] để hiển thị lỗi hoặc báo cho [SessionBloc]
/// khi xác thực thành công, đồng thời bố cục theo chuẩn `.login-page-refresh`
/// của Hoa Nắng Visual System v2 và Apple HIG.
class LoginForm extends StatelessWidget {
  const LoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginBloc, LoginState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == LoginSubmissionStatus.success &&
            state.authenticatedUser != null) {
          context.read<SessionBloc>().add(
            SessionUserAuthenticated(state.authenticatedUser!),
          );
        }
      },
      builder: (context, state) {
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const LoginHeaderLogo(),
                  const SizedBox(height: AppSpacing.md),
                  AppSectionCard(
                    kicker: 'CHÀO MỪNG TRỞ LẠI',
                    title: 'Đăng nhập hệ thống',
                    icon: Icons.verified_user_rounded,
                    iconColor: AppColors.primary,
                    children: [
                      if (state.status == LoginSubmissionStatus.failure &&
                          state.errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.dangerBg,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMd,
                            ),
                            border: Border.all(
                              color: AppColors.danger.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                color: AppColors.danger,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  state.errorMessage!,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: AppColors.danger,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      const UsernameInputField(),
                      const SizedBox(height: AppSpacing.sm),
                      const PasswordInputField(),
                      const SizedBox(height: AppSpacing.md),
                      const LoginSubmitButton(),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DemoQuickLoginBar(
                    enabled: state.status != LoginSubmissionStatus.submitting,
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
