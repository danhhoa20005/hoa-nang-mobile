import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/guard_logs_entities.dart';

/// **G06 — Chi tiết khách ra vào trường**: hiển thị đầy đủ trường tối giản đã tải
/// và nút xác nhận check-out khi khách đang ở trong trường.
Future<void> showGuardVisitorDetailSheet(
  BuildContext context, {
  required GuardVisitor visitor,
  bool busy = false,
  VoidCallback? onCheckout,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (sheetCtx) => _GuardVisitorDetailBody(
      visitor: visitor,
      busy: busy,
      onCheckout: onCheckout == null
          ? null
          : () {
              Navigator.of(sheetCtx).pop();
              onCheckout();
            },
    ),
  );
}

/// **G06 — Chi tiết lượt xe giao hàng nhà cung cấp**: hiển thị đầy đủ thông tin đơn PO,
/// tài xế, biển số, hàng hóa, người nhận và nút xác nhận xe rời cổng khi đang giao.
Future<void> showGuardDeliveryDetailSheet(
  BuildContext context, {
  required GuardSupplierDelivery delivery,
  bool busy = false,
  VoidCallback? onCheckout,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (sheetCtx) => _GuardDeliveryDetailBody(
      delivery: delivery,
      busy: busy,
      onCheckout: onCheckout == null
          ? null
          : () {
              Navigator.of(sheetCtx).pop();
              onCheckout();
            },
    ),
  );
}

class _GuardVisitorDetailBody extends StatelessWidget {
  const _GuardVisitorDetailBody({required this.visitor, required this.busy, this.onCheckout});

  final GuardVisitor visitor;
  final bool busy;
  final VoidCallback? onCheckout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppCardHeader(
            title: Text(visitor.fullName, style: theme.textTheme.titleLarge),
            subtitle: Text(
              'Khách ra vào · ${Formatters.dateKeyDisplay(visitor.visitDate)}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(
              label: visitor.isInside ? 'Đang trong trường' : 'Đã rời trường',
              tone: visitor.isInside ? StatusTone.info : StatusTone.success,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DetailFieldRow(label: 'Mục đích', value: visitor.purpose),
                _DetailFieldRow(label: 'Người / bộ phận tiếp đón', value: visitor.hostName),
                _DetailFieldRow(label: 'Đơn vị / Công ty', value: visitor.organization),
                _DetailFieldRow(label: 'Số điện thoại', value: visitor.phone),
                _DetailFieldRow(label: 'Khu vực được phép', value: visitor.allowedArea),
                _DetailFieldRow(
                  label: 'CCCD (4 số cuối)',
                  value: visitor.identityLast4.isEmpty ? '' : '****${visitor.identityLast4}',
                ),
                _DetailFieldRow(label: 'Biển số xe', value: visitor.vehiclePlate),
                _DetailFieldRow(label: 'Số thẻ khách', value: visitor.badgeNumber),
                _DetailFieldRow(label: 'Giờ vào cổng', value: Formatters.dateTime(visitor.checkInAt)),
                _DetailFieldRow(label: 'Giờ rời cổng', value: Formatters.dateTime(visitor.checkOutAt)),
                _DetailFieldRow(label: 'Người ghi nhận vào', value: visitor.recordedByName),
                _DetailFieldRow(label: 'Người xác nhận ra', value: visitor.checkedOutByName),
                _DetailFieldRow(label: 'Ghi chú', value: visitor.note),
              ],
            ),
          ),
          if (visitor.isInside && onCheckout != null) ...[
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Xác nhận khách rời trường',
              icon: Icons.logout_rounded,
              loading: busy,
              onPressed: busy ? null : onCheckout,
            ),
          ],
        ],
      ),
    );
  }
}

class _GuardDeliveryDetailBody extends StatelessWidget {
  const _GuardDeliveryDetailBody({required this.delivery, required this.busy, this.onCheckout});

  final GuardSupplierDelivery delivery;
  final bool busy;
  final VoidCallback? onCheckout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppCardHeader(
            title: Text(delivery.supplierName, style: theme.textTheme.titleLarge),
            subtitle: Text(
              'Giao nhận hàng NCC · ${Formatters.dateKeyDisplay(delivery.deliveryDate)}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(
              label: delivery.isInside ? 'Đang giao' : 'Đã rời cổng',
              tone: delivery.isInside ? StatusTone.warning : StatusTone.success,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DetailFieldRow(label: 'Mã đơn PO', value: delivery.orderCode),
                _DetailFieldRow(label: 'Tài xế giao hàng', value: delivery.driverName),
                _DetailFieldRow(label: 'Số điện thoại', value: delivery.phone),
                _DetailFieldRow(label: 'Biển số xe', value: delivery.vehiclePlate),
                _DetailFieldRow(label: 'Hàng hóa giao nhận', value: delivery.itemsDescription),
                _DetailFieldRow(label: 'Người nhận tại trường', value: delivery.recipientName),
                _DetailFieldRow(label: 'Khu vực giao nhận', value: delivery.allowedArea),
                _DetailFieldRow(label: 'Giờ xe vào cổng', value: Formatters.dateTime(delivery.checkInAt)),
                _DetailFieldRow(label: 'Giờ xe rời cổng', value: Formatters.dateTime(delivery.checkOutAt)),
                _DetailFieldRow(label: 'Người ghi nhận vào', value: delivery.recordedByName),
                _DetailFieldRow(label: 'Người xác nhận ra', value: delivery.checkedOutByName),
                _DetailFieldRow(label: 'Ghi chú', value: delivery.note),
              ],
            ),
          ),
          if (delivery.isInside && onCheckout != null) ...[
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Xác nhận xe giao hàng ra',
              icon: Icons.logout_rounded,
              loading: busy,
              onPressed: busy ? null : onCheckout,
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailFieldRow extends StatelessWidget {
  const _DetailFieldRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final clean = value.trim();
    if (clean.isEmpty || clean == '—') return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 2),
          Text(clean, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
