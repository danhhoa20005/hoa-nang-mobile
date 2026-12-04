import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/session_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_motion.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/conversations_bloc.dart';
import '../widgets/chat_safety_dialog.dart';
import '../widgets/conversation_tile.dart';

/// Tab tin nhắn dùng chung cho cả Phụ huynh (`/parent/messages`) và Giáo viên (`/teacher/messages`).
class ConversationsPage extends StatelessWidget {
  const ConversationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ConversationsBloc>()..add(const ConversationsStarted()),
      child: const ConversationsView(),
    );
  }
}

/// Nội dung màn hình danh sách hội thoại (tách riêng để kiểm thử widget với MockBloc).
class ConversationsView extends StatefulWidget {
  const ConversationsView({super.key});

  @override
  State<ConversationsView> createState() => _ConversationsViewState();
}

class _ConversationsViewState extends State<ConversationsView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<ConversationsBloc>()..add(const ConversationsRefreshed());
    refreshUnreadBadges(context);
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  Future<void> _openRoute(BuildContext context, String path) async {
    await context.push(path);
    if (!context.mounted) return;
    context.read<ConversationsBloc>().add(const ConversationsRefreshed());
    refreshUnreadBadges(context);
  }

  Future<void> _confirmArchive(BuildContext context, String conversationId) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.chatArchiveConfirmTitle,
      message: l10n.chatArchiveConfirmMessage,
      confirmLabel: l10n.chatArchiveAction,
      icon: Icons.archive_outlined,
    );
    if (confirmed && context.mounted) {
      context.read<ConversationsBloc>().add(ConversationArchiveRequested(conversationId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final role = context.select<AuthBloc, UserRole>((b) => b.state.role ?? UserRole.parent);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navMessages)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openRoute(context, ChatPaths.contactsFor(role)),
        icon: const Icon(Icons.edit_outlined),
        label: Text(l10n.chatNewMessage),
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<ConversationsBloc, ConversationsState>(
            listenWhen: (a, b) =>
                (b.failure != null && b.failure != a.failure && b.status.hasContent) ||
                (b.actionFailure != null && b.actionTick != a.actionTick),
            listener: (context, state) {
              final err = state.actionFailure ?? state.failure;
              if (err == null) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(failureMessage(l10n, err))));
            },
          ),
          BlocListener<ConversationsBloc, ConversationsState>(
            listenWhen: (a, b) => a.archiveSuccessTick != b.archiveSuccessTick,
            listener: (context, _) {
              refreshUnreadBadges(context);
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(l10n.chatArchivedSuccess)));
            },
          ),
        ],
        child: BlocBuilder<ConversationsBloc, ConversationsState>(
          builder: (context, state) {
            final bloc = context.read<ConversationsBloc>();
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
                  child: AppSearchBar(
                    controller: _searchController,
                    hint: l10n.chatSearchHint,
                    onChanged: (q) => bloc.add(ConversationsSearchChanged(q)),
                  ),
                ),
                Expanded(
                  child: AsyncContent(
                    status: state.status,
                    failure: state.failure,
                    emptyTitle: l10n.chatEmptyTitle,
                    emptyMessage: l10n.chatEmptyMessage,
                    emptyIcon: Icons.chat_bubble_outline_rounded,
                    emptyIllustrationAsset: AppAssets.illustrationEmptyChat,
                    onRetry: () => bloc.add(const ConversationsStarted()),
                    onRefresh: () => _refresh(context),
                    builder: (_) => _ConversationList(
                      state: state,
                      role: role,
                      onOpenThread: (id) => _openRoute(context, ChatPaths.threadFor(role, id)),
                      onOpenContacts: () => _openRoute(context, ChatPaths.contactsFor(role)),
                      onArchive: (id) => _confirmArchive(context, id),
                      onOpenSafety: () => showChatSafetyDialog(context),
                      onLoadMore: () => bloc.add(const ConversationsMoreRequested()),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ConversationList extends StatelessWidget {
  const _ConversationList({
    required this.state,
    required this.role,
    required this.onOpenThread,
    required this.onOpenContacts,
    required this.onArchive,
    required this.onOpenSafety,
    required this.onLoadMore,
  });

  final ConversationsState state;
  final UserRole role;
  final ValueChanged<String> onOpenThread;
  final VoidCallback onOpenContacts;
  final ValueChanged<String> onArchive;
  final VoidCallback onOpenSafety;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final visible = state.visible;
    if (visible.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.page,
        children: [
          AppEmptyState(
            title: state.query.trim().isNotEmpty ? l10n.chatSearchEmptyTitle : l10n.chatEmptyTitle,
            message: state.query.trim().isNotEmpty ? null : l10n.chatEmptyMessage,
            icon: Icons.chat_bubble_outline_rounded,
            illustrationAsset: AppAssets.illustrationEmptyChat,
            action: state.query.trim().isNotEmpty
                ? null
                : AppButton(
                    label: l10n.chatNewMessage,
                    icon: Icons.edit_outlined,
                    onPressed: onOpenContacts,
                    expand: false,
                  ),
          ),
        ],
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200 && state.hasMore && !state.loadingMore) {
          onLoadMore();
        }
        return false;
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 88),
        itemCount: visible.length + 1 + (state.loadingMore ? 1 : 0),
        separatorBuilder: (_, index) => SizedBox(height: index == 0 ? AppSpacing.xs : AppSpacing.xs),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Align(
              alignment: Alignment.centerLeft,
              child: LastUpdatedLabel(time: state.lastUpdated),
            );
          }
          final itemIndex = index - 1;
          if (itemIndex >= visible.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final conversation = visible[itemIndex];
          return HnStaggerReveal(
            index: itemIndex.clamp(0, 6),
            child: ConversationTile(
              conversation: conversation,
              archiving: state.archivingIds.contains(conversation.id),
              onTap: () => onOpenThread(conversation.id),
              onArchive: () => onArchive(conversation.id),
              onOpenSafety: onOpenSafety,
            ),
          );
        },
      ),
    );
  }
}
