import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_morph_action_button.dart';
import '../../domain/entities/kitchen_safety_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';

/// Bottom sheet ghi nhận kiểm thực 3 bước (`PUT /nutrition/safety/:mealType/steps/:step`).
Future<void> showChefSafetyStepSheet(
  BuildContext context, {
  required ChefSafetyInventoryBloc bloc,
  required KitchenMealSlot mealType,
  required int step,
  KitchenFoodInspection? existing,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _SafetyStepBody(bloc: bloc, mealType: mealType, step: step, existing: existing),
  );
}

class _SafetyStepBody extends StatefulWidget {
  const _SafetyStepBody({required this.bloc, required this.mealType, required this.step, this.existing});

  final ChefSafetyInventoryBloc bloc;
  final KitchenMealSlot mealType;
  final int step;
  final KitchenFoodInspection? existing;

  @override
  State<_SafetyStepBody> createState() => _SafetyStepBodyState();
}

class _SafetyStepBodyState extends State<_SafetyStepBody> {
  late final Map<String, bool> _checks = _initialChecks();
  late final TextEditingController _noteCtrl = TextEditingController(text: _initialNote());
  String? _noteError;

  Map<String, bool> _initialChecks() {
    final ex = widget.existing;
    return switch (widget.step) {
      1 => {
        'sourceVerified': ex?.step1?.sourceVerified ?? true,
        'packagingPassed': ex?.step1?.packagingPassed ?? true,
        'sensoryPassed': ex?.step1?.sensoryPassed ?? true,
      },
      2 => {
        'kitchenHygiene': ex?.step2?.kitchenHygiene ?? true,
        'equipmentHygiene': ex?.step2?.equipmentHygiene ?? true,
        'staffHygiene': ex?.step2?.staffHygiene ?? true,
        'rawCookedSeparated': ex?.step2?.rawCookedSeparated ?? true,
        'cookingVerified': ex?.step2?.cookingVerified ?? true,
      },
      _ => {'sensoryPassed': ex?.step3?.sensoryPassed ?? true, 'utensilsHygiene': ex?.step3?.utensilsHygiene ?? true},
    };
  }

  String _initialNote() => switch (widget.step) {
    1 => widget.existing?.step1?.note ?? '',
    2 => widget.existing?.step2?.note ?? '',
    _ => widget.existing?.step3?.note ?? '',
  };

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  static List<(String, String)> _fieldsForStep(int step) => switch (step) {
    1 => const [
      ('sourceVerified', 'Nguồn gốc, hóa đơn & chứng từ nguyên liệu hợp lệ'),
      ('packagingPassed', 'Bao bì nguyên vẹn, còn hạn sử dụng rõ ràng'),
      ('sensoryPassed', 'Cảm quan nguyên liệu tươi mới, không mùi lạ'),
    ],
    2 => const [
      ('kitchenHygiene', 'Khu vực chế biến sạch sẽ, sàn khô ráo'),
      ('equipmentHygiene', 'Dụng cụ, dao thớt vệ sinh đúng quy trình'),
      ('staffHygiene', 'Nhân viên bếp đủ bảo hộ, găng tay, tạp dề'),
      ('rawCookedSeparated', 'Phân tách nghiêm ngặt thực phẩm sống và chín'),
      ('cookingVerified', 'Kiểm soát nhiệt độ nấu chín kỹ đạt yêu cầu'),
    ],
    _ => const [
      ('sensoryPassed', 'Món ăn chín đều, màu sắc & mùi vị đạt chuẩn'),
      ('utensilsHygiene', 'Khay, thìa, bát chia suất sạch và đã khử khuẩn'),
    ],
  };

  static String _stepTitle(int step) => switch (step) {
    1 => 'Bước 1 · Nguyên liệu đầu vào',
    2 => 'Bước 2 · Quá trình chế biến',
    _ => 'Bước 3 · Trước khi chia suất & ăn',
  };

  void _submit() {
    final passed = _checks.values.every((v) => v);
    final note = _noteCtrl.text.trim();
    if (!passed && note.isEmpty) {
      setState(() => _noteError = 'Có mục chưa đạt; bắt buộc nhập ghi chú xử lý');
      return;
    }
    widget.bloc.add(
      ChefSafetyStepSubmitted(
        mealType: widget.mealType,
        step: widget.step,
        checks: Map<String, Object?>.from(_checks),
        note: note,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fields = _fieldsForStep(widget.step);
    final passed = _checks.values.every((v) => v);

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
          Text('${_stepTitle(widget.step)} · ${widget.mealType.label}', style: theme.textTheme.titleLarge),
          if (widget.step == 3) ...[
            const SizedBox(height: AppSpacing.xs),
            const LucianInlineAlert(
              tone: LucianAlertTone.info,
              title: 'Điều kiện lưu mẫu trước Bước 3',
              message: 'Hệ thống yêu cầu đã lưu mẫu đủ các món trong thực đơn bữa này trước khi xác nhận đạt Bước 3.',
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          for (final (key, label) in fields)
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(label, style: theme.textTheme.bodyMedium),
              value: _checks[key] ?? false,
              onChanged: (v) => setState(() {
                _checks[key] = v;
                _noteError = null;
              }),
            ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: passed ? 'Ghi chú kiểm thực (không bắt buộc)' : 'Ghi chú xử lý mục chưa đạt *',
            controller: _noteCtrl,
            maxLines: 2,
            maxLength: 500,
            errorText: _noteError,
            onChanged: (_) => setState(() => _noteError = null),
          ),
          const SizedBox(height: AppSpacing.md),
          if (passed)
            LucianMorphActionButton(
              label: 'Xác nhận đạt Bước ${widget.step}',
              icon: Icons.verified_outlined,
              onPressed: _submit,
            )
          else
            AppButton(
              label: 'Ghi nhận tạm giữ (chưa đạt)',
              icon: Icons.pause_circle_outline_rounded,
              variant: AppButtonVariant.danger,
              onPressed: _submit,
            ),
        ],
      ),
    );
  }
}
