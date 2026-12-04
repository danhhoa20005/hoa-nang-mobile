import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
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
    final Widget child;
    if (slice.status == LoadStatus.initial || (slice.status == LoadStatus.loading && !slice.hasData)) {
      child = KeyedSubtree(
        key: const ValueKey('loading'),
        child: AppSkeleton(itemCount: 1, lines: skeletonLines, showAvatar: false),
      );
    } else if (slice.status == LoadStatus.failure && slice.failure != null && !slice.hasData) {
      child = KeyedSubtree(
        key: const ValueKey('error'),
        child: AppCard(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: AppErrorState(failure: slice.failure!, compact: true, onRetry: onRetry),
        ),
      );
    } else if (slice.status == LoadStatus.empty && emptyMessage != null) {
      child = KeyedSubtree(
        key: const ValueKey('empty'),
        child: AppCard(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Text(emptyMessage!, style: Theme.of(context).textTheme.bodyMedium),
        ),
      );
    } else {
      final data = slice.data;
      child = data == null
          ? const SizedBox.shrink(key: ValueKey('none'))
          : KeyedSubtree(key: const ValueKey('content'), child: builder(context, data));
    }
    return LucianSectionSwitcher(child: child);
  }
}

/// Khối đón trả hôm nay dạng thẻ nhóm sắc nét ([HnGroupedCard]).
class PickupOverviewSection extends StatelessWidget {
  const PickupOverviewSection({super.key, required this.slice, required this.onRetry});

  final SectionSlice<PickupOverview> slice;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final semantic = context.semantic;
    return TeacherSectionFrame<PickupOverview>(
      slice: slice,
      onRetry: onRetry,
      builder: (context, data) {
        void openPickups() => context.push(TeacherHomePaths.pickups);
        return HnGroupedCard(
          children: [
            HnGroupedRow(
              icon: Icons.verified_outlined,
              tintContainer: semantic.successContainer,
              tintForeground: semantic.success,
              title: l10n.teacherHomePickupDeparted,
              subtitle: l10n.teacherHomePickupPresentSummary(data.presentCount, data.totalStudents),
              trailing: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 112),
                child: AppStatusChip(
                  label: l10n.teacherHomeStudentsCountChip(data.departedCount),
                  tone: StatusTone.success,
                  dense: true,
                ),
              ),
              showChevron: true,
              onTap: openPickups,
            ),
            HnGroupedRow(
              icon: Icons.hourglass_top_rounded,
              tintContainer: semantic.warningContainer,
              tintForeground: semantic.warning,
              title: l10n.teacherHomePickupWaiting,
              subtitle: l10n.teacherHomePickupVerifyHint,
              trailing: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 112),
                child: AppStatusChip(
                  label: l10n.teacherHomeStudentsCountChip(data.waitingCount),
                  tone: data.waitingCount > 0 ? StatusTone.warning : StatusTone.neutral,
                  dense: true,
                ),
              ),
              showChevron: true,
              onTap: openPickups,
            ),
          ],
        );
      },
    );
  }
}
