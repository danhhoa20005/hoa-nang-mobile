import 'package:go_router/go_router.dart';

/// Các route đẩy toàn màn hình (nếu có) của phân hệ Bảo vệ cổng (`guard_ops`).
///
/// NOTE: 4 màn hình nghiệp vụ của Bảo vệ (`/guard/home`, `/guard/gate`,
/// `/guard/logs`, `/guard/safety`) được khai báo trong `guardShellRoute()`
/// (`lib/app/shell/guard_shell.dart`).
List<RouteBase> guardOpsRoutes() => const <RouteBase>[];
