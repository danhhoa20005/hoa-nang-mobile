import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_key_value_row.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../domain/entities/guard_visitor.dart';

/// Thẻ hiển thị thông tin một lượt khách tại cổng trường (`GuardVisitorCard`).
class GuardVisitorCard extends StatelessWidget {
  const GuardVisitorCard({
    super.key,
    required this.visitor,
    required this.isSubmitting,
    required this.onCheckOut,
  });

  final GuardVisitor visitor;
  final bool isSubmitting;
  final VoidCallback onCheckOut;

  @override
  Widget build(BuildContext context) {
    return AppSectionCard(
      title: visitor.fullName,
      icon: Icons.badge_outlined,
      iconColor: AppColors.secondary,
      trailing: AppStatusBadge.fromStatus(
        status: visitor.isInside ? 'scheduled' : 'confirmed',
        label: visitor.statusLabel,
      ),
      children: [
        AppKeyValueRow(label: 'Mục đích', value: visitor.purpose),
        AppKeyValueRow(label: 'Người cần gặp', value: visitor.hostName),
        if (visitor.phone.isNotEmpty)
          AppKeyValueRow(label: 'Điện thoại', value: visitor.phone),
        if (visitor.vehiclePlate.isNotEmpty)
          AppKeyValueRow(label: 'Biển số xe', value: visitor.vehiclePlate),
        AppKeyValueRow(
          label: 'Giờ vào',
          value: SchoolDateUtils.formatVietnameseDateTime(visitor.checkInAt),
        ),
        if (visitor.isInside) ...[
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: OutlinedButton.icon(
              onPressed: isSubmitting ? null : onCheckOut,
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Xác nhận rời trường'),
            ),
          ),
        ],
      ],
    );
  }
}
