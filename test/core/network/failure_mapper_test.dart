import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/failure_mapper.dart';
import 'package:school_mobile/core/network/retry_policy.dart';

DioException _bad(int status, {Object? data, String method = 'GET', Map<String, List<String>>? headers}) {
  final options = RequestOptions(path: '/x', method: method);
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<Object?>(
      requestOptions: options,
      statusCode: status,
      data: data,
      headers: Headers.fromMap(headers ?? {}),
    ),
  );
}

void main() {
  group('mapStatus / mapDioException', () {
    test('ánh xạ đủ các mã HTTP yêu cầu', () {
      expect(mapStatus(400, null), isA<BadRequestFailure>());
      expect(mapStatus(401, null), isA<UnauthorizedFailure>());
      expect(mapStatus(403, null), isA<ForbiddenFailure>());
      expect(mapStatus(404, null), isA<NotFoundFailure>());
      expect(mapStatus(409, null), isA<ConflictFailure>());
      expect(mapStatus(422, null), isA<ValidationFailure>());
      expect(mapStatus(429, null), isA<RateLimitedFailure>());
      expect(mapStatus(500, null), isA<ServerFailure>());
      expect(mapStatus(501, null), isA<ModuleUnavailableFailure>());
      expect(mapStatus(503, null), isA<MaintenanceFailure>());
    });

    test('giữ message và code từ body backend', () {
      final f = mapStatus(401, {'message': 'Cần mã trường', 'code': 'SCHOOL_CODE_REQUIRED'});
      expect(f.message, 'Cần mã trường');
      expect(f.code, 'SCHOOL_CODE_REQUIRED');
      expect((f as UnauthorizedFailure).isSessionInvalid, isFalse);
    });

    test('401 phiên bị thu hồi là session invalid', () {
      expect((mapStatus(401, {'code': 'SESSION_REVOKED'}) as UnauthorizedFailure).isSessionInvalid, isTrue);
      expect((mapStatus(401, {'code': 'ACCOUNT_LOCKED'}) as UnauthorizedFailure).isSessionInvalid, isFalse);
    });

    test('403 module bị tắt được nhận diện', () {
      final f = mapStatus(403, {'code': 'MODULE_DISABLED_BY_SUPERADMIN'}) as ForbiddenFailure;
      expect(f.isModuleDisabled, isTrue);
    });

    test('429 đọc Retry-After', () {
      final f =
          mapDioException(
                _bad(
                  429,
                  headers: {
                    'retry-after': ['7'],
                  },
                ),
              )
              as RateLimitedFailure;
      expect(f.retryAfter, const Duration(seconds: 7));
    });

    test('timeout của mutation đánh dấu isMutation', () {
      final post = DioException(
        requestOptions: RequestOptions(path: '/p', method: 'POST'),
        type: DioExceptionType.receiveTimeout,
      );
      final get = DioException(
        requestOptions: RequestOptions(path: '/p'),
        type: DioExceptionType.connectionTimeout,
      );
      expect((mapDioException(post) as TimeoutFailure).isMutation, isTrue);
      expect((mapDioException(get) as TimeoutFailure).isMutation, isFalse);
    });

    test('hủy request → CancelledFailure; lỗi kết nối → NetworkFailure', () {
      expect(
        mapDioException(DioException(requestOptions: RequestOptions(), type: DioExceptionType.cancel)),
        isA<CancelledFailure>(),
      );
      expect(
        mapDioException(DioException(requestOptions: RequestOptions(), type: DioExceptionType.connectionError)),
        isA<NetworkFailure>(),
      );
    });
  });

  group('RetryPolicyInterceptor.shouldRetry', () {
    test('chỉ retry GET khi 5xx (trừ 501) / 429 / lỗi mạng', () {
      expect(RetryPolicyInterceptor.shouldRetry(_bad(500)), isTrue);
      expect(RetryPolicyInterceptor.shouldRetry(_bad(429)), isTrue);
      expect(RetryPolicyInterceptor.shouldRetry(_bad(501)), isFalse);
      expect(RetryPolicyInterceptor.shouldRetry(_bad(404)), isFalse);
    });

    test('KHÔNG BAO GIỜ retry request ghi (POST/PUT/PATCH/DELETE)', () {
      for (final m in ['POST', 'PUT', 'PATCH', 'DELETE']) {
        expect(RetryPolicyInterceptor.shouldRetry(_bad(500, method: m)), isFalse, reason: m);
        final timeout = DioException(
          requestOptions: RequestOptions(method: m),
          type: DioExceptionType.connectionTimeout,
        );
        expect(RetryPolicyInterceptor.shouldRetry(timeout), isFalse, reason: m);
      }
    });
  });
}
