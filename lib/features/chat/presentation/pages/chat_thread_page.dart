import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/shell/session_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/chat_thread_bloc.dart';
import '../widgets/chat_composer.dart';
import '../widgets/chat_message_actions.dart';
import '../widgets/chat_message_item.dart';
import '../widgets/chat_safety_dialog.dart';

/// Màn hình chi tiết cuộc trò chuyện (`/parent/messages/:id`, `/teacher/messages/:id`).
class ChatThreadPage extends StatelessWidget {
  const ChatThreadPage({super.key, required this.conversationId});

  final String conversationId;

  @override
  Widget build(BuildContext context) {
    final myUserId = context.read<AuthBloc>().state.session?.user.id ?? '';
    return BlocProvider(
      create: (_) => sl<ChatThreadBloc>()..add(ChatThreadStarted(conversationId: conversationId, myUserId: myUserId)),
      child: ChatThreadView(conversationId: conversationId),
    );
  }
}

/// Nội dung màn hình luồng tin nhắn (lắng nghe vòng đời app để dừng/tiếp tục polling).
class ChatThreadView extends StatefulWidget {
  const ChatThreadView({super.key, required this.conversationId});

  final String conversationId;

  @override
  State<ChatThreadView> createState() => _ChatThreadViewState();
}

class _ChatThreadViewState extends State<ChatThreadView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // PERFORMANCE: Dừng polling ngay khi app xuống nền và tiếp tục khi quay lại.
    _lifecycle = AppLifecycleListener(
      onPause: () => _setVisible(false),
      onHide: () => _setVisible(false),
      onInactive: () => _setVisible(false),
      onDetach: () => _setVisible(false),
      onResume: () => _setVisible(true),
    );
  }

  void _setVisible(bool visible) {
    if (!mounted) return;
    context.read<ChatThreadBloc>().add(ChatThreadVisibilityChanged(visible: visible));
  }

  Future<void> _confirmArchive(BuildContext context, ChatThreadBloc bloc) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.chatArchiveConfirmTitle,
      message: l10n.chatArchiveConfirmMessage,
      confirmLabel: l10n.chatArchiveAction,
      icon: Icons.archive_outlined,
    );
    if (confirmed && mounted) {
      bloc.add(const ChatConversationArchived());
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<ChatThreadBloc, ChatThreadState>(
          listenWhen: (a, b) => !a.archived && b.archived,
          listener: (context, _) {
            refreshUnreadBadges(context);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.chatArchivedSuccess)));
            if (Navigator.of(context).canPop()) Navigator.of(context).pop();
          },
        ),
        BlocListener<ChatThreadBloc, ChatThreadState>(
          listenWhen: (a, b) => a.markReadTick != b.markReadTick,
          listener: (context, _) => refreshUnreadBadges(context),
        ),
        BlocListener<ChatThreadBloc, ChatThreadState>(
          listenWhen: (a, b) => b.actionStatus == SubmitStatus.failure && b.actionFailure != a.actionFailure,
          listener: (context, state) {
            if (state.actionFailure == null) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.actionFailure!))));
          },
        ),
        BlocListener<ChatThreadBloc, ChatThreadState>(
          listenWhen: (a, b) => b.failure != null && b.failure != a.failure && b.status != LoadStatus.failure,
          listener: (context, state) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!))));
          },
        ),
      ],
      child: BlocBuilder<ChatThreadBloc, ChatThreadState>(
        builder: (context, state) {
          final bloc = context.read<ChatThreadBloc>();
          final conv = state.conversation;
          final subtitle = conv == null
              ? null
              : (conv.className.isNotEmpty
                    ? l10n.chatStudentClass(conv.studentName, conv.className)
                    : conv.studentName);
          final canCompose = state.status.hasContent || state.status == LoadStatus.empty;
          return Scaffold(
            appBar: AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppReadableText(conv?.otherName ?? l10n.navMessages, singleLineOnly: true),
                  if (subtitle != null && subtitle.isNotEmpty)
                    AppReadableText(
                      subtitle,
                      singleLineOnly: true,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: l10n.chatRefreshTooltip,
                  onPressed: state.status.isBusy ? null : () => bloc.add(const ChatThreadRefreshed()),
                  icon: const Icon(Icons.refresh_rounded),
                ),
                PopupMenuButton<String>(
                  tooltip: l10n.chatMoreOptions,
                  enabled: !state.archiving,
                  onSelected: (choice) {
                    if (choice == 'archive') {
                      _confirmArchive(context, bloc);
                    } else if (choice == 'safety') {
                      showChatSafetyDialog(context);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'archive',
                      child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.archive_outlined),
                        title: Text(l10n.chatArchiveAction),
                      ),
                    ),
                    PopupMenuItem(
                      value: 'safety',
                      child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.shield_outlined),
                        title: Text(l10n.chatSafetyAction),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            body: Column(
              children: [
                Expanded(
                  child: _ThreadBody(
                    state: state,
                    onRetryLoad: () {
                      final myUserId = context.read<AuthBloc>().state.session?.user.id ?? '';
                      bloc.add(ChatThreadStarted(conversationId: widget.conversationId, myUserId: myUserId));
                    },
                    onLoadOlder: () => bloc.add(const ChatOlderRequested()),
                    onLongPress: (item) => showChatMessageActions(context, item: item, bloc: bloc),
                    onCheckDelivery: () => bloc.add(const ChatThreadRefreshed()),
                    onRetrySend: (key) => bloc.add(ChatMessageRetried(key)),
                    onDiscardFailed: (key) => bloc.add(ChatFailedMessageDiscarded(key)),
                  ),
                ),
                if (canCompose)
                  ChatComposer(sending: state.isSending, onSubmit: (text) => bloc.add(ChatMessageSubmitted(text))),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ThreadBody extends StatelessWidget {
  const _ThreadBody({
    required this.state,
    required this.onRetryLoad,
    required this.onLoadOlder,
    required this.onLongPress,
    required this.onCheckDelivery,
    required this.onRetrySend,
    required this.onDiscardFailed,
  });

  final ChatThreadState state;
  final VoidCallback onRetryLoad;
  final VoidCallback onLoadOlder;
  final ValueChanged<ThreadItem> onLongPress;
  final VoidCallback onCheckDelivery;
  final ValueChanged<String> onRetrySend;
  final ValueChanged<String> onDiscardFailed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (state.status == LoadStatus.initial || state.status == LoadStatus.loading) {
      return const Padding(padding: AppSpacing.page, child: AppSkeleton(lines: 2, showAvatar: false, itemCount: 5));
    }
    if (state.status == LoadStatus.failure && state.failure != null) {
      return AppErrorState(failure: state.failure!, onRetry: onRetryLoad);
    }
    if (state.items.isEmpty) {
      return AppEmptyState(
        title: l10n.chatThreadEmptyTitle,
        message: l10n.chatThreadEmptyMessage,
        icon: Icons.chat_outlined,
      );
    }

    final totalCount = state.items.length + (state.hasMore ? 1 : 0);
    final now = SchoolTime.now();
    final todayKey = SchoolTime.dateKey(now);
    final yesterdayKey = SchoolTime.dateKey(DateTime(now.year, now.month, now.day - 1));
    var latestConfirmedMineIndex = -1;
    for (var i = state.items.length - 1; i >= 0; i--) {
      final candidate = state.items[i];
      if (!candidate.isLocal && state.isMine(candidate.message) && !candidate.message.deleted) {
        latestConfirmedMineIndex = i;
        break;
      }
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        // NOTE: ListView reverse=true nên cuộn lên đầu là tiến tới maxScrollExtent.
        if (n.metrics.pixels >= n.metrics.maxScrollExtent - 160 && state.hasMore && !state.loadingOlder) {
          onLoadOlder();
        }
        return false;
      },
      child: ListView.builder(
        reverse: true,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        itemCount: totalCount,
        itemBuilder: (context, index) {
          if (state.hasMore && index == state.items.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Center(
                child: state.loadingOlder
                    ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2))
                    : TextButton(onPressed: onLoadOlder, child: Text(l10n.chatLoadOlder)),
              ),
            );
          }
          final chronoIndex = state.items.length - 1 - index;
          final item = state.items[chronoIndex];
          final currAt = item.message.createdAt;
          final currKey = currAt == null ? null : SchoolTime.dateKey(currAt);
          final prevAt = chronoIndex > 0 ? state.items[chronoIndex - 1].message.createdAt : null;
          final prevKey = prevAt == null ? null : SchoolTime.dateKey(prevAt);
          final showDateChip = currKey != null && (chronoIndex == 0 || currKey != prevKey);
          final isMine = state.isMine(item.message);
          final canEditOrDelete = !item.isLocal && isMine && !item.message.deleted;
          final messageWidget = ChatMessageItem(
            item: item,
            isMine: isMine,
            showSentConfirmed: chronoIndex == latestConfirmedMineIndex,
            onLongPress: canEditOrDelete ? () => onLongPress(item) : null,
            onCheckDelivery: item.delivery == DeliveryState.unknown ? onCheckDelivery : null,
            onRetry: item.isFailedOrUnknown ? () => onRetrySend(item.key) : null,
            onDiscard: item.isFailedOrUnknown ? () => onDiscardFailed(item.key) : null,
          );
          if (!showDateChip) return messageWidget;
          final label = currKey == todayKey
              ? l10n.commonToday
              : (currKey == yesterdayKey ? l10n.commonYesterday : Formatters.date(currAt));
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ChatDateSeparator(label: label),
              messageWidget,
            ],
          );
        },
      ),
    );
  }
}

/// Nhãn ngăn cách ngày nằm giữa các tin nhắn khác ngày trong cuộc trò chuyện (P21/T15).
class _ChatDateSeparator extends StatelessWidget {
  const _ChatDateSeparator({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: AppSpacing.xxs + 1),
          decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerHighest, borderRadius: AppRadius.chip),
          child: Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
