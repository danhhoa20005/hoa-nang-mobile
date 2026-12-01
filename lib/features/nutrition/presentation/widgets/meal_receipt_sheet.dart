import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/nutrition_entities.dart';
import '../bloc/nutrition_bloc.dart';

/// Mở bottom sheet xác nhận nhận suất ăn trong ngày của lớp (giáo viên).
///
/// NOTE: Sheet giữ nguyên trạng thái nhập liệu khi server trả lỗi để giáo viên
/// chỉnh sửa/thử lại và chỉ tự đóng khi `submitStatus == SubmitStatus.success`.
Future<void> showMealReceiptSheet(BuildContext context, {required MealServingRecord record}) {
  final bloc = context.read<NutritionBloc>()..add(const NutritionMealReceiptStatusCleared());
  return showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider.value(
      value: bloc,
      child: _MealReceiptSheet(record: record),
    ),
  );
}

class _MealReceiptSheet extends StatefulWidget {
  const _MealReceiptSheet({required this.record});

  final MealServingRecord record;

  @override
  State<_MealReceiptSheet> createState() => _MealReceiptSheetState();
}

class _MealReceiptSheetState extends State<_MealReceiptSheet> {
  late final TextEditingController _countController = TextEditingController(
    text: '${widget.record.deliveredCount ?? 0}',
  );
  final TextEditingController _noteController = TextEditingController();
  String? _countError;
  String? _noteError;

  @override
  void dispose() {
    _countController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final l10n = context.l10n;
    final max = widget.record.deliveredCount ?? 0;
    final parsed = int.tryParse(_countController.text.trim());
    final note = _noteController.text.trim();

    String? countErr;
    String? noteErr;
    if (parsed == null || parsed < 0 || parsed > max) {
      countErr = l10n.nutritionServingCountInvalid(max);
    } else if (parsed != max && note.isEmpty) {
      noteErr = l10n.nutritionServingNoteRequired;
    }

    if (countErr != null || noteErr != null) {
      setState(() {
        _countError = countErr;
        _noteError = noteErr;
      });
      return;
    }

    setState(() {
      _countError = null;
      _noteError = null;
    });
    context.read<NutritionBloc>().add(NutritionMealReceiptSubmitted(count: parsed!, note: note));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final delivered = widget.record.deliveredCount ?? 0;

    return BlocConsumer<NutritionBloc, NutritionState>(
      listenWhen: (a, b) => a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        final isSubmitting = state.submitStatus == SubmitStatus.submitting;
        final serverError = state.submitStatus == SubmitStatus.failure && state.submitFailure != null
            ? failureMessage(l10n, state.submitFailure!)
            : null;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.nutritionServingConfirmAction, style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.nutritionServingDelivered(delivered),
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                if (serverError != null && serverError.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.error_outline, size: AppSizes.iconSm, color: theme.colorScheme.onErrorContainer),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            serverError,
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onErrorContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: l10n.nutritionServingCountLabel,
                  controller: _countController,
                  keyboardType: TextInputType.number,
                  enabled: !isSubmitting,
                  errorText: _countError,
                  onChanged: (_) {
                    if (_countError != null || _noteError != null) {
                      setState(() {
                        _countError = null;
                        _noteError = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  label: l10n.nutritionServingNoteLabel,
                  controller: _noteController,
                  maxLines: 3,
                  maxLength: MealServingRecord.noteMaxLength,
                  enabled: !isSubmitting,
                  errorText: _noteError,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) {
                    if (_noteError != null) setState(() => _noteError = null);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: l10n.commonCancel,
                        variant: AppButtonVariant.outlined,
                        onPressed: isSubmitting ? null : () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppButton(label: l10n.commonConfirm, loading: isSubmitting, onPressed: _submit),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
