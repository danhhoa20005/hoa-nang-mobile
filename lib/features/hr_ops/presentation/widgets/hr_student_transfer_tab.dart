import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/hr_staffing_entities.dart';
import '../bloc/hr_staffing_bloc.dart';

/// Phân đoạn 3 của Tab 2 — Tìm học sinh, xem lịch sử chuyển lớp và chuyển lớp (`Idempotency-Key`).
class HrStudentTransferTab extends StatelessWidget {
  const HrStudentTransferTab({super.key, required this.state});

  final HrStaffingState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrStaffingBloc>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSearchBar(
          hint: 'Tìm học sinh theo họ tên hoặc mã HS...',
          onChanged: (q) => bloc.add(HrStudentSearchChanged(q)),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (state.studentsLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (state.students.isEmpty)
          const AppEmptyState(
            icon: Icons.child_care_outlined,
            title: 'Không tìm thấy học sinh phù hợp',
            message: 'Nhập họ tên hoặc mã học sinh để thực hiện chuyển lớp.',
          )
        else
          for (final student in state.students) ...[
            _StudentTransferCard(
              student: student,
              onTransfer: () => _openTransferSheet(context, bloc, student),
              onHistory: () => _openHistorySheet(context, bloc, student),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }

  Future<void> _openTransferSheet(BuildContext context, HrStaffingBloc bloc, HrStudentItem student) async {
    final targetOptions = state.classrooms.where((c) => c.id != student.classroomId).toList(growable: false);
    if (targetOptions.isEmpty) {
      showLucianPopupToast(context, message: 'Chưa có lớp học khác để chuyển đến.', tone: LucianToastTone.warning);
      return;
    }
    final res = await showAppBottomSheet<({String toClassroomId, String reason})>(
      context,
      builder: (_) => _TransferStudentSheet(student: student, classrooms: targetOptions),
    );
    if (res != null && context.mounted) {
      bloc.add(HrStudentTransferred(studentId: student.id, toClassroomId: res.toClassroomId, reason: res.reason));
    }
  }

  void _openHistorySheet(BuildContext context, HrStaffingBloc bloc, HrStudentItem student) {
    bloc.add(HrStudentTransferHistoryRequested(student.id));
    showAppBottomSheet<void>(
      context,
      builder: (_) => BlocProvider<HrStaffingBloc>.value(
        value: bloc,
        child: _TransferHistorySheet(student: student),
      ),
    );
  }
}

class _StudentTransferCard extends StatelessWidget {
  const _StudentTransferCard({required this.student, required this.onTransfer, required this.onHistory});

  final HrStudentItem student;
  final VoidCallback onTransfer;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(student.fullName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              '${student.studentCode} · Lớp hiện tại: ${student.className.isEmpty ? 'Chưa xếp lớp' : student.className}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(
              label: student.schoolYear.isEmpty ? 'Đang học' : student.schoolYear,
              tone: StatusTone.primary,
              dense: true,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              OutlinedButton.icon(
                onPressed: onTransfer,
                icon: const Icon(Icons.compare_arrows_rounded, size: 16),
                label: const Text('Chuyển lớp'),
              ),
              TextButton.icon(
                onPressed: onHistory,
                icon: const Icon(Icons.history_rounded, size: 16),
                label: const Text('Lịch sử chuyển lớp'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TransferStudentSheet extends StatefulWidget {
  const _TransferStudentSheet({required this.student, required this.classrooms});

  final HrStudentItem student;
  final List<ClassroomOption> classrooms;

  @override
  State<_TransferStudentSheet> createState() => _TransferStudentSheetState();
}

class _TransferStudentSheetState extends State<_TransferStudentSheet> {
  late String _toClassroomId = widget.classrooms.first.id;
  final _reasonCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Chuyển lớp — ${widget.student.fullName}',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Lớp hiện tại: ${widget.student.className}',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (_error != null) ...[
            Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
            const SizedBox(height: AppSpacing.xs),
          ],
          DropdownButtonFormField<String>(
            initialValue: _toClassroomId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Lớp chuyển đến *'),
            items: [
              for (final cls in widget.classrooms)
                DropdownMenuItem(
                  value: cls.id,
                  child: Text('${cls.name} (${cls.currentStudents}/${cls.maxSize} HS · ${cls.schoolYear})'),
                ),
            ],
            onChanged: (v) => setState(() => _toClassroomId = v ?? widget.classrooms.first.id),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Lý do chuyển lớp *', controller: _reasonCtrl, maxLines: 2),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Xác nhận chuyển lớp',
            icon: Icons.compare_arrows_rounded,
            onPressed: () {
              final reason = _reasonCtrl.text.trim();
              if (reason.isEmpty) {
                setState(() => _error = 'Vui lòng nhập lý do chuyển lớp.');
                return;
              }
              Navigator.of(context).pop((toClassroomId: _toClassroomId, reason: reason));
            },
          ),
        ],
      ),
    );
  }
}

class _TransferHistorySheet extends StatelessWidget {
  const _TransferHistorySheet({required this.student});

  final HrStudentItem student;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Lịch sử chuyển lớp — ${student.fullName}',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          BlocBuilder<HrStaffingBloc, HrStaffingState>(
            buildWhen: (p, c) =>
                p.transferHistoryStatus != c.transferHistoryStatus || p.transferHistory != c.transferHistory,
            builder: (context, state) {
              if (state.transferHistoryStatus == LoadStatus.loading) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (state.transferHistory.isEmpty) {
                return const AppEmptyState(icon: Icons.history_rounded, title: 'Học sinh chưa từng chuyển lớp');
              }
              return Column(
                children: [
                  for (final rec in state.transferHistory) ...[
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${rec.fromClassName} → ${rec.toClassName}',
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'Ngày hiệu lực: ${Formatters.date(rec.effectiveDate)} · Bởi ${rec.transferredByName}',
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                          if (rec.reason.isNotEmpty) Text('Lý do: ${rec.reason}', style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
