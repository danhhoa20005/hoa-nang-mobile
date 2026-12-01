import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/staff_timekeeping_entities.dart';
import '../bloc/my_timekeeping_bloc.dart';

/// Mở bottom sheet tạo phiếu đề nghị chấm công bù (`POST /timekeeping/corrections`).
///
/// NOTE: Giữ sheet mở trong lúc gửi để nếu API báo lỗi, toàn bộ nội dung
/// (ngày, giờ, lý do) vẫn được giữ nguyên cho giáo viên chỉnh sửa và gửi lại.
Future<bool?> showCorrectionRequestSheet(BuildContext context, {required MyTimekeepingBloc bloc}) {
  return showAppBottomSheet<bool>(
    context,
    builder: (_) => BlocProvider<MyTimekeepingBloc>.value(value: bloc, child: const _CorrectionRequestForm()),
  );
}

class _CorrectionRequestForm extends StatefulWidget {
  const _CorrectionRequestForm();

  @override
  State<_CorrectionRequestForm> createState() => _CorrectionRequestFormState();
}

class _CorrectionRequestFormState extends State<_CorrectionRequestForm> {
  DateTime _workDate = SchoolTime.now();
  String _adjustmentType = 'MISSING_CHECK_IN';
  TimeOfDay _requestedTime = const TimeOfDay(hour: 7, minute: 30);
  final _reason = TextEditingController();
  bool _showReasonError = false;
  bool _submittedFromSheet = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  String _formatTime(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _pickDate() async {
    final today = SchoolTime.now();
    final picked = await pickAppDate(
      context,
      initial: _workDate,
      first: today.subtract(const Duration(days: 60)),
      last: today,
    );
    if (picked != null && mounted) setState(() => _workDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _requestedTime,
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child ?? const SizedBox.shrink(),
      ),
    );
    if (picked != null && mounted) setState(() => _requestedTime = picked);
  }

  void _submit() {
    final cleanReason = _reason.text.trim();
    if (cleanReason.isEmpty) {
      setState(() => _showReasonError = true);
      return;
    }
    setState(() => _submittedFromSheet = true);
    context.read<MyTimekeepingBloc>().add(
      TimekeepingCorrectionSubmitted(
        CorrectionRequestInput(
          workDate: SchoolTime.dateKey(_workDate),
          adjustmentType: _adjustmentType,
          requestedTime: _formatTime(_requestedTime),
          reason: cleanReason,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return BlocConsumer<MyTimekeepingBloc, MyTimekeepingState>(
      listenWhen: (a, b) => _submittedFromSheet && a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success && mounted) {
          Navigator.of(context).pop(true);
        }
      },
      builder: (context, state) {
        final submitting = state.submitStatus == SubmitStatus.submitting;
        final inlineError = _submittedFromSheet && state.submitStatus == SubmitStatus.failure
            ? state.submitFailure
            : null;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.timekeepingCorrectionTitle, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.md),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment<String>(value: 'MISSING_CHECK_IN', label: Text(l10n.timekeepingMissingCheckIn)),
                    ButtonSegment<String>(value: 'MISSING_CHECK_OUT', label: Text(l10n.timekeepingMissingCheckOut)),
                  ],
                  selected: {_adjustmentType},
                  onSelectionChanged: submitting
                      ? null
                      : (v) {
                          if (v.isEmpty) return;
                          setState(() {
                            _adjustmentType = v.first;
                            _requestedTime = _adjustmentType == 'MISSING_CHECK_OUT'
                                ? const TimeOfDay(hour: 17, minute: 0)
                                : const TimeOfDay(hour: 7, minute: 30);
                          });
                        },
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: submitting ? null : _pickDate,
                        icon: const Icon(Icons.calendar_today_outlined, size: AppSizes.iconSm),
                        label: Text('${l10n.timekeepingCorrectionDate}: ${Formatters.date(_workDate, locale)}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: submitting ? null : _pickTime,
                        icon: const Icon(Icons.access_time_rounded, size: AppSizes.iconSm),
                        label: Text('${l10n.timekeepingRequestedTime}: ${_formatTime(_requestedTime)}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  label: l10n.timekeepingCorrectionReason,
                  hint: l10n.timekeepingCorrectionReasonHint,
                  controller: _reason,
                  enabled: !submitting,
                  maxLines: 3,
                  maxLength: 500,
                  errorText: _showReasonError ? l10n.commonRequiredField : null,
                  onChanged: (_) {
                    if (_showReasonError) setState(() => _showReasonError = false);
                  },
                ),
                if (inlineError != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Semantics(
                    liveRegion: true,
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(color: theme.colorScheme.errorContainer, borderRadius: AppRadius.input),
                      child: Text(
                        failureMessage(l10n, inlineError),
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onErrorContainer),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: l10n.commonSend,
                  icon: Icons.send_outlined,
                  loading: submitting,
                  onPressed: submitting ? null : _submit,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
