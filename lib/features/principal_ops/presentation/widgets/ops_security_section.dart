import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../l10n/gen/app_localizations.dart';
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
    final l10n = context.l10n;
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
            title: l10n.prinOpenIncidentsBannerTitle(openIncidents.length),
            message: l10n.prinOpenIncidentsBannerMsg,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (widget.dashboard != null) ...[
          AppSectionHeader(
            title: l10n.prinLiveGateHeader(Formatters.dateKeyDisplay(widget.dashboard!.date)),
            topPadding: AppSpacing.xs,
          ),
          PrincipalKpiGrid(
            items: [
              PrincipalKpiData(
                label: l10n.prinKpiGateStudents,
                value: '${widget.dashboard!.arrived}/${widget.dashboard!.enrolled}',
                subtitle: l10n.prinGateRemainingDeparted(widget.dashboard!.remaining, widget.dashboard!.departed),
                icon: Icons.door_front_door_rounded,
                tone: StatusTone.primary,
              ),
              PrincipalKpiData(
                label: l10n.prinKpiPickupSchedule,
                value: l10n.prinCompletedCountShort(widget.dashboard!.pickupCompleted),
                subtitle: l10n.prinWaitingPickupCount(widget.dashboard!.pickupPending),
                icon: Icons.family_restroom_rounded,
                tone: StatusTone.info,
              ),
              PrincipalKpiData(
                label: l10n.prinKpiVisitorsInside,
                value: '${widget.dashboard!.visitorsInside}',
                icon: Icons.badge_outlined,
                tone: StatusTone.neutral,
              ),
              PrincipalKpiData(
                label: l10n.prinKpiOpenIncidents,
                value: '${widget.dashboard!.openIncidents}',
                icon: Icons.shield_outlined,
                tone: widget.dashboard!.openIncidents > 0 ? StatusTone.danger : StatusTone.success,
              ),
            ],
          ),
        ],
        AppSectionHeader(title: l10n.prinGateIncidentsHeader(visible.length), topPadding: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            AppFilterChip(
              label: l10n.prinPeriodOpenChip,
              count: openIncidents.length,
              selected: _filter == _IncidentStatusFilter.open,
              onSelected: (_) => setState(() => _filter = _IncidentStatusFilter.open),
            ),
            AppFilterChip(
              label: l10n.prinStatusClosed,
              count: closedCount,
              selected: _filter == _IncidentStatusFilter.closed,
              onSelected: (_) => setState(() => _filter = _IncidentStatusFilter.closed),
            ),
            AppFilterChip(
              label: l10n.prinFilterAll,
              count: widget.incidents.length,
              selected: _filter == _IncidentStatusFilter.all,
              onSelected: (_) => setState(() => _filter = _IncidentStatusFilter.all),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        if (visible.isEmpty)
          PrincipalEmptyQueueCard(
            message: _filter == _IncidentStatusFilter.closed ? l10n.prinNoClosedIncidents : l10n.prinNoOpenIncidents,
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
                        subtitle: l10n.prinReportedByDate(
                          item.reportedByName,
                          Formatters.dateKeyDisplay(item.incidentDate),
                        ),
                        icon: Icons.report_problem_outlined,
                        tintContainer: item.status == 'closed' ? sBg : (item.severity == 'emergency' ? dBg : wBg),
                        tintForeground: item.status == 'closed' ? sFg : (item.severity == 'emergency' ? dFg : wFg),
                        trailing: _severityChip(l10n, item.severity),
                        showChevron: true,
                        onTap: () => _openDetail(item),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xxs,
                        children: [
                          _statusChip(item.status),
                          if (item.acknowledgedByName.isNotEmpty)
                            AppStatusChip(
                              label: l10n.prinAcknowledgedByChip(item.acknowledgedByName),
                              tone: StatusTone.info,
                              dense: true,
                            ),
                          if (item.managementNotes.isNotEmpty)
                            AppStatusChip(
                              label: l10n.prinDirectivesCountChip(item.managementNotes.length),
                              tone: StatusTone.primary,
                              dense: true,
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(item.description, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          AppButton(
                            label: l10n.prinViewAndInstructBtn,
                            icon: Icons.visibility_outlined,
                            variant: AppButtonVariant.outlined,
                            expand: false,
                            onPressed: () => _openDetail(item),
                          ),
                          if (item.needsAcknowledgement)
                            AppButton(
                              label: l10n.prinAcknowledgeAlertBtn,
                              icon: Icons.check_circle_outline_rounded,
                              variant: AppButtonVariant.tonal,
                              expand: false,
                              onPressed: widget.busy ? null : () => widget.onAcknowledgeIncident(item),
                            ),
                          if (item.status != 'closed')
                            AppButton(
                              label: l10n.prinCloseIncidentBtn,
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

  static AppStatusChip _severityChip(AppLocalizations l10n, String severity) => switch (severity) {
    'emergency' => AppStatusChip(label: l10n.prinPriorityUrgent, tone: StatusTone.danger, dense: true),
    'serious' => AppStatusChip(label: l10n.prinSeveritySerious, tone: StatusTone.warning, dense: true),
    _ => AppStatusChip(label: l10n.prinSeverityNormal, tone: StatusTone.neutral, dense: true),
  };

  static AppStatusChip _statusChip(String status) {
    final (label, tone) = PrincipalApprovalLabels.securityIncidentStatus(status);
    return AppStatusChip(label: label, tone: tone, dense: true);
  }
}
