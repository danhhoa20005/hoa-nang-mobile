import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/privacy_mask_widgets.dart';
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
    final l10n = context.l10n;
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
              l10n.guardVisitorDetailSubtitle(Formatters.dateKeyDisplay(visitor.visitDate)),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(
              label: visitor.isInside ? l10n.guardVisitorStatusInside : l10n.guardVisitorStatusCheckedOut,
              tone: visitor.isInside ? StatusTone.info : StatusTone.success,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DetailFieldRow(label: l10n.guardPurposeField, value: visitor.purpose),
                _DetailFieldRow(label: l10n.guardVisitorHostDetailField, value: visitor.hostName),
                _DetailFieldRow(label: l10n.guardOrgField, value: visitor.organization),
                _MaskedPhoneFieldRow(label: l10n.guardPhoneLabel, phone: visitor.phone),
                _DetailFieldRow(label: l10n.guardVisitorAllowedAreaDetailField, value: visitor.allowedArea),
                _DetailFieldRow(
                  label: l10n.guardIdLast4DetailField,
                  value: visitor.identityLast4.isEmpty ? '' : '****${visitor.identityLast4}',
                ),
                _DetailFieldRow(label: l10n.guardVehiclePlateLabel, value: visitor.vehiclePlate),
                _DetailFieldRow(label: l10n.guardBadgeNumberField, value: visitor.badgeNumber),
                _DetailFieldRow(
                  label: l10n.guardVisitorCheckInTimeField,
                  value: Formatters.dateTime(visitor.checkInAt),
                ),
                _DetailFieldRow(
                  label: l10n.guardVisitorCheckOutTimeField,
                  value: Formatters.dateTime(visitor.checkOutAt),
                ),
                _DetailFieldRow(label: l10n.guardRecordedByInField, value: visitor.recordedByName),
                _DetailFieldRow(label: l10n.guardCheckedOutByField, value: visitor.checkedOutByName),
                _DetailFieldRow(label: l10n.commonNote, value: visitor.note),
              ],
            ),
          ),
          if (visitor.isInside && onCheckout != null) ...[
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: l10n.guardVisitorCheckoutConfirmTitle,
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
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final allowedArea = delivery.allowedArea.isNotEmpty ? delivery.allowedArea : l10n.guardDeliveryAreaDetailField;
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
              l10n.guardDeliveryDetailSubtitle(Formatters.dateKeyDisplay(delivery.deliveryDate)),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(
              label: delivery.isInside ? l10n.guardDeliveryStatusInside : l10n.guardDeliveryStatusDeparted,
              tone: delivery.isInside ? StatusTone.warning : StatusTone.success,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DetailFieldRow(label: l10n.guardDeliveryPoCodeField, value: delivery.orderCode),
                _DetailFieldRow(label: l10n.guardDeliveryDriverDetailField, value: delivery.driverName),
                _MaskedPhoneFieldRow(label: l10n.guardPhoneLabel, phone: delivery.phone),
                _DetailFieldRow(label: l10n.guardVehiclePlateLabel, value: delivery.vehiclePlate),
                _DetailFieldRow(label: l10n.guardDeliveryItemsDetailField, value: delivery.itemsDescription),
                _DetailFieldRow(label: l10n.guardDeliveryRecipientDetailField, value: delivery.recipientName),
                _DetailFieldRow(label: l10n.guardDeliveryAreaDetailField, value: allowedArea),
                _DetailFieldRow(
                  label: l10n.guardDeliveryCheckInTimeField,
                  value: Formatters.dateTime(delivery.checkInAt),
                ),
                _DetailFieldRow(
                  label: l10n.guardDeliveryCheckOutTimeField,
                  value: Formatters.dateTime(delivery.checkOutAt),
                ),
                _DetailFieldRow(label: l10n.guardRecordedByInField, value: delivery.recordedByName),
                _DetailFieldRow(label: l10n.guardCheckedOutByField, value: delivery.checkedOutByName),
                _DetailFieldRow(label: l10n.commonNote, value: delivery.note),
              ],
            ),
          ),
          if (delivery.isInside && onCheckout != null) ...[
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: l10n.guardDeliveryCheckoutConfirmBtn,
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
          const SizedBox(height: AppSpacing.xxs),
          Text(clean, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _MaskedPhoneFieldRow extends StatefulWidget {
  const _MaskedPhoneFieldRow({required this.label, required this.phone});

  final String label;
  final String phone;

  @override
  State<_MaskedPhoneFieldRow> createState() => _MaskedPhoneFieldRowState();
}

class _MaskedPhoneFieldRowState extends State<_MaskedPhoneFieldRow> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final clean = widget.phone.trim();
    if (clean.isEmpty || clean == '—') return const SizedBox.shrink();
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.label,
                  style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(PrivacyMask.phone(clean, revealed: _revealed), style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          PrivacyRevealButton(
            revealed: _revealed,
            onToggle: () => setState(() => _revealed = !_revealed),
            onAutoHide: () => setState(() => _revealed = false),
            showLabel: l10n.privacyShowSensitive,
            hideLabel: l10n.privacyHideSensitive,
            compact: true,
          ),
        ],
      ),
    );
  }
}
