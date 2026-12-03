import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../domain/entities/guard_logs_entities.dart';
import '../bloc/guard_logs_bloc.dart';
import 'guard_logs_sheets.dart';

/// Phân đoạn 2 của Tab 3: Đơn mua hàng chờ giao (`GET /guard/deliveries/expected-orders`),
/// sổ xe giao hàng nhà cung cấp (`GET/POST /guard/deliveries`) và xác nhận xe ra cổng.
class GuardDeliveriesTab extends StatelessWidget {
  const GuardDeliveriesTab({super.key, required this.state, required this.isToday});

  final GuardLogsState state;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<GuardLogsBloc>();
    final theme = Theme.of(context);

    final sem = context.semantic;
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
        if (isToday) ...[
          AppButton(
            label: 'Ghi nhận xe giao hàng vào',
            icon: Icons.local_shipping_outlined,
            loading: state.isSubmitting,
            onPressed: state.isSubmitting
                ? null
                : () => showGuardCreateDeliverySheet(context, bloc: bloc, expectedOrders: state.expectedOrders),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (state.expectedOrders.isNotEmpty) ...[
          AppSectionHeader(title: 'Đơn PO đã duyệt chờ giao (${state.expectedOrders.length})'),
          for (final po in state.expectedOrders) ...[
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppCardHeader(
                    title: Text('${po.orderCode} · ${po.supplierName}', style: theme.textTheme.titleSmall),
                    subtitle: po.itemsSummary.isEmpty
                        ? null
                        : Text(
                            po.itemsSummary,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                    trailing: po.expectedDelivery == null
                        ? null
                        : AppStatusChip(
                            label: Formatters.date(po.expectedDelivery),
                            tone: StatusTone.info,
                            dense: true,
                          ),
                  ),
                  if (isToday) ...[
                    const SizedBox(height: AppSpacing.xs),
                    AppButton(
                      label: 'Tiếp nhận xe theo PO này',
                      icon: Icons.add_task_rounded,
                      variant: AppButtonVariant.outlined,
                      loading: state.isSubmitting,
                      onPressed: state.isSubmitting
                          ? null
                          : () => showGuardCreateDeliverySheet(
                              context,
                              bloc: bloc,
                              expectedOrders: state.expectedOrders,
                              initialOrder: po,
                            ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
        ],
        AppSectionHeader(
          title: 'Sổ xe giao hàng (${state.deliveries.length} · ${state.deliveriesInsideCount} đang giao)',
        ),
        if (state.deliveries.isEmpty)
          const AppCard(child: Text('Chưa có lượt xe giao hàng nhà cung cấp nào trong ngày.'))
        else
          for (final delivery in state.deliveries) ...[
            _DeliveryCard(
              delivery: delivery,
              busy: state.isSubmitting,
              onCheckout: () async {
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
              },
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }
}

class _DeliveryCard extends StatelessWidget {
  const _DeliveryCard({required this.delivery, required this.busy, required this.onCheckout});

  final GuardSupplierDelivery delivery;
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
            title: Text(delivery.supplierName, style: theme.textTheme.titleSmall),
            subtitle: Text(
              'Tài xế: ${delivery.driverName}'
              '${delivery.vehiclePlate.isEmpty ? '' : ' · ${delivery.vehiclePlate}'}'
              ' · Nhận: ${delivery.recipientName}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(
              label: delivery.isInside ? 'Đang giao hàng' : 'Đã rời trường',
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
