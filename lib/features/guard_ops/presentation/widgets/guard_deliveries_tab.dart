import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../domain/entities/guard_logs_entities.dart';
import '../bloc/guard_logs_bloc.dart';
import 'guard_logs_sheets.dart';

/// Phân đoạn 2 của Tab 3 (**G05** + **G06**): Đơn mua hàng chờ giao, sổ xe giao hàng nhà cung cấp
/// kèm tìm kiếm, lọc trạng thái và mở chi tiết **G06** khi chạm thẻ.
class GuardDeliveriesTab extends StatefulWidget {
  const GuardDeliveriesTab({super.key, required this.state, required this.isToday});

  final GuardLogsState state;
  final bool isToday;

  @override
  State<GuardDeliveriesTab> createState() => _GuardDeliveriesTabState();
}

class _GuardDeliveriesTabState extends State<GuardDeliveriesTab> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _filter = 'all';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchCtrl.clear();
    setState(() {
      _query = '';
      _filter = 'all';
    });
  }

  bool _matchesQuery(GuardSupplierDelivery d, String needle) {
    if (needle.isEmpty) return true;
    return d.supplierName.toLowerCase().contains(needle) ||
        d.driverName.toLowerCase().contains(needle) ||
        d.orderCode.toLowerCase().contains(needle) ||
        d.phone.toLowerCase().contains(needle) ||
        d.recipientName.toLowerCase().contains(needle) ||
        d.vehiclePlate.toLowerCase().contains(needle) ||
        d.itemsDescription.toLowerCase().contains(needle);
  }

  Future<void> _confirmCheckout(BuildContext context, GuardLogsBloc bloc, GuardSupplierDelivery delivery) async {
    final ok = await showAppConfirmDialog(
      context,
      title: 'Xác nhận xe giao hàng rời trường',
      message: 'Ghi nhận xe giao hàng của ${delivery.supplierName} đã rời khỏi cổng trường?',
      confirmLabel: 'Xe giao hàng ra',
      icon: Icons.logout_rounded,
    );
    if (ok && context.mounted) {
      bloc.add(GuardDeliveryCheckedOut(delivery.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<GuardLogsBloc>();
    final theme = Theme.of(context);
    final state = widget.state;
    final sem = context.semantic;
    final needle = _query.trim().toLowerCase();
    final completedCount = state.deliveries.where((d) => !d.isInside).length;
    final filtered = state.deliveries
        .where((d) {
          if (_filter == 'inside' && !d.isInside) return false;
          if (_filter == 'completed' && d.isInside) return false;
          return _matchesQuery(d, needle);
        })
        .toList(growable: false);
    final hasActiveFilter = _filter != 'all' || needle.isNotEmpty;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
      children: [
        HnStatStrip(
          items: [
            HnStatItem(label: 'PO chờ giao', value: '${state.expectedOrders.length}', accentColor: sem.info),
            HnStatItem(
              label: 'Xe hôm nay',
              value: '${state.deliveries.length}',
              accentColor: theme.colorScheme.primary,
            ),
            HnStatItem(
              label: 'Đang giao',
              value: '${state.deliveriesInsideCount}',
              accentColor: state.deliveriesInsideCount > 0 ? sem.warning : sem.success,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (widget.isToday) ...[
          AppButton(
            label: 'Ghi nhận xe giao hàng vào',
            icon: Icons.local_shipping_outlined,
            loading: state.isSubmitting,
            onPressed: state.isSubmitting
                ? null
                : () => showGuardCreateDeliverySheet(context, bloc: bloc, expectedOrders: state.expectedOrders),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (state.expectedOrders.isNotEmpty) ...[
          AppSectionHeader(title: 'Đơn PO đã duyệt chờ giao (${state.expectedOrders.length})'),
          for (final po in state.expectedOrders) ...[
            _ExpectedOrderCard(
              order: po,
              isToday: widget.isToday,
              busy: state.isSubmitting,
              onReceive: () => showGuardCreateDeliverySheet(
                context,
                bloc: bloc,
                expectedOrders: state.expectedOrders,
                initialOrder: po,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
        ],
        AppSectionHeader(
          title: 'Sổ xe giao hàng (${state.deliveries.length} · ${state.deliveriesInsideCount} đang giao)',
        ),
        AppSearchBar(
          controller: _searchCtrl,
          hint: 'Tìm nhà cung cấp, tài xế, mã PO, SĐT, người nhận, biển số...',
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            AppFilterChip(
              label: 'Tất cả',
              count: state.deliveries.length,
              selected: _filter == 'all',
              onSelected: (_) => setState(() => _filter = 'all'),
            ),
            AppFilterChip(
              label: 'Đang giao',
              count: state.deliveriesInsideCount,
              selected: _filter == 'inside',
              onSelected: (_) => setState(() => _filter = 'inside'),
            ),
            AppFilterChip(
              label: 'Đã rời cổng',
              count: completedCount,
              selected: _filter == 'completed',
              onSelected: (_) => setState(() => _filter = 'completed'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (filtered.isEmpty && hasActiveFilter)
          AppFilterEmptyState(
            title: 'Không có lượt giao hàng phù hợp',
            message: 'Thử từ khóa khác hoặc xóa bộ lọc để xem toàn bộ sổ giao hàng.',
            clearLabel: 'Xóa bộ lọc',
            onClearFilter: _clearFilters,
          )
        else if (filtered.isEmpty)
          const AppCard(child: Text('Chưa có lượt xe giao hàng nhà cung cấp nào trong ngày.'))
        else
          for (final delivery in filtered) ...[
            _DeliveryCard(
              delivery: delivery,
              busy: state.isSubmitting,
              onOpenDetail: () => showGuardDeliveryDetailSheet(
                context,
                delivery: delivery,
                busy: state.isSubmitting,
                onCheckout: delivery.isInside ? () => _confirmCheckout(context, bloc, delivery) : null,
              ),
              onCheckout: () => _confirmCheckout(context, bloc, delivery),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }
}

class _ExpectedOrderCard extends StatelessWidget {
  const _ExpectedOrderCard({required this.order, required this.isToday, required this.busy, required this.onReceive});

  final GuardExpectedOrder order;
  final bool isToday;
  final bool busy;
  final VoidCallback onReceive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text('${order.orderCode} · ${order.supplierName}', style: theme.textTheme.titleSmall),
            subtitle: order.itemsSummary.isEmpty
                ? null
                : Text(
                    order.itemsSummary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
            trailing: order.expectedDelivery == null
                ? null
                : AppStatusChip(label: Formatters.date(order.expectedDelivery), tone: StatusTone.info, dense: true),
          ),
          if (isToday) ...[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: 'Tiếp nhận xe theo PO này',
              icon: Icons.add_task_rounded,
              variant: AppButtonVariant.outlined,
              loading: busy,
              onPressed: busy ? null : onReceive,
            ),
          ],
        ],
      ),
    );
  }
}

class _DeliveryCard extends StatelessWidget {
  const _DeliveryCard({
    required this.delivery,
    required this.busy,
    required this.onOpenDetail,
    required this.onCheckout,
  });

  final GuardSupplierDelivery delivery;
  final bool busy;
  final VoidCallback onOpenDetail;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onOpenDetail,
      semanticLabel: 'Chi tiết giao hàng ${delivery.supplierName}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(delivery.supplierName, style: theme.textTheme.titleSmall),
            subtitle: Text(
              'Tài xế: ${delivery.driverName}'
              '${delivery.vehiclePlate.isEmpty ? '' : ' · ${delivery.vehiclePlate}'}'
              ' · Nhận: ${delivery.recipientName}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(
              label: delivery.isInside ? 'Đang giao' : 'Đã rời cổng',
              tone: delivery.isInside ? StatusTone.warning : StatusTone.success,
              dense: true,
            ),
          ),
          const SizedBox(height: 6),
          Text(delivery.itemsDescription, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 4),
          Text(
            [
              if (delivery.orderCode.isNotEmpty) 'PO: ${delivery.orderCode}',
              'Vào ${Formatters.time(delivery.checkInAt)}',
              if (delivery.checkOutAt != null) 'Ra ${Formatters.time(delivery.checkOutAt)}',
            ].join(' · '),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          if (delivery.isInside) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Xe giao hàng ra',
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
