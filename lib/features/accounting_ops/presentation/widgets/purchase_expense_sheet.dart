import 'package:flutter/material.dart';

import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/expense_payroll_entities.dart';
import '../bloc/accountant_expenses_bloc.dart';
import 'accounting_disburse_sheets.dart';

/// Bottom sheet ghi nhận chi mua sắm (`POST /finance/expenses` kèm `Idempotency-Key` ghim theo phiên & `LucianSlideConfirm`).
Future<RecordPurchaseExpenseInput?> showRecordPurchaseExpenseSheet(
  BuildContext context, {
  required ExpenseOrderItem order,
  AccountantExpensesBloc? bloc,
  String? pinnedIdempotencyKey,
}) {
  return showHardenedPurchaseExpenseSheet(
    context,
    order: order,
    bloc: bloc,
    pinnedIdempotencyKey: pinnedIdempotencyKey,
  );
}
