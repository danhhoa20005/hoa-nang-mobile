import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import '../../domain/entities/principal_operations_entities.dart';
import 'principal_approval_labels.dart';

/// Các khối danh mục cảnh báo con cho sheet Cảnh báo điều hành (`PR06`).
class AlertsSecurityBlock extends StatelessWidget {
  const AlertsSecurityBlock({super.key, required this.incidents, required this.onTapIncident});

  final List<SecurityIncidentItem> incidents;
  final ValueChanged<SecurityIncidentItem> onTapIncident;

  @override
  Widget build(BuildContext context) {
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: 'An ninh cổng (${incidents.length})', topPadding: AppSpacing.xs),
        HnGroupedCard(
          children: [
            for (final inc in incidents)
              HnGroupedRow(
                title: '${inc.location} · ${PrincipalApprovalLabels.securityIncidentCategory(inc.category)}',
                subtitle: '${inc.description} (${inc.reportedByName})',
                icon: Icons.shield_outlined,
                tintContainer: inc.severity == 'emergency' ? dBg : wBg,
                tintForeground: inc.severity == 'emergency' ? dFg : wFg,
                trailing: AppStatusChip(
                  label: inc.severity == 'emergency' ? 'Khẩn cấp' : 'Mở',
                  tone: inc.severity == 'emergency' ? StatusTone.danger : StatusTone.warning,
                  dense: true,
                ),
                showChevron: true,
                onTap: () => onTapIncident(inc),
              ),
          ],
        ),
      ],
    );
  }
}

class AlertsHrBlock extends StatelessWidget {
  const AlertsHrBlock({super.key, required this.shortages, required this.duties, this.onOpenHr});

  final List<TeacherShortageAlert> shortages;
  final List<UncoveredDutyAlert> duties;
  final VoidCallback? onOpenHr;

  @override
  Widget build(BuildContext context) {
    if (shortages.isEmpty && duties.isEmpty) return const SizedBox.shrink();
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: 'Nhân sự & Ca trực (${shortages.length + duties.length})', topPadding: AppSpacing.sm),
        HnGroupedCard(
          children: [
            for (final s in shortages)
              HnGroupedRow(
                title: 'Thiếu GV: ${s.className}',
                subtitle: 'Hiện diện ${s.presentTeachers}/${s.requiredTeachers} GV (thiếu ${s.missingTeachers})',
                icon: Icons.person_off_outlined,
                tintContainer: dBg,
                tintForeground: dFg,
                showChevron: onOpenHr != null,
                onTap: onOpenHr,
              ),
            for (final d in duties)
              HnGroupedRow(
                title: 'Ca trực trống: ${d.shiftType}',
                subtitle: '${d.employeeName} · ${d.time}',
                icon: Icons.schedule_rounded,
                tintContainer: wBg,
                tintForeground: wFg,
                showChevron: onOpenHr != null,
                onTap: onOpenHr,
              ),
          ],
        ),
      ],
    );
  }
}

class AlertsKitchenBlock extends StatelessWidget {
  const AlertsKitchenBlock({
    super.key,
    required this.alerts,
    required this.showCritical,
    required this.showWarning,
    this.onOpenKitchen,
  });

  final PrincipalAlerts alerts;
  final bool showCritical;
  final bool showWarning;
  final VoidCallback? onOpenKitchen;

  @override
  Widget build(BuildContext context) {
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    final rows = <Widget>[
      if (showCritical) ...[
        for (final h in alerts.heldInspections)
          HnGroupedRow(
            title: 'Kiểm thực bị giữ: ${PrincipalApprovalLabels.mealType(h.mealType)}',
            subtitle: 'Ngày ${Formatters.dateKeyDisplay(h.mealDateKey)} · ${h.inspectorName}',
            icon: Icons.gpp_bad_outlined,
            tintContainer: dBg,
            tintForeground: dFg,
            showChevron: onOpenKitchen != null,
            onTap: onOpenKitchen,
          ),
        for (final w in alerts.menuWarnings)
          HnGroupedRow(
            title: 'Cảnh báo dị ứng: ${w.studentName}',
            subtitle: 'Món ${w.dishName} (${w.allergenMatched.isNotEmpty ? w.allergenMatched : w.diseaseMatched})',
            icon: Icons.warning_amber_rounded,
            tintContainer: dBg,
            tintForeground: dFg,
            showChevron: onOpenKitchen != null,
            onTap: onOpenKitchen,
          ),
      ],
      if (showWarning) ...[
        for (final d in alerts.mealDiscrepancies)
          HnGroupedRow(
            title: 'Lệch suất ăn: ${d.className}',
            subtitle: d.message,
            icon: Icons.restaurant_outlined,
            tintContainer: wBg,
            tintForeground: wFg,
            showChevron: onOpenKitchen != null,
            onTap: onOpenKitchen,
          ),
        for (final item in alerts.nearExpiryItems)
          HnGroupedRow(
            title: 'Kho cận/hết hạn: ${item.ingredientName}',
            subtitle: '${item.quantity} ${item.unit} · HSD: ${Formatters.date(item.expiryDate)}',
            icon: Icons.inventory_2_outlined,
            tintContainer: wBg,
            tintForeground: wFg,
            showChevron: onOpenKitchen != null,
            onTap: onOpenKitchen,
          ),
        for (final req in alerts.pendingKitchenRequests)
          HnGroupedRow(
            title: 'Đề xuất bếp chờ duyệt: ${req.title}',
            subtitle: PrincipalApprovalLabels.kitchenRequestType(req.requestType),
            icon: Icons.soup_kitchen_outlined,
            tintContainer: wBg,
            tintForeground: wFg,
            showChevron: onOpenKitchen != null,
            onTap: onOpenKitchen,
          ),
      ],
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: 'Bếp ăn & An toàn thực phẩm (${rows.length})', topPadding: AppSpacing.sm),
        HnGroupedCard(children: rows),
      ],
    );
  }
}

class AlertsPickupBlock extends StatelessWidget {
  const AlertsPickupBlock({super.key, required this.classes, this.onOpenAttendance});

  final List<PickupClassAlert> classes;
  final VoidCallback? onOpenAttendance;

  @override
  Widget build(BuildContext context) {
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: 'Trẻ đang chờ đón tại lớp (${classes.length} lớp)', topPadding: AppSpacing.sm),
        HnGroupedCard(
          children: [
            for (final c in classes)
              HnGroupedRow(
                title: c.className,
                subtitle: 'Đang chờ đón: ${c.atSchool} bé · Đã đón: ${c.pickedUp} · Vắng: ${c.absent}',
                icon: Icons.family_restroom_rounded,
                tintContainer: iBg,
                tintForeground: iFg,
                trailing: AppStatusChip(label: '${c.atSchool} bé', tone: StatusTone.info, dense: true),
                showChevron: onOpenAttendance != null,
                onTap: onOpenAttendance,
              ),
          ],
        ),
      ],
    );
  }
}

class AlertsOverdueBlock extends StatelessWidget {
  const AlertsOverdueBlock({super.key, required this.items, this.onOpenApprovals});

  final List<OverdueAlertItem> items;
  final VoidCallback? onOpenApprovals;

  @override
  Widget build(BuildContext context) {
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: 'Phê duyệt & Nhiệm vụ quá hạn (${items.length})', topPadding: AppSpacing.sm),
        HnGroupedCard(
          children: [
            for (final o in items)
              HnGroupedRow(
                title: '${o.typeLabel}: ${o.title}',
                subtitle: o.dueDate != null
                    ? 'Hạn: ${Formatters.date(o.dueDate)}'
                    : (o.createdAt != null ? 'Tạo lúc: ${Formatters.date(o.createdAt)}' : null),
                icon: Icons.schedule_rounded,
                tintContainer: dBg,
                tintForeground: dFg,
                trailing: AppStatusChip(label: 'Trễ ${o.daysOverdue}n', tone: StatusTone.danger, dense: true),
                showChevron: onOpenApprovals != null,
                onTap: onOpenApprovals,
              ),
          ],
        ),
        if (onOpenApprovals != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerRight,
            child: AppButton(
              label: 'Mở Trung tâm Phê duyệt',
              icon: Icons.fact_check_outlined,
              variant: AppButtonVariant.outlined,
              expand: false,
              onPressed: onOpenApprovals,
            ),
          ),
        ],
      ],
    );
  }
}
