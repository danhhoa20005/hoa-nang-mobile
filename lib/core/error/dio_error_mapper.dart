import 'package:dio/dio.dart';
import '../constants/app_strings.dart';
import 'app_exception.dart';

/// Bộ ánh xạ lỗi từ [DioException] hoặc lỗi giải mã sang [AppException] chuẩn của ứng dụng.
abstract final class DioErrorMapper {
  /// Chuyển đổi một lỗi bất kỳ từ tầng mạng/dữ liệu sang [AppException].
  static AppException map(Object error) {
    if (error is AppException) return error;

    if (error is DioException) {
      return _mapDioException(error);
    }

    if (error is FormatException || error is TypeError) {
      return AppException(
        code: AppErrorCode.server,
        userMessage: 'Dữ liệu phản hồi từ máy chủ không đúng định dạng.',
        technicalCause: error.toString(),
      );
    }

    return AppException(
      code: AppErrorCode.server,
      userMessage: AppStrings.unexpectedError,
      technicalCause: error.toString(),
    );
  }

  static AppException _mapDioException(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return AppException(
          code: AppErrorCode.timeout,
          userMessage: AppStrings.timeoutError,
          technicalCause: exception.message,
        );
      case DioExceptionType.connectionError:
        return AppException(
          code: AppErrorCode.network,
          userMessage: AppStrings.networkError,
          technicalCause: exception.message,
        );
      case DioExceptionType.badCertificate:
        return const AppException(
          code: AppErrorCode.network,
          userMessage: 'Chứng chỉ bảo mật kết nối không hợp lệ.',
        );
      case DioExceptionType.cancel:
        return const AppException(
          code: AppErrorCode.network,
          userMessage: 'Yêu cầu đã được hủy.',
        );
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        return _mapBadResponse(exception.response);
    }
  }

  static AppException _mapBadResponse(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final data = response?.data;

    String? serverMessage;
    String? serverErrorCode;

    if (data is Map<String, dynamic>) {
      final rawMessage = data['message'];
      if (rawMessage is String && rawMessage.trim().isNotEmpty) {
        serverMessage = rawMessage.trim();
      }
      final rawCode = data['code'];
      if (rawCode is String && rawCode.trim().isNotEmpty) {
        serverErrorCode = rawCode.trim();
      }
    }

    if (statusCode == 403 && serverErrorCode == 'PARENT_STUDENT_NOT_LINKED') {
      return AppException(
        code: AppErrorCode.parentStudentNotLinked,
        statusCode: 403,
        userMessage: serverMessage ?? AppStrings.parentStudentNotLinkedError,
      );
    }

    return switch (statusCode) {
      400 || 422 => AppException(
        code: AppErrorCode.validation,
        statusCode: statusCode,
        userMessage: serverMessage ?? 'Dữ liệu gửi lên không hợp lệ.',
      ),
      401 => AppException(
        code: AppErrorCode.unauthorized,
        statusCode: 401,
        userMessage: serverMessage ?? AppStrings.unauthorizedError,
      ),
      403 => AppException(
        code: AppErrorCode.forbidden,
        statusCode: 403,
        userMessage: serverMessage ?? AppStrings.forbiddenError,
      ),
      404 => AppException(
        code: AppErrorCode.notFound,
        statusCode: 404,
        userMessage: serverMessage ?? 'Không tìm thấy dữ liệu yêu cầu.',
      ),
      409 => AppException(
        code: AppErrorCode.conflict,
        statusCode: 409,
        userMessage: serverMessage ?? 'Dữ liệu bị trùng lặp hoặc vừa thay đổi.',
      ),
      429 => AppException(
        code: AppErrorCode.rateLimited,
        statusCode: 429,
        userMessage: serverMessage ?? AppStrings.rateLimitError,
      ),
      _ => AppException(
        code: AppErrorCode.server,
        statusCode: statusCode,
        userMessage: serverMessage ?? AppStrings.serverError,
      ),
    };
  }
}
