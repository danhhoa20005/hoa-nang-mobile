import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../auth/domain/entities/auth_entities.dart';

/// Thẻ hồ sơ tài khoản đang đăng nhập (tên, vai trò, username, SĐT, email, trường).
class AccountProfileCard extends StatelessWidget {
  const AccountProfileCard({super.key, required this.session});

  final AuthSession session;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final user = session.user;
    final tenant = session.tenant;
    final roleLabel = user.role == UserRole.teacher ? l10n.settingsRoleTeacher : l10n.settingsRoleParent;
    final schoolValue = tenant.code.isNotEmpty ? '${tenant.name} (${tenant.code})' : tenant.name;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppAvatar(name: user.displayName, size: AppSizes.avatarLg),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.displayName,
                      style: theme.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    AppStatusChip(
                      label: roleLabel,
                      tone: StatusTone.primary,
                      icon: user.role == UserRole.teacher ? Icons.school_outlined : Icons.family_restroom_outlined,
                      dense: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: AppSpacing.lg),
          InfoRow(icon: Icons.badge_outlined, label: l10n.settingsUsernameLabel, value: user.username),
          if (user.phone.isNotEmpty)
            InfoRow(icon: Icons.phone_outlined, label: l10n.settingsPhoneLabel, value: user.phone),
          if (user.email.isNotEmpty)
            InfoRow(icon: Icons.mail_outline_rounded, label: l10n.settingsEmailLabel, value: user.email),
          InfoRow(icon: Icons.apartment_outlined, label: l10n.settingsSchoolLabel, value: schoolValue),
        ],
      ),
    );
  }
}
