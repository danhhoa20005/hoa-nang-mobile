import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_chat_messages_usecase.dart';
import '../../domain/usecases/mark_chat_conversation_read_usecase.dart';
import '../../domain/usecases/send_chat_message_usecase.dart';
import '../bloc/chat_room/chat_room_bloc.dart';
import '../bloc/chat_room/chat_room_event.dart';
import '../forms/chat_room_form.dart';

/// Trang phòng trò chuyện chi tiết (`ChatRoomPage`).
///
/// Tuân thủ `R07`: nhận tham số route, cấp [BlocProvider] cho [ChatRoomBloc] và bọc [ChatRoomForm].
class ChatRoomPage extends StatelessWidget {
  const ChatRoomPage({
    super.key,
    required this.conversationId,
    required this.peerName,
    this.studentName,
  });

  final String conversationId;
  final String peerName;
  final String? studentName;

  @override
  Widget build(BuildContext context) {
    final subtitle = studentName != null && studentName!.trim().isNotEmpty
        ? ' · Bé $studentName'
        : '';
    return BlocProvider<ChatRoomBloc>(
      create: (ctx) => ChatRoomBloc(
        getMessagesUseCase: ctx.read<GetChatMessagesUseCase>(),
        sendMessageUseCase: ctx.read<SendChatMessageUseCase>(),
        markReadUseCase: ctx.read<MarkChatConversationReadUseCase>(),
      )..add(ChatRoomMessagesRequested(conversationId)),
      child: Scaffold(
        appBar: AppBar(title: Text('$peerName$subtitle')),
        body: SafeArea(child: ChatRoomForm(conversationId: conversationId)),
      ),
    );
  }
}
