import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../../nutrition/domain/entities/nutrition_entities.dart';

/// Nhãn tóm tắt dị ứng/y tế cho một trẻ (dùng chung cho danh sách trẻ & màn xem trước).
AppStatusChip buildStudentAllergyBadge(StudentDietaryAlert alert, [String? locale]) {
  final hasSevere = alert.allergies.any((a) => a.severity == 'severe');
  final allergens = alert.allergies.map((a) => a.allergen).where((e) => e.trim().isNotEmpty).toList();
  final label = allergens.isNotEmpty
      ? PureL10n.pCoreAllergyPrefix(allergens.join(', '), locale)
      : (alert.medicalReviewRequired ? PureL10n.pCoreMedicalReviewNeeded(locale) : PureL10n.pCoreMedicalNote(locale));
  return AppStatusChip(
    label: label,
    tone: hasSevere ? StatusTone.danger : StatusTone.warning,
    icon: Icons.warning_amber_rounded,
    dense: true,
  );
}

/// Khối cảnh báo dị ứng thực phẩm hiển thị ngay trên ô nhập Bữa ăn (`T03`/`T16`/`T-07`).
///
/// SECURITY:
/// - Khi tải cảnh báo dị ứng thất bại (`failure != null`), tuyệt đối không hiển thị
///   "Không có dị ứng" — luôn hiển thị cảnh báo đỏ rõ ràng kèm nút Thử lại.
/// - Khi nguồn dị ứng chưa xác minh (`alerts == null && failure == null && unverifiedSource`),
///   hiển thị cảnh báo trung tính yêu cầu đối chiếu hồ sơ trẻ trước giờ ăn (`ptUpCareAllergyUnverifiedNotice`).
class CareAllergyCallout extends StatelessWidget {
  const CareAllergyCallout({
    super.key,
    this.alerts,
    this.failure,
    this.unverifiedSource = false,
    required this.onRetry,
  });

  final ClassroomDietaryAlerts? alerts;
  final Failure? failure;
  final bool unverifiedSource;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final data = alerts;

    if (failure != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LucianInlineAlert(
            tone: LucianAlertTone.danger,
            icon: Icons.warning_amber_rounded,
            title: l10n.dailyCareAllergyLoadFailedTitle,
            message: l10n.dailyCareAllergyLoadFailedMessage(failureMessage(l10n, failure!)),
            action: TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(l10n.commonRetry),
            ),
          ),
          if (data != null && data.alerts.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            _AllergyStudentsCard(data: data, stale: true),
          ],
        ],
      );
    }

    if (data == null) {
      if (!unverifiedSource) return const SizedBox.shrink();
      return LucianInlineAlert(
        tone: LucianAlertTone.warning,
        icon: Icons.warning_amber_rounded,
        title: l10n.dailyCareMealSafetyTitle,
        message: l10n.ptUpCareAllergyUnverifiedNotice,
      );
    }

    if (data.alerts.isEmpty) {
      return LucianInlineAlert(
        tone: LucianAlertTone.info,
        icon: Icons.verified_user_outlined,
        title: l10n.dailyCareMealSafetyTitle,
        message: l10n.nutritionDietaryAlertsNone,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AllergyStudentsCard(data: data, stale: false),
        if (data.blockedAllergens.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xxs),
          Semantics(
            liveRegion: true,
            child: Text(
              '${l10n.nutritionBlockedAllergens}: ${data.blockedAllergens.join(', ')}',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ],
    );
  }
}

/// Cảnh báo dị ứng / lưu ý y tế của riêng một trẻ đặt ngay phía trên mục Bữa ăn trong `StudentDailyReportSheet` (`T-08`).
class ChildDietaryAlertCallout extends StatelessWidget {
  const ChildDietaryAlertCallout({super.key, required this.studentName, this.alert, this.unverifiedSource = false});

  final String studentName;
  final StudentDietaryAlert? alert;
  final bool unverifiedSource;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = alert;
    final hasAlert =
        data != null && (data.allergies.isNotEmpty || data.medicalNote.trim().isNotEmpty || data.medicalReviewRequired);

    if (hasAlert) {
      final theme = Theme.of(context);
      return AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(Icons.warning_amber_rounded, color: theme.colorScheme.error, size: 18),
                Text(studentName, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
                buildStudentAllergyBadge(data),
              ],
            ),
            if (data.medicalNote.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xxs),
              Text(
                data.medicalNote.trim(),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ],
        ),
      );
    }

    if (unverifiedSource) {
      return LucianInlineAlert(
        tone: LucianAlertTone.warning,
        icon: Icons.warning_amber_rounded,
        title: l10n.dailyCareMealSafetyTitle,
        message: l10n.ptUpCareAllergyUnverifiedNotice,
      );
    }

    return const SizedBox.shrink();
  }
}

class _AllergyStudentsCard extends StatelessWidget {
  const _AllergyStudentsCard({required this.data, required this.stale});

  final ClassroomDietaryAlerts data;
  final bool stale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: theme.colorScheme.error, size: 20),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  stale ? l10n.dailyCareAllergyListStale : l10n.dailyCareAllergyClassTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              AppStatusChip(
                label: l10n.dailyCareChildrenCount(data.alerts.length),
                tone: StatusTone.danger,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          for (var i = 0; i < data.alerts.length; i++) ...[
            if (i > 0) const Divider(height: AppSpacing.sm),
            _AllergyItemRow(alert: data.alerts[i]),
          ],
        ],
      ),
    );
  }
}

class _AllergyItemRow extends StatelessWidget {
  const _AllergyItemRow({required this.alert});

  final StudentDietaryAlert alert;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xxs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(alert.studentName, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
            buildStudentAllergyBadge(alert),
          ],
        ),
        if (alert.medicalNote.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            alert.medicalNote,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}
