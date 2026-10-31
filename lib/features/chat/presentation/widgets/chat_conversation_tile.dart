import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../domain/entities/chat_conversation.dart';

/// Một dòng hiển thị cuộc trò chuyện trong [ChatListForm].
///
/// Tái sử dụng [AppAvatar] từ `lib/shared/widgets/`.
class ChatConversationTile extends StatelessWidget {
  const ChatConversationTile({
    super.key,
    required this.conversation,
    required this.onTap,
  });

  final ChatConversation conversation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasUnread = conversation.unreadCount > 0;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      color: hasUnread
          ? (isDark ? AppColors.darkSurfaceVariant : AppColors.primaryLight)
          : (isDark ? AppColors.darkSurface : AppColors.surface),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              AppAvatar(
                fullName: conversation.otherUserName,
                radius: 22,
                backgroundColor: AppColors.secondaryLight,
                foregroundColor: AppColors.secondary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      conversation.otherUserName,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: hasUnread
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Bé: ${conversation.studentName}${conversation.className.isNotEmpty ? ' · Lớp ${conversation.className}' : ''}',
                      style: AppTextStyles.labelMedium,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      conversation.lastMessageText.isNotEmpty
                          ? conversation.lastMessageText
                          : 'Bấm để bắt đầu trao đổi...',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: hasUnread
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (conversation.lastMessageAt != null)
                    Text(
                      SchoolDateUtils.formatVietnameseDateTime(
                        conversation.lastMessageAt,
                      ),
                      style: AppTextStyles.labelMedium,
                    ),
                  if (hasUnread) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryDark,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${conversation.unreadCount}',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
