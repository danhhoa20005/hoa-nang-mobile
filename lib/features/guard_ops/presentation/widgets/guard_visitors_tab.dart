import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../domain/entities/guard_logs_entities.dart';
import '../bloc/guard_logs_bloc.dart';
import 'guard_logs_sheets.dart';

/// Phân đoạn 1 của Tab 3: Sổ khách ra vào trường (`GET/POST /guard/visitors`, `PATCH .../check-out`).
class GuardVisitorsTab extends StatefulWidget {
  const GuardVisitorsTab({super.key, required this.state, required this.isToday});

  final GuardLogsState state;
  final bool isToday;

  @override
  State<GuardVisitorsTab> createState() => _GuardVisitorsTabState();
}

class _GuardVisitorsTabState extends State<GuardVisitorsTab> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<GuardLogsBloc>();
    final state = widget.state;
    final filtered = state.visitors
        .where((v) {
          if (_filter == 'inside') return v.isInside;
          if (_filter == 'checked_out') return v.isCheckedOut;
          return true;
        })
        .toList(growable: false);

    final sem = context.semantic;
    final checkedOutCount = state.visitors.where((v) => v.isCheckedOut).length;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
      children: [
        HnStatStrip(
          items: [
            HnStatItem(
              label: 'Tổng khách',
              value: '${state.visitors.length}',
              accentColor: Theme.of(context).colorScheme.primary,
            ),
            HnStatItem(label: 'Trong trường', value: '${state.visitorsInsideCount}', accentColor: sem.info),
            HnStatItem(label: 'Đã rời', value: '$checkedOutCount', accentColor: sem.success),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (widget.isToday) ...[
          AppButton(
            label: 'Ghi nhận khách vào',
            icon: Icons.person_add_alt_1_rounded,
            loading: state.isSubmitting,
            onPressed: state.isSubmitting ? null : () => showGuardCreateVisitorSheet(context, bloc: bloc),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            AppFilterChip(
              label: 'Tất cả',
              count: state.visitors.length,
              selected: _filter == 'all',
              onSelected: (_) => setState(() => _filter = 'all'),
            ),
            AppFilterChip(
              label: 'Đang trong trường',
              count: state.visitorsInsideCount,
              selected: _filter == 'inside',
              onSelected: (_) => setState(() => _filter = 'inside'),
            ),
            AppFilterChip(
              label: 'Đã rời trường',
              count: state.visitors.where((v) => v.isCheckedOut).length,
              selected: _filter == 'checked_out',
              onSelected: (_) => setState(() => _filter = 'checked_out'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (filtered.isEmpty && _filter != 'all')
          AppFilterEmptyState(
            title: 'Không có lượt khách phù hợp bộ lọc',
            message: 'Chưa có lượt khách nào ở trạng thái đang chọn.',
            clearLabel: 'Xóa bộ lọc',
            onClearFilter: () => setState(() => _filter = 'all'),
          )
        else if (filtered.isEmpty)
          const AppCard(child: Text('Chưa có lượt khách ra vào nào trong ngày.'))
        else
          for (final visitor in filtered) ...[
            _VisitorCard(
              visitor: visitor,
              busy: state.isSubmitting,
              onCheckout: () async {
                final ok = await showAppConfirmDialog(
                  context,
                  title: 'Xác nhận khách rời trường',
                  message: 'Ghi nhận khách ${visitor.fullName} đã rời khỏi trường?',
                  confirmLabel: 'Khách rời trường',
                  icon: Icons.logout_rounded,
                );
                if (ok && context.mounted) {
                  bloc.add(GuardVisitorCheckedOut(visitor.id));
                }
              },
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }
}

class _VisitorCard extends StatelessWidget {
  const _VisitorCard({required this.visitor, required this.busy, required this.onCheckout});

  final GuardVisitor visitor;
  final bool busy;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(visitor.fullName, style: theme.textTheme.titleSmall),
            subtitle: Text(
              'Gặp: ${visitor.hostName}${visitor.organization.isEmpty ? '' : ' · ${visitor.organization}'}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(
              label: visitor.isInside ? 'Đang trong trường' : 'Đã rời trường',
              tone: visitor.isInside ? StatusTone.info : StatusTone.success,
              dense: true,
            ),
          ),
          const SizedBox(height: 6),
          Text(visitor.purpose, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 4),
          Text(
            [
              'Vào ${Formatters.time(visitor.checkInAt)}',
              if (visitor.checkOutAt != null) 'Ra ${Formatters.time(visitor.checkOutAt)}',
              if (visitor.allowedArea.isNotEmpty) visitor.allowedArea,
              if (visitor.identityLast4.isNotEmpty) 'CCCD ***${visitor.identityLast4}',
              if (visitor.vehiclePlate.isNotEmpty) visitor.vehiclePlate,
              if (visitor.badgeNumber.isNotEmpty) 'Thẻ ${visitor.badgeNumber}',
            ].join(' · '),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          if (visitor.isInside) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Khách rời trường',
              icon: Icons.logout_rounded,
              variant: AppButtonVariant.outlined,
              loading: busy,
              onPressed: busy ? null : onCheckout,
            ),
          ],
        ],
      ),
    );
  }
}
