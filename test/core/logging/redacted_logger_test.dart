import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/core/logging/redacted_logger.dart';

void main() {
  group('RedactedLogger (HN-A09)', () {
    test('che sạch JWT, Bearer, mật khẩu, OTP, SĐT Việt Nam, CCCD 12 số và email', () {
      const sample =
          'Authorization: Bearer eyJhbGciOiJIUzI1NiJ9.eyJ1c2VySWQiOiJ1MSJ9.abc123def456 '
          'password="Secret123!" otp=654321 phone=0901234567 cccd=079095001234 email=parent@kindexa.vn';

      final out = RedactedLogger.redact(sample);
      expect(out, isNot(contains('eyJhbGciOiJIUzI1NiJ9')));
      expect(out, isNot(contains('Secret123!')));
      expect(out, isNot(contains('654321')));
      expect(out, isNot(contains('0901234567')));
      expect(out, isNot(contains('079095001234')));
      expect(out, isNot(contains('parent@kindexa.vn')));
      expect(out, contains('[REDACTED_JWT]'));
      expect(out, contains('[REDACTED_PHONE]'));
      expect(out, contains('[REDACTED_ID]'));
      expect(out, contains('[REDACTED_EMAIL]'));
    });

    test('redactUri ẩn tham số query nhạy cảm nhưng giữ tham số phân trang vô hại', () {
      final uri = Uri.parse(
        'https://chaosin3d.io.vn/api/v1/pickups/students-search?page=2&token=secretjwt&phone=0912345678',
      );
      final redacted = RedactedLogger.redactUri(uri);
      expect(redacted, contains('page=2'));
      expect(redacted, isNot(contains('secretjwt')));
      expect(redacted, isNot(contains('0912345678')));
    });

    test('RUN-01: che sạch mã BHYT 15 ký tự, IP nội bộ RFC1918/loopback và trường lương/ngân hàng/BHXH', () {
      const sample =
          'Student medical BHYT=TE1797938123456 host=http://192.168.1.25:5000/api/v1 '
          'upstream=10.0.4.18 bankAccountNumber="19036812345678" socialInsuranceNumber=7912345678 '
          'appVersion=0.2.5+7';
      final out = RedactedLogger.redact(sample);
      expect(out, isNot(contains('TE1797938123456')));
      expect(out, isNot(contains('192.168.1.25')));
      expect(out, isNot(contains('10.0.4.18')));
      expect(out, isNot(contains('19036812345678')));
      expect(out, isNot(contains('7912345678')));
      expect(out, contains('[REDACTED_BHYT]'));
      expect(out, contains('[REDACTED_IP]'));
      expect(out, contains('0.2.5+7'));

      final lanUri = Uri.parse('http://192.168.1.25:5000/api/v1/students?bhyt=TE1797938123456&page=1');
      final cleanLanUri = RedactedLogger.redactUri(lanUri);
      expect(cleanLanUri, isNot(contains('192.168.1.25')));
      expect(cleanLanUri, isNot(contains('TE1797938123456')));
      expect(cleanLanUri, contains('page=1'));
    });
  });
}
