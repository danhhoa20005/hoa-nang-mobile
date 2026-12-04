import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/privacy_mask_widgets.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../auth/domain/entities/auth_entities.dart';

/// Thẻ hồ sơ & đơn vị chuẩn **Facebook Menu Profile Card**:
/// đầu thẻ là avatar, họ tên, huy hiệu vai trò và nút hiện/che thông tin nhạy cảm;
/// phía dưới là dải cơ sở có chấm xanh đang hoạt động cùng thông tin tài khoản gọn gàng.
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
    final scheme = theme.colorScheme;
    final tactile = context.tactile;
    final sem = context.semantic;
    final isDark = theme.brightness == Brightness.dark;
    final user = widget.session.user;
    final tenant = widget.session.tenant;

    final roleLabel = user.role == UserRole.parent
        ? l10n.settingsRoleParent
        : (user.position.isNotEmpty ? PreschoolEnums.positionLabel(user.position) : user.role.defaultRoleLabel);
    final roleIcon = switch (user.role) {
      UserRole.parent => Icons.family_restroom_outlined,
      UserRole.teacher => Icons.school_outlined,
      UserRole.principal => Icons.account_balance_outlined,
      UserRole.chef => Icons.restaurant_outlined,
      UserRole.accountant => Icons.account_balance_wallet_outlined,
      UserRole.hr => Icons.badge_outlined,
      UserRole.guard => Icons.shield_outlined,
      UserRole.unsupported => Icons.person_outline,
    };
    final schoolValue = tenant.code.isNotEmpty ? '${tenant.name} (${tenant.code})' : tenant.name;
    final hasSensitive = user.phone.isNotEmpty || user.email.isNotEmpty;
    final campusBg = sem.successContainer;
    final campusBorder = isDark
        ? AppPalette.featherGreen.withValues(alpha: 0.45)
        : AppPalette.featherGreen.withValues(alpha: 0.55);

    return AppCard(
      onTap: widget.onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.sm, AppSpacing.sm),
            child: Row(
              children: [
                AppAvatar(name: user.displayName, size: 48),
                const SizedBox(width: AppSpacing.sm + 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.displayName,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          AppStatusChip(label: roleLabel, tone: StatusTone.primary, icon: roleIcon, dense: true),
                          Text(
                            l10n.settingsViewPersonalProfile,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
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
                  )
                else
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      shape: BoxShape.circle,
                      border: Border.all(color: tactile.outlineSubtle),
                    ),
                    child: Icon(Icons.chevron_right_rounded, size: 20, color: scheme.onSurfaceVariant),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: campusBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: campusBorder, width: 1.5),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(color: AppPalette.featherGreen, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      schoolValue,
                      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w800, color: sem.success),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs + 2, AppSpacing.md, AppSpacing.sm),
            child: Column(
              children: [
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}
