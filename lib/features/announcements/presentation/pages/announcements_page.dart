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
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_motion.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../domain/entities/announcement.dart';
import '../bloc/announcements_bloc.dart';

/// Màn hình danh sách thông báo lớp (`/parent/announcements`, `/teacher/announcements`).
class AnnouncementsPage extends StatelessWidget {
  const AnnouncementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final role = context.read<AuthBloc>().state.role ?? UserRole.unsupported;
    final isPrincipal = role == UserRole.principal;
    final canManage = role == UserRole.teacher || isPrincipal;
    final requireClassScope = canManage && !isPrincipal;
    final initialClassroomId = requireClassScope ? readSelectedClassroomId(context) : null;
    return BlocProvider(
      create: (_) {
        final bloc = sl<AnnouncementsBloc>();
        if (!requireClassScope || initialClassroomId != null) {
          bloc.add(AnnouncementsStarted(classroomId: initialClassroomId));
        }
        return bloc;
      },
      child: isPrincipal
          ? BlocListener<ClassSelectorBloc, ClassSelectorState>(
              listenWhen: (a, b) => a.selectedId != b.selectedId,
              listener: (context, classState) =>
                  context.read<AnnouncementsBloc>().add(AnnouncementsClassroomChanged(classState.selectedId)),
              child: AnnouncementsView(
                isTeacher: true,
                allowAllClasses: true,
                createPath: AnnouncementsPaths.newForRole(role),
              ),
            )
          : AnnouncementsView(
              isTeacher: canManage,
              requireClassScope: requireClassScope,
              createPath: AnnouncementsPaths.newForRole(role),
            ),
    );
  }
}

/// Nội dung danh sách thông báo lớp (tách riêng cho kiểm thử widget).
class AnnouncementsView extends StatelessWidget {
  const AnnouncementsView({
    super.key,
    required this.isTeacher,
    this.allowAllClasses = false,
    this.requireClassScope = false,
    this.createPath = AnnouncementsPaths.teacherNew,
  });

  final bool isTeacher;
  final bool allowAllClasses;
  final bool requireClassScope;
  final String createPath;

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<AnnouncementsBloc>()..add(const AnnouncementsRefreshed());
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  Future<void> _openCreate(BuildContext context) async {
    final created = await context.push<bool>(createPath);
    if (created == true && context.mounted) {
      context.read<AnnouncementsBloc>().add(const AnnouncementsRefreshed());
    }
  }

  Widget _buildBody(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<AnnouncementsBloc, AnnouncementsState>(
      listenWhen: (a, b) => b.failure != null && b.failure != a.failure && b.status.hasContent,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!))));
      },
      builder: (context, state) {
        final bloc = context.read<AnnouncementsBloc>();
        final content = AsyncContent(
          status: state.status,
          failure: state.failure,
          emptyTitle: l10n.announcementsEmptyTitle,
          emptyMessage: l10n.announcementsEmptyMessage,
          emptyIcon: Icons.campaign_outlined,
          onRetry: () => bloc.add(AnnouncementsStarted(classroomId: state.classroomId)),
          onRefresh: () => _refresh(context),
          builder: (_) => ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, isTeacher ? 88 : AppSpacing.xl),
            itemCount: state.items.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: LastUpdatedLabel(time: state.lastUpdated),
                );
              }
              return HnStaggerReveal(
                index: (index - 1).clamp(0, 6),
                child: _AnnouncementCard(item: state.items[index - 1]),
              );
            },
          ),
        );
        if (!allowAllClasses) return content;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PrincipalScopeBar(selectedClassroomId: state.classroomId),
            Expanded(child: content),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.announcementsTitle),
        actions: [
          if (isTeacher)
            const Padding(
              padding: EdgeInsets.only(right: AppSpacing.sm),
              child: Center(child: ClassSwitcher()),
            ),
        ],
      ),
      floatingActionButton: isTeacher
          ? FloatingActionButton.extended(
              onPressed: () => _openCreate(context),
              icon: const Icon(Icons.campaign_outlined),
              label: Text(l10n.announcementsNewAction),
            )
          : null,
      body: requireClassScope
          ? ClassScope(
              onChanged: (room) => context.read<AnnouncementsBloc>().add(AnnouncementsClassroomChanged(room.id)),
              builder: (context, _) => _buildBody(context),
            )
          : _buildBody(context),
    );
  }
}

/// Thanh lọc phạm vi lớp cho Hiệu trưởng: hỗ trợ "Tất cả lớp" (`classroomId: null`) hoặc từng lớp (PR14).
class _PrincipalScopeBar extends StatelessWidget {
  const _PrincipalScopeBar({required this.selectedClassroomId});

  final String? selectedClassroomId;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AnnouncementsBloc>();
    return BlocBuilder<ClassSelectorBloc, ClassSelectorState>(
      builder: (context, classState) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xs),
                child: AppFilterChip(
                  label: context.l10n.announcementsAllClasses,
                  selected: selectedClassroomId == null,
                  onSelected: (_) => bloc.add(const AnnouncementsClassroomChanged(null)),
                ),
              ),
              for (final room in classState.classrooms)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: AppFilterChip(
                    label: room.name,
                    selected: selectedClassroomId == room.id,
                    onSelected: (_) => bloc.add(AnnouncementsClassroomChanged(room.id)),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({required this.item});

  final Announcement item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final formattedTime = Formatters.dateTime(item.publishedAt);
    final meta = item.createdByName.isNotEmpty
        ? l10n.announcementsByAuthor(item.createdByName, formattedTime)
        : formattedTime;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.className.isNotEmpty) ...[
            AppStatusChip(label: item.className, tone: StatusTone.primary, icon: Icons.groups_outlined, dense: true),
            const SizedBox(height: AppSpacing.xs),
          ],
          Text(item.title, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(meta, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: AppSpacing.sm),
          Text(item.content, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
