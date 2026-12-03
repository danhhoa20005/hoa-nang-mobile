import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/hn_mascot.dart';

/// Trang thông tin quyền riêng tư tĩnh, trung thực với hành vi thật của ứng dụng (P24 / T24 — Spec §12).
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final act = context.activityColors;
    final sections = [
      (Icons.lock_outline_rounded, act.care, l10n.settingsPrivacyStorageTitle, l10n.settingsPrivacyStorageBody),
      (Icons.no_sim_outlined, act.learning, l10n.settingsPrivacyNoCacheTitle, l10n.settingsPrivacyNoCacheBody),
      (Icons.verified_user_outlined, act.attendance, l10n.settingsPrivacyAccessTitle, l10n.settingsPrivacyAccessBody),
      (Icons.support_agent_outlined, act.sleep, l10n.settingsPrivacyContactTitle, l10n.settingsPrivacyContactBody),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsPrivacy)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: SingleChildScrollView(
            padding: AppSpacing.page,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: HnMascot(pose: HnMascotPose.privacy, size: 104)),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.settingsPrivacyIntro,
                  style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                for (final section in sections) ...[
                  AppCard(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: section.$2.container,
                            borderRadius: AppRadius.input,
                            border: Border.all(color: section.$2.foreground.withValues(alpha: 0.24), width: 1.5),
                          ),
                          child: Icon(section.$1, color: section.$2.foreground, size: 22),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                section.$3,
                                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(section.$4, style: theme.textTheme.bodyMedium),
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
          ),
        ),
      ),
    );
  }
}
