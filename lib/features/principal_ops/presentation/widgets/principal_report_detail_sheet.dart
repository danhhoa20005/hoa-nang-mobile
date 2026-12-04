import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../domain/entities/principal_module_drilldown_entities.dart';
import '../bloc/principal_module_drilldown_bloc.dart';
import 'principal_approval_labels.dart';
import 'principal_kpi_widgets.dart';

/// Mở sheet chi tiết chỉ đọc cho một dòng báo cáo chất lượng lớp / học phí (`PR13`, không xuất file mobile).
Future<void> showPrincipalReportDetailSheet(
  BuildContext context, {
  required String title,
  required List<(String, String)> rows,
  String? subtitle,
  AppStatusChip? badge,
  String? note,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _StaticReportDetailBody(title: title, subtitle: subtitle, badge: badge, rows: rows, note: note),
  );
}

/// Mở sheet duyệt danh sách bản lưu báo cáo định kỳ (`GET /reports` & `GET /reports/:id`, chỉ đọc `PR13`).
Future<void> showPrincipalSavedReportsSheet(
  BuildContext context, {
  required bool isVicePrincipal,
  PrincipalModuleDrilldownBloc? bloc,
}) async {
  final owned = bloc == null;
  final activeBloc = bloc ?? sl<PrincipalModuleDrilldownBloc>();
  activeBloc.add(const SavedReportsLoaded());
  await showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider<PrincipalModuleDrilldownBloc>.value(
      value: activeBloc,
      child: _SavedReportsBody(isVicePrincipal: isVicePrincipal),
    ),
  );
  if (owned) await activeBloc.close();
}

class _StaticReportDetailBody extends StatelessWidget {
  const _StaticReportDetailBody({required this.title, required this.rows, this.subtitle, this.badge, this.note});

  final String title;
  final String? subtitle;
  final AppStatusChip? badge;
  final List<(String, String)> rows;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.82;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      if (subtitle != null && subtitle!.isNotEmpty)
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                  tooltip: l10n.commonClose,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            if (badge != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Align(alignment: Alignment.centerLeft, child: badge),
            ],
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              child: Column(
                children: [for (final (label, val) in rows) PrincipalKeyValueRow(label: label, value: val)],
              ),
            ),
            if (note != null && note!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(note!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ],
        ),
      ),
    );
  }
}

class _SavedReportsBody extends StatefulWidget {
  const _SavedReportsBody({required this.isVicePrincipal});

  final bool isVicePrincipal;

  @override
  State<_SavedReportsBody> createState() => _SavedReportsBodyState();
}

class _SavedReportsBodyState extends State<_SavedReportsBody> {
  SavedReportSummary? _selected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return BlocBuilder<PrincipalModuleDrilldownBloc, PrincipalModuleDrilldownState>(
      builder: (context, state) {
        final bloc = context.read<PrincipalModuleDrilldownBloc>();
        final visibleReports = state.savedReports
            .where((r) {
              if (widget.isVicePrincipal && (r.reportType == 'finance' || r.reportType == 'hr')) return false;
              return true;
            })
            .toList(growable: false);

        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.xs, AppSpacing.xs),
                child: Row(
                  children: [
                    if (_selected != null)
                      IconButton(
                        constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                        tooltip: l10n.prinBackToListTooltip,
                        onPressed: () => setState(() => _selected = null),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                    Expanded(
                      child: Text(
                        _selected == null
                            ? l10n.prinSavedReportsSheetTitle
                            : '${PrincipalApprovalLabels.reportType(_selected!.reportType)} · ${_selected!.periodValue}',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                      tooltip: l10n.commonClose,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: _selected != null
                    ? AsyncContent(
                        status: state.detailStatus,
                        failure: state.detailFailure,
                        onRetry: () => bloc.add(SavedReportDetailLoaded(_selected!.id)),
                        builder: (context) => _SavedReportDetailContent(detail: state.savedReportDetail),
                      )
                    : AsyncContent(
                        status: state.status,
                        failure: state.failure,
                        emptyTitle: l10n.prinSavedReportsEmptyTitle,
                        emptyMessage: l10n.prinSavedReportsEmptyMsg,
                        onRetry: () => bloc.add(const SavedReportsLoaded()),
                        builder: (context) => SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
                          child: visibleReports.isEmpty
                              ? PrincipalEmptyQueueCard(message: l10n.prinNoSavedReportsInScope)
                              : HnGroupedCard(
                                  children: [
                                    for (final rep in visibleReports)
                                      HnGroupedRow(
                                        title:
                                            '${PrincipalApprovalLabels.reportType(rep.reportType)} · ${rep.periodValue}',
                                        subtitle:
                                            '${l10n.prinGeneratedByPrefix(rep.generatedByName)}'
                                            '${rep.generatedAt != null ? ' · ${Formatters.dateTime(rep.generatedAt)}' : ''}',
                                        icon: Icons.description_outlined,
                                        trailing: AppStatusChip(
                                          label: rep.status == 'published'
                                              ? l10n.prinStatusPublished
                                              : l10n.prinStatusDraft,
                                          tone: rep.status == 'published' ? StatusTone.success : StatusTone.neutral,
                                          dense: true,
                                        ),
                                        showChevron: true,
                                        onTap: () {
                                          setState(() => _selected = rep);
                                          bloc.add(SavedReportDetailLoaded(rep.id));
                                        },
                                      ),
                                  ],
                                ),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SavedReportDetailContent extends StatelessWidget {
  const _SavedReportDetailContent({this.detail});

  final SavedReportDetail? detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (detail == null) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: PrincipalEmptyQueueCard(message: l10n.prinNoSavedReportDetail),
      );
    }
    final summary = detail!.summary;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              children: [
                PrincipalKeyValueRow(
                  label: l10n.prinFieldReportType,
                  value: PrincipalApprovalLabels.reportType(summary.reportType),
                ),
                PrincipalKeyValueRow(label: l10n.prinFieldReportPeriod, value: summary.periodValue),
                PrincipalKeyValueRow(label: l10n.prinFieldGeneratedBy, value: summary.generatedByName),
                if (summary.generatedAt != null)
                  PrincipalKeyValueRow(label: l10n.prinFieldSavedAt, value: Formatters.dateTime(summary.generatedAt)),
                if (summary.note.isNotEmpty) PrincipalKeyValueRow(label: l10n.commonNote, value: summary.note),
              ],
            ),
          ),
          if (detail!.metrics.isNotEmpty) ...[
            AppSectionHeader(title: l10n.prinSavedReportMetricsHeader, topPadding: AppSpacing.md),
            AppCard(
              child: Column(
                children: [
                  for (final entry in detail!.metrics.entries)
                    PrincipalKeyValueRow(label: entry.key, value: entry.value),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
