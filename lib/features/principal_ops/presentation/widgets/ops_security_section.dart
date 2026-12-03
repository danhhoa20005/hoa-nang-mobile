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
import 'principal_incident_detail_sheet.dart';
import 'principal_kpi_widgets.dart';

enum _IncidentStatusFilter { open, closed, all }

/// Mục An ninh cổng & Sự cố trong tab Điều hành trường (`/principal/operations`, `PR04` & `PR07`).
class OpsSecuritySection extends StatefulWidget {
  const OpsSecuritySection({
    super.key,
    required this.busy,
    this.dashboard,
    required this.incidents,
    this.activeEmergency,
    required this.onAcknowledgeIncident,
    required this.onCloseIncident,
    required this.onResolveEmergency,
    this.onIncidentMutated,
  });

  final bool busy;
  final GuardLiveDashboard? dashboard;
  final List<SecurityIncidentItem> incidents;
  final EmergencyModeInfo? activeEmergency;
  final ValueChanged<SecurityIncidentItem> onAcknowledgeIncident;
  final ValueChanged<SecurityIncidentItem> onCloseIncident;
  final ValueChanged<EmergencyModeInfo> onResolveEmergency;
  final VoidCallback? onIncidentMutated;

  @override
  State<OpsSecuritySection> createState() => _OpsSecuritySectionState();
}

class _OpsSecuritySectionState extends State<OpsSecuritySection> {
  _IncidentStatusFilter _filter = _IncidentStatusFilter.open;

  List<SecurityIncidentItem> get _filteredIncidents => switch (_filter) {
    _IncidentStatusFilter.open => widget.incidents.where((i) => i.status != 'closed').toList(growable: false),
    _IncidentStatusFilter.closed => widget.incidents.where((i) => i.status == 'closed').toList(growable: false),
    _IncidentStatusFilter.all => widget.incidents,
  };

  Future<void> _openDetail(SecurityIncidentItem item) async {
    final mutated = await showPrincipalIncidentDetailSheet(context, incident: item);
    if (mutated) widget.onIncidentMutated?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final openIncidents = widget.incidents.where((i) => i.status != 'closed').toList(growable: false);
    final closedCount = widget.incidents.length - openIncidents.length;
    final visible = _filteredIncidents;
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);
    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.activeEmergency != null && widget.activeEmergency!.isActive) ...[
          EmergencyActiveBanner(
            emergency: widget.activeEmergency!,
            busy: widget.busy,
            onResolve: () => widget.onResolveEmergency(widget.activeEmergency!),
          ),
          const SizedBox(height: AppSpacing.sm),
        ] else if (openIncidents.isNotEmpty) ...[
          LucianInlineAlert(
            tone: openIncidents.any((e) => e.severity == 'emergency')
                ? LucianAlertTone.danger
                : LucianAlertTone.warning,
            icon: Icons.shield_outlined,
            title: 'Có ${openIncidents.length} sự cố an ninh cổng chưa đóng',
            message: 'Chạm vào sự cố để xem đầy đủ diễn biến, ghi chỉ đạo quản lý hoặc đóng sự cố.',
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (widget.dashboard != null) ...[
          AppSectionHeader(
            title: 'Trực cổng trực tiếp (${Formatters.dateKeyDisplay(widget.dashboard!.date)})',
            topPadding: AppSpacing.xs,
          ),
          PrincipalKpiGrid(
            items: [
              PrincipalKpiData(
                label: 'Học sinh qua cổng',
                value: '${widget.dashboard!.arrived}/${widget.dashboard!.enrolled}',
                subtitle: 'Đang trong trường: ${widget.dashboard!.remaining} · Đã về: ${widget.dashboard!.departed}',
                icon: Icons.door_front_door_rounded,
                tone: StatusTone.primary,
              ),
              PrincipalKpiData(
                label: 'Lịch đón trả',
                value: '${widget.dashboard!.pickupCompleted} xong',
                subtitle: 'Đang chờ đón: ${widget.dashboard!.pickupPending}',
                icon: Icons.family_restroom_rounded,
                tone: StatusTone.info,
              ),
              PrincipalKpiData(
                label: 'Khách trong trường',
                value: '${widget.dashboard!.visitorsInside}',
                icon: Icons.badge_outlined,
                tone: StatusTone.neutral,
              ),
              PrincipalKpiData(
                label: 'Sự cố đang mở',
                value: '${widget.dashboard!.openIncidents}',
                icon: Icons.shield_outlined,
                tone: widget.dashboard!.openIncidents > 0 ? StatusTone.danger : StatusTone.success,
              ),
            ],
          ),
        ],
        AppSectionHeader(title: 'Sự cố an ninh cổng (${visible.length})', topPadding: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            AppFilterChip(
              label: 'Đang mở',
              count: openIncidents.length,
              selected: _filter == _IncidentStatusFilter.open,
              onSelected: (_) => setState(() => _filter = _IncidentStatusFilter.open),
            ),
            AppFilterChip(
              label: 'Đã đóng',
              count: closedCount,
              selected: _filter == _IncidentStatusFilter.closed,
              onSelected: (_) => setState(() => _filter = _IncidentStatusFilter.closed),
            ),
            AppFilterChip(
              label: 'Tất cả',
              count: widget.incidents.length,
              selected: _filter == _IncidentStatusFilter.all,
              onSelected: (_) => setState(() => _filter = _IncidentStatusFilter.all),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        if (visible.isEmpty)
          PrincipalEmptyQueueCard(
            message: _filter == _IncidentStatusFilter.closed
                ? 'Chưa có sự cố an ninh đã đóng trong danh sách.'
                : 'Hiện không có sự cố an ninh nào đang mở.',
          )
        else
          HnGroupedCard(
            children: [
              for (final item in visible)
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
                        tintContainer: item.status == 'closed' ? sBg : (item.severity == 'emergency' ? dBg : wBg),
                        tintForeground: item.status == 'closed' ? sFg : (item.severity == 'emergency' ? dFg : wFg),
                        trailing: _severityChip(item.severity),
                        showChevron: true,
                        onTap: () => _openDetail(item),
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
                          if (item.managementNotes.isNotEmpty)
                            AppStatusChip(
                              label: '${item.managementNotes.length} chỉ đạo',
                              tone: StatusTone.primary,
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
                          AppButton(
                            label: 'Xem & Chỉ đạo',
                            icon: Icons.visibility_outlined,
                            variant: AppButtonVariant.outlined,
                            expand: false,
                            onPressed: () => _openDetail(item),
                          ),
                          if (item.needsAcknowledgement)
                            AppButton(
                              label: 'Tiếp nhận cảnh báo',
                              icon: Icons.check_circle_outline_rounded,
                              variant: AppButtonVariant.tonal,
                              expand: false,
                              onPressed: widget.busy ? null : () => widget.onAcknowledgeIncident(item),
                            ),
                          if (item.status != 'closed')
                            AppButton(
                              label: 'Đóng sự cố',
                              icon: Icons.task_alt_rounded,
                              variant: AppButtonVariant.outlined,
                              expand: false,
                              onPressed: (widget.busy || !item.canClose) ? null : () => widget.onCloseIncident(item),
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
