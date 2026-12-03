import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/chat_entities.dart';

/// Một dòng hội thoại trong danh sách tin nhắn.
class ConversationTile extends StatelessWidget {
  const ConversationTile({super.key, required this.conversation, required this.onTap});

  final Conversation conversation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final hasUnread = conversation.unreadCount > 0;
    final subtitle = conversation.className.isNotEmpty
        ? l10n.chatStudentClass(conversation.studentName, conversation.className)
        : conversation.studentName;
    final preview = conversation.lastMessageText.isNotEmpty ? conversation.lastMessageText : l10n.chatNoMessagesPreview;

    return AppCard(
      onTap: onTap,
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
                      child: Text(
                        conversation.otherName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary),
                  ),
                ],
                const SizedBox(height: AppSpacing.xxs),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        preview,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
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
              ],
            ),
          ),
        ],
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
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
