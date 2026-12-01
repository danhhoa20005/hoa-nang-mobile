import 'package:go_router/go_router.dart';

import '../../app/router/app_paths.dart';
import 'presentation/pages/feedback_form_page.dart';
import 'presentation/pages/feedback_list_page.dart';

export '../../app/router/app_paths.dart' show FeedbackPaths;

/// Route toàn màn hình của feature `feedback`.
List<RouteBase> feedbackRoutes() => [
  GoRoute(path: FeedbackPaths.parentList, builder: (_, _) => const FeedbackListPage()),
  GoRoute(path: FeedbackPaths.parentNew, builder: (_, _) => const FeedbackFormPage()),
];
