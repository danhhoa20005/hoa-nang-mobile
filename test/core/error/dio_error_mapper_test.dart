import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/core/error/app_exception.dart';
import 'package:hoa_nang_mobile/core/error/dio_error_mapper.dart';

void main() {
  group('DioErrorMapper', () {
    test('ánh xạ 401 sang AppErrorCode.unauthorized', () {
      final requestOptions = RequestOptions(path: '/api/auth/me');
      final dioError = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: requestOptions,
          statusCode: 401,
          data: <String, dynamic>{'message': 'Token đã hết hạn'},
        ),
      );

      final result = DioErrorMapper.map(dioError);

      expect(result.code, AppErrorCode.unauthorized);
      expect(result.statusCode, 401);
      expect(result.userMessage, 'Token đã hết hạn');
    });

    test(
      'ánh xạ 403 PARENT_STUDENT_NOT_LINKED sang AppErrorCode.parentStudentNotLinked',
      () {
        final requestOptions = RequestOptions(path: '/api/auth/login');
        final dioError = DioException(
          requestOptions: requestOptions,
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: requestOptions,
            statusCode: 403,
            data: <String, dynamic>{
              'code': 'PARENT_STUDENT_NOT_LINKED',
              'message':
                  'Tài khoản phụ huynh chưa được liên kết với hồ sơ học sinh.',
            },
          ),
        );

        final result = DioErrorMapper.map(dioError);

        expect(result.code, AppErrorCode.parentStudentNotLinked);
        expect(result.statusCode, 403);
        expect(
          result.userMessage,
          'Tài khoản phụ huynh chưa được liên kết với hồ sơ học sinh.',
        );
      },
    );

    test('ánh xạ 403 thông thường sang AppErrorCode.forbidden', () {
      final requestOptions = RequestOptions(path: '/api/students/123');
      final dioError = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: requestOptions,
          statusCode: 403,
          data: <String, dynamic>{'message': 'Không có quyền truy cập'},
        ),
      );

      final result = DioErrorMapper.map(dioError);

      expect(result.code, AppErrorCode.forbidden);
      expect(result.statusCode, 403);
    });

    test('ánh xạ timeout sang AppErrorCode.timeout', () {
      final requestOptions = RequestOptions(path: '/api/students');
      final dioError = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.connectionTimeout,
      );

      final result = DioErrorMapper.map(dioError);

      expect(result.code, AppErrorCode.timeout);
    });
  });
}
