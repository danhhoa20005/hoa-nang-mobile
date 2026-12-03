import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../domain/entities/personal_profile_entities.dart';

/// Thẻ đầu trang Hồ sơ cá nhân: ảnh đại diện, tên, chức danh/vai trò chuẩn (C05) và tên trường.
class PersonalProfileHeaderCard extends StatelessWidget {
  const PersonalProfileHeaderCard({super.key, required this.profile, this.schoolName});

  final PersonalProfile profile;
  final String? schoolName;

  static String resolveRoleLabel(BuildContext context, PersonalProfile profile) {
    final l10n = context.l10n;
    final emp = profile.employee;
    if (emp != null && emp.position.isNotEmpty) {
      return PreschoolEnums.positionLabel(emp.position);
    }
    final role = UserRole.fromApi(profile.role);
    return switch (role) {
      UserRole.teacher => l10n.settingsRoleTeacher,
      UserRole.parent => l10n.settingsRoleParent,
      _ => role.defaultRoleLabel,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final roleTitle = resolveRoleLabel(context, profile);
    final school = schoolName?.trim() ?? '';

    return AppCard(
      child: Row(
        children: [
          AppAvatar(name: profile.fullName.isEmpty ? profile.username : profile.fullName, size: AppSizes.avatarLg),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.fullName.isEmpty ? profile.username : profile.fullName,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xxs),
                AppStatusChip(label: roleTitle, tone: StatusTone.primary, dense: true),
                if (school.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Row(
                    children: [
                      Icon(Icons.school_outlined, size: 14, color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          school,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '@${profile.username}',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
