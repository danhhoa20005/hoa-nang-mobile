import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../bloc/hr_directory_state.dart';

/// Thẻ phân loại "Cần xử lý hôm nay" đặt ngay trên bộ chuyển danh bạ của màn Trang chủ HR,
/// cung cấp lối vào 1 chạm tới Chấm công & đơn nghỉ và Phân công lớp.
class HrTodayTriageCard extends StatelessWidget {
  const HrTodayTriageCard({super.key, required this.state});

  final HrDirectoryState state;

  @override
  Widget build(BuildContext context) {
    final canAttendance = isAnyTenantModuleEnabled(context, const [TenantModules.hr, TenantModules.timekeeping]);
    final canStaffing = isAnyTenantModuleEnabled(context, const [TenantModules.hr, TenantModules.classrooms]);
    if (!canAttendance && !canStaffing) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);
    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCardHeader(
            title: Text('Cần xử lý hôm nay', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            trailing: state.onLeaveCount > 0
                ? AppStatusChip(dense: true, label: '${state.onLeaveCount} tạm nghỉ', tone: StatusTone.warning)
                : const AppStatusChip(dense: true, label: 'Tác vụ nhanh', tone: StatusTone.info),
          ),
          const SizedBox(height: AppSpacing.xs),
          if (canAttendance)
            HnGroupedRow(
              title: 'Chấm công & đơn nghỉ',
              subtitle: 'Theo dõi chấm công ngày, đơn bù công và tổng hợp nghỉ phép',
              icon: Icons.access_time_filled_rounded,
              tintContainer: iBg,
              tintForeground: iFg,
              showChevron: true,
              onTap: () => context.go(AppPaths.hrAttendance),
            ),
          if (canAttendance && canStaffing) const Divider(height: AppSpacing.sm),
          if (canStaffing)
            HnGroupedRow(
              title: 'Phân công lớp',
              subtitle: 'Rà soát thiếu giáo viên đứng lớp và điều phối lịch trực tuần',
              icon: Icons.school_rounded,
              tintContainer: sBg,
              tintForeground: sFg,
              showChevron: true,
              onTap: () => context.go(AppPaths.hrStaffing),
            ),
        ],
      ),
    );
  }
}
