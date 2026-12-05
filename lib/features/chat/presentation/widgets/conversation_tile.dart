import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../domain/entities/chat_entities.dart';

/// Một dòng hội thoại trong danh sách tin nhắn.
class ConversationTile extends StatelessWidget {
  const ConversationTile({
    super.key,
    required this.conversation,
    required this.onTap,
    this.onArchive,
    this.onUnarchive,
    this.onOpenSafety,
    this.isArchived = false,
    this.archiving = false,
  });

  final Conversation conversation;
  final VoidCallback onTap;
  final VoidCallback? onArchive;
  final VoidCallback? onUnarchive;
  final VoidCallback? onOpenSafety;
  final bool isArchived;
  final bool archiving;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final hasUnread = conversation.unreadCount > 0;
    final subtitle = conversation.className.isNotEmpty
        ? l10n.chatStudentClass(conversation.studentName, conversation.className)
        : conversation.studentName;
    final preview = conversation.lastMessageText.isNotEmpty ? conversation.lastMessageText : l10n.chatNoMessagesPreview;

    return Opacity(
      opacity: archiving ? 0.6 : 1,
      child: AppCard(
        onTap: archiving ? null : onTap,
        color: hasUnread ? theme.colorScheme.primaryContainer.withValues(alpha: 0.24) : null,
        padding: const EdgeInsets.all(AppSpacing.sm + 2),
        semanticLabel: hasUnread
            ? '${conversation.otherName}, $subtitle, ${l10n.chatUnreadSemantic(conversation.unreadCount)}'
            : '${conversation.otherName}, $subtitle',
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppAvatar(name: conversation.otherName),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppReadableText(
                          conversation.otherName,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: hasUnread ? FontWeight.w800 : FontWeight.w600,
                          ),
                        ),
                      ),
                      if (conversation.lastMessageAt != null) ...[
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          _formatTime(conversation.lastMessageAt!),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: hasUnread ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                            fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    AppReadableText(
                      subtitle,
                      style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xxs),
                  Row(
                    children: [
                      Expanded(
                        child: AppReadableText(
                          preview,
                          preferSingleLine: false,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: hasUnread ? theme.colorScheme.onSurface : theme.colorScheme.onSurfaceVariant,
                            fontWeight: hasUnread ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                      if (hasUnread) ...[
                        const SizedBox(width: AppSpacing.xs),
                        _UnreadBadge(count: conversation.unreadCount),
                      ],
                    ],
                  ),
                  if (isArchived && onUnarchive != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: archiving ? null : onUnarchive,
                        icon: const Icon(Icons.unarchive_outlined, size: AppSizes.iconSm),
                        label: Text(l10n.rdChatUnarchiveAction),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if ((isArchived ? onUnarchive != null : onArchive != null) || onOpenSafety != null)
              PopupMenuButton<String>(
                tooltip: l10n.chatMoreOptions,
                enabled: !archiving,
                icon: Icon(Icons.more_vert_rounded, size: 20, color: theme.colorScheme.onSurfaceVariant),
                onSelected: (choice) {
                  if (choice == 'archive') onArchive?.call();
                  if (choice == 'unarchive') onUnarchive?.call();
                  if (choice == 'safety') onOpenSafety?.call();
                },
                itemBuilder: (_) => [
                  if (!isArchived && onArchive != null)
                    PopupMenuItem(
                      value: 'archive',
                      child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.archive_outlined),
                        title: Text(l10n.chatArchiveAction),
                      ),
                    ),
                  if (isArchived && onUnarchive != null)
                    PopupMenuItem(
                      value: 'unarchive',
                      child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.unarchive_outlined),
                        title: Text(l10n.rdChatUnarchiveAction),
                      ),
                    ),
                  if (onOpenSafety != null)
                    PopupMenuItem(
                      value: 'safety',
                      child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.shield_outlined),
                        title: Text(l10n.chatSafetyAction),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final schoolTs = SchoolTime.toSchool(timestamp);
    final today = SchoolTime.now();
    final sameDay = schoolTs.year == today.year && schoolTs.month == today.month && schoolTs.day == today.day;
    return sameDay ? Formatters.time(timestamp) : Formatters.date(timestamp);
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label = count > 99 ? '99+' : '$count';
    return Semantics(
      label: context.l10n.chatUnreadSemantic(count),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 2),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: scheme.primary, borderRadius: AppRadius.chip),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onPrimary, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
