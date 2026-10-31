import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/core/config/app_config.dart';
import 'package:hoa_nang_mobile/core/network/api_client.dart';
import 'package:hoa_nang_mobile/core/network/get_response_cache.dart';
import 'package:hoa_nang_mobile/core/network/sanitized_log_interceptor.dart';
import 'package:hoa_nang_mobile/core/storage/token_storage.dart';

class _FakeTokenStorage implements TokenStorage {
  @override
  Future<void> clearToken() async {}

  @override
  Future<String?> readToken() async => 'test-jwt';

  @override
  Future<void> saveToken(String token) async {}
}

class _FlakyAdapter implements HttpClientAdapter {
  _FlakyAdapter(this.handler);

  final ResponseBody Function(RequestOptions options, int callCount) handler;
  int callCount = 0;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    callCount++;
    return handler(options, callCount);
  }
}

void main() {
  group('GetResponseCache & SanitizedLogInterceptor', () {
    test('lưu và tự động hết hạn bộ nhớ đệm GET theo TTL', () {
      final cache = GetResponseCache(ttl: const Duration(seconds: 10));
      final baseTime = DateTime.utc(2026, 10, 30, 8, 0, 0);
      final key = GetResponseCache.buildKey('/api/students', {
        'page': 1,
        'mode': 'list',
      });

      expect(key, '/api/students?mode=list&page=1');
      cache.write(key, {'total': 2}, now: baseTime);

      expect(
        cache.read(key, now: baseTime.add(const Duration(seconds: 5))),
        isNotNull,
      );
      expect(
        cache.read(key, now: baseTime.add(const Duration(seconds: 11))),
        isNull,
      );
    });

    test('SanitizedLogInterceptor che giấu hoàn toàn mật khẩu và token', () {
      final sanitized = SanitizedLogInterceptor.redactMap({
        'email': 'parent@hoanang.edu.vn',
        'password': 'SecretPassword123',
        'nested': {'accessToken': 'jwt-secret-value', 'role': 'parent'},
      });

      expect(sanitized['email'], 'parent@hoanang.edu.vn');
      expect(sanitized['password'], '***REDACTED***');
      final nested = sanitized['nested'] as Map<String, dynamic>;
      expect(nested['accessToken'], '***REDACTED***');
      expect(nested['role'], 'parent');
    });
  });

  group('ApiClient & RetryInterceptor', () {
    test(
      'tự động thử lại yêu cầu GET khi gặp lỗi 503 tạm thời và báo trực tuyến',
      () async {
        final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000'));
        final adapter = _FlakyAdapter((options, count) {
          if (count == 1) {
            return ResponseBody.fromString(
              '{"message":"Service Unavailable"}',
              503,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }
          return ResponseBody.fromString(
            '{"ok":true}',
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });
        dio.httpClientAdapter = adapter;

        bool? latestConnectivity;
        final client = ApiClient(
          config: const AppConfig(
            apiBaseUrl: 'http://localhost:5000',
            environment: 'test',
          ),
          tokenStorage: _FakeTokenStorage(),
          onUnauthorized: () {},
          onConnectivityChanged: (isOnline) => latestConnectivity = isOnline,
          retryBaseDelay: Duration.zero,
          dio: dio,
        );

        final data = await client.get('/api/notifications');
        expect(adapter.callCount, 2);
        expect((data as Map<String, dynamic>)['ok'], isTrue);
        expect(latestConnectivity, isTrue);
      },
    );
  });
}
