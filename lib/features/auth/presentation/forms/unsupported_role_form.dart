import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/session/session_bloc.dart';
import '../../../../app/session/session_event.dart';
import '../../../../app/session/session_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Biểu mẫu thông báo cho các vai trò chưa được hỗ trợ trong ứng dụng di động MVP
/// (`guard`, `hr`, `principal`, `accountant`, `chef`, `admin`).
class UnsupportedRoleForm extends StatelessWidget {
  const UnsupportedRoleForm({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionBloc, SessionState>(
      builder: (context, state) {
        final user = state.user;
        final roleLabel = user?.role.vietnameseLabel ?? 'Này';

        return Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.desktop_windows_outlined,
                      size: 56,
                      color: AppColors.warning,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Vai trò $roleLabel sử dụng Cổng Quản trị Website',
                      style: AppTextStyles.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const Text(
                      'Phiên bản ứng dụng di động hiện tại dành riêng cho Phụ huynh và Giáo viên. '
                      'Vui lòng đăng nhập trên hệ thống Website của trường Mầm non Hoa Nắng để thực hiện nghiệp vụ quản trị.',
                      style: AppTextStyles.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ElevatedButton.icon(
                      onPressed: () {
                        context.read<SessionBloc>().add(
                          const SessionLogoutRequested(),
                        );
                      },
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Đăng xuất tài khoản'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
