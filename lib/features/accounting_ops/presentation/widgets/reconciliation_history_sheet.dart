import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/cashbook_audit_entities.dart';
import 'accounting_shared_widgets.dart';

/// Bottom sheet hiển thị đầy đủ lịch sử các phiên bản đối soát cuối ngày (`daily[].reconciliation.history`).
Future<void> showReconciliationHistorySheet(
  BuildContext context, {
  required CashbookDaySummary day,
  required List<DailyReconciliationHistoryEntry> history,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      final semantic = ctx.semantic;
      return Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xl),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Lịch sử đối soát ngày ${Formatters.dateKeyDisplay(day.workDate)}',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(
                '${history.length} phiên bản kiểm quỹ đã lưu (đối chiếu thủ công với sao kê)',
                style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final h in history.reversed) ...[
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppCardHeader(
                        title: Text('Phiên bản #${h.revision}', style: theme.textTheme.titleSmall),
                        subtitle: Text(
                          '${h.changedByName} · ${Formatters.dateTime(h.changedAt)}',
                          style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                        ),
                        trailing: AppStatusChip(dense: true, label: h.evidenceReference, tone: StatusTone.info),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      MoneyRow(
                        label: 'Thực tế (Thu / Chi)',
                        value: '${Formatters.money(h.actual.totalIn)} / ${Formatters.money(h.actual.totalOut)}',
                      ),
                      MoneyRow(
                        label: 'Sổ sách (Thu / Chi)',
                        value:
                            '${Formatters.money(h.bookSnapshot.totalIn)} / ${Formatters.money(h.bookSnapshot.totalOut)}',
                      ),
                      if (h.changeReason.isNotEmpty)
                        Text('Lý do sửa: ${h.changeReason}', style: theme.textTheme.bodySmall),
                      if (h.note.isNotEmpty)
                        Text('Ghi chú: ${h.note}', style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted)),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
            ],
          ),
        ),
      );
    },
  );
}
