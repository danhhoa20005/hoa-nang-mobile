import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../bloc/chat_list/chat_list_bloc.dart';
import '../bloc/chat_list/chat_list_event.dart';
import '../bloc/chat_list/chat_list_state.dart';
import '../widgets/chat_contact_sheet.dart';
import '../widgets/chat_conversation_tile.dart';

/// Biểu mẫu danh sách cuộc trò chuyện và danh bạ liên hệ Phụ huynh - Giáo viên (`ChatListForm`).
///
/// Tái sử dụng [AppLoadingView], [AppErrorView], [AppEmptyView] từ `lib/shared/widgets/`.
class ChatListForm extends StatelessWidget {
  const ChatListForm({super.key});

  void _reload(BuildContext context) {
    context.read<ChatListBloc>().add(const ChatListRequested());
  }

  Future<void> _openRoom(
    BuildContext context, {
    required String conversationId,
    required String peerName,
    required String studentName,
  }) async {
    await Navigator.of(context).pushNamed(
      AppRoutes.chatRoom,
      arguments: {
        'conversationId': conversationId,
        'peerName': peerName,
        'studentName': studentName,
      },
    );
    if (context.mounted) {
      _reload(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChatListBloc, ChatListState>(
      listenWhen: (prev, curr) =>
          prev.openedConversationId != curr.openedConversationId ||
          prev.errorMessage != curr.errorMessage,
      listener: (context, state) {
        if (state.openedConversationId != null && state.openedContact != null) {
          final convId = state.openedConversationId!;
          final contact = state.openedContact!;
          context.read<ChatListBloc>().add(const ChatOpenedNavigationCleared());
          _openRoom(
            context,
            conversationId: convId,
            peerName: contact.fullName,
            studentName: contact.studentName,
          );
          return;
        }
        if (state.errorMessage != null &&
            state.status == ChatListStatus.success) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        return switch (state.status) {
          ChatListStatus.initial || ChatListStatus.loading =>
            const AppLoadingView(message: 'Đang tải danh sách trò chuyện...'),
          ChatListStatus.failure => AppErrorView(
            message:
                state.errorMessage ?? 'Không thể tải danh sách trò chuyện.',
            onRetry: () => _reload(context),
          ),
          ChatListStatus.empty => AppEmptyView(
            title: 'Chưa có liên hệ hoặc cuộc trò chuyện nào.',
            subtitle:
                'Hệ thống chỉ cho phép trò chuyện giữa Phụ huynh và Giáo viên chủ nhiệm của lớp học sinh đang theo học.',
            icon: Icons.chat_bubble_outline_rounded,
            actionLabel: 'Tải lại',
            onAction: () => _reload(context),
          ),
          ChatListStatus.success => RefreshIndicator(
            onRefresh: () async => _reload(context),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                ChatContactSheet(
                  contacts: state.contacts,
                  isOpening: state.isOpening,
                  onSelectContact: (contact) {
                    context.read<ChatListBloc>().add(
                      ChatContactConversationOpened(contact),
                    );
                  },
                ),
                if (state.contacts.isNotEmpty)
                  const SizedBox(height: AppSpacing.md),
                if (state.conversations.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: AppSpacing.xl),
                    child: AppEmptyView(
                      title: 'Chưa có lịch sử tin nhắn.',
                      subtitle:
                          'Hãy bấm vào một liên hệ ở phía trên để bắt đầu trao đổi.',
                      icon: Icons.forum_outlined,
                    ),
                  )
                else
                  for (final conv in state.conversations) ...[
                    ChatConversationTile(
                      conversation: conv,
                      onTap: () => _openRoom(
                        context,
                        conversationId: conv.id,
                        peerName: conv.otherUserName,
                        studentName: conv.studentName,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
              ],
            ),
          ),
        };
      },
    );
  }
}
