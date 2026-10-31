import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_key_value_row.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../domain/entities/security_incident.dart';

/// Thẻ hiển thị một sự cố an ninh cổng trường (`GuardIncidentCard`).
class GuardIncidentCard extends StatelessWidget {
  const GuardIncidentCard({super.key, required this.incident});

  final SecurityIncidentItem incident;

  @override
  Widget build(BuildContext context) {
    final badgeStatus = switch (incident.severity) {
      'emergency' => 'rejected',
      'serious' => 'pending',
      _ => 'scheduled',
    };

    return AppSectionCard(
      title: '${incident.categoryLabel} — ${incident.location}',
      icon: Icons.report_problem_outlined,
      iconColor: AppColors.danger,
      trailing: AppStatusBadge.fromStatus(
        status: badgeStatus,
        label: incident.severityLabel,
      ),
      children: [
        AppKeyValueRow(label: 'Mô tả sự việc', value: incident.description),
        if (incident.actionTaken.trim().isNotEmpty)
          AppKeyValueRow(label: 'Xử lý ban đầu', value: incident.actionTaken),
        AppKeyValueRow(
          label: 'Thời điểm ghi nhận',
          value: SchoolDateUtils.formatVietnameseDateTime(incident.occurredAt),
        ),
      ],
    );
  }
}
