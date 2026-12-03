import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_morph_action_button.dart';
import '../../../../core/widgets/lucian_slide_confirm.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../bloc/chef_daily_bloc.dart';
import 'chef_reconciliation_review_section.dart';

/// Mở bottom sheet ghi nhận số suất đã nấu hoặc đã giao cho một lớp.
Future<void> showChefServingCountSheet(
  BuildContext context, {
  required ChefDailyBloc bloc,
  required ClassroomServingPlan plan,
  required bool isDelivery,
  required int expectedCount,
  int? initialCount,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (sheetCtx) => _ServingCountSheetBody(
      bloc: bloc,
      plan: plan,
      isDelivery: isDelivery,
      expectedCount: expectedCount,
      initialCount: initialCount ?? expectedCount,
    ),
  );
}

class _ServingCountSheetBody extends StatefulWidget {
  const _ServingCountSheetBody({
    required this.bloc,
    required this.plan,
    required this.isDelivery,
    required this.expectedCount,
    required this.initialCount,
  });

  final ChefDailyBloc bloc;
  final ClassroomServingPlan plan;
  final bool isDelivery;
  final int expectedCount;
  final int initialCount;

  @override
  State<_ServingCountSheetBody> createState() => _ServingCountSheetBodyState();
}

class _ServingCountSheetBodyState extends State<_ServingCountSheetBody> {
  late final TextEditingController _countCtrl = TextEditingController(text: '${widget.initialCount}');
  final TextEditingController _noteCtrl = TextEditingController();
  String? _countError;
  String? _noteError;
  LucianActionButtonPhase _phase = LucianActionButtonPhase.idle;

  @override
  void dispose() {
    _countCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final parsed = int.tryParse(_countCtrl.text.trim());
    final note = _noteCtrl.text.trim();
    String? cErr;
    String? nErr;

    if (parsed == null || parsed < 0) {
      cErr = 'Số suất phải là số nguyên không âm';
    } else if (widget.isDelivery && parsed > widget.expectedCount) {
      cErr = 'Số suất giao không thể vượt quá số suất đã nấu (${widget.expectedCount})';
    } else if (parsed != widget.expectedCount && note.isEmpty) {
      nErr = widget.isDelivery
          ? 'Số suất giao khác số đã nấu; vui lòng nhập lý do'
          : 'Số suất nấu khác số điểm danh; vui lòng nhập lý do';
    }

    if (cErr != null || nErr != null) {
      setState(() {
        _countError = cErr;
        _noteError = nErr;
      });
      return;
    }

    setState(() => _phase = LucianActionButtonPhase.busy);
    if (widget.isDelivery) {
      widget.bloc.add(ChefDailyDeliveredRecorded(classroomId: widget.plan.classroomId, count: parsed!, note: note));
    } else {
      widget.bloc.add(ChefDailyCookedRecorded(classroomId: widget.plan.classroomId, count: parsed!, note: note));
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = widget.isDelivery ? 'Ghi nhận đã giao lớp' : 'Ghi nhận đã nấu xong';
    final hintText = widget.isDelivery
        ? 'Số suất đã nấu: ${widget.expectedCount} suất'
        : 'Số suất khuyến nghị theo điểm danh: ${widget.expectedCount} suất';

    return Padding(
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
          Text('$title · ${widget.plan.className}', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(hintText, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: widget.isDelivery ? 'Số suất thực giao *' : 'Số suất thực nấu *',
            controller: _countCtrl,
            keyboardType: TextInputType.number,
            errorText: _countError,
            onChanged: (_) => setState(() => _countError = null),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: 'Ghi chú / Lý do chênh lệch',
            hint: 'Bắt buộc nếu số suất khác kế hoạch',
            controller: _noteCtrl,
            maxLines: 2,
            maxLength: 500,
            errorText: _noteError,
            onChanged: (_) => setState(() => _noteError = null),
          ),
          const SizedBox(height: AppSpacing.md),
          LucianMorphActionButton(label: 'Xác nhận lưu', icon: Icons.check_rounded, phase: _phase, onPressed: _submit),
        ],
      ),
    );
  }
}

/// Mở bottom sheet chốt đối soát suất ăn cuối ngày (`POST /nutrition/servings/reconciliation/close`).
Future<void> showCloseReconciliationSheet(
  BuildContext context, {
  required ChefDailyBloc bloc,
  required KitchenReconciliationReport report,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (sheetCtx) => _CloseReconciliationSheetBody(bloc: bloc, report: report),
  );
}

class _CloseReconciliationSheetBody extends StatefulWidget {
  const _CloseReconciliationSheetBody({required this.bloc, required this.report});

  final ChefDailyBloc bloc;
  final KitchenReconciliationReport report;

  @override
  State<_CloseReconciliationSheetBody> createState() => _CloseReconciliationSheetBodyState();
}

class _CloseReconciliationSheetBodyState extends State<_CloseReconciliationSheetBody> {
  late final TextEditingController _leftoverCtrl = TextEditingController(
    text: '${widget.report.undeliveredCookedCount}',
  );
  final TextEditingController _disposedCtrl = TextEditingController(text: '0');
  final TextEditingController _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _leftoverCtrl.dispose();
    _disposedCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  String? _validate() {
    final leftover = int.tryParse(_leftoverCtrl.text.trim());
    final disposed = int.tryParse(_disposedCtrl.text.trim());
    final note = _noteCtrl.text.trim();
    final undelivered = widget.report.undeliveredCookedCount;

    if (leftover == null || disposed == null || leftover < 0 || disposed < 0) {
      return 'Số suất còn lại và số suất hủy phải là số nguyên không âm.';
    }
    if (leftover + disposed != undelivered) {
      return 'Tổng suất còn lại + hủy phải bằng đúng $undelivered suất nấu chưa giao.';
    }
    if ((widget.report.hasVariance || disposed > 0) && note.isEmpty) {
      return 'Có chênh lệch suất hoặc suất hủy; cần ghi rõ lý do trước khi chốt.';
    }
    return null;
  }

  void _submitConfirmed() {
    if (_validate() != null) return;
    final leftover = int.parse(_leftoverCtrl.text.trim());
    final disposed = int.parse(_disposedCtrl.text.trim());
    final note = _noteCtrl.text.trim();
    widget.bloc.add(
      ChefDailyReconciliationClosed(leftoverCookedCount: leftover, disposedCookedCount: disposed, note: note),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final undelivered = widget.report.undeliveredCookedCount;
    final validationError = _validate();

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
          Text('Chốt đối soát suất ăn cuối ngày', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Nấu: ${widget.report.totalCooked} · Giao: ${widget.report.totalDelivered} · '
            'Nhận: ${widget.report.totalReceived} · Chưa giao: $undelivered suất',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          LucianInlineAlert(
            tone: LucianAlertTone.warning,
            title: 'Khóa dữ liệu sau khi chốt sổ',
            message:
                'Sau khi chốt sổ ngày ${widget.report.dateKey}, bếp sẽ không thể chỉnh sửa số suất nấu/giao của ngày này.',
          ),
          if (widget.report.rows.isNotEmpty ||
              widget.report.safety.isNotEmpty ||
              widget.report.stockMovements.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            ChefReconciliationReviewSection(report: widget.report),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: 'Suất còn lại',
                  controller: _leftoverCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppTextField(
                  label: 'Suất đã hủy',
                  controller: _disposedCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: widget.report.hasVariance ? 'Ghi chú giải trình chênh lệch *' : 'Ghi chú cuối ngày',
            controller: _noteCtrl,
            maxLines: 3,
            maxLength: 2000,
            errorText: validationError,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.md),
          LucianSlideConfirm(
            label: 'Trượt để chốt đối soát cuối ngày',
            confirmedLabel: 'Đã chốt đối soát',
            enabled: validationError == null,
            onConfirmed: _submitConfirmed,
          ),
        ],
      ),
    );
  }
}
