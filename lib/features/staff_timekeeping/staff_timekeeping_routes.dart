import 'package:go_router/go_router.dart';

import '../../app/router/app_paths.dart';
import 'presentation/pages/internal_notices_page.dart';
import 'presentation/pages/schedule_page.dart';
import 'presentation/pages/timekeeping_page.dart';
import 'presentation/pages/timesheets_page.dart';

export '../../app/router/app_paths.dart' show StaffTimekeepingPaths;

/// Route toàn màn hình của feature `staff_timekeeping` cho mọi vai trò nhân sự.
List<RouteBase> staffTimekeepingRoutes() => [
  for (final role in AppPaths.staffRoles) ...[
    GoRoute(path: StaffTimekeepingPaths.timekeepingFor(role), builder: (_, _) => const TimekeepingPage()),
    GoRoute(path: StaffTimekeepingPaths.scheduleFor(role), builder: (_, _) => const SchedulePage()),
    GoRoute(path: StaffTimekeepingPaths.timesheetsFor(role), builder: (_, _) => const TimesheetsPage()),
    GoRoute(path: StaffTimekeepingPaths.internalNoticesFor(role), builder: (_, _) => const InternalNoticesPage()),
  ],
];
