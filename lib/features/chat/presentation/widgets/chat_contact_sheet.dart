import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../domain/entities/chat_contact.dart';

/// Khối danh bạ liên hệ cuộn ngang gọn gàng trên điện thoại để bắt đầu trò chuyện mới.
///
/// Tái sử dụng [AppAvatar] từ `lib/shared/widgets/`.
class ChatContactSheet extends StatelessWidget {
  const ChatContactSheet({
    super.key,
    required this.contacts,
    required this.isOpening,
    required this.onSelectContact,
  });

  final List<ChatContact> contacts;
  final bool isOpening;
  final ValueChanged<ChatContact> onSelectContact;

  @override
  Widget build(BuildContext context) {
    if (contacts.isEmpty) {
      return const SizedBox.shrink();
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Danh bạ liên hệ (${contacts.length})',
          style: AppTextStyles.titleMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        SizedBox(
          height: 64,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: contacts.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final item = contacts[index];
              return Material(
                color: isDark ? AppColors.darkSurface : AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  onTap: isOpening ? null : () => onSelectContact(item),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(
                        color: isDark ? AppColors.darkBorder : AppColors.border,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppAvatar(
                          fullName: item.fullName,
                          radius: 16,
                          backgroundColor: AppColors.primaryLight,
                          foregroundColor: AppColors.primaryDark,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.fullName, style: AppTextStyles.bodyLarge),
                            Text(
                              'Bé ${item.studentName}',
                              style: AppTextStyles.labelMedium,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
