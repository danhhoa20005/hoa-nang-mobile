import 'dart:math';

/// Sinh khóa bất biến `Idempotency-Key` chuẩn UUID v4 (36 ký tự, dùng `Random.secure()`).
///
/// SECURITY: Mọi thao tác tiền tệ (`POST /finance/payment`, `/expenses`,
/// `/operating-expense-requests`, `/operating-expenses`, `/refund-requests/:id/pay`)
/// và chuyển lớp (`POST /students/:id/transfer`) bắt buộc gửi header `Idempotency-Key`
/// (16–128 ký tự) để backend chống ghi đúp khi mạng chập chờn.
String generateIdempotencyKey() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;

  String hex(int b) => b.toRadixString(16).padLeft(2, '0');
  final buf = StringBuffer();
  for (var i = 0; i < 16; i++) {
    if (i == 4 || i == 6 || i == 8 || i == 10) buf.write('-');
    buf.write(hex(bytes[i]));
  }
  return buf.toString();
}
