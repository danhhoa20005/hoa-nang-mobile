import 'package:go_router/go_router.dart';

import 'domain/entities/tuition_entities.dart';
import 'presentation/pages/tuition_detail_page.dart';
import 'presentation/pages/tuition_list_page.dart';

/// Đường dẫn của feature học phí (dùng cho `context.push`).
abstract final class TuitionPaths {
  static const parentList = '/parent/tuition';
  static const parentDetailPattern = '/parent/tuition/:invoiceId';
  static String parentDetail(String invoiceId) => '/parent/tuition/$invoiceId';
}

/// Route toàn màn hình của feature `tuition`.
List<RouteBase> tuitionRoutes() => [
  GoRoute(path: TuitionPaths.parentList, builder: (_, _) => const TuitionListPage()),
  GoRoute(
    path: TuitionPaths.parentDetailPattern,
    builder: (_, state) => TuitionDetailPage(
      invoiceId: state.pathParameters['invoiceId'] ?? '',
      initialInvoice: state.extra is TuitionInvoice ? state.extra! as TuitionInvoice : null,
    ),
  ),
];
