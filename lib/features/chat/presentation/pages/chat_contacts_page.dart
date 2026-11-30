import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../chat_routes.dart';
import '../../domain/entities/chat_entities.dart';
import '../bloc/chat_contacts_bloc.dart';

/// Danh bạ nhắn tin (`/parent/contacts` và `/teacher/contacts`).
class ChatContactsPage extends StatelessWidget {
  const ChatContactsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ChatContactsBloc>()..add(const ChatContactsStarted()),
      child: const ChatContactsView(),
    );
  }
}

/// Nội dung màn hình chọn người nhắn tin (tách riêng cho kiểm thử widget).
class ChatContactsView extends StatefulWidget {
  const ChatContactsView({super.key});

  @override
  State<ChatContactsView> createState() => _ChatContactsViewState();
}

class _ChatContactsViewState extends State<ChatContactsView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<ChatContactsBloc>()..add(const ChatContactsStarted());
    await bloc.stream.firstWhere((s) => !s.status.isBusy).catchError((_) => bloc.state);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final role = context.select<AuthBloc, UserRole>((b) => b.state.role ?? UserRole.parent);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.chatContactsTitle)),
      body: BlocConsumer<ChatContactsBloc, ChatContactsState>(
        listenWhen: (a, b) =>
            a.openStatus != b.openStatus || (b.failure != null && b.failure != a.failure && b.status.hasContent),
        listener: (context, state) {
          if (state.openStatus == SubmitStatus.success && state.openedConversationId != null) {
            context.pushReplacement(ChatPaths.threadFor(role, state.openedConversationId!));
            return;
          }
          final err = state.openStatus == SubmitStatus.failure ? state.openFailure : state.failure;
          if (err != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(failureMessage(l10n, err))));
          }
        },
        builder: (context, state) {
          final bloc = context.read<ChatContactsBloc>();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
                child: AppSearchBar(
                  controller: _searchController,
                  hint: l10n.chatContactsSearchHint,
                  onChanged: (q) => bloc.add(ChatContactsSearchChanged(q)),
                ),
              ),
              Expanded(
                child: AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  emptyTitle: l10n.chatContactsEmptyTitle,
                  emptyMessage: l10n.chatContactsEmptyMessage,
                  emptyIcon: Icons.contacts_outlined,
                  onRetry: () => bloc.add(const ChatContactsStarted()),
                  onRefresh: () => _refresh(context),
                  builder: (_) =>
                      _ContactsList(state: state, onSelect: (contact) => bloc.add(ChatContactOpened(contact))),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ContactsList extends StatelessWidget {
  const _ContactsList({required this.state, required this.onSelect});

  final ChatContactsState state;
  final ValueChanged<ChatContact> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final visible = state.visible;
    if (visible.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.page,
        children: [AppEmptyState(title: l10n.chatSearchEmptyTitle, icon: Icons.search_off_rounded)],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      itemCount: visible.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
      itemBuilder: (context, index) {
        final contact = visible[index];
        final isOpening = state.openStatus == SubmitStatus.submitting && state.openingKey == contact.key;
        final subtitle = contact.className.isNotEmpty
            ? l10n.chatStudentClass(contact.studentName, contact.className)
            : contact.studentName;
        return AppCard(
          onTap: state.openStatus == SubmitStatus.submitting ? null : () => onSelect(contact),
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: [
              AppAvatar(name: contact.fullName),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(contact.fullName, style: Theme.of(context).textTheme.titleSmall),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              if (isOpening)
                const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
              else
                const Icon(Icons.chevron_right_rounded),
            ],
          ),
        );
      },
    );
  }
}
