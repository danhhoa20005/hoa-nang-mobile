import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_chat_contacts_usecase.dart';
import '../../domain/usecases/get_chat_conversations_usecase.dart';
import '../../domain/usecases/open_chat_conversation_usecase.dart';
import '../bloc/chat_list/chat_list_bloc.dart';
import '../bloc/chat_list/chat_list_event.dart';
import '../forms/chat_list_form.dart';

/// Trang danh sách cuộc trò chuyện Phụ huynh - Giáo viên (`ChatListPage`).
///
/// Tuân thủ `R07`: chỉ khởi tạo [BlocProvider] cho [ChatListBloc] và bọc [ChatListForm] trong [Scaffold].
class ChatListPage extends StatelessWidget {
  const ChatListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ChatListBloc>(
      create: (ctx) => ChatListBloc(
        getConversationsUseCase: ctx.read<GetChatConversationsUseCase>(),
        getContactsUseCase: ctx.read<GetChatContactsUseCase>(),
        openConversationUseCase: ctx.read<OpenChatConversationUseCase>(),
      )..add(const ChatListRequested()),
      child: Scaffold(
        appBar: AppBar(title: const Text('Nhắn tin trao đổi')),
        body: const SafeArea(child: ChatListForm()),
      ),
    );
  }
}
