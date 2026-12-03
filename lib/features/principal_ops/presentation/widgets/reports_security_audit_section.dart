import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_accordion.dart';
import '../../domain/entities/principal_report_entities.dart';
import 'principal_approval_labels.dart';
import 'principal_kpi_widgets.dart';

/// Báo cáo An ninh cổng & Nhật ký kiểm toán nhân sự (chỉ Hiệu trưởng) dùng **Lucian #044**.
class ReportsSecurityAuditSection extends StatelessWidget {
  const ReportsSecurityAuditSection({super.key, this.guardReport, required this.hrAudit});

  final GuardSummaryReport? guardReport;
  final List<HrAuditEntry> hrAudit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionHeader(title: 'Tổng hợp an ninh cổng trường', topPadding: AppSpacing.xs),
        if (guardReport == null)
          const PrincipalEmptyQueueCard(message: 'Chưa có số liệu báo cáo an ninh cổng trong tháng.')
        else
          PrincipalKpiGrid(
            items: [
              PrincipalKpiData(
                label: 'Lượt qua cổng',
                value: '${guardReport!.arrivals} vào / ${guardReport!.departures} ra',
                icon: Icons.door_front_door_rounded,
                tone: StatusTone.primary,
              ),
              PrincipalKpiData(
                label: 'Bàn giao đón trả',
                value: '${guardReport!.pickups}',
                subtitle: 'Qua OTP: ${guardReport!.otpPickups}',
                icon: Icons.verified_user_outlined,
                tone: StatusTone.info,
              ),
              PrincipalKpiData(
                label: 'Khách & Giao hàng',
                value: '${guardReport!.visitors} khách · ${guardReport!.deliveries} xe',
                subtitle: 'Bàn giao ca: ${guardReport!.handovers}',
                icon: Icons.local_shipping_outlined,
                tone: StatusTone.neutral,
              ),
              PrincipalKpiData(
                label: 'Sự cố an ninh',
                value: '${guardReport!.incidents}',
                subtitle: 'Khẩn cấp: ${guardReport!.emergencyIncidents}',
                icon: Icons.warning_amber_rounded,
                tone: guardReport!.incidents > 0 ? StatusTone.danger : StatusTone.success,
              ),
            ],
          ),
        AppSectionHeader(title: 'Nhật ký kiểm toán nhân sự (${hrAudit.length})', topPadding: AppSpacing.md),
        if (hrAudit.isEmpty)
          const PrincipalEmptyQueueCard(message: 'Không có bản ghi nhật ký kiểm toán HR trong khoảng thời gian này.')
        else
          LucianAccordion(
            initialOpenIndex: 0,
            items: [
              for (final entry in hrAudit.take(15))
                LucianAccordionItem(
                  title: entry.action,
                  subtitle:
                      '${entry.actorName} (${PrincipalApprovalLabels.roleLabel(entry.actorRole)})'
                      '${entry.occurredAt != null ? ' · ${Formatters.dateTime(entry.occurredAt)}' : ''}',
                  trailingBadge: AppStatusChip(
                    label: PrincipalApprovalLabels.auditCategory(entry.category),
                    tone: StatusTone.neutral,
                    dense: true,
                  ),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PrincipalKeyValueRow(
                        label: 'Nguồn thao tác',
                        value: PrincipalApprovalLabels.auditSource(entry.source),
                      ),
                      if (entry.reason.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(entry.reason, style: theme.textTheme.bodySmall),
                      ],
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
