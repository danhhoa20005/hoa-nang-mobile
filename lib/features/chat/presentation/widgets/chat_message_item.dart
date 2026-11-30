import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/domain_cards.dart';
import '../bloc/chat_thread_bloc.dart';

/// Một dòng tin nhắn kèm trạng thái gửi (đang gửi / gửi lỗi + nút gửi lại thủ công).
class ChatMessageItem extends StatelessWidget {
  const ChatMessageItem({
    super.key,
    required this.item,
    required this.isMine,
    this.onLongPress,
    this.onRetry,
    this.onDiscard,
  });

  final ThreadItem item;
  final bool isMine;
  final VoidCallback? onLongPress;
  final VoidCallback? onRetry;
  final VoidCallback? onDiscard;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        MessageBubble(
          text: item.message.body,
          isMine: isMine,
          time: item.message.createdAt,
          edited: item.message.edited,
          deleted: item.message.deleted,
          failed: item.delivery == DeliveryState.failed,
          editedLabel: l10n.chatEdited,
          deletedLabel: l10n.chatDeleted,
          onLongPress: onLongPress,
        ),
        if (item.delivery == DeliveryState.sending)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox.square(dimension: 12, child: CircularProgressIndicator(strokeWidth: 1.8)),
                const SizedBox(width: AppSpacing.xxs),
                Text(
                  l10n.chatSending,
                  style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        if (item.delivery == DeliveryState.failed) _FailedControls(item: item, onRetry: onRetry, onDiscard: onDiscard),
      ],
    );
  }
}

class _FailedControls extends StatelessWidget {
  const _FailedControls({required this.item, this.onRetry, this.onDiscard});

  final ThreadItem item;
  final VoidCallback? onRetry;
  final VoidCallback? onDiscard;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final reason = item.failure == null ? l10n.chatSendFailed : failureMessage(l10n, item.failure!);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            reason,
            textAlign: TextAlign.end,
            style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.error),
          ),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.xxs,
            children: [
              TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, size: AppSizes.iconSm),
                label: Text(l10n.chatRetrySend),
              ),
              TextButton(onPressed: onDiscard, child: Text(l10n.chatDiscardFailed)),
            ],
          ),
        ],
      ),
    );
  }
}
