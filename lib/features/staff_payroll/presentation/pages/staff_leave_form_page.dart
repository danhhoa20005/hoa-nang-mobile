import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/staff_payroll_entities.dart';
import '../bloc/staff_leave_form_bloc.dart';
import 'staff_leave_list_page.dart';

/// Màn hình tạo đơn xin nghỉ phép giáo viên (`/teacher/staff-leave/new`).
class StaffLeaveFormPage extends StatelessWidget {
  const StaffLeaveFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<StaffLeaveFormBloc>()..add(const StaffLeaveFormStarted()),
      child: const StaffLeaveFormView(),
    );
  }
}

/// Nội dung biểu mẫu xin nghỉ phép (tách riêng cho widget test).
class StaffLeaveFormView extends StatefulWidget {
  const StaffLeaveFormView({super.key});

  @override
  State<StaffLeaveFormView> createState() => _StaffLeaveFormViewState();
}

class _StaffLeaveFormViewState extends State<StaffLeaveFormView> {
  StaffLeaveType _leaveType = StaffLeaveType.annual;
  DateTime _startDate = SchoolTime.now();
  DateTime _endDate = SchoolTime.now();
  final _reason = TextEditingController();

  @override
  void initState() {
    super.initState();
    _reason.addListener(_onChanged);
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _reason
      ..removeListener(_onChanged)
      ..dispose();
    super.dispose();
  }

  Future<void> _pickStart() async {
    final picked = await pickAppDate(
      context,
      initial: _startDate,
      first: SchoolTime.now().subtract(const Duration(days: 7)),
      last: SchoolTime.now().add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _startDate = picked;
      if (_endDate.isBefore(_startDate)) _endDate = _startDate;
    });
  }

  Future<void> _pickEnd() async {
    final picked = await pickAppDate(
      context,
      initial: _endDate.isBefore(_startDate) ? _startDate : _endDate,
      first: _startDate,
      last: _startDate.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) setState(() => _endDate = picked);
  }

  String _errorMessage(BuildContext context, Failure failure) {
    final l10n = context.l10n;
    return switch (failure) {
      ValidationFailure(code: 'INVALID_REASON_LENGTH') => l10n.staffLeaveReasonLengthError,
      ValidationFailure(code: 'INVALID_DATE_RANGE') => l10n.staffLeaveDateOrderError,
      ValidationFailure(code: 'MISSING_EMPLOYEE') => l10n.staffLeaveNoEmployeeError,
      _ => failureMessage(l10n, failure),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;

    return BlocListener<StaffLeaveFormBloc, StaffLeaveFormState>(
      listenWhen: (a, b) => a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.staffLeaveSubmitSuccess)));
          context.pop(true);
        } else if (state.submitStatus == SubmitStatus.failure && state.submitFailure != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(_errorMessage(context, state.submitFailure!))));
        }
      },
      child: FormGuardScope(
        isDirty: _reason.text.trim().isNotEmpty,
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.staffLeaveCreateTitle)),
          body: SafeArea(
            child: BlocBuilder<StaffLeaveFormBloc, StaffLeaveFormState>(
              builder: (context, state) {
                if (state.employeeStatus == LoadStatus.initial || state.employeeStatus == LoadStatus.loading) {
                  return const SingleChildScrollView(padding: AppSpacing.page, child: AppSkeleton());
                }
                if (state.employeeStatus == LoadStatus.failure && state.employeeFailure != null) {
                  return AppErrorState(
                    failure: state.employeeFailure!,
                    onRetry: () => context.read<StaffLeaveFormBloc>().add(const StaffLeaveFormStarted()),
                  );
                }
                final busy = state.submitStatus == SubmitStatus.submitting;
                final reasonError =
                    state.submitStatus == SubmitStatus.failure &&
                        state.submitFailure is ValidationFailure &&
                        state.submitFailure?.code == 'INVALID_REASON_LENGTH'
                    ? l10n.staffLeaveReasonLengthError
                    : null;

                return ListView(
                  padding: AppSpacing.page,
                  children: [
                    DropdownButtonFormField<StaffLeaveType>(
                      initialValue: _leaveType,
                      decoration: InputDecoration(labelText: l10n.staffLeaveTypeLabel),
                      items: [
                        for (final type in StaffLeaveType.values)
                          DropdownMenuItem(value: type, child: Text(staffLeaveTypeLabel(context, type))),
                      ],
                      onChanged: busy
                          ? null
                          : (v) {
                              if (v != null) setState(() => _leaveType = v);
                            },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: busy ? null : _pickStart,
                            icon: const Icon(Icons.calendar_today_outlined, size: AppSizes.iconSm),
                            label: Text('${l10n.staffLeaveStartDate}: ${Formatters.date(_startDate, locale)}'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: busy ? null : _pickEnd,
                            icon: const Icon(Icons.event_outlined, size: AppSizes.iconSm),
                            label: Text('${l10n.staffLeaveEndDate}: ${Formatters.date(_endDate, locale)}'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      label: l10n.staffLeaveReason,
                      hint: l10n.staffLeaveReasonHint,
                      controller: _reason,
                      enabled: !busy,
                      maxLines: 4,
                      maxLength: 500,
                      errorText: reasonError,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: l10n.staffLeaveSubmit,
                      icon: Icons.send_outlined,
                      loading: busy,
                      onPressed: () => context.read<StaffLeaveFormBloc>().add(
                        StaffLeaveFormSubmitted(
                          leaveType: _leaveType,
                          startDate: _startDate,
                          endDate: _endDate,
                          reason: _reason.text,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
