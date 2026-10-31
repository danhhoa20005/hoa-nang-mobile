import 'dart:math';

/// Bộ sinh khóa `Idempotency-Key` tuân thủ biểu thức chính quy
/// `/^[A-Za-z0-9_-]{16,128}$/` của máy chủ Hoa Nắng.
abstract final class IdempotencyKeyGenerator {
  static const String _alphabet =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-';
  static final Random _random = Random.secure();

  /// Sinh một khóa chống ghi trùng mới (mặc định 32 ký tự kèm tiền tố nghiệp vụ).
  static String generate({String prefix = 'hn'}) {
    final sanitizedPrefix = prefix
        .replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '')
        .trim();
    final timestamp = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
    final buffer = StringBuffer()
      ..write(sanitizedPrefix.isEmpty ? 'hn' : sanitizedPrefix)
      ..write('_')
      ..write(timestamp)
      ..write('_');

    while (buffer.length < 36) {
      buffer.write(_alphabet[_random.nextInt(_alphabet.length)]);
    }
    return buffer.toString();
  }
}
