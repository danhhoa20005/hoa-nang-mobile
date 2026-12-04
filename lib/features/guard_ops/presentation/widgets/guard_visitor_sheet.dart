import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/guard_params.dart';
import '../bloc/guard_logs_bloc.dart';

/// Bottom sheet ghi nhận khách vào trường (`POST /guard/visitors`).
Future<void> showGuardCreateVisitorSheet(BuildContext context, {required GuardLogsBloc bloc}) {
  return showAppBottomSheet<void>(context, builder: (_) => _CreateVisitorSheetBody(bloc: bloc));
}

class _CreateVisitorSheetBody extends StatefulWidget {
  const _CreateVisitorSheetBody({required this.bloc});

  final GuardLogsBloc bloc;

  @override
  State<_CreateVisitorSheetBody> createState() => _CreateVisitorSheetBodyState();
}

class _CreateVisitorSheetBodyState extends State<_CreateVisitorSheetBody> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _orgCtrl = TextEditingController();
  final _purposeCtrl = TextEditingController();
  final _hostCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _id4Ctrl = TextEditingController();
  final _plateCtrl = TextEditingController();
  final _badgeCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _orgCtrl.dispose();
    _purposeCtrl.dispose();
    _hostCtrl.dispose();
    _areaCtrl.dispose();
    _id4Ctrl.dispose();
    _plateCtrl.dispose();
    _badgeCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    if (_nameCtrl.text.trim().isEmpty || _purposeCtrl.text.trim().isEmpty || _hostCtrl.text.trim().isEmpty) {
      setState(() => _error = l10n.guardVisitorValidationRequired);
      return;
    }
    final id4 = _id4Ctrl.text.trim();
    if (id4.isNotEmpty && !RegExp(r'^\d{4}$').hasMatch(id4)) {
      setState(() => _error = l10n.guardVisitorValidationId4);
      return;
    }
    widget.bloc.add(
      GuardVisitorCreated(
        CreateGuardVisitorParams(
          fullName: _nameCtrl.text,
          phone: _phoneCtrl.text,
          organization: _orgCtrl.text,
          purpose: _purposeCtrl.text,
          hostName: _hostCtrl.text,
          allowedArea: _areaCtrl.text,
          identityLast4: id4,
          vehiclePlate: _plateCtrl.text,
          badgeNumber: _badgeCtrl.text,
          note: _noteCtrl.text,
        ),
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
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.guardCreateVisitorTitle, style: theme.textTheme.titleLarge),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
          ],
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: l10n.guardVisitorNameField, controller: _nameCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.guardVisitorPurposeField, controller: _purposeCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.guardVisitorHostField, controller: _hostCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.guardPhoneLabel, controller: _phoneCtrl, keyboardType: TextInputType.phone),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.guardOrgField, controller: _orgCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.guardAllowedAreaField, controller: _areaCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.guardIdLast4ShortField,
            controller: _id4Ctrl,
            keyboardType: TextInputType.number,
            maxLength: 4,
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.guardVehiclePlateLabel,
            controller: _plateCtrl,
            textCapitalization: TextCapitalization.characters,
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.guardBadgeNumberField,
            controller: _badgeCtrl,
            textCapitalization: TextCapitalization.characters,
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.commonNote, controller: _noteCtrl, maxLength: 500, maxLines: 2),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: l10n.guardSaveVisitorBtn, icon: Icons.person_add_alt_1_rounded, onPressed: _submit),
        ],
      ),
    );
  }
}
