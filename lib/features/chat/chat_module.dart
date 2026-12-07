import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import '../../core/session/session_events.dart';
import 'data/repositories/chat_repository_impl.dart';
import 'domain/repositories/chat_repository.dart';
import 'domain/usecases/chat_usecases.dart';
import 'presentation/bloc/chat_contacts_bloc.dart';
import 'presentation/bloc/chat_draft_memory.dart';
import 'presentation/bloc/chat_thread_bloc.dart';
import 'presentation/bloc/conversations_bloc.dart';

/// Đăng ký phụ thuộc của feature `chat`.
void registerChatModule(GetIt sl) {
  if (sl.isRegistered<SessionEvents>()) {
    sl<SessionEvents>().registerCacheClearer(ChatDraftMemory.clearAll);
  }
  sl
    ..registerLazySingleton<ChatRepository>(() => ChatRepositoryImpl(sl<ApiClient>()))
    ..registerLazySingleton(() => GetConversations(sl()))
    ..registerLazySingleton(() => GetConversation(sl()))
    ..registerLazySingleton(() => GetChatContacts(sl()))
    ..registerLazySingleton(() => OpenConversation(sl()))
    ..registerLazySingleton(() => GetMessages(sl()))
    ..registerLazySingleton(() => SendMessage(sl()))
    ..registerLazySingleton(() => EditMessage(sl()))
    ..registerLazySingleton(() => DeleteMessage(sl()))
    ..registerLazySingleton(() => MarkConversationRead(sl()))
    ..registerFactory(() => ConversationsBloc(sl(), chatRepository: sl<ChatRepository>()))
    ..registerFactory(() => ChatContactsBloc(sl(), sl()))
    ..registerFactory(
      () => ChatThreadBloc(
        getConversation: sl(),
        getMessages: sl(),
        sendMessage: sl(),
        editMessage: sl(),
        deleteMessage: sl(),
        markRead: sl(),
        chatRepository: sl<ChatRepository>(),
      ),
    );
}
