import 'dart:math';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';

/// Lớp nền dùng chung cho các mixin repository của phân hệ Bảo vệ cổng (`guard_ops`).
abstract class GuardOpsBaseRepository {
  GuardOpsBaseRepository(this.api, {DateTime Function()? clock, Random? random})
    : _clock = clock ?? DateTime.now,
      _random = random ?? Random();

  final ApiClient api;
  final DateTime Function() _clock;
  final Random _random;

  /// Tạo khóa chống trùng `clientEventId` (<= 100 ký tự) cho các thao tác ghi cổng trường.
  String nextClientEventId(String prefix) {
    final ts = _clock().toUtc().microsecondsSinceEpoch;
    final suffix = _random.nextInt(0x7fffffff).toRadixString(16);
    return '$prefix-$ts-$suffix';
  }

  String nowIsoUtc() => _clock().toUtc().toIso8601String();

  List<JsonMap> readList(Object? body) {
    final map = requireMap(body);
    final data = map['data'];
    if (data is List<Object?>) {
      return data.whereType<Map<String, Object?>>().toList(growable: false);
    }
    return const [];
  }
}
