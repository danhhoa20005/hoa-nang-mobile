import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/guard_params.dart';
import '../bloc/guard_safety_bloc.dart';

/// Danh mục loại sự cố an ninh (khớp 100% `SecurityIncident.category`).
Map<String, String> get guardIncidentCategories => {
  'unauthorized_person': PureL10n.pGuardIncidentCatUnauthorized(),
  'invalid_picker': PureL10n.pGuardIncidentCatInvalidPicker(),
  'child_safety': PureL10n.pGuardIncidentCatChildSafety(),
  'accident': PureL10n.pGuardIncidentCatAccident(),
  'lost_property': PureL10n.pGuardIncidentCatLostProperty(),
  'equipment': PureL10n.pGuardIncidentCatEquipment(),
  'fire': PureL10n.pGuardIncidentCatFire(),
  'traffic': PureL10n.pGuardIncidentCatTraffic(),
  'other': PureL10n.pGuardIncidentCatOther(),
};

/// Cảnh báo ứng cứu tại chỗ bắt buộc hiển thị trên G09 và thẻ kích hoạt khẩn cấp.
String get kGuardOnSiteEmergencyNotice => PureL10n.pGuardOnSiteEmergencyNotice();

/// **G09 — Bottom sheet báo cáo sự cố an ninh mới** (`POST /guard/incidents`).
///
/// Hỗ trợ mở từ cả Tab 4 ([bloc]) lẫn Tab 1 G01 Home ([onSubmit]).
Future<void> showGuardCreateIncidentSheet(
  BuildContext context, {
  GuardSafetyBloc? bloc,
  ValueChanged<CreateGuardIncidentParams>? onSubmit,
}) {
  assert(bloc != null || onSubmit != null, 'Either bloc or onSubmit must be provided for G09');
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _CreateIncidentSheetBody(bloc: bloc, onSubmit: onSubmit),
  );
}

class _CreateIncidentSheetBody extends StatefulWidget {
  const _CreateIncidentSheetBody({this.bloc, this.onSubmit});

  final GuardSafetyBloc? bloc;
  final ValueChanged<CreateGuardIncidentParams>? onSubmit;

  @override
  State<_CreateIncidentSheetBody> createState() => _CreateIncidentSheetBodyState();
}

class _CreateIncidentSheetBodyState extends State<_CreateIncidentSheetBody> {
  final _locationCtrl = TextEditingController(text: PureL10n.pGuardDefaultIncidentLocation());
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
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.guardReportIncidentSheetTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          LucianInlineAlert(
            tone: LucianAlertTone.danger,
            icon: Icons.local_hospital_outlined,
            title: l10n.guardOnSiteEmergencyAlertTitle,
            message: kGuardOnSiteEmergencyNotice,
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: InputDecoration(labelText: l10n.guardIncidentCategoryField),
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
            decoration: InputDecoration(labelText: l10n.guardIncidentSeverityField),
            items: [
              DropdownMenuItem(value: 'normal', child: Text(l10n.guardIncidentSeverityNormalOpt)),
              DropdownMenuItem(value: 'serious', child: Text(l10n.guardIncidentSeveritySeriousOpt)),
              DropdownMenuItem(value: 'emergency', child: Text(l10n.guardIncidentSeverityEmergencyOpt)),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _severity = v);
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.guardIncidentLocationField,
            controller: _locationCtrl,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.guardIncidentDescField,
            controller: _descCtrl,
            maxLines: 3,
            maxLength: 2000,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.guardIncidentActionTakenLabel,
            controller: _actionCtrl,
            maxLines: 2,
            maxLength: 1000,
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.guardIncidentSubmitBtn,
            icon: Icons.report_problem_outlined,
            variant: _severity == 'normal' ? AppButtonVariant.primary : AppButtonVariant.danger,
            onPressed: !_canSubmit
                ? null
                : () {
                    final params = CreateGuardIncidentParams(
                      category: _category,
                      severity: _severity,
                      location: _locationCtrl.text,
                      description: _descCtrl.text,
                      actionTaken: _actionCtrl.text,
                    );
                    if (widget.onSubmit != null) {
                      widget.onSubmit!(params);
                    } else {
                      widget.bloc?.add(GuardIncidentCreated(params));
                    }
                    Navigator.of(context).pop();
                  },
          ),
        ],
      ),
    );
  }
}
