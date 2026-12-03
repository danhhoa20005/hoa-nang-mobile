import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../../domain/entities/kitchen_menu_entities.dart';

/// Thẻ suất ăn theo từng lớp: cảnh báo dị ứng, sĩ số, trạng thái nấu/giao/nhận & nút thao tác.
class ChefClassroomServingCard extends StatefulWidget {
  const ChefClassroomServingCard({
    super.key,
    required this.plan,
    this.operation,
    this.allergySummary,
    required this.canOperateToday,
    required this.busy,
    required this.onRecordCooked,
    required this.onRecordDelivered,
  });

  final ClassroomServingPlan plan;
  final MealServingOperation? operation;
  final ClassroomAllergySummary? allergySummary;
  final bool canOperateToday;
  final bool busy;
  final VoidCallback onRecordCooked;
  final VoidCallback onRecordDelivered;

  @override
  State<ChefClassroomServingCard> createState() => _ChefClassroomServingCardState();
}

class _ChefClassroomServingCardState extends State<ChefClassroomServingCard> {
  bool _showAllergyTrays = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final op = widget.operation;
    final allergies = widget.allergySummary;
    final hasAllergy = (allergies?.count ?? 0) > 0;
    final canCook = widget.canOperateToday && !(op?.isDelivered ?? false);
    final canDeliver = widget.canOperateToday && op != null && !op.isReceived;

    final (statusLabel, statusTone) = _resolveStatus(op);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(widget.plan.className, style: theme.textTheme.titleMedium),
            subtitle: Text(
              'Có mặt: ${widget.plan.actualPresentStudents}/${widget.plan.totalEnrolledStudents}'
              '${widget.plan.absentCount > 0 ? ' · Nghỉ: ${widget.plan.absentCount}' : ''}'
              '${widget.plan.unmarkedCount > 0 ? ' · Chưa ĐD: ${widget.plan.unmarkedCount}' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppStatusChip(
                label: 'Khuyến nghị: ${widget.plan.recommendedServings} suất',
                tone: StatusTone.primary,
                icon: Icons.restaurant_rounded,
                dense: true,
              ),
              if (op != null)
                AppStatusChip(
                  label: 'Đã nấu: ${op.cookedCount}',
                  tone: StatusTone.info,
                  icon: Icons.soup_kitchen_rounded,
                  dense: true,
                ),
              if (op?.deliveredCount != null)
                AppStatusChip(
                  label: 'Đã giao: ${op!.deliveredCount}',
                  tone: StatusTone.warning,
                  icon: Icons.local_shipping_outlined,
                  dense: true,
                ),
              if (op?.receivedCount != null)
                AppStatusChip(
                  label: 'Lớp nhận: ${op!.receivedCount}',
                  tone: StatusTone.success,
                  icon: Icons.verified_outlined,
                  dense: true,
                ),
              if (hasAllergy)
                AppStatusChip(
                  label: '${allergies!.count} bé dị ứng/bệnh lý',
                  tone: StatusTone.danger,
                  icon: Icons.warning_amber_rounded,
                  dense: true,
                ),
            ],
          ),
          if (hasAllergy) ...[
            const SizedBox(height: AppSpacing.xs),
            InkWell(
              borderRadius: AppRadius.row,
              onTap: () => setState(() => _showAllergyTrays = !_showAllergyTrays),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(color: semantic.dangerContainer, borderRadius: AppRadius.row),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.no_meals_rounded, size: 16, color: semantic.danger),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            allergies!.blockedAllergens.isEmpty
                                ? 'Lưu ý khay riêng cho ${allergies.count} học sinh'
                                : 'Loại trừ: ${allergies.blockedAllergens.map(KitchenAllergenCatalog.label).join(', ')}',
                            style: theme.textTheme.labelMedium?.copyWith(color: semantic.danger),
                          ),
                        ),
                        Icon(
                          _showAllergyTrays ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                          size: 18,
                          color: semantic.danger,
                        ),
                      ],
                    ),
                    if (_showAllergyTrays) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      for (final student in allergies.alerts)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '• ${student.studentName}: '
                            '${student.allergies.map((a) => '${KitchenAllergenCatalog.label(a.allergen)} (${a.severity})').join(', ')}'
                            '${student.medicalNote.isNotEmpty ? ' · Bệnh lý: ${student.medicalNote}' : ''}',
                            style: theme.textTheme.bodySmall?.copyWith(color: semantic.danger),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          if (canCook || canDeliver) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                if (canCook)
                  AppButton(
                    label: op == null ? 'Đã nấu xong' : 'Sửa số nấu',
                    icon: Icons.soup_kitchen_rounded,
                    variant: op == null ? AppButtonVariant.primary : AppButtonVariant.outlined,
                    expand: false,
                    onPressed: widget.busy ? null : widget.onRecordCooked,
                  ),
                if (canDeliver)
                  AppButton(
                    label: op.isDelivered ? 'Cập nhật giao lớp' : 'Đã giao lớp',
                    icon: Icons.local_shipping_outlined,
                    variant: op.isDelivered ? AppButtonVariant.outlined : AppButtonVariant.tonal,
                    expand: false,
                    onPressed: widget.busy ? null : widget.onRecordDelivered,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static (String, StatusTone) _resolveStatus(MealServingOperation? op) {
    if (op == null) return ('Chờ nấu', StatusTone.neutral);
    if (op.isReceived) return ('Lớp đã nhận', StatusTone.success);
    if (op.isDelivered) return ('Đã giao lớp', StatusTone.warning);
    return ('Đã nấu xong', StatusTone.info);
  }
}
