import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../students/domain/entities/student.dart';
import '../bloc/student_detail_bloc.dart';
import '../widgets/student_detail_sections.dart';
import '../widgets/student_growth_sheet.dart';
import '../widgets/student_monthly_attendance_sheet.dart';
import '../widgets/student_vaccination_sheet.dart';
import '../widgets/teacher_student_form_sheet.dart';

/// `/teacher/students/:studentId` — hồ sơ chi tiết học sinh, chuyển lớp, cân đo, tiêm chủng và chuyên cần.
class StudentDetailPage extends StatelessWidget {
  const StudentDetailPage({super.key, required this.studentId});

  final String studentId;

  @override
  Widget build(BuildContext context) {
    final attendanceEnabled = isTenantModuleEnabled(context, TenantModules.attendance);
    final nutritionEnabled = isTenantModuleEnabled(context, TenantModules.nutrition);
    return BlocProvider(
      create: (_) => sl<StudentDetailBloc>()
        ..add(
          StudentDetailStarted(studentId, attendanceEnabled: attendanceEnabled, nutritionEnabled: nutritionEnabled),
        ),
      child: const StudentDetailView(),
    );
  }
}

class StudentDetailView extends StatelessWidget {
  const StudentDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final attendanceEnabled = isTenantModuleEnabled(context, TenantModules.attendance);
    final nutritionEnabled = isTenantModuleEnabled(context, TenantModules.nutrition);
    return MultiBlocListener(
      listeners: [
        BlocListener<StudentDetailBloc, StudentDetailState>(
          listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status.hasContent,
          listener: (context, s) =>
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, s.failure!)))),
        ),
        BlocListener<StudentDetailBloc, StudentDetailState>(
          listenWhen: (a, b) =>
              a.mutationStatus != b.mutationStatus &&
              b.mutationStatus == SubmitStatus.failure &&
              b.mutationFailure != null &&
              b.mutationFailure is! TimeoutFailure &&
              b.mutationFailure is! NetworkFailure,
          listener: (context, s) => ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(failureMessage(l10n, s.mutationFailure!)))),
        ),
      ],
      child: BlocBuilder<StudentDetailBloc, StudentDetailState>(
        builder: (context, state) {
          final bloc = context.read<StudentDetailBloc>();
          return Scaffold(
            appBar: AppBar(title: Text(state.detail?.summary.fullName ?? l10n.classroomsStudentDetailTitle)),
            body: AsyncContent(
              status: state.status,
              failure: state.failure,
              lastUpdated: state.lastUpdated,
              onRetry: () => bloc.add(
                StudentDetailRefreshed(attendanceEnabled: attendanceEnabled, nutritionEnabled: nutritionEnabled),
              ),
              onRefresh: () async {
                bloc.add(
                  StudentDetailRefreshed(attendanceEnabled: attendanceEnabled, nutritionEnabled: nutritionEnabled),
                );
                await awaitBlocIdle(bloc, (s) => s.status.isBusy);
              },
              builder: (context) => _DetailBody(state: state),
            ),
            bottomNavigationBar: state.detail == null
                ? null
                : SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
                      child: AppButton(
                        label: l10n.classroomsMessageParent,
                        icon: Icons.chat_bubble_outline_rounded,
                        onPressed: () => context.push(ClassroomsPaths.teacherContacts),
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.state});

  final StudentDetailState state;

  Future<void> _openEditStudent(BuildContext context, StudentDetail detail) async {
    final outcome = await showTeacherStudentFormSheet(context, existingDetail: detail);
    if (!context.mounted || outcome == null) return;
    final bloc = context.read<StudentDetailBloc>();
    if (outcome.forbidden) {
      bloc.add(const StudentDetailUpdated(null, forbidden: true));
      return;
    }
    if (outcome.saved != null) {
      bloc.add(StudentDetailUpdated(outcome.saved));
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.rdClsStudentFormSaved)));
    }
  }

  Future<void> _confirmDeleteGrowth(BuildContext context, StudentDetail detail, GrowthRecord record) async {
    final id = record.id;
    if (id == null || id.isEmpty) return;
    final l10n = context.l10n;
    final period = record.month.isNotEmpty ? record.month : Formatters.date(record.date);
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.rdClsGrowthDeleteTitle,
      message: l10n.rdClsGrowthDeleteBody(period, detail.summary.fullName),
      destructive: true,
    );
    if (confirmed && context.mounted) {
      context.read<StudentDetailBloc>().add(StudentGrowthDeleteRequested(id));
    }
  }

  Future<void> _confirmDeleteVax(BuildContext context, StudentDetail detail, VaccinationRecord record) async {
    final id = record.id;
    if (id == null || id.isEmpty) return;
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.rdClsVaxDeleteTitle,
      message: l10n.rdClsVaxDeleteBody(record.name, detail.summary.fullName),
      destructive: true,
    );
    if (confirmed && context.mounted) {
      context.read<StudentDetailBloc>().add(StudentVaccinationDeleteRequested(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final detail = state.detail!;
    final theme = Theme.of(context);
    final bloc = context.read<StudentDetailBloc>();
    final canMutate = !state.mutationForbidden && isTenantModuleEnabled(context, TenantModules.students);
    final canCare = isTenantModuleEnabled(context, TenantModules.dailyCare);
    final canAttendance = isTenantModuleEnabled(context, TenantModules.attendance);
    final hasUnknownMutation =
        state.mutationStatus == SubmitStatus.failure &&
        (state.mutationFailure is TimeoutFailure || state.mutationFailure is NetworkFailure);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      children: [
        if (hasUnknownMutation) ...[
          AppUnknownWriteState(
            title: l10n.acctUnknownWriteTitle,
            message: l10n.acctUnknownWriteFallback,
            reconcileLabel: l10n.attendanceReloadStatus,
            onReconcile: () => bloc
              ..add(const StudentDetailMutationCleared())
              ..add(
                StudentDetailRefreshed(
                  attendanceEnabled: readTenantModuleEnabled(context, TenantModules.attendance),
                  nutritionEnabled: readTenantModuleEnabled(context, TenantModules.nutrition),
                ),
              ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        AppCard(
          padding: AppSpacing.card,
          child: Row(
            children: [
              AppAvatar(
                name: detail.summary.fullName,
                photoUrl: detail.summary.avatarUrl,
                size: AppSizes.avatarLg,
                highlightFrame: true,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(detail.summary.fullName, style: theme.textTheme.titleMedium),
                    if (detail.summary.className.isNotEmpty)
                      Text(
                        detail.summary.className,
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    const SizedBox(height: AppSpacing.xxs),
                    LastUpdatedLabel(time: state.lastUpdated),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (canCare || canAttendance || canMutate) ...[
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (canCare)
                AppButton(
                  label: l10n.rdClsOpenPersonalCareBtn,
                  icon: Icons.favorite_border_rounded,
                  variant: AppButtonVariant.tonal,
                  expand: false,
                  onPressed: () => context.go(AppPaths.teacherCare),
                ),
              if (canAttendance)
                AppButton(
                  label: l10n.rdClsOpenMonthlyAttBtn,
                  icon: Icons.calendar_month_outlined,
                  variant: AppButtonVariant.outlined,
                  expand: false,
                  onPressed: () => showStudentMonthlyAttendanceSheet(
                    context,
                    studentId: detail.summary.id,
                    studentName: detail.summary.fullName,
                  ),
                ),
              if (canMutate)
                AppButton(
                  label: l10n.rdClsEditStudentBtn,
                  icon: Icons.edit_outlined,
                  variant: AppButtonVariant.outlined,
                  expand: false,
                  onPressed: () => _openEditStudent(context, detail),
                ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        StudentHealthAlertCard(detail: detail),
        AppSectionHeader(title: l10n.classroomsBasicInfoTitle),
        StudentBasicInfoCard(detail: detail),
        if (detail.parents.isNotEmpty) ...[
          AppSectionHeader(title: l10n.rdClsParentContactsSection),
          StudentParentsSection(parents: detail.parents),
        ],
        AppSectionHeader(title: l10n.classroomsAuthorizedPickersTitle),
        StudentPickersSection(pickers: detail.authorizedPickers),
        AppSectionHeader(title: l10n.rdHealthTransferHistorySection),
        StudentTransferHistorySection(
          state: state,
          onRetry: () => bloc.add(const StudentDetailTransferHistoryRetried()),
        ),
        StudentHealthRecordsSection(
          detail: detail,
          canMutate: canMutate,
          onAddGrowth: () => showStudentGrowthSheet(context, detail: detail, bloc: bloc),
          onDeleteGrowth: (g) => _confirmDeleteGrowth(context, detail, g),
          onAddVaccination: () => showStudentVaccinationSheet(context, detail: detail, bloc: bloc),
          onDeleteVaccination: (v) => _confirmDeleteVax(context, detail, v),
        ),
        AppSectionHeader(title: l10n.classroomsAttendance30dTitle),
        StudentAttendanceHistorySection(state: state, onRetry: () => bloc.add(const StudentDetailAttendanceRetried())),
      ],
    );
  }
}
