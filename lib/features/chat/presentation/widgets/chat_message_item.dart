import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/domain_cards.dart';
import '../../../../core/widgets/lucian_send_button.dart';
import '../bloc/chat_thread_bloc.dart';

/// Một dòng tin nhắn kèm trạng thái gửi/đã xem (đang gửi / đã gửi / đã xem / chưa rõ kết quả / gửi lỗi).
class ChatMessageItem extends StatelessWidget {
  const ChatMessageItem({
    super.key,
    required this.item,
    required this.isMine,
    this.showSentConfirmed = false,
    this.onLongPress,
    this.onCheckDelivery,
    this.onRetry,
    this.onDiscard,
  });

  final ThreadItem item;
  final bool isMine;
  final bool showSentConfirmed;
  final VoidCallback? onLongPress;
  final VoidCallback? onCheckDelivery;
  final VoidCallback? onRetry;
  final VoidCallback? onDiscard;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final readAt = item.message.readAt;
    final isSeen = readAt != null;
    final receiptColor = isSeen ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant;
    final receiptLabel = isSeen ? l10n.chatSeenAt(Formatters.time(readAt)) : l10n.ptUpChatSentConfirmed;

    return Column(
      crossAxisAlignment: isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        LucianMessagePop(
          isMine: isMine,
          animate: item.delivery == DeliveryState.sending,
          child: MessageBubble(
            text: item.message.body,
            isMine: isMine,
            time: item.message.createdAt,
            edited: item.message.edited,
            deleted: item.message.deleted,
            failed: item.isFailedOrUnknown,
            editedLabel: l10n.chatEdited,
            deletedLabel: l10n.chatDeleted,
            onLongPress: onLongPress,
          ),
        ),
        if (isMine && showSentConfirmed && item.delivery == DeliveryState.sent && !item.message.deleted)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(isSeen ? Icons.done_all_rounded : Icons.done_rounded, size: 13, color: receiptColor),
                const SizedBox(width: 3),
                Text(
                  receiptLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: receiptColor,
                    fontWeight: isSeen ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ],
            ),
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
        if (item.isFailedOrUnknown)
          _DeliveryControls(item: item, onCheckDelivery: onCheckDelivery, onRetry: onRetry, onDiscard: onDiscard),
      ],
    );
  }
}

class _DeliveryControls extends StatelessWidget {
  const _DeliveryControls({required this.item, this.onCheckDelivery, this.onRetry, this.onDiscard});

  final ThreadItem item;
  final VoidCallback? onCheckDelivery;
  final VoidCallback? onRetry;
  final VoidCallback? onDiscard;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isUnknown = item.delivery == DeliveryState.unknown;
    final reason = isUnknown
        ? l10n.chatSendUnknown
        : (item.failure == null ? l10n.chatSendFailed : failureMessage(l10n, item.failure!));
    final color = isUnknown ? context.semantic.warning : theme.colorScheme.error;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Semantics(
            liveRegion: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isUnknown ? Icons.help_outline_rounded : Icons.error_outline_rounded,
                  size: AppSizes.iconMetadata,
                  color: color,
                ),
                const SizedBox(width: AppSpacing.xxs),
                Flexible(
                  child: Text(
                    reason,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodyMedium?.copyWith(color: color, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.xxs,
            children: [
              if (isUnknown && onCheckDelivery != null)
                TextButton.icon(
                  onPressed: onCheckDelivery,
                  icon: const Icon(Icons.sync_rounded, size: AppSizes.iconSm),
                  label: Text(l10n.chatCheckDelivery),
                ),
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
