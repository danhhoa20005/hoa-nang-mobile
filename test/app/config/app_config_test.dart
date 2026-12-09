import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/config/app_config.dart';

void main() {
  group('AppConfig Store URL, HTTPS & Chat Feature Gate invariants (HN9-013 / HN9-014)', () {
    test('rejects reserved, loopback, private IP, and placeholder domains for legal/support URLs', () {
      final cfg = AppConfig.parse(
        env: 'prod',
        baseUrl: 'https://api.kindexa.vn/api/v1',
        isReleaseMode: true,
        privacyPolicyUrl: 'https://localhost/privacy',
        termsUrl: 'https://192.168.1.10/terms',
        supportUrl: 'https://staging.invalid/support',
        accountDeletionUrl: 'https://example.com/delete',
      );

      expect(cfg.privacyPolicyUrl, isNull);
      expect(cfg.termsUrl, isNull);
      expect(cfg.supportUrl, isNull);
      expect(cfg.accountDeletionUrl, isNull);
    });

    test('fails closed when enforceStoreUrls is true on store channel and any required URL is missing or invalid', () {
      expect(
        () => AppConfig.parse(
          env: 'prod',
          channel: 'store',
          baseUrl: 'https://api.kindexa.vn/api/v1',
          isReleaseMode: true,
          enforceStoreUrls: true,
          privacyPolicyUrl: 'https://kindexa.vn/privacy',
          termsUrl: 'https://kindexa.vn/terms',
          supportUrl: 'https://staging.invalid/support',
          accountDeletionUrl: 'https://kindexa.vn/account-deletion',
        ),
        throwsA(isA<AppConfigException>().having((e) => e.message, 'message', contains('SUPPORT_URL'))),
      );

      expect(
        () => AppConfig.parse(
          env: 'prod',
          channel: 'store',
          baseUrl: 'https://api.kindexa.vn/api/v1',
          isReleaseMode: true,
          enforceStoreUrls: true,
          privacyPolicyUrl: 'https://kindexa.vn/privacy',
          termsUrl: 'https://kindexa.vn/terms',
          supportUrl: 'https://kindexa.vn/support',
        ),
        throwsA(isA<AppConfigException>().having((e) => e.message, 'message', contains('ACCOUNT_DELETION_URL'))),
      );
    });

    test('accepts valid public FQDN HTTPS Store URLs and parses CHAT_ENABLED flag deterministically', () {
      final cfg = AppConfig.parse(
        env: 'prod',
        channel: 'store',
        baseUrl: 'https://api.kindexa.vn/api/v1',
        isReleaseMode: true,
        enforceStoreUrls: true,
        enableChat: 'false',
        privacyPolicyUrl: 'https://kindexa.vn/privacy',
        termsUrl: 'https://kindexa.vn/terms',
        supportUrl: 'https://kindexa.vn/support',
        accountDeletionUrl: 'https://kindexa.vn/account-deletion',
      );

      expect(cfg.isStoreChannel, isTrue);
      expect(cfg.enableChat, isFalse);
      expect(cfg.enableGitHubSelfUpdate, isFalse);
      expect(cfg.privacyPolicyUrl, 'https://kindexa.vn/privacy');
      expect(cfg.termsUrl, 'https://kindexa.vn/terms');
      expect(cfg.supportUrl, 'https://kindexa.vn/support');
      expect(cfg.accountDeletionUrl, 'https://kindexa.vn/account-deletion');
    });

    test('rejects invalid CHAT_ENABLED boolean token fail-closed', () {
      expect(
        () => AppConfig.parse(env: 'dev', baseUrl: 'http://127.0.0.1:5001/api/v1', enableChat: 'maybe'),
        throwsA(isA<AppConfigException>()),
      );
    });
  });
}
