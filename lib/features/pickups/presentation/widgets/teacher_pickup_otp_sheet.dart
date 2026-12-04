import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/pickup_entities.dart';
import '../bloc/teacher_pickup_otp_bloc.dart';
import 'pickup_record_card.dart';
import 'teacher_pickup_otp_verify_step.dart';

/// Mở bottom sheet xác minh người đón hộ bằng OTP 6 số (Khoa `/pickups/pickup-otp`).
Future<PickupRecord?> showTeacherPickupOtpSheet(BuildContext context, {PickupRosterItem? preselected}) {
  return showModalBottomSheet<PickupRecord>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => BlocProvider(
      create: (_) {
        final bloc = sl<TeacherPickupOtpBloc>();
        if (preselected != null) {
          bloc.add(
            TeacherPickupOtpStudentSelected(
              PickupStudentSearchItem(
                id: preselected.studentId,
                fullName: preselected.fullName,
                studentCode: preselected.studentCode,
                className: preselected.className,
              ),
            ),
          );
        } else {
          bloc.add(const TeacherPickupOtpSearchChanged(''));
        }
        return bloc;
      },
      child: const TeacherPickupOtpSheet(),
    ),
  );
}

/// Giao diện 2 bước: (1) Chọn học sinh & nhập người đón hộ → gửi OTP; (2) Nhập 6 số OTP để xác minh.
class TeacherPickupOtpSheet extends StatefulWidget {
  const TeacherPickupOtpSheet({super.key, this.now});

  final DateTime Function()? now;

  @override
  State<TeacherPickupOtpSheet> createState() => _TeacherPickupOtpSheetState();
}

class _TeacherPickupOtpSheetState extends State<TeacherPickupOtpSheet> {
  final _search = TextEditingController();
  final _fullName = TextEditingController();
  final _phone = TextEditingController();
  final _idLast4 = TextEditingController();
  final _vehiclePlate = TextEditingController();
  final _otp = TextEditingController();
  String _relationship = PreschoolEnums.defaultPickerRelation;
  String _vehicleType = PreschoolEnums.defaultVehicleType;

  void _resetPickerForm() {
    _fullName.clear();
    _phone.clear();
    _idLast4.clear();
    _vehiclePlate.clear();
    _otp.clear();
    setState(() {
      _relationship = PreschoolEnums.defaultPickerRelation;
      _vehicleType = PreschoolEnums.defaultVehicleType;
    });
  }

  @override
  void dispose() {
    for (final c in [_search, _fullName, _phone, _idLast4, _vehiclePlate, _otp]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return MultiBlocListener(
      listeners: [
        BlocListener<TeacherPickupOtpBloc, TeacherPickupOtpState>(
          listenWhen: (a, b) => a.verifiedRecord != b.verifiedRecord && b.verifiedRecord != null,
          listener: (context, state) => Navigator.of(context).pop(state.verifiedRecord),
        ),
        // SAFETY (HN-R07): Xóa sạch form người đón & OTP mỗi khi đổi/bỏ chọn học sinh
        // để tránh gửi nhầm thông tin của học sinh trước sang học sinh mới.
        BlocListener<TeacherPickupOtpBloc, TeacherPickupOtpState>(
          listenWhen: (a, b) => a.selectedStudent?.id != b.selectedStudent?.id,
          listener: (_, _) => _resetPickerForm(),
        ),
      ],
      child: BlocBuilder<TeacherPickupOtpBloc, TeacherPickupOtpState>(
        builder: (context, state) {
          final requesting = state.requestStatus == SubmitStatus.submitting;
          final verifying = state.verifyStatus == SubmitStatus.submitting;
          return Padding(
            padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.md + bottomInset),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.pickupsOtpTitle, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.pickupsOtpSubtitle,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (state.isWaitingOtp)
                    TeacherPickupOtpVerifyStep(
                      challenge: state.challenge!,
                      otpController: _otp,
                      verifying: verifying,
                      isExpired: state.isExpired,
                      now: widget.now,
                    )
                  else
                    _buildRequestStep(context, state, requesting),
                  if (state.unknownOutcome) ...[
                    const SizedBox(height: AppSpacing.sm),
                    AppNoticeBanner(
                      message: l10n.pickupsOtpUnknownOutcome,
                      tone: StatusTone.warning,
                      icon: Icons.wifi_off_rounded,
                    ),
                  ] else if (state.actionFailure != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      pickupFailureMessage(l10n, state.actionFailure!),
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRequestStep(BuildContext context, TeacherPickupOtpState state, bool requesting) {
    final l10n = context.l10n;
    final selected = state.selectedStudent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (selected == null) ...[
          _buildStudentSearch(context, state),
        ] else ...[
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(selected.fullName, style: Theme.of(context).textTheme.titleSmall),
                      if (selected.className.isNotEmpty || selected.studentCode.isNotEmpty)
                        Text([selected.className, selected.studentCode].where((v) => v.isNotEmpty).join(' · ')),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: state.isBusy
                      ? null
                      : () => context.read<TeacherPickupOtpBloc>().add(const TeacherPickupOtpStudentCleared()),
                  child: Text(l10n.pickupsOtpChangeStudent),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: l10n.pickupsOtpPickerName, controller: _fullName, enabled: !requesting),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.pickupsOtpPickerPhone,
            controller: _phone,
            keyboardType: TextInputType.phone,
            enabled: !requesting,
          ),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: _relationship,
            decoration: InputDecoration(labelText: l10n.pickupsOtpRelationship),
            items: [
              for (final r in PreschoolEnums.pickerRelations)
                DropdownMenuItem(value: r, child: Text(PreschoolEnums.pickerRelationLabel(r))),
            ],
            onChanged: requesting
                ? null
                : (v) => setState(() => _relationship = v ?? PreschoolEnums.defaultPickerRelation),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.pickupsOtpIdLast4,
            controller: _idLast4,
            keyboardType: TextInputType.number,
            maxLength: 4,
            enabled: !requesting,
          ),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: _vehicleType,
            decoration: InputDecoration(labelText: l10n.profileReqPickerVehicleType),
            items: [
              for (final v in PreschoolEnums.vehicleTypes)
                DropdownMenuItem(value: v, child: Text(PreschoolEnums.vehicleTypeLabel(v))),
            ],
            onChanged: requesting ? null : (v) => setState(() => _vehicleType = v ?? PreschoolEnums.defaultVehicleType),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.profileReqPickerVehiclePlate,
            controller: _vehiclePlate,
            textCapitalization: TextCapitalization.characters,
            enabled: !requesting,
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.pickupsOtpSendAction,
            icon: Icons.sms_outlined,
            loading: requesting,
            onPressed: requesting
                ? null
                : () => context.read<TeacherPickupOtpBloc>().add(
                    TeacherPickupOtpRequested(
                      RequestPickupOtpParams(
                        studentId: selected.id,
                        fullName: _fullName.text,
                        phone: _phone.text,
                        relationship: _relationship,
                        identityCardLast4: _idLast4.text,
                        vehicleType: _vehicleType,
                        vehiclePlate: _vehiclePlate.text,
                      ),
                    ),
                  ),
          ),
        ],
      ],
    );
  }

  Widget _buildStudentSearch(BuildContext context, TeacherPickupOtpState state) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: l10n.pickupsSearchHint,
          controller: _search,
          prefixIcon: Icons.search,
          onChanged: (q) => context.read<TeacherPickupOtpBloc>().add(TeacherPickupOtpSearchChanged(q)),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (state.searchStatus == LoadStatus.loading)
          const LinearProgressIndicator(minHeight: 2)
        else if (state.searchStatus == LoadStatus.failure && state.searchFailure != null)
          AppErrorState(
            failure: state.searchFailure!,
            compact: true,
            onRetry: () => context.read<TeacherPickupOtpBloc>().add(TeacherPickupOtpSearchChanged(_search.text)),
          )
        else if (state.searchStatus == LoadStatus.empty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Text(
              l10n.pickupsOtpSearchEmpty,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          )
        else if (state.searchResults.isNotEmpty) ...[
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: state.searchResults.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final s = state.searchResults[i];
              return ListTile(
                dense: true,
                title: Text(s.fullName),
                subtitle: Text([s.className, s.studentCode].where((v) => v.isNotEmpty).join(' · ')),
                onTap: () => context.read<TeacherPickupOtpBloc>().add(TeacherPickupOtpStudentSelected(s)),
              );
            },
          ),
          if (state.searchFailure != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: AppErrorState(
                failure: state.searchFailure!,
                compact: true,
                onRetry: () => context.read<TeacherPickupOtpBloc>().add(const TeacherPickupOtpSearchNextPage()),
              ),
            ),
          if (state.hasMoreSearchResults)
            TextButton.icon(
              onPressed: state.isLoadingMore
                  ? null
                  : () => context.read<TeacherPickupOtpBloc>().add(const TeacherPickupOtpSearchNextPage()),
              icon: state.isLoadingMore
                  ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.expand_more),
              label: Text(l10n.pickupsOtpLoadMore),
            ),
        ],
      ],
    );
  }
}
