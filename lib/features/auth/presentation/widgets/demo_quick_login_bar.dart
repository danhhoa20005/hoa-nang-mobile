import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../bloc/login/login_bloc.dart';
import '../bloc/login/login_event.dart';

/// Thanh chọn nhanh tài khoản trải nghiệm (`Demo Sandbox`) trên Máy ảo
/// dành cho 3 vai trò: Phụ huynh (`phuhuynh.demo`), Giáo viên (`giaovien.demo`) và Bảo vệ (`baove.demo`).
class DemoQuickLoginBar extends StatelessWidget {
  const DemoQuickLoginBar({super.key, required this.enabled});

  final bool enabled;

  void _quickLogin(BuildContext context, String username) {
    if (!enabled) return;
    context.read<LoginBloc>()
      ..add(LoginUsernameChanged(username))
      ..add(const LoginPasswordChanged('HoaNang@2026'))
      ..add(const LoginSubmitted());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bolt_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'TRẢI NGHIỆM NHANH TRÊN MÁY ẢO (DEMO SANDBOX)',
                  style: AppTextStyles.kicker.copyWith(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              ActionChip(
                avatar: const Icon(
                  Icons.family_restroom_rounded,
                  size: 16,
                  color: AppColors.toneBlueFg,
                ),
                label: const Text('Phụ huynh Demo'),
                onPressed: enabled
                    ? () => _quickLogin(context, 'phuhuynh.demo')
                    : null,
              ),
              ActionChip(
                avatar: const Icon(
                  Icons.school_rounded,
                  size: 16,
                  color: AppColors.toneGreenFg,
                ),
                label: const Text('Giáo viên Demo'),
                onPressed: enabled
                    ? () => _quickLogin(context, 'giaovien.demo')
                    : null,
              ),
              ActionChip(
                avatar: const Icon(
                  Icons.shield_rounded,
                  size: 16,
                  color: AppColors.toneVioletFg,
                ),
                label: const Text('Bảo vệ Demo'),
                onPressed: enabled
                    ? () => _quickLogin(context, 'baove.demo')
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
