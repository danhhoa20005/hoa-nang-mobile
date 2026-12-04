import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../domain/entities/principal_module_drilldown_entities.dart';
import '../bloc/principal_directives_history_bloc.dart';
import 'principal_approval_labels.dart';
import 'principal_kpi_widgets.dart';

/// Danh sách chỉ đạo nội bộ đã phát hành (`GET /hr/internal`) & biên nhận đọc (`.../receipts`, `PR15`).
class InternalDirectiveHistoryView extends StatefulWidget {
  const InternalDirectiveHistoryView({super.key});

  @override
  State<InternalDirectiveHistoryView> createState() => _InternalDirectiveHistoryViewState();
}

class _InternalDirectiveHistoryViewState extends State<InternalDirectiveHistoryView> {
  SentInternalDirective? _selected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sem = context.semantic;

    return BlocBuilder<PrincipalDirectivesHistoryBloc, PrincipalDirectivesHistoryState>(
      builder: (context, state) {
        final bloc = context.read<PrincipalDirectivesHistoryBloc>();

        if (_selected != null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                    tooltip: l10n.prinBackToSentList,
                    onPressed: () => setState(() => _selected = null),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  Expanded(
                    child: AppReadableText(
                      _selected!.title,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                      preferSingleLine: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              AsyncContent(
                status: state.receiptsStatus,
                failure: state.receiptsFailure,
                onRetry: () => bloc.add(DirectiveReceiptsLoaded(_selected!.id)),
                builder: (context) {
                  final rep = state.receipts;
                  if (rep == null) {
                    return PrincipalEmptyQueueCard(message: l10n.prinNoReceiptData);
                  }
                  final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);
                  final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HnStatStrip(
                        items: [
                          HnStatItem(
                            label: l10n.prinReadLabel,
                            value: '${rep.readCount}/${rep.total}',
                            accentColor: sem.success,
                          ),
                          HnStatItem(label: l10n.commonUnread, value: '${rep.unreadCount}', accentColor: sem.warning),
                          HnStatItem(
                            label: l10n.prinReadRateLabel,
                            value: '${rep.readPercent}%',
                            accentColor: sem.info,
                          ),
                        ],
                      ),
                      AppSectionHeader(
                        title: l10n.prinRecipientsListHeader(rep.recipients.length),
                        topPadding: AppSpacing.md,
                      ),
                      if (rep.recipients.isEmpty)
                        PrincipalEmptyQueueCard(message: l10n.prinNoRecipientsForNotice)
                      else
                        HnGroupedCard(
                          children: [
                            for (final r in rep.recipients)
                              HnGroupedRow(
                                title: r.fullName,
                                subtitle: r.readAt != null
                                    ? l10n.prinRoleReadAt(
                                        PrincipalApprovalLabels.roleLabel(r.role),
                                        Formatters.dateTime(r.readAt),
                                      )
                                    : PrincipalApprovalLabels.roleLabel(r.role),
                                icon: r.isRead ? Icons.mark_email_read_outlined : Icons.mark_email_unread_outlined,
                                tintContainer: r.isRead ? sBg : wBg,
                                tintForeground: r.isRead ? sFg : wFg,
                                trailing: AppStatusChip(
                                  label: r.isRead ? l10n.prinReadLabel : l10n.commonUnread,
                                  tone: r.isRead ? StatusTone.success : StatusTone.warning,
                                  dense: true,
                                ),
                              ),
                          ],
                        ),
                    ],
                  );
                },
              ),
            ],
          );
        }

        return AsyncContent(
          status: state.status,
          failure: state.failure,
          emptyTitle: l10n.prinNoDirectivesSentTitle,
          emptyMessage: l10n.prinNoDirectivesSentMsg,
          onRetry: () => bloc.add(const SentDirectivesLoaded()),
          builder: (context) => HnGroupedCard(
            children: [
              for (final item in state.directives) ...[
                _SentDirectiveRow(
                  item: item,
                  onTap: () {
                    setState(() => _selected = item);
                    bloc.add(DirectiveReceiptsLoaded(item.id));
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SentDirectiveRow extends StatelessWidget {
  const _SentDirectiveRow({required this.item, required this.onTap});

  final SentInternalDirective item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (prioLabel, prioTone) = PrincipalApprovalLabels.priorityBadge(item.priority);
    final (bg, fg) = AppStatusChip.toneColors(context, prioTone);
    final rolesText = item.targetRoles.map(PrincipalApprovalLabels.roleLabel).join(', ');
    final subtitleParts = [
      PrincipalApprovalLabels.directiveCategory(item.category),
      if (item.recipientCount > 0) l10n.prinRecipientCount(item.recipientCount),
      if (rolesText.isNotEmpty) rolesText,
      if (item.createdAt != null) Formatters.dateTime(item.createdAt),
    ];

    return HnGroupedRow(
      title: item.title,
      subtitle: subtitleParts.join(' · '),
      icon: Icons.campaign_outlined,
      tintContainer: bg,
      tintForeground: fg,
      trailing: AppStatusChip(label: prioLabel, tone: prioTone, dense: true),
      showChevron: true,
      onTap: onTap,
    );
  }
}
