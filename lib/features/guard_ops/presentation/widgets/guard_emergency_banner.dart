import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/guard_dashboard_entities.dart';

/// Biểu ngữ cảnh báo đỏ nổi bật chuẩn **Lucian #072** khi trường đang bật Chế độ khẩn cấp.
///
/// SECURITY (`guardController.js:973`): Bảo vệ KHÔNG có quyền kết thúc chế độ
/// khẩn cấp (`403`). Biểu ngữ này tuyệt đối KHÔNG hiển thị nút Kết thúc/Resolve
/// hay bất kỳ `ButtonStyleButton`/`IconButton` nào; chỉ hướng dẫn liên hệ Ban Giám hiệu.
class GuardEmergencyBanner extends StatelessWidget {
  const GuardEmergencyBanner({super.key, required this.emergency});

  final GuardEmergencyMode emergency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final isDark = theme.brightness == Brightness.dark;
    final actor = emergency.activatedByName.isEmpty ? 'Nhân sự trường' : emergency.activatedByName;
    final timeSuffix = emergency.activatedAt == null ? '' : ' lúc ${Formatters.time(emergency.activatedAt)}';
    final detailLines = <String>[
      emergency.title,
      if (emergency.instructions.isNotEmpty) emergency.instructions,
      'Kích hoạt bởi $actor$timeSuffix',
    ];

    return Semantics(
      liveRegion: true,
      label: 'Cảnh báo chế độ khẩn cấp đang bật: ${emergency.title}',
      child: LucianInlineAlert(
        tone: LucianAlertTone.danger,
        icon: Icons.warning_amber_rounded,
        title: 'CHẾ ĐỘ KHẨN CẤP ĐANG BẬT',
        message: detailLines.join('\n'),
        dismissible: false,
        action: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AppStatusChip(
              label: emergency.level.label,
              tone: StatusTone.danger,
              icon: Icons.emergency_rounded,
              dense: true,
            ),
            const SizedBox(height: AppSpacing.xs),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                color: semantic.dangerContainer.withValues(alpha: isDark ? 0.55 : 0.85),
                borderRadius: AppRadius.input,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 16, color: semantic.danger),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Liên hệ Ban Giám hiệu để kết thúc chế độ khẩn cấp.',
                      style: theme.textTheme.labelMedium?.copyWith(color: semantic.danger, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
