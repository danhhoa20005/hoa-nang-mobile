import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/session/session_bloc.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../bloc/chat_room/chat_room_bloc.dart';
import '../bloc/chat_room/chat_room_event.dart';
import '../bloc/chat_room/chat_room_state.dart';
import '../widgets/chat_message_bubble.dart';
import '../widgets/chat_message_input_bar.dart';

/// Biểu mẫu phòng trò chuyện trực tiếp giữa Phụ huynh và Giáo viên (`ChatRoomForm`).
class ChatRoomForm extends StatefulWidget {
  const ChatRoomForm({super.key, required this.conversationId});

  final String conversationId;

  @override
  State<ChatRoomForm> createState() => _ChatRoomFormState();
}

class _ChatRoomFormState extends State<ChatRoomForm> {
  final TextEditingController _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _send() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    context.read<ChatRoomBloc>().add(ChatRoomMessageSubmitted(text));
    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.select<SessionBloc, String>(
      (b) => b.state.user?.id ?? '',
    );

    return BlocConsumer<ChatRoomBloc, ChatRoomState>(
      listenWhen: (prev, curr) => prev.errorMessage != curr.errorMessage,
      listener: (context, state) {
        if (state.errorMessage != null &&
            state.status != ChatRoomStatus.failure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        return Column(
          children: [
            Expanded(
              child: switch (state.status) {
                ChatRoomStatus.initial || ChatRoomStatus.loading =>
                  const AppLoadingView(message: 'Đang tải tin nhắn...'),
                ChatRoomStatus.failure => AppErrorView(
                  message:
                      state.errorMessage ?? 'Không thể tải lịch sử tin nhắn.',
                  onRetry: () {
                    context.read<ChatRoomBloc>().add(
                      ChatRoomMessagesRequested(widget.conversationId),
                    );
                  },
                ),
                ChatRoomStatus.empty => const AppEmptyView(
                  title: 'Chưa có tin nhắn nào trong cuộc trò chuyện.',
                  subtitle: 'Hãy gửi lời chào đầu tiên ở khung bên dưới.',
                  icon: Icons.mark_chat_unread_outlined,
                ),
                ChatRoomStatus.success => ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: state.messages.length,
                  itemBuilder: (context, index) {
                    final msg = state.messages[index];
                    return ChatMessageBubble(
                      message: msg,
                      isMine: msg.isMine(currentUserId),
                    );
                  },
                ),
              },
            ),
            ChatMessageInputBar(
              controller: _messageController,
              isSending: state.isSending,
              onSend: _send,
            ),
          ],
        );
      },
    );
  }
}
