import 'package:flutter/material.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/platform/external_link_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/lucian_copy_button.dart';

/// Trang Điều khoản sử dụng & miễn trừ y tế (HN-007 / HN-008 / GPL-06).
///
/// Truy cập được cả TRƯỚC đăng nhập (`/terms`) và SAU đăng nhập (`/<role>/terms`).
class TermsPage extends StatelessWidget {
  const TermsPage({super.key, this.configOverride, this.linkLauncher = const ExternalLinkLauncher()});

  /// Tùy chọn truyền [AppConfig] trong kiểm thử widget mà không phụ thuộc GetIt.
  final AppConfig? configOverride;

  final ExternalLinkLauncher linkLauncher;

  Future<void> _openLink(BuildContext context, String url) async {
    final opened = await linkLauncher.open(url);
    if (!opened && context.mounted) {
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.settingsExternalLinkOpenFailed)));
    }
  }

  AppConfig? _resolveConfig() {
    if (configOverride != null) return configOverride;
    return sl.isRegistered<AppConfig>() ? sl<AppConfig>() : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final act = context.activityColors;
    final config = _resolveConfig();

    final sections = [
      (Icons.badge_outlined, act.care, l10n.settingsTermsAccountsTitle, l10n.settingsTermsAccountsBody),
      (Icons.forum_outlined, act.learning, l10n.settingsTermsMessagingTitle, l10n.settingsTermsMessagingBody),
      (
        Icons.health_and_safety_outlined,
        act.emotion,
        l10n.settingsTermsHealthDisclaimerTitle,
        l10n.settingsTermsHealthDisclaimerBody,
      ),
      (Icons.support_agent_outlined, act.sleep, l10n.settingsTermsSupportTitle, l10n.settingsTermsSupportBody),
    ];

    final configuredLinks = <(String, String)>[
      if (config?.termsUrl != null) (l10n.settingsLinkTerms, config!.termsUrl!),
      if (config?.supportUrl != null) (l10n.settingsLinkSupport, config!.supportUrl!),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTerms)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: SingleChildScrollView(
            padding: AppSpacing.page,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.settingsTermsIntro,
                  style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.md),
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
                if (configuredLinks.isNotEmpty)
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.settingsOfficialLinksTitle,
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        for (var i = 0; i < configuredLinks.length; i++) ...[
                          if (i > 0) const Divider(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      configuredLinks[i].$1,
                                      style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                    const SizedBox(height: AppSpacing.xxs),
                                    SelectableText(
                                      configuredLinks[i].$2,
                                      style: theme.textTheme.bodySmall?.copyWith(color: context.tactile.linkText),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              IconButton(
                                key: ValueKey<String>('terms.openLink.$i'),
                                tooltip: l10n.settingsOpenExternalLink,
                                constraints: const BoxConstraints(
                                  minWidth: AppSizes.minTouch,
                                  minHeight: AppSizes.minTouch,
                                ),
                                onPressed: () => _openLink(context, configuredLinks[i].$2),
                                icon: const Icon(Icons.open_in_new_rounded),
                              ),
                              LucianCopyButton(text: configuredLinks[i].$2),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
