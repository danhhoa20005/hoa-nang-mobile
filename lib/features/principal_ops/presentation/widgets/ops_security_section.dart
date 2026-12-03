import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import '../../domain/entities/principal_operations_entities.dart';
import 'principal_approval_labels.dart';
import 'principal_dashboard_sections.dart';
import 'principal_kpi_widgets.dart';

/// Mục An ninh cổng & Sự cố trong tab Điều hành trường (`/principal/operations`).
class OpsSecuritySection extends StatelessWidget {
  const OpsSecuritySection({
    super.key,
    required this.busy,
    this.dashboard,
    required this.incidents,
    this.activeEmergency,
    required this.onAcknowledgeIncident,
    required this.onCloseIncident,
    required this.onResolveEmergency,
  });

  final bool busy;
  final GuardLiveDashboard? dashboard;
  final List<SecurityIncidentItem> incidents;
  final EmergencyModeInfo? activeEmergency;
  final ValueChanged<SecurityIncidentItem> onAcknowledgeIncident;
  final ValueChanged<SecurityIncidentItem> onCloseIncident;
  final ValueChanged<EmergencyModeInfo> onResolveEmergency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final openIncidents = incidents.where((i) => i.status != 'closed').toList();
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (activeEmergency != null && activeEmergency!.isActive) ...[
          EmergencyActiveBanner(
            emergency: activeEmergency!,
            busy: busy,
            onResolve: () => onResolveEmergency(activeEmergency!),
          ),
          const SizedBox(height: AppSpacing.sm),
        ] else if (openIncidents.isNotEmpty) ...[
          LucianInlineAlert(
            tone: openIncidents.any((e) => e.severity == 'emergency')
                ? LucianAlertTone.danger
                : LucianAlertTone.warning,
            icon: Icons.shield_outlined,
            title: 'Có ${openIncidents.length} sự cố an ninh cổng chưa đóng',
            message: 'Ban Giám hiệu cần tiếp nhận cảnh báo và xác nhận kết quả xử lý cùng tổ bảo vệ.',
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (dashboard != null) ...[
          AppSectionHeader(
            title: 'Trực cổng trực tiếp (${Formatters.dateKeyDisplay(dashboard!.date)})',
            topPadding: AppSpacing.xs,
          ),
          PrincipalKpiGrid(
            items: [
              PrincipalKpiData(
                label: 'Học sinh qua cổng',
                value: '${dashboard!.arrived}/${dashboard!.enrolled}',
                subtitle: 'Đang trong trường: ${dashboard!.remaining} · Đã về: ${dashboard!.departed}',
                icon: Icons.door_front_door_rounded,
                tone: StatusTone.primary,
              ),
              PrincipalKpiData(
                label: 'Lịch đón trả',
                value: '${dashboard!.pickupCompleted} xong',
                subtitle: 'Đang chờ đón: ${dashboard!.pickupPending}',
                icon: Icons.family_restroom_rounded,
                tone: StatusTone.info,
              ),
              PrincipalKpiData(
                label: 'Khách trong trường',
                value: '${dashboard!.visitorsInside}',
                icon: Icons.badge_outlined,
                tone: StatusTone.neutral,
              ),
              PrincipalKpiData(
                label: 'Sự cố đang mở',
                value: '${dashboard!.openIncidents}',
                icon: Icons.shield_outlined,
                tone: dashboard!.openIncidents > 0 ? StatusTone.danger : StatusTone.success,
              ),
            ],
          ),
        ],
        AppSectionHeader(title: 'Sự cố an ninh chưa đóng (${openIncidents.length})', topPadding: AppSpacing.md),
        if (openIncidents.isEmpty)
          const PrincipalEmptyQueueCard(message: 'Hiện không có sự cố an ninh nào đang mở.')
        else
          HnGroupedCard(
            children: [
              for (final item in openIncidents)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HnGroupedRow(
                        title: '${item.location} · ${PrincipalApprovalLabels.securityIncidentCategory(item.category)}',
                        subtitle:
                            'Báo cáo bởi: ${item.reportedByName} · ${Formatters.dateKeyDisplay(item.incidentDate)}',
                        icon: Icons.report_problem_outlined,
                        tintContainer: item.severity == 'emergency' ? dBg : wBg,
                        tintForeground: item.severity == 'emergency' ? dFg : wFg,
                        trailing: _severityChip(item.severity),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xxs,
                        children: [
                          _statusChip(item.status),
                          if (item.acknowledgedByName.isNotEmpty)
                            AppStatusChip(
                              label: 'Đã tiếp nhận bởi ${item.acknowledgedByName}',
                              tone: StatusTone.info,
                              dense: true,
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(item.description, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          if (item.needsAcknowledgement)
                            AppButton(
                              label: 'Tiếp nhận cảnh báo',
                              icon: Icons.check_circle_outline_rounded,
                              variant: AppButtonVariant.tonal,
                              expand: false,
                              onPressed: busy ? null : () => onAcknowledgeIncident(item),
                            ),
                          AppButton(
                            label: 'Đóng sự cố',
                            icon: Icons.task_alt_rounded,
                            variant: AppButtonVariant.outlined,
                            expand: false,
                            onPressed: (busy || !item.canClose) ? null : () => onCloseIncident(item),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }

  static AppStatusChip _severityChip(String severity) => switch (severity) {
    'emergency' => const AppStatusChip(label: 'Khẩn cấp', tone: StatusTone.danger, dense: true),
    'serious' => const AppStatusChip(label: 'Nghiêm trọng', tone: StatusTone.warning, dense: true),
    _ => const AppStatusChip(label: 'Thông thường', tone: StatusTone.neutral, dense: true),
  };

  static AppStatusChip _statusChip(String status) {
    final (label, tone) = PrincipalApprovalLabels.securityIncidentStatus(status);
    return AppStatusChip(label: label, tone: tone, dense: true);
  }
}
