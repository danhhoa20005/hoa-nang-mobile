import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Dòng chọn điểm đánh giá từ 1 đến 5 sao (`StarRatingRow`).
class StarRatingRow extends StatelessWidget {
  const StarRatingRow({
    super.key,
    required this.label,
    required this.rating,
    required this.onChanged,
  });

  final String label;
  final int rating;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.bodyLarge)),
          for (var star = 1; star <= 5; star++)
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => onChanged(star),
              icon: Icon(
                star <= rating
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                color: star <= rating ? AppColors.warning : AppColors.textMuted,
              ),
            ),
        ],
      ),
    );
  }
}
