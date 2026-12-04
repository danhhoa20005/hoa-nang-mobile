import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/teacher_home_entities.dart';
import '../../teacher_home_routes.dart';
import 'teacher_home_sections.dart';

/// (c) Đơn xin nghỉ đang chờ duyệt của lớp (giáo viên CHỈ XEM, tuyệt đối không có nút duyệt/từ chối).
class PendingLeavesSection extends StatelessWidget {
  const PendingLeavesSection({super.key, required this.slice, required this.onRetry});

  final SectionSlice<List<PendingLeaveItem>> slice;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TeacherSectionFrame<List<PendingLeaveItem>>(
      slice: slice,
      onRetry: onRetry,
      emptyMessage: l10n.teacherHomeNoPendingLeaves,
      builder: (context, items) {
        void openLeaves() => context.push(TeacherHomePaths.leaveRequests);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LucianInlineAlert(
              tone: LucianAlertTone.info,
              icon: Icons.event_busy_outlined,
              title: l10n.teacherHomePendingLeavesCount(items.length),
              message: l10n.teacherHomePendingLeavesNotice,
            ),
            const SizedBox(height: AppSpacing.xs),
            HnGroupedCard(
              children: [
                for (final item in items.take(3))
                  HnGroupedRow(
                    leading: AppAvatar(name: item.studentName, size: 38),
                    title: item.studentName,
                    subtitle: [
                      '${Formatters.dateKeyDisplay(item.startDate)} → ${Formatters.dateKeyDisplay(item.endDate)}',
                      if (item.reason.trim().isNotEmpty) item.reason.trim(),
                    ].join(' · '),
                    showChevron: true,
                    onTap: openLeaves,
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// (d) Cảnh báo dị ứng / lưu ý dinh dưỡng của lớp dùng [LucianInlineAlert] (#072) khi khẩn.
class DietaryAlertsSection extends StatelessWidget {
  const DietaryAlertsSection({super.key, required this.slice, required this.onRetry});

  final SectionSlice<DietaryAlertsOverview> slice;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final semantic = context.semantic;
    // SAFETY: Khi không tải được danh sách dị ứng, phải hiện cảnh báo nổi bật cùng nút Thử lại
    // ngay đầu trang để giáo viên không nhầm lẫn rằng lớp "không có dị ứng".
    if (slice.status == LoadStatus.failure && !slice.hasData) {
      final errText = slice.failure != null
          ? l10n.teacherHomeDietaryLoadFailedWithError(failureMessage(l10n, slice.failure!))
          : l10n.teacherHomeDietaryLoadFailed;
      return LucianInlineAlert(
        tone: LucianAlertTone.danger,
        icon: Icons.warning_amber_rounded,
        title: l10n.teacherHomeDietaryAlertsTitle,
        message: errText,
        action: Align(
          alignment: Alignment.centerLeft,
          child: AppButton(
            label: l10n.commonRetry,
            icon: Icons.refresh_rounded,
            variant: AppButtonVariant.tonal,
            expand: false,
            onPressed: onRetry,
          ),
        ),
      );
    }
    return TeacherSectionFrame<DietaryAlertsOverview>(
      slice: slice,
      onRetry: onRetry,
      builder: (context, data) {
        if (data.count <= 0) {
          return HnGroupedCard(
            children: [
              HnGroupedRow(
                icon: Icons.restaurant_outlined,
                tintContainer: semantic.successContainer,
                tintForeground: semantic.success,
                title: l10n.teacherHomeNoDietaryAlerts,
                // HN-024: Diễn đạt trung thực theo dữ liệu ghi nhận, không khẳng định tuyệt đối "an toàn".
                subtitle: l10n.teacherHomeNoDietaryAlertsSubtitle,
                showChevron: true,
                onTap: () => context.push(TeacherHomePaths.menu),
              ),
            ],
          );
        }

        final allergensText = data.blockedAllergens.isEmpty
            ? l10n.teacherHomeDietaryCheckPortions
            : l10n.teacherHomeDietaryAvoid(data.blockedAllergens.join(', '));
        final detailsLines = [
          for (final student in data.alerts)
            '• ${student.studentName}: ${[...student.allergens, if (student.medicalNote.isNotEmpty) student.medicalNote].join(', ')}',
        ];

        return LucianInlineAlert(
          tone: LucianAlertTone.danger,
          icon: Icons.warning_amber_rounded,
          title: l10n.teacherHomeDietaryAlertsCount(data.count),
          message: allergensText,
          details: detailsLines.isEmpty ? null : detailsLines.join('\n'),
          detailsLabel: l10n.teacherHomeDietaryDetailsLabel,
          action: Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
              ),
              onPressed: () => context.push(TeacherHomePaths.menu),
              icon: const Icon(Icons.restaurant_menu_rounded, size: 16),
              label: Text(l10n.teacherHomeOpenMenu),
            ),
          ),
        );
      },
    );
  }
}

/// (e) Nhắc việc vận hành từ `/reports/dashboard` → `operationalAlerts` dùng [LucianInlineAlert] (#072).
class OperationalAlertsSection extends StatelessWidget {
  const OperationalAlertsSection({super.key, required this.slice, required this.onRetry});

  final SectionSlice<List<OperationalAlert>> slice;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TeacherSectionFrame<List<OperationalAlert>>(
      slice: slice,
      onRetry: onRetry,
      emptyMessage: l10n.teacherHomeNoTasks,
      builder: (context, alerts) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < alerts.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.xs),
              _OperationalAlertBanner(alert: alerts[i]),
            ],
          ],
        );
      },
    );
  }
}

class _OperationalAlertBanner extends StatelessWidget {
  const _OperationalAlertBanner({required this.alert});

  final OperationalAlert alert;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (tone, icon) = switch (alert.severity) {
      'critical' => (LucianAlertTone.danger, Icons.error_outline_rounded),
      'warning' => (LucianAlertTone.warning, Icons.warning_amber_rounded),
      _ => (LucianAlertTone.info, Icons.task_alt_rounded),
    };
    final destination = switch (alert.type) {
      'attendance' => TeacherHomePaths.attendance,
      'leave_request' => TeacherHomePaths.leaveRequests,
      'nutrition' => TeacherHomePaths.menu,
      _ => null,
    };

    return LucianInlineAlert(
      tone: tone,
      icon: icon,
      title: alert.title.isNotEmpty ? alert.title : l10n.teacherHomeOperationalFallbackTitle,
      message: alert.message.isNotEmpty ? alert.message : l10n.teacherHomeOperationalFallbackBody,
      action: destination == null
          ? null
          : Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                  minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                ),
                onPressed: () => context.push(destination),
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: Text(l10n.teacherHomeOperationalOpenAction),
              ),
            ),
    );
  }
}
