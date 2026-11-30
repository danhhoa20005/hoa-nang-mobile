import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';

/// Trang thông tin quyền riêng tư tĩnh, trung thực với hành vi thật của ứng dụng (AGENTS.md §3).
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sections = [
      (Icons.lock_outline_rounded, l10n.settingsPrivacyStorageTitle, l10n.settingsPrivacyStorageBody),
      (Icons.no_sim_outlined, l10n.settingsPrivacyNoCacheTitle, l10n.settingsPrivacyNoCacheBody),
      (Icons.verified_user_outlined, l10n.settingsPrivacyAccessTitle, l10n.settingsPrivacyAccessBody),
      (Icons.support_agent_outlined, l10n.settingsPrivacyContactTitle, l10n.settingsPrivacyContactBody),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsPrivacy)),
      body: ListView(
        padding: AppSpacing.page,
        children: [
          Text(
            l10n.settingsPrivacyIntro,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final section in sections) ...[
            AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(section.$1, color: theme.colorScheme.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(section.$2, style: theme.textTheme.titleSmall),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(section.$3, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}
