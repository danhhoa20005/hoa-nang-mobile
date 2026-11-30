import 'package:go_router/go_router.dart';

import '../../app/router/app_paths.dart';
import 'presentation/pages/chat_contacts_page.dart';
import 'presentation/pages/chat_thread_page.dart';

export '../../app/router/app_paths.dart' show ChatPaths;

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
