import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../domain/entities/profile_change_request.dart';
import '../bloc/profile_requests_bloc.dart';
import '../widgets/profile_change_display_helper.dart';

/// Màn hình lịch sử yêu cầu cập nhật hồ sơ (`/parent/profile-requests`).
class ProfileRequestsPage extends StatelessWidget {
  const ProfileRequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedId = context.read<ChildSelectorBloc>().state.selectedId;
    return BlocProvider(
      create: (_) {
        final bloc = sl<ProfileRequestsBloc>();
        if (selectedId != null) bloc.add(ProfileRequestsLoaded(selectedId));
        return bloc;
      },
      child: const ProfileRequestsView(),
    );
  }
}

/// Nội dung danh sách yêu cầu cập nhật hồ sơ (tách riêng cho widget test).
class ProfileRequestsView extends StatelessWidget {
  const ProfileRequestsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<ChildSelectorBloc, ChildSelectorState>(
          listenWhen: (a, b) => a.selectedId != b.selectedId && b.selectedId == null,
          listener: (context, _) => context.read<ProfileRequestsBloc>().add(const ProfileRequestsCleared()),
        ),
        BlocListener<ProfileRequestsBloc, ProfileRequestsState>(
          listenWhen: (a, b) => b.failure != null && b.status == LoadStatus.success && a.failure != b.failure,
          listener: (context, state) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!))));
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.profileReqTitle)),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openCreate(context),
          icon: const Icon(Icons.edit_note_rounded),
          label: Text(l10n.profileReqNewButton),
        ),
        body: SafeArea(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
                child: ChildSwitcher(),
              ),
              Expanded(
                child: ChildScope(
                  onChanged: (child) => context.read<ProfileRequestsBloc>().add(ProfileRequestsLoaded(child.id)),
                  builder: (context, child) {
                    return BlocBuilder<ProfileRequestsBloc, ProfileRequestsState>(
                      builder: (context, state) {
                        return AsyncContent(
                          status: state.status,
                          failure: state.failure,
                          lastUpdated: state.lastUpdated,
                          emptyTitle: l10n.profileReqEmptyTitle,
                          emptyMessage: l10n.profileReqEmptyMessage,
                          emptyIcon: Icons.assignment_outlined,
                          onRetry: () => context.read<ProfileRequestsBloc>().add(ProfileRequestsLoaded(child.id)),
                          onRefresh: () async {
                            final bloc = context.read<ProfileRequestsBloc>();
                            bloc.add(ProfileRequestsRefreshed(child.id));
                            await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                          },
                          builder: (context) => _RequestList(
                            requests: state.requests,
                            currentStudent: state.currentStudent,
                            lastUpdated: state.lastUpdated,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openCreate(BuildContext context) async {
    final bloc = context.read<ProfileRequestsBloc>();
    final created = await context.push<bool>(ProfileRequestsPaths.create);
    if (created == true && context.mounted) {
      final studentId = context.read<ChildSelectorBloc>().state.selectedId;
      if (studentId != null) bloc.add(ProfileRequestsRefreshed(studentId));
    }
  }
}

class _RequestList extends StatelessWidget {
  const _RequestList({required this.requests, required this.currentStudent, required this.lastUpdated});

  final List<ProfileChangeRequest> requests;
  final StudentDetail? currentStudent;
  final DateTime? lastUpdated;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.sectionLarge + AppSpacing.xl,
      ),
      itemCount: requests.length + (lastUpdated != null ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        if (lastUpdated != null && index == 0) {
          return LastUpdatedLabel(time: lastUpdated);
        }
        final itemIndex = lastUpdated != null ? index - 1 : index;
        final item = requests[itemIndex];
        return _ProfileRequestCard(request: item, currentStudent: currentStudent, locale: locale);
      },
    );
  }
}

class _ProfileRequestCard extends StatelessWidget {
  const _ProfileRequestCard({required this.request, required this.currentStudent, required this.locale});

  final ProfileChangeRequest request;
  final StudentDetail? currentStudent;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final status = StatusPresentation.request(context, request.status);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.studentName.isEmpty ? l10n.profileReqTitle : request.studentName,
                      style: theme.textTheme.titleSmall,
                    ),
                    if (request.createdAt != null)
                      Text(
                        Formatters.dateTime(request.createdAt, locale),
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
              status.chip(dense: true),
            ],
          ),
          if (request.changes.isNotEmpty) ...[
            const Divider(height: AppSpacing.md),
            Text(
              l10n.profileReqChangesHeader,
              style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.xs),
            for (final change in request.changes)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        ProfileChangeDisplayHelper.fieldLabel(context, change.field),
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      flex: 3,
                      child: Text(
                        l10n.rdProfReqCompare(
                          ProfileChangeDisplayHelper.currentValueForField(
                            context,
                            field: change.field,
                            student: currentStudent,
                            locale: locale,
                          ),
                          ProfileChangeDisplayHelper.proposedValueForEntry(
                            context,
                            field: change.field,
                            rawDisplayValue: change.displayValue,
                            locale: locale,
                          ),
                        ),
                        style: theme.textTheme.bodyMedium,
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (request.reviewNote.isNotEmpty) ...[
            const Divider(height: AppSpacing.md),
            Text(
              l10n.profileReqReviewNote,
              style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(request.reviewNote, style: theme.textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}
