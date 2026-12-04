import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/idempotency.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/principal_operations_entities.dart';
import '../bloc/principal_operations_bloc.dart';

/// Bottom sheet đổi trạng thái học sinh (`PATCH /students/:id/status`).
Future<void> showChangeStudentStatusSheet(
  BuildContext context, {
  required PrincipalOperationsBloc bloc,
  required PrincipalStudent student,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _ChangeStudentStatusSheet(bloc: bloc, student: student),
  );
}

/// Bottom sheet chuyển lớp học sinh (`POST /students/:id/transfer` kèm `Idempotency-Key` ghim phiên).
Future<void> showTransferStudentSheet(
  BuildContext context, {
  required PrincipalOperationsBloc bloc,
  required PrincipalStudent student,
  required List<PrincipalClassroom> classrooms,
  String? pinnedIdempotencyKey,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _TransferStudentSheet(
      bloc: bloc,
      student: student,
      classrooms: classrooms,
      pinnedIdempotencyKey: pinnedIdempotencyKey,
    ),
  );
}

class _ChangeStudentStatusSheet extends StatefulWidget {
  const _ChangeStudentStatusSheet({required this.bloc, required this.student});

  final PrincipalOperationsBloc bloc;
  final PrincipalStudent student;

  @override
  State<_ChangeStudentStatusSheet> createState() => _ChangeStudentStatusSheetState();
}

class _ChangeStudentStatusSheetState extends State<_ChangeStudentStatusSheet> {
  late String _status = widget.student.status;
  final _reasonCtrl = TextEditingController();

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final statuses = [
      ('enrolled', l10n.prinStudentStatusCurrentlyEnrolled),
      ('temporarily_absent', l10n.prinStudentStatusTempAbsent),
      ('withdrawn', l10n.prinStudentStatusWithdrawn),
      ('transferred', l10n.prinStudentStatusTransferred),
      ('graduated', l10n.prinStudentStatusGraduated),
    ];

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.md + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.prinChangeStudentStatusTitle(widget.student.fullName),
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final (code, label) in statuses)
                AppFilterChip(
                  label: label,
                  selected: _status == code,
                  onSelected: (_) => setState(() => _status = code),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: l10n.prinChangeReasonLabel, controller: _reasonCtrl, maxLines: 2),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.prinSaveStatusBtn,
            onPressed: () {
              widget.bloc.add(
                StudentStatusChanged(studentId: widget.student.id, status: _status, reason: _reasonCtrl.text.trim()),
              );
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}

class _TransferStudentSheet extends StatefulWidget {
  const _TransferStudentSheet({
    required this.bloc,
    required this.student,
    required this.classrooms,
    this.pinnedIdempotencyKey,
  });

  final PrincipalOperationsBloc bloc;
  final PrincipalStudent student;
  final List<PrincipalClassroom> classrooms;
  final String? pinnedIdempotencyKey;

  @override
  State<_TransferStudentSheet> createState() => _TransferStudentSheetState();
}

class _TransferStudentSheetState extends State<_TransferStudentSheet> {
  late final String _idempotencyKey;
  String? _targetClassId;
  final _reasonCtrl = TextEditingController();
  String? _error;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    // SECURITY: Tạo và ghim DUY NHẤT 1 Idempotency-Key cho cả phiên modal chuyển lớp; KHÔNG tạo mới khi retry.
    _idempotencyKey = widget.pinnedIdempotencyKey ?? generateIdempotencyKey();
  }

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    if (_targetClassId == null) {
      setState(() => _error = l10n.prinErrSelectTargetClass);
      return;
    }
    if (_reasonCtrl.text.trim().isEmpty) {
      setState(() => _error = l10n.prinErrTransferReason);
      return;
    }
    setState(() {
      _error = null;
      _submitted = true;
    });
    widget.bloc.add(
      StudentTransferred(
        studentId: widget.student.id,
        toClassroomId: _targetClassId!,
        reason: _reasonCtrl.text.trim(),
        idempotencyKey: _idempotencyKey,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final options = widget.classrooms.where((c) => c.id != widget.student.classroomId).toList();
    return BlocConsumer<PrincipalOperationsBloc, PrincipalOperationsState>(
      bloc: widget.bloc,
      listenWhen: (a, b) => a.actionTick != b.actionTick || a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (!_submitted || !mounted) return;
        if (state.submitStatus == SubmitStatus.success) {
          Navigator.of(context).pop();
        } else if (state.submitStatus == SubmitStatus.failure) {
          setState(() {
            _error = state.submitFailure != null
                ? failureMessage(context.l10n, state.submitFailure!)
                : context.l10n.prinErrTransferFailed;
          });
        }
      },
      builder: (context, state) {
        final submitting = _submitted && state.submitStatus == SubmitStatus.submitting;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.md + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.prinTransferStudentTitle(widget.student.fullName),
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(l10n.prinCurrentClassLabel(widget.student.className), style: theme.textTheme.bodySmall),
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.prinSelectTargetClassLabel, style: theme.textTheme.labelMedium),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final cls in options)
                    AppFilterChip(
                      label: '${cls.name} (${cls.currentStudents}/${cls.maxSize})',
                      selected: _targetClassId == cls.id,
                      onSelected: (_) => setState(() {
                        _targetClassId = cls.id;
                        _error = null;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(label: l10n.prinTransferReasonRequired, controller: _reasonCtrl, maxLines: 2),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
              ],
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: submitting ? l10n.prinTransferringBtn : l10n.prinConfirmTransferBtn,
                icon: Icons.drive_file_move_outlined,
                onPressed: submitting ? null : _submit,
              ),
            ],
          ),
        );
      },
    );
  }
}
