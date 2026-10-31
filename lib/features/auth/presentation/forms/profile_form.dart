import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/session/session_bloc.dart';
import '../../../../app/session/session_event.dart';
import '../../../../app/session/session_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../../../shared/widgets/confirm_action_dialog.dart';
import '../widgets/profile_info_card.dart';
import '../widgets/theme_preference_card.dart';

/// Biểu mẫu hiển thị thông tin Tài khoản cá nhân, Tùy chọn Giao diện/Trợ năng,
/// Đổi mật khẩu và Đăng xuất.
class ProfileForm extends StatelessWidget {
  const ProfileForm({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionBloc, SessionState>(
      builder: (context, state) {
        final user = state.user;
        if (user == null) {
          return const SizedBox.shrink();
        }

        return ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            ProfileInfoCard(user: user),
            const SizedBox(height: AppSpacing.md),
            const ThemePreferenceCard(),
            const SizedBox(height: AppSpacing.md),
            AppSectionCard(
              kicker: 'BẢO MẬT & PHIÊN ĐĂNG NHẬP',
              title: 'Quản lý tài khoản',
              icon: Icons.shield_outlined,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.lock_reset_outlined,
                    color: AppColors.primary,
                  ),
                  title: const Text('Đổi mật khẩu'),
                  subtitle: const Text(
                    'Cập nhật mật khẩu đăng nhập an toàn (8-72 ký tự)',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).pushNamed(AppRoutes.changePassword);
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.logout_rounded,
                    color: AppColors.danger,
                  ),
                  title: const Text(
                    'Đăng xuất',
                    style: TextStyle(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: const Text('Xóa phiên làm việc trên thiết bị này'),
                  onTap: () async {
                    final confirmed = await ConfirmActionDialog.show(
                      context,
                      title: 'Xác nhận đăng xuất',
                      message:
                          'Bạn có chắc chắn muốn đăng xuất khỏi ứng dụng Hoa Nắng Mobile?',
                      confirmLabel: 'Đăng xuất',
                      isDanger: true,
                    );
                    if (confirmed && context.mounted) {
                      context.read<SessionBloc>().add(
                        const SessionLogoutRequested(),
                      );
                    }
                  },
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
