import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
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
  final _reasonCtrl = TextEditingController(text: 'Hoàn trả nguyên liệu chưa sử dụng');
  bool _rawAndSafe = true;
  String? _error;

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final qty = double.tryParse(_qtyCtrl.text.trim());
    if (_sourceTxId == null) {
      setState(() => _error = 'Cần chọn phiếu xuất nguồn hợp lệ của lô hàng này.');
      return;
    }
    if (!_rawAndSafe) {
      setState(() => _error = 'Chỉ hoàn trả nguyên liệu chưa chế biến, còn nguyên trạng và ATTP.');
      return;
    }
    if (qty == null || qty <= 0) {
      setState(() => _error = 'Số lượng hoàn trả phải lớn hơn 0.');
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
          Text('Hoàn trả về lô · ${widget.lot.ingredientName}', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Lô ${widget.lot.batchNumber} · Còn ${widget.lot.quantity} ${KitchenIngredient.unitLabel(widget.lot.unit)}',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (widget.exportTransactions.isEmpty)
            Text(
              'Chưa tìm thấy phiếu xuất FEFO gần đây thuộc lô ${widget.lot.batchNumber} để đối chiếu hoàn trả.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
            )
          else ...[
            DropdownButtonFormField<String>(
              initialValue: _sourceTxId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Phiếu xuất nguồn *'),
              items: [
                for (final tx in widget.exportTransactions)
                  DropdownMenuItem(
                    value: tx.id,
                    child: Text(
                      '${Formatters.dateTime(tx.createdAt)} · Xuất ${tx.quantity} ${tx.unit}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (v) => setState(() => _sourceTxId = v),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: 'Số lượng hoàn trả *', controller: _qtyCtrl, keyboardType: TextInputType.number),
            const SizedBox(height: AppSpacing.xs),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _rawAndSafe,
              onChanged: (v) => setState(() => _rawAndSafe = v ?? false),
              title: Text(
                'Xác nhận nguyên liệu chưa chế biến, còn nguyên trạng và bảo đảm ATTP',
                style: theme.textTheme.bodySmall,
              ),
            ),
            AppTextField(label: 'Lý do hoàn trả', controller: _reasonCtrl, errorText: _error),
            const SizedBox(height: AppSpacing.md),
            AppButton(label: 'Xác nhận hoàn trả', icon: Icons.undo_rounded, onPressed: _submit),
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
  final reason = await showAppReasonDialog(
    context,
    title: 'Hủy lô ${lot.batchNumber}?',
    label: 'Lý do xử lý hàng hết hạn / hư hỏng *',
    message: '${lot.ingredientName} · Tồn hiện tại: ${lot.quantity} ${KitchenIngredient.unitLabel(lot.unit)}',
    confirmLabel: 'Xác nhận hủy lô',
  );
  if (reason != null && reason.trim().isNotEmpty) {
    bloc.add(ChefInventoryDisposed(lotId: lot.id, reason: reason.trim()));
  }
}
