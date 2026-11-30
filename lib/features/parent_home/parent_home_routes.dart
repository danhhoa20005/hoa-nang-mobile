import 'package:go_router/go_router.dart';

/// Đường dẫn của feature `parent_home` (tab gốc `/parent/home` do shell quản lý).
abstract final class ParentHomePaths {
  static const home = '/parent/home';
}

/// Route toàn màn hình của feature `parent_home`.
List<RouteBase> parentHomeRoutes() => const [];
