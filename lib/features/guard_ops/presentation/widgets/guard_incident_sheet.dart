import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/guard_params.dart';
import '../bloc/guard_safety_bloc.dart';

/// Danh mục loại sự cố an ninh (khớp 100% `SecurityIncident.category`).
const Map<String, String> guardIncidentCategories = {
  'unauthorized_person': 'Người lạ xâm nhập',
  'invalid_picker': 'Người đón không hợp lệ',
  'child_safety': 'An toàn trẻ',
  'accident': 'Tai nạn / va chạm',
  'lost_property': 'Thất lạc tài sản',
  'equipment': 'Sự cố thiết bị',
  'fire': 'Cháy / khói',
  'traffic': 'Giao thông cổng trường',
  'other': 'Sự cố khác',
};

/// Bottom sheet báo cáo sự cố an ninh mới (`POST /guard/incidents`).
Future<void> showGuardCreateIncidentSheet(BuildContext context, {required GuardSafetyBloc bloc}) {
  return showAppBottomSheet<void>(context, builder: (_) => _CreateIncidentSheetBody(bloc: bloc));
}

class _CreateIncidentSheetBody extends StatefulWidget {
  const _CreateIncidentSheetBody({required this.bloc});

  final GuardSafetyBloc bloc;

  @override
  State<_CreateIncidentSheetBody> createState() => _CreateIncidentSheetBodyState();
}

class _CreateIncidentSheetBodyState extends State<_CreateIncidentSheetBody> {
  final _locationCtrl = TextEditingController(text: 'Cổng chính');
  final _descCtrl = TextEditingController();
  final _actionCtrl = TextEditingController();

  String _category = 'unauthorized_person';
  String _severity = 'normal';

  @override
  void dispose() {
    _locationCtrl.dispose();
    _descCtrl.dispose();
    _actionCtrl.dispose();
    super.dispose();
  }

  bool get _canSubmit => _locationCtrl.text.trim().isNotEmpty && _descCtrl.text.trim().isNotEmpty;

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
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Báo cáo sự cố an ninh', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'Loại sự cố *'),
            items: [
              for (final entry in guardIncidentCategories.entries)
                DropdownMenuItem(value: entry.key, child: Text(entry.value)),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _category = v);
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: _severity,
            decoration: const InputDecoration(labelText: 'Mức độ nghiêm trọng *'),
            items: const [
              DropdownMenuItem(value: 'normal', child: Text('Thông thường')),
              DropdownMenuItem(value: 'serious', child: Text('Nghiêm trọng (cảnh báo BGH)')),
              DropdownMenuItem(value: 'emergency', child: Text('Khẩn cấp (cảnh báo ưu tiên)')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _severity = v);
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Vị trí xảy ra *', controller: _locationCtrl, onChanged: (_) => setState(() {})),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: 'Mô tả sự việc *',
            controller: _descCtrl,
            maxLines: 3,
            maxLength: 2000,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Biện pháp xử lý ban đầu', controller: _actionCtrl, maxLines: 2, maxLength: 1000),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Gửi báo cáo sự cố',
            icon: Icons.report_problem_outlined,
            variant: _severity == 'normal' ? AppButtonVariant.primary : AppButtonVariant.danger,
            onPressed: !_canSubmit
                ? null
                : () {
                    widget.bloc.add(
                      GuardIncidentCreated(
                        CreateGuardIncidentParams(
                          category: _category,
                          severity: _severity,
                          location: _locationCtrl.text,
                          description: _descCtrl.text,
                          actionTaken: _actionCtrl.text,
                        ),
                      ),
                    );
                    Navigator.of(context).pop();
                  },
          ),
        ],
      ),
    );
  }
}
