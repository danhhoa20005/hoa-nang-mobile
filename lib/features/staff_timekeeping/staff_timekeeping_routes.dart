import 'package:go_router/go_router.dart';

import 'presentation/pages/internal_notices_page.dart';
import 'presentation/pages/schedule_page.dart';
import 'presentation/pages/timekeeping_page.dart';
import 'presentation/pages/timesheets_page.dart';

/// Đường dẫn tuyệt đối của feature `staff_timekeeping`.
abstract final class StaffTimekeepingPaths {
  static const timekeeping = '/teacher/timekeeping';
  static const schedule = '/teacher/schedule';
  static const timesheets = '/teacher/timesheets';
  static const internalNotices = '/teacher/internal-notices';
}

/// Route toàn màn hình của feature `staff_timekeeping`.
List<RouteBase> staffTimekeepingRoutes() => [
  GoRoute(path: StaffTimekeepingPaths.timekeeping, builder: (_, _) => const TimekeepingPage()),
  GoRoute(path: StaffTimekeepingPaths.schedule, builder: (_, _) => const SchedulePage()),
  GoRoute(path: StaffTimekeepingPaths.timesheets, builder: (_, _) => const TimesheetsPage()),
  GoRoute(path: StaffTimekeepingPaths.internalNotices, builder: (_, _) => const InternalNoticesPage()),
];
