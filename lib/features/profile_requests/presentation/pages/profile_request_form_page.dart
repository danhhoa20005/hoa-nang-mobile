import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../domain/entities/profile_change_request.dart';
import '../bloc/profile_request_form_bloc.dart';
import '../widgets/profile_request_form_fields.dart';

/// Màn hình gửi yêu cầu cập nhật hồ sơ (`/parent/profile-requests/new`).
class ProfileRequestFormPage extends StatelessWidget {
  const ProfileRequestFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<ProfileRequestFormBloc>(), child: const ProfileRequestFormView());
  }
}

/// Nội dung biểu mẫu cập nhật hồ sơ (tách riêng cho widget test).
class ProfileRequestFormView extends StatefulWidget {
  const ProfileRequestFormView({super.key});

  @override
  State<ProfileRequestFormView> createState() => _ProfileRequestFormViewState();
}

class _ProfileRequestFormViewState extends State<ProfileRequestFormView> {
  final _address = TextEditingController();
  final _healthInsurance = TextEditingController();
  final _allergies = TextEditingController();
  final _disease = TextEditingController();
  final _emergencyName = TextEditingController();
  final _emergencyPhone = TextEditingController();
  final _emergencyRelation = TextEditingController();
  String _bloodType = '';
  String _ethnicity = '';
  List<StudentAllergyItem> _allergyItems = const [];
  List<EditablePickerInput> _pickers = const [];
  String? _prefilledStudentId;
  bool _dirty = false;
  bool _isHydrating = false;

  List<TextEditingController> get _controllers => [
    _address,
    _healthInsurance,
    _allergies,
    _disease,
    _emergencyName,
    _emergencyPhone,
    _emergencyRelation,
  ];

  @override
  void initState() {
    super.initState();
    for (final c in _controllers) {
      c.addListener(_onFieldChanged);
    }
    // NOTE: Kích hoạt prefill một lần trong initState thay vì bên trong BlocBuilder.builder.
    final formBloc = context.read<ProfileRequestFormBloc>();
    final selectedId = context.read<ChildSelectorBloc>().state.selectedId;
    final baseline = formBloc.state.baseline;
    if (baseline != null && (selectedId == null || baseline.summary.id == selectedId)) {
      _applyBaseline(baseline, notifyState: false);
    } else if (formBloc.state.prefillStatus == LoadStatus.initial && selectedId != null) {
      formBloc.add(ProfileRequestFormStarted(selectedId));
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c
        ..removeListener(_onFieldChanged)
        ..dispose();
    }
    super.dispose();
  }

  /// SECURITY/SAFETY: Xóa sạch toàn bộ dữ liệu cũ ngay lập tức khi đổi trẻ để nếu
  /// tải hồ sơ trẻ mới thất bại thì dữ liệu của trẻ trước không bao giờ rò rỉ
  /// hay bị gửi nhầm dưới tên trẻ mới.
  void _resetForChild(String studentId) {
    _clearFormFields();
    context.read<ProfileRequestFormBloc>().add(ProfileRequestFormStarted(studentId));
  }

  void _clearFormFields() {
    _isHydrating = true;
    _prefilledStudentId = null;
    for (final c in _controllers) {
      c.clear();
    }
    _isHydrating = false;
    if (mounted) {
      setState(() {
        _bloodType = '';
        _ethnicity = '';
        _allergyItems = const [];
        _pickers = const [];
        _dirty = false;
      });
    } else {
      _bloodType = '';
      _ethnicity = '';
      _allergyItems = const [];
      _pickers = const [];
      _dirty = false;
    }
  }

  void _applyBaseline(StudentDetail detail, {bool notifyState = true}) {
    if (_prefilledStudentId == detail.summary.id) return;
    _prefilledStudentId = detail.summary.id;
    _isHydrating = true;
    _address.text = detail.address;
    _healthInsurance.text = detail.healthInsuranceCode;
    _allergies.clear();
    _disease.text = baselineDiseaseFieldValue(detail);
    _emergencyName.text = detail.emergencyContactName;
    _emergencyPhone.text = detail.emergencyContactPhone;
    _emergencyRelation.text = detail.emergencyContactRelationship;
    _isHydrating = false;

    final blood = detail.bloodType.trim().toUpperCase();
    final nextBlood = ProfileChangeWhitelist.validBloodTypes.contains(blood) ? blood : '';
    final nextEthnicity = detail.ethnicity.trim();
    final nextAllergies = detail.resolvedAllergyItems;
    final nextPickers = detail.authorizedPickers.map(EditablePickerInput.fromEntity).toList(growable: false);
    if (notifyState && mounted) {
      setState(() {
        _bloodType = nextBlood;
        _ethnicity = nextEthnicity;
        _allergyItems = nextAllergies;
        _pickers = nextPickers;
        _dirty = false;
      });
    } else {
      _bloodType = nextBlood;
      _ethnicity = nextEthnicity;
      _allergyItems = nextAllergies;
      _pickers = nextPickers;
      _dirty = false;
    }
  }

  ProfileChangeFormInput _buildFormInput() => ProfileChangeFormInput(
    address: _address.text,
    healthInsuranceCode: _healthInsurance.text,
    ethnicity: _ethnicity,
    bloodType: _bloodType,
    allergiesRaw: _allergies.text,
    allergyItems: _allergyItems,
    diseaseNote: _disease.text,
    emergencyName: _emergencyName.text,
    emergencyPhone: _emergencyPhone.text,
    emergencyRelationship: _emergencyRelation.text,
    authorizedPickers: _pickers,
  );

  bool _hasUnsavedChanges(StudentDetail? baseline) {
    if (_allergies.text.trim().isNotEmpty) return true;
    return buildProfileChangesDiff(input: _buildFormInput(), baseline: baseline).isNotEmpty;
  }

  void _onFieldChanged() {
    if (_isHydrating || !mounted) return;
    final dirty = _hasUnsavedChanges(context.read<ProfileRequestFormBloc>().state.baseline);
    if (dirty != _dirty) setState(() => _dirty = dirty);
  }

  void _syncDirty() {
    _dirty = _hasUnsavedChanges(context.read<ProfileRequestFormBloc>().state.baseline);
  }

  Future<void> _confirmDiscard() async {
    final l10n = context.l10n;
    final discard = await showAppConfirmDialog(
      context,
      title: l10n.commonDiscardTitle,
      message: l10n.commonDiscardMessage,
      confirmLabel: l10n.commonDiscard,
      destructive: true,
    );
    if (!discard || !mounted) return;
    setState(() => _dirty = false);
    _popRoute(false);
  }

  void _popRoute(bool result) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.pop(result);
    } else {
      Navigator.of(context).pop(result);
    }
  }

  String _submitError(BuildContext context, Failure failure) {
    final l10n = context.l10n;
    return switch (failure) {
      ValidationFailure(code: 'NO_CHANGES') => l10n.profileReqNoChangesError,
      ValidationFailure(code: 'INVALID_PICKERS') => l10n.profileReqInvalidPickerError,
      _ => failureMessage(l10n, failure),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocSelector<ProfileRequestFormBloc, ProfileRequestFormState, SubmitStatus>(
      selector: (state) => state.submitStatus,
      builder: (context, submitStatus) => PopScope(
        canPop: !_dirty || submitStatus == SubmitStatus.success,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && submitStatus != SubmitStatus.submitting) _confirmDiscard();
        },
        child: MultiBlocListener(
          listeners: [
            BlocListener<ChildSelectorBloc, ChildSelectorState>(
              listenWhen: (a, b) => a.selectedId != null && b.selectedId == null,
              listener: (_, _) => _clearFormFields(),
            ),
            BlocListener<ProfileRequestFormBloc, ProfileRequestFormState>(
              listenWhen: (a, b) => b.baseline != null && a.baseline != b.baseline,
              listener: (context, state) {
                final activeId = context.read<ChildSelectorBloc>().state.selectedId;
                final detail = state.baseline;
                if (detail == null || (activeId != null && detail.summary.id != activeId)) return;
                _applyBaseline(detail);
              },
            ),
            BlocListener<ProfileRequestFormBloc, ProfileRequestFormState>(
              listenWhen: (a, b) => a.submitStatus != b.submitStatus,
              listener: (context, state) {
                if (state.submitStatus == SubmitStatus.success) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.profileReqSubmitSuccess)));
                  _popRoute(true);
                } else if (state.submitStatus == SubmitStatus.failure && state.submitFailure != null) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(_submitError(context, state.submitFailure!))));
                }
              },
            ),
          ],
          child: Scaffold(
            appBar: AppBar(title: Text(l10n.profileReqCreateTitle)),
            body: SafeArea(
              child: ChildScope(
                onChanged: (child) => _resetForChild(child.id),
                builder: (context, child) => BlocBuilder<ProfileRequestFormBloc, ProfileRequestFormState>(
                  builder: (context, state) {
                    if (state.prefillStatus == LoadStatus.loading && state.baseline == null) {
                      return const Padding(padding: AppSpacing.page, child: AppSkeleton());
                    }
                    return ProfileRequestFormFields(
                      studentId: child.id,
                      prefillStatus: state.prefillStatus,
                      baseline: state.baseline,
                      busy: state.submitStatus == SubmitStatus.submitting,
                      addressController: _address,
                      healthInsuranceController: _healthInsurance,
                      allergiesController: _allergies,
                      diseaseController: _disease,
                      emergencyNameController: _emergencyName,
                      emergencyPhoneController: _emergencyPhone,
                      emergencyRelationController: _emergencyRelation,
                      bloodType: _bloodType,
                      allergyItems: _allergyItems,
                      pickers: _pickers,
                      onBloodTypeChanged: (v) => setState(() {
                        _bloodType = v;
                        _syncDirty();
                      }),
                      onAllergiesChanged: (updated) => setState(() {
                        _allergyItems = updated;
                        _syncDirty();
                      }),
                      onPickersChanged: (updated) => setState(() {
                        _pickers = updated;
                        _syncDirty();
                      }),
                      onSubmit: () => context.read<ProfileRequestFormBloc>().add(
                        ProfileRequestFormSubmitted(studentId: child.id, input: _buildFormInput()),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
