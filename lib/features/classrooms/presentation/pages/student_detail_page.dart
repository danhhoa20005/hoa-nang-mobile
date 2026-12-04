import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_content.dart';
import '../bloc/student_detail_bloc.dart';
import '../widgets/student_detail_sections.dart';

/// `/teacher/students/:studentId` — hồ sơ chi tiết học sinh và chuyên cần 30 ngày.
class StudentDetailPage extends StatelessWidget {
  const StudentDetailPage({super.key, required this.studentId});

  final String studentId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<StudentDetailBloc>()..add(StudentDetailStarted(studentId)),
      child: const StudentDetailView(),
    );
  }
}

class StudentDetailView extends StatelessWidget {
  const StudentDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<StudentDetailBloc, StudentDetailState>(
      listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status.hasContent,
      listener: (context, s) =>
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, s.failure!)))),
      builder: (context, state) {
        final bloc = context.read<StudentDetailBloc>();
        return Scaffold(
          appBar: AppBar(title: Text(state.detail?.summary.fullName ?? l10n.classroomsStudentDetailTitle)),
          body: AsyncContent(
            status: state.status,
            failure: state.failure,
            lastUpdated: state.lastUpdated,
            onRetry: () => bloc.add(const StudentDetailRefreshed()),
            onRefresh: () async {
              bloc.add(const StudentDetailRefreshed());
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
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.state});

  final StudentDetailState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final detail = state.detail!;
    final theme = Theme.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      children: [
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
        const SizedBox(height: AppSpacing.sm),
        StudentHealthAlertCard(detail: detail),
        AppSectionHeader(title: l10n.classroomsBasicInfoTitle),
        StudentBasicInfoCard(detail: detail),
        AppSectionHeader(title: l10n.classroomsAuthorizedPickersTitle),
        StudentPickersSection(pickers: detail.authorizedPickers),
        StudentHealthRecordsSection(detail: detail),
        AppSectionHeader(title: l10n.classroomsAttendance30dTitle),
        StudentAttendanceHistorySection(
          state: state,
          onRetry: () => context.read<StudentDetailBloc>().add(const StudentDetailAttendanceRetried()),
        ),
      ],
    );
  }
}
