import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/teacher_home_entities.dart';
import '../../teacher_home_routes.dart';

/// Khung hiển thị độc lập cho từng khối dữ liệu trên màn hình Hôm nay.
class TeacherSectionFrame<T> extends StatelessWidget {
  const TeacherSectionFrame({
    super.key,
    required this.slice,
    required this.onRetry,
    required this.builder,
    this.emptyMessage,
    this.skeletonLines = 2,
  });

  final SectionSlice<T> slice;
  final VoidCallback onRetry;
  final Widget Function(BuildContext context, T data) builder;
  final String? emptyMessage;
  final int skeletonLines;

  @override
  Widget build(BuildContext context) {
    if (slice.status == LoadStatus.initial || (slice.status == LoadStatus.loading && !slice.hasData)) {
      return AppSkeleton(itemCount: 1, lines: skeletonLines, showAvatar: false);
    }
    if (slice.status == LoadStatus.failure && slice.failure != null && !slice.hasData) {
      return AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: AppErrorState(failure: slice.failure!, compact: true, onRetry: onRetry),
      );
    }
    if (slice.status == LoadStatus.empty && emptyMessage != null) {
      return AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Text(emptyMessage!, style: Theme.of(context).textTheme.bodyMedium),
      );
    }
    final data = slice.data;
    if (data == null) return const SizedBox.shrink();
    return builder(context, data);
  }
}

/// (a) Tổng quan chuyên cần lớp đang chọn — chạm vào ô để mở điểm danh.
class ClassOverviewSection extends StatelessWidget {
  const ClassOverviewSection({super.key, required this.slice, required this.onRetry});

  final SectionSlice<ClassOverview> slice;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TeacherSectionFrame<ClassOverview>(
      slice: slice,
      onRetry: onRetry,
      skeletonLines: 3,
      builder: (context, data) {
        void openAttendance() => context.push(TeacherHomePaths.attendance);
        final tiles = [
          (l10n.statusPresent, data.present, StatusTone.success, Icons.check_circle_outline),
          (l10n.statusLate, data.late, StatusTone.warning, Icons.schedule),
          (l10n.statusAbsent, data.absent, StatusTone.danger, Icons.cancel_outlined),
          (l10n.statusAbsentPermission, data.absentPermission, StatusTone.info, Icons.event_busy_outlined),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                AppStatusChip(
                  label: l10n.teacherHomeTotalStudents(data.totalStudents),
                  tone: StatusTone.primary,
                  icon: Icons.groups_outlined,
                ),
                if (data.notRecordedCount > 0)
                  AppStatusChip(
                    label: l10n.teacherHomeNotRecordedCount(data.notRecordedCount),
                    tone: StatusTone.neutral,
                    icon: Icons.radio_button_unchecked,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 560 ? 4 : 2;
                final width = (constraints.maxWidth - AppSpacing.xs * (columns - 1)) / columns;
                return Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final (label, value, tone, icon) in tiles)
                      SizedBox(
                        width: width,
                        child: StatTile(label: label, value: '$value', icon: icon, tone: tone, onTap: openAttendance),
                      ),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}

/// (b) Đón trả hôm nay — tóm tắt đã về / đang chờ.
class PickupOverviewSection extends StatelessWidget {
  const PickupOverviewSection({super.key, required this.slice, required this.onRetry});

  final SectionSlice<PickupOverview> slice;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TeacherSectionFrame<PickupOverview>(
      slice: slice,
      onRetry: onRetry,
      builder: (context, data) {
        void openPickups() => context.push(TeacherHomePaths.pickups);
        return AppCard(
          onTap: openPickups,
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      label: l10n.teacherHomePickupDeparted,
                      value: '${data.departedCount}',
                      icon: Icons.verified_outlined,
                      tone: StatusTone.success,
                      onTap: openPickups,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: StatTile(
                      label: l10n.teacherHomePickupWaiting,
                      value: '${data.waitingCount}',
                      icon: Icons.hourglass_top_rounded,
                      tone: StatusTone.warning,
                      onTap: openPickups,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.teacherHomePickupPresentSummary(data.presentCount, data.totalStudents),
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        );
      },
    );
  }
}
