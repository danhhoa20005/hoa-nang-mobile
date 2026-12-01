import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/assets/app_svg.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../teacher_home_routes.dart';
import '../bloc/teacher_home_bloc.dart';

/// Lưới 2×2 Bento tóm tắt công việc hôm nay của giáo viên (Điểm danh / Chăm sóc / Đón trẻ / Đơn nghỉ).
class TeacherTodayBentoGrid extends StatelessWidget {
  const TeacherTodayBentoGrid({super.key, required this.state});

  final TeacherHomeState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final act = context.activityColors;
    final overview = state.classOverview.data;
    final pickup = state.pickup.data;
    final leaves = state.pendingLeaves.data;

    final attValue = overview != null
        ? '${overview.present}/${overview.totalStudents} ${l10n.statusPresent}'
        : l10n.parentHomeNotYetShort;
    final pickupValue = pickup != null
        ? '${pickup.waitingCount} ${l10n.teacherHomePickupWaiting}'
        : l10n.parentHomeNotYetShort;
    final leaveValue = leaves != null
        ? (leaves.isEmpty ? l10n.teacherHomeNoPendingLeaves : '${leaves.length}')
        : l10n.parentHomeNotYetShort;

    final cards = [
      if (isTenantModuleEnabled(context, TenantModules.attendance))
        _TeacherBentoCard(
          tone: act.care,
          rasterAsset: AppAssets.clayIconAttendance,
          svgFallback: AppAssets.featureAttendance,
          fallbackIcon: Icons.event_available_rounded,
          label: '${l10n.teacherHomeQuickAttendance}:',
          value: attValue,
          onTap: () => context.push(TeacherHomePaths.attendance),
        ),
      if (isTenantModuleEnabled(context, TenantModules.dailyCare))
        _TeacherBentoCard(
          tone: act.meal,
          rasterAsset: AppAssets.clayIconCareBook,
          svgFallback: AppAssets.featureDailyCare,
          fallbackIcon: Icons.volunteer_activism_rounded,
          label: '${l10n.teacherHomeQuickCare}:',
          value: l10n.parentHomeSeeDetail,
          onTap: () => context.go(TeacherHomePaths.careTab),
        ),
      if (isTenantModuleEnabled(context, TenantModules.pickups))
        _TeacherBentoCard(
          tone: act.sleep,
          rasterAsset: AppAssets.clayIconPickup,
          svgFallback: AppAssets.featurePickup,
          fallbackIcon: Icons.directions_walk_rounded,
          label: '${l10n.teacherHomeQuickPickups}:',
          value: pickupValue,
          onTap: () => context.push(TeacherHomePaths.pickups),
        ),
      if (isTenantModuleEnabled(context, TenantModules.attendance))
        _TeacherBentoCard(
          tone: act.learning,
          rasterAsset: AppAssets.clayIconLeave,
          svgFallback: AppAssets.featureLeave,
          fallbackIcon: Icons.edit_calendar_rounded,
          label: '${l10n.parentHomeQuickLeave}:',
          value: leaveValue,
          onTap: () => context.push(TeacherHomePaths.leaveRequests),
        ),
    ];

    if (cards.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final singleCol = constraints.maxWidth < 260 || textScale >= 1.85;
        const gap = AppSpacing.sm;
        if (singleCol) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < cards.length; i++) ...[if (i > 0) const SizedBox(height: gap), cards[i]],
            ],
          );
        }
        return Column(
          children: [
            for (var i = 0; i < cards.length; i += 2) ...[
              if (i > 0) const SizedBox(height: gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: cards[i]),
                    const SizedBox(width: gap),
                    Expanded(child: i + 1 < cards.length ? cards[i + 1] : const SizedBox.shrink()),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _TeacherBentoCard extends StatelessWidget {
  const _TeacherBentoCard({
    required this.tone,
    required this.rasterAsset,
    required this.svgFallback,
    required this.fallbackIcon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final ActivityTone tone;
  final String rasterAsset;
  final String svgFallback;
  final IconData fallbackIcon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Semantics(
      button: true,
      label: '$label $value',
      child: AppPressScale(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 132),
          decoration: BoxDecoration(
            color: tone.container,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: tone.foreground.withValues(alpha: isDark ? 0.24 : 0.10)),
            boxShadow: isDark
                ? null
                : const [BoxShadow(color: AppPalette.cardShadow, blurRadius: 14, offset: Offset(0, 5))],
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm + 2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ExcludeSemantics(
                      child: Image.asset(
                        rasterAsset,
                        width: 58,
                        height: 58,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => AppSvg(asset: svgFallback, size: 46, fallbackIcon: fallbackIcon),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      label,
                      style: theme.textTheme.labelMedium?.copyWith(color: tone.foreground, fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      value,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onSurface,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
