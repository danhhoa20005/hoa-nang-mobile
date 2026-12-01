import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/core/network/failure_mapper.dart';
import 'package:school_mobile/core/network/retry_policy.dart';

class _ScriptedAdapter implements HttpClientAdapter {
  _ScriptedAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options, int callIndex) handler;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancelFuture) {
    calls++;
    return handler(options, calls);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int status, String body, {Map<String, List<String>>? extraHeaders}) => ResponseBody.fromString(
  body,
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
    ...?extraHeaders,
  },
);

void main() {
  group('parseRetryAfterHeader & RetryPolicyInterceptor (HN-R10)', () {
    test('parseRetryAfterHeader hỗ trợ cả delta-seconds và HTTP-date RFC 9110', () {
      final fixedNow = DateTime.utc(2026, 12, 1, 10, 0, 0);
      expect(parseRetryAfterHeader('15', now: () => fixedNow), const Duration(seconds: 15));
      expect(parseRetryAfterHeader('-5', now: () => fixedNow), Duration.zero);
      expect(parseRetryAfterHeader('Tue, 01 Dec 2026 10:02:00 GMT', now: () => fixedNow), const Duration(seconds: 120));
      expect(parseRetryAfterHeader('not-a-date', now: () => fixedNow), isNull);
    });

    test('T-R10-01: 429 với Retry-After vượt quá totalDeadline KHÔNG nén xuống 10s và trả lỗi ngay', () async {
      final delays = <Duration>[];
      final adapter = _ScriptedAdapter(
        (_, _) async => _json(
          429,
          '{"message":"Quá nhiều yêu cầu"}',
          extraHeaders: {
            'retry-after': ['120'],
          },
        ),
      );
      final dio = Dio(BaseOptions(baseUrl: 'https://api.school.test/api/v1'))..httpClientAdapter = adapter;
      dio.interceptors.add(
        RetryPolicyInterceptor(
          dio: dio,
          random: Random(1),
          totalDeadline: const Duration(seconds: 25),
          delay: (d) async => delays.add(d),
        ),
      );

      await expectLater(
        dio.get<Object?>('/students'),
        throwsA(isA<DioException>().having((e) => e.response?.statusCode, 'status', 429)),
      );
      expect(adapter.calls, 1);
      expect(delays, isEmpty);
    });

    test('T-R10-01: 429 với HTTP-date trong hạn deadline đợi đúng khoảng thời gian và thử lại thành công', () async {
      final fixedNow = DateTime.utc(2026, 12, 1, 10, 0, 0);
      final delays = <Duration>[];
      final adapter = _ScriptedAdapter((_, call) async {
        if (call == 1) {
          return _json(
            429,
            '{"message":"Đợi chút"}',
            extraHeaders: {
              'retry-after': ['Tue, 01 Dec 2026 10:00:03 GMT'],
            },
          );
        }
        return _json(200, '{"success":true}');
      });
      final dio = Dio(BaseOptions(baseUrl: 'https://api.school.test/api/v1'))..httpClientAdapter = adapter;
      dio.interceptors.add(
        RetryPolicyInterceptor(
          dio: dio,
          random: Random(1),
          now: () => fixedNow,
          totalDeadline: const Duration(seconds: 25),
          delay: (d) async => delays.add(d),
        ),
      );

      final res = await dio.get<Object?>('/students');
      expect(res.statusCode, 200);
      expect(adapter.calls, 2);
      expect(delays, [const Duration(seconds: 3)]);
    });

    test('T-R10-01: KHÔNG retry 503 MAINTENANCE_MODE, lỗi chứng chỉ SSL hoặc request ghi POST', () async {
      final adapter = _ScriptedAdapter((options, _) async {
        if (options.path == '/maint') {
          return _json(503, '{"code":"MAINTENANCE_MODE","message":"Đang bảo trì"}');
        }
        return _json(500, '{"message":"Lỗi máy chủ"}');
      });
      final dio = Dio(BaseOptions(baseUrl: 'https://api.school.test/api/v1'))..httpClientAdapter = adapter;
      dio.interceptors.add(RetryPolicyInterceptor(dio: dio, delay: (_) async {}));

      await expectLater(dio.get<Object?>('/maint'), throwsA(isA<DioException>()));
      expect(adapter.calls, 1);

      await expectLater(dio.post<Object?>('/pickups', data: {'a': 1}), throwsA(isA<DioException>()));
      expect(adapter.calls, 2);

      expect(
        RetryPolicyInterceptor.shouldRetry(
          DioException(
            requestOptions: RequestOptions(path: '/x', method: 'GET'),
            type: DioExceptionType.badCertificate,
          ),
        ),
        isFalse,
      );
    });

    test('T-R10-02: hủy CancelToken giữa thời gian chờ backoff kết thúc ngay lập tức', () async {
      final adapter = _ScriptedAdapter(
        (_, _) async => _json(
          429,
          '{"message":"Thử lại"}',
          extraHeaders: {
            'retry-after': ['10'],
          },
        ),
      );
      final dio = Dio(BaseOptions(baseUrl: 'https://api.school.test/api/v1'))..httpClientAdapter = adapter;
      dio.interceptors.add(RetryPolicyInterceptor(dio: dio, totalDeadline: const Duration(seconds: 25)));
      final cancelToken = CancelToken();

      final sw = Stopwatch()..start();
      final future = dio.get<Object?>('/students', cancelToken: cancelToken);
      await Future<void>.delayed(const Duration(milliseconds: 25));
      cancelToken.cancel('logout');

      await expectLater(future, throwsA(isA<DioException>().having((e) => e.type, 'type', DioExceptionType.cancel)));
      sw.stop();
      expect(sw.elapsedMilliseconds, lessThan(1500));
      expect(adapter.calls, 1);
    });
  });
}
