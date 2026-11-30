import 'package:go_router/go_router.dart';

import '../auth/domain/entities/auth_entities.dart';
import 'presentation/pages/chat_contacts_page.dart';
import 'presentation/pages/chat_thread_page.dart';

/// Đường dẫn của feature trò chuyện (dùng cho `context.push`).
abstract final class ChatPaths {
  static const parentContacts = '/parent/contacts';
  static const teacherContacts = '/teacher/contacts';
  static const parentThreadPattern = '/parent/messages/:conversationId';
  static const teacherThreadPattern = '/teacher/messages/:conversationId';

  static String contactsFor(UserRole role) => role == UserRole.teacher ? teacherContacts : parentContacts;

  static String parentThread(String conversationId) => '/parent/messages/$conversationId';

  static String teacherThread(String conversationId) => '/teacher/messages/$conversationId';

  static String threadFor(UserRole role, String conversationId) =>
      role == UserRole.teacher ? teacherThread(conversationId) : parentThread(conversationId);
}

/// Route toàn màn hình của feature `chat` (đường dẫn tuyệt đối /parent/... hoặc /teacher/...).
List<RouteBase> chatRoutes() => [
  GoRoute(path: ChatPaths.parentContacts, builder: (_, _) => const ChatContactsPage()),
  GoRoute(path: ChatPaths.teacherContacts, builder: (_, _) => const ChatContactsPage()),
  GoRoute(
    path: ChatPaths.parentThreadPattern,
    builder: (_, state) => ChatThreadPage(conversationId: state.pathParameters['conversationId'] ?? ''),
  ),
  GoRoute(
    path: ChatPaths.teacherThreadPattern,
    builder: (_, state) => ChatThreadPage(conversationId: state.pathParameters['conversationId'] ?? ''),
  ),
];
