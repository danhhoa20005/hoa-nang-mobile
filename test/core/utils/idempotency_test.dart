import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/core/utils/idempotency.dart';

void main() {
  test('generateIdempotencyKey tạo chuỗi UUID v4 36 ký tự duy nhất hợp lệ cho backend', () {
    final uuidV4 = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');
    final keys = List.generate(32, (_) => generateIdempotencyKey());
    for (final k in keys) {
      expect(k.length, 36);
      expect(uuidV4.hasMatch(k), isTrue, reason: 'Không khớp UUID v4: $k');
    }
    expect(keys.toSet().length, 32);
  });
}
