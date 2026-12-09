import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/kitchen_inventory_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';

/// Bottom sheet hoàn trả nguyên liệu chưa chế biến từ phiếu xuất về lô kho (`POST /nutrition/inventory/:id/return`).
Future<void> showReturnInventoryLotSheet(
  BuildContext context, {
  required ChefSafetyInventoryBloc bloc,
  required KitchenInventoryLot lot,
  required List<KitchenInventoryTransaction> exportTransactions,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _ReturnLotBody(bloc: bloc, lot: lot, exportTransactions: exportTransactions),
  );
}

class _ReturnLotBody extends StatefulWidget {
  const _ReturnLotBody({required this.bloc, required this.lot, required this.exportTransactions});

  final ChefSafetyInventoryBloc bloc;
  final KitchenInventoryLot lot;
  final List<KitchenInventoryTransaction> exportTransactions;

  @override
  State<_ReturnLotBody> createState() => _ReturnLotBodyState();
}

class _ReturnLotBodyState extends State<_ReturnLotBody> {
  late String? _sourceTxId = widget.exportTransactions.isNotEmpty ? widget.exportTransactions.first.id : null;
  final _qtyCtrl = TextEditingController(text: '1');
  final _reasonCtrl = TextEditingController(text: PureL10n.pKitchDefaultReturnReason());
  bool _rawAndSafe = true;
  String? _error;

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    final qty = double.tryParse(_qtyCtrl.text.trim());
    if (_sourceTxId == null) {
      setState(() => _error = l10n.kitchErrReturnSourceReq);
      return;
    }
    if (!_rawAndSafe) {
      setState(() => _error = l10n.kitchErrReturnRawSafeReq);
      return;
    }
    if (qty == null || qty <= 0) {
      setState(() => _error = l10n.kitchErrReturnQtyPositive);
      return;
    }
    widget.bloc.add(
      ChefInventoryReturned(
        lotId: widget.lot.id,
        quantity: qty,
        sourceExportTransactionId: _sourceTxId!,
        reason: _reasonCtrl.text.trim(),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.kitchReturnLotTitle(widget.lot.ingredientName), style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.kitchReturnLotSub(
              widget.lot.batchNumber,
              widget.lot.quantity,
              KitchenIngredient.unitLabel(widget.lot.unit),
            ),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (widget.exportTransactions.isEmpty)
            Text(
              l10n.kitchReturnNoSourceTx(widget.lot.batchNumber),
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
            )
          else ...[
            DropdownButtonFormField<String>(
              initialValue: _sourceTxId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.kitchFieldSourceExportTx),
              items: [
                for (final tx in widget.exportTransactions)
                  DropdownMenuItem(
                    value: tx.id,
                    child: AppReadableText(
                      l10n.kitchExportTxOption(
                        Formatters.dateTime(tx.createdAt),
                        tx.quantity,
                        KitchenIngredient.unitLabel(tx.unit),
                      ),
                      preferSingleLine: true,
                      minSingleLineScale: 0.88,
                    ),
                  ),
              ],
              onChanged: (v) => setState(() => _sourceTxId = v),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: l10n.kitchFieldReturnQty, controller: _qtyCtrl, keyboardType: TextInputType.number),
            const SizedBox(height: AppSpacing.xs),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _rawAndSafe,
              onChanged: (v) => setState(() => _rawAndSafe = v ?? false),
              title: Text(l10n.kitchCheckReturnRawSafe, style: theme.textTheme.bodySmall),
            ),
            AppTextField(label: l10n.kitchFieldReturnReason, controller: _reasonCtrl, errorText: _error),
            const SizedBox(height: AppSpacing.md),
            AppButton(label: l10n.kitchBtnConfirmReturn, icon: Icons.undo_rounded, onPressed: _submit),
          ],
        ],
      ),
    );
  }
}

/// Hộp thoại lập biên bản hủy lô hết hạn / hư hỏng (`POST /nutrition/inventory/:id/dispose`).
Future<void> showDisposeInventoryLotDialog(
  BuildContext context, {
  required ChefSafetyInventoryBloc bloc,
  required KitchenInventoryLot lot,
}) async {
  final l10n = context.l10n;
  final reason = await showAppReasonDialog(
    context,
    title: l10n.kitchDisposeLotConfirmTitle(lot.batchNumber),
    label: l10n.kitchFieldDisposeReasonReq,
    message: l10n.kitchDisposeLotConfirmMsg(lot.ingredientName, lot.quantity, KitchenIngredient.unitLabel(lot.unit)),
    confirmLabel: l10n.kitchBtnConfirmDisposeLot,
  );
  if (reason != null && reason.trim().isNotEmpty) {
    bloc.add(ChefInventoryDisposed(lotId: lot.id, reason: reason.trim()));
  }
}
