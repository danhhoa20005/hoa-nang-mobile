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
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../domain/entities/announcement.dart';
import '../bloc/announcements_bloc.dart';

ChildSelectorBloc? _maybeChildBloc(BuildContext context) {
  try {
    return context.read<ChildSelectorBloc>();
  } on ProviderNotFoundException {
    return null;
  }
}

/// Màn hình danh sách thông báo lớp (`/parent/announcements`, `/teacher/announcements`).
class AnnouncementsPage extends StatelessWidget {
  const AnnouncementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final role = context.read<AuthBloc>().state.role ?? UserRole.unsupported;
    final isPrincipal = role == UserRole.principal;
    final isParent = role == UserRole.parent;
    final canManage = role == UserRole.teacher || isPrincipal;
    final requireClassScope = canManage && !isPrincipal;
    final childBloc = isParent ? _maybeChildBloc(context) : null;
    final parentChildClassroomId = childBloc?.state.selected?.classroomId;
    final initialClassroomId = requireClassScope
        ? readSelectedClassroomId(context)
        : (isParent ? parentChildClassroomId : null);

    Widget view = AnnouncementsView(
      isTeacher: canManage,
      allowAllClasses: isPrincipal,
      requireClassScope: requireClassScope,
      createPath: AnnouncementsPaths.newForRole(role),
    );
    if (isPrincipal) {
      view = BlocListener<ClassSelectorBloc, ClassSelectorState>(
        listenWhen: (a, b) => a.selectedId != b.selectedId,
        listener: (context, classState) =>
            context.read<AnnouncementsBloc>().add(AnnouncementsClassroomChanged(classState.selectedId)),
        child: view,
      );
    } else if (isParent && childBloc != null) {
      view = BlocListener<ChildSelectorBloc, ChildSelectorState>(
        listenWhen: (a, b) => a.selectedId != b.selectedId || a.selected?.classroomId != b.selected?.classroomId,
        listener: (context, childState) =>
            context.read<AnnouncementsBloc>().add(AnnouncementsParentChildChanged(childState.selected?.classroomId)),
        child: view,
      );
    }

    return BlocProvider(
      create: (_) {
        final bloc = sl<AnnouncementsBloc>();
        if (!requireClassScope || initialClassroomId != null) {
          bloc.add(
            AnnouncementsStarted(
              classroomId: initialClassroomId,
              childClassroomId: isParent ? parentChildClassroomId : null,
            ),
          );
        }
        return bloc;
      },
      child: view,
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

  void _navigateParentTab(BuildContext context, String path) {
    if (GoRouter.maybeOf(context) != null) {
      context.go(path);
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
        final visibleItems = state.visibleItems;
        final hasLoadMore = state.hasMoreVisible;
        final content = AsyncContent(
          status: state.status,
          failure: state.failure,
          emptyTitle: l10n.announcementsEmptyTitle,
          emptyMessage: l10n.announcementsEmptyMessage,
          emptyIcon: Icons.campaign_outlined,
          onRetry: () =>
              bloc.add(AnnouncementsStarted(classroomId: state.classroomId, childClassroomId: state.childClassroomId)),
          onRefresh: () => _refresh(context),
          builder: (_) => ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, isTeacher ? 88 : AppSpacing.xl),
            itemCount: visibleItems.length + 1 + (hasLoadMore ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: LastUpdatedLabel(time: state.lastUpdated),
                );
              }
              final itemIdx = index - 1;
              if (itemIdx >= visibleItems.length) {
                return AppButton(
                  label: l10n.rdAnnLoadMore,
                  icon: Icons.expand_more_rounded,
                  variant: AppButtonVariant.outlined,
                  onPressed: () => bloc.add(const AnnouncementsLoadMoreRequested()),
                );
              }
              final item = visibleItems[itemIdx];
              final itemDateKey = item.publishedAt == null ? null : SchoolTime.dateKey(item.publishedAt!);
              final matchesChildClass =
                  state.childClassroomId == null ||
                  item.classroomId.isEmpty ||
                  item.classroomId == state.childClassroomId;
              final hasSameDayCare =
                  !isTeacher &&
                  itemDateKey != null &&
                  matchesChildClass &&
                  state.careReportDateKeys.contains(itemDateKey);
              return _AnnouncementCard(
                item: item,
                isParent: !isTeacher,
                hasSameDayCareReport: hasSameDayCare,
                onOpenCareSameDay: hasSameDayCare
                    ? () => _navigateParentTab(context, '${AppPaths.parentCare}?date=$itemDateKey')
                    : null,
                onMessageTeacher: !isTeacher ? () => _navigateParentTab(context, AppPaths.parentMessages) : null,
              );
            },
          ),
        );
        if (allowAllClasses) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PrincipalScopeBar(selectedClassroomId: state.classroomId),
              Expanded(child: content),
            ],
          );
        }
        if (!isTeacher) {
          final hasParentSwitcher = _maybeChildBloc(context)?.state.hasMultiple ?? false;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (hasParentSwitcher)
                const Padding(
                  padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 0),
                  child: ChildSwitcher(),
                ),
              _ParentScopeBar(filterByChildClass: state.filterByChildClass),
              Expanded(child: content),
            ],
          );
        }
        return content;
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

/// Thanh lọc phạm vi thông báo dành cho Phụ huynh: "Theo lớp của bé" hoặc "Tất cả thông báo".
class _ParentScopeBar extends StatelessWidget {
  const _ParentScopeBar({required this.filterByChildClass});

  final bool filterByChildClass;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<AnnouncementsBloc>();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
      child: Row(
        children: [
          AppFilterChip(
            label: l10n.rdAnnFilterMyChildClass,
            selected: filterByChildClass,
            onSelected: (_) => bloc.add(const AnnouncementsParentFilterModeChanged(filterByChildClass: true)),
          ),
          const SizedBox(width: AppSpacing.xs),
          AppFilterChip(
            label: l10n.rdAnnFilterAllAnnouncements,
            selected: !filterByChildClass,
            onSelected: (_) => bloc.add(const AnnouncementsParentFilterModeChanged(filterByChildClass: false)),
          ),
        ],
      ),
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
  const _AnnouncementCard({
    required this.item,
    this.isParent = false,
    this.hasSameDayCareReport = false,
    this.onOpenCareSameDay,
    this.onMessageTeacher,
  });

  final Announcement item;
  final bool isParent;
  final bool hasSameDayCareReport;
  final VoidCallback? onOpenCareSameDay;
  final VoidCallback? onMessageTeacher;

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
          if (isParent && (hasSameDayCareReport || onMessageTeacher != null)) ...[
            const Divider(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                if (hasSameDayCareReport && onOpenCareSameDay != null)
                  TextButton.icon(
                    onPressed: onOpenCareSameDay,
                    icon: const Icon(Icons.menu_book_outlined, size: AppSizes.iconSm),
                    label: Text(l10n.rdAnnOpenCareSameDay),
                  ),
                if (onMessageTeacher != null)
                  TextButton.icon(
                    onPressed: onMessageTeacher,
                    icon: const Icon(Icons.chat_bubble_outline_rounded, size: AppSizes.iconSm),
                    label: Text(l10n.rdAnnMessageTeacher),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
