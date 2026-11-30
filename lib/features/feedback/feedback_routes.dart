import 'package:go_router/go_router.dart';

import 'presentation/pages/feedback_form_page.dart';
import 'presentation/pages/feedback_list_page.dart';

/// Đường dẫn của feature góp ý (dùng cho `context.push`).
abstract final class FeedbackPaths {
  static const parentList = '/parent/feedback';
  static const parentNew = '/parent/feedback/new';
}

/// Route toàn màn hình của feature `feedback`.
List<RouteBase> feedbackRoutes() => [
  GoRoute(path: FeedbackPaths.parentList, builder: (_, _) => const FeedbackListPage()),
  GoRoute(path: FeedbackPaths.parentNew, builder: (_, _) => const FeedbackFormPage()),
];
