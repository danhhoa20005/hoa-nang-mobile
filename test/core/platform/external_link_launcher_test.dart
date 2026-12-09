import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/core/platform/external_link_launcher.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ExternalLinkLauncher (HN9-014)', () {
    const channel = MethodChannel('vn.kindexa.app/test_external_links');
    late List<MethodCall> calls;

    setUp(() {
      calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        if (call.method == 'openExternalUrl') {
          final args = call.arguments as Map<Object?, Object?>;
          return args['url'] == 'https://kindexa.vn/privacy';
        }
        return false;
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
    });

    test('validates public FQDN https:// URLs and rejects http, IP, localhost, and placeholder domains', () {
      expect(ExternalLinkLauncher.isValidPublicHttpsUrl('https://kindexa.vn/privacy'), isTrue);
      expect(ExternalLinkLauncher.isValidPublicHttpsUrl('http://kindexa.vn/privacy'), isFalse);
      expect(ExternalLinkLauncher.isValidPublicHttpsUrl('javascript:alert(1)'), isFalse);
      expect(ExternalLinkLauncher.isValidPublicHttpsUrl('https://localhost/privacy'), isFalse);
      expect(ExternalLinkLauncher.isValidPublicHttpsUrl('https://10.0.2.2/privacy'), isFalse);
      expect(ExternalLinkLauncher.isValidPublicHttpsUrl('https://staging.invalid/privacy'), isFalse);
      expect(ExternalLinkLauncher.isValidPublicHttpsUrl('https://api.example.edu.vn/privacy'), isFalse);
    });

    test('dispatches openExternalUrl only for valid public HTTPS URLs and handles PlatformException safely', () async {
      const launcher = ExternalLinkLauncher(channel: channel);

      final rejected = await launcher.open('http://kindexa.vn/insecure');
      expect(rejected, isFalse);
      expect(calls, isEmpty);

      final opened = await launcher.open('https://kindexa.vn/privacy');
      expect(opened, isTrue);
      expect(calls, hasLength(1));
      expect(calls.single.method, 'openExternalUrl');
      expect(calls.single.arguments, {'url': 'https://kindexa.vn/privacy'});

      final failed = await launcher.open('https://kindexa.vn/unhandled');
      expect(failed, isFalse);
    });
  });
}
