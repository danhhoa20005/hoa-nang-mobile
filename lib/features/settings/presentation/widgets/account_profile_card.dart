import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/privacy_mask_widgets.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../auth/domain/entities/auth_entities.dart';

/// Thẻ hồ sơ tài khoản đang đăng nhập (tên, vai trò/chức danh, username, SĐT/email che mặc định, trường).
class AccountProfileCard extends StatefulWidget {
  const AccountProfileCard({super.key, required this.session, this.onTap});

  final AuthSession session;
  final VoidCallback? onTap;

  @override
  State<AccountProfileCard> createState() => _AccountProfileCardState();
}

class _AccountProfileCardState extends State<AccountProfileCard> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final user = widget.session.user;
    final tenant = widget.session.tenant;
    final roleLabel = user.role == UserRole.teacher
        ? (user.position.isNotEmpty ? PreschoolEnums.positionLabel(user.position) : l10n.settingsRoleTeacher)
        : l10n.settingsRoleParent;
    final schoolValue = tenant.code.isNotEmpty ? '${tenant.name} (${tenant.code})' : tenant.name;
    final hasSensitive = user.phone.isNotEmpty || user.email.isNotEmpty;

    return AppCard(
      onTap: widget.onTap,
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
              if (hasSensitive)
                PrivacyRevealButton(
                  revealed: _revealed,
                  onToggle: () => setState(() => _revealed = !_revealed),
                  onAutoHide: () => setState(() => _revealed = false),
                  showLabel: l10n.privacyShowSensitive,
                  hideLabel: l10n.privacyHideSensitive,
                  compact: true,
                ),
            ],
          ),
          const Divider(height: AppSpacing.lg),
          InfoRow(icon: Icons.badge_outlined, label: l10n.settingsUsernameLabel, value: user.username),
          if (user.phone.isNotEmpty)
            InfoRow(
              icon: Icons.phone_outlined,
              label: l10n.settingsPhoneLabel,
              value: PrivacyMask.phone(user.phone, revealed: _revealed),
            ),
          if (user.email.isNotEmpty)
            InfoRow(
              icon: Icons.mail_outline_rounded,
              label: l10n.settingsEmailLabel,
              value: PrivacyMask.email(user.email, revealed: _revealed),
            ),
          InfoRow(icon: Icons.apartment_outlined, label: l10n.settingsSchoolLabel, value: schoolValue),
        ],
      ),
    );
  }
}
