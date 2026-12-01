import 'package:dio/dio.dart';

import '../errors/failure.dart';

/// Chuyển [DioException] thành [Failure] đã chuẩn hóa.
///
/// NOTE: Module bị tắt bởi `SAAS_MODE` trả 404 (router `next('router')`), còn
/// tenant tắt module trả 403 `MODULE_DISABLED_BY_SUPERADMIN`. Cả hai được phân
/// biệt để UI không hiển thị "rỗng" thay cho "không có quyền".
Failure mapDioException(DioException error) {
  final isMutation = error.requestOptions.method.toUpperCase() != 'GET';
  switch (error.type) {
    case DioExceptionType.cancel:
      return const CancelledFailure();
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return TimeoutFailure(isMutation: isMutation);
    case DioExceptionType.connectionError:
      return const NetworkFailure();
    case DioExceptionType.badCertificate:
      // SECURITY: không bao giờ bỏ qua lỗi chứng chỉ.
      return const NetworkFailure(message: 'Chứng chỉ máy chủ không hợp lệ');
    case DioExceptionType.badResponse:
      return mapStatus(
        error.response?.statusCode ?? 0,
        error.response?.data,
        retryAfterHeader: error.response?.headers.value('retry-after'),
      );
    case DioExceptionType.unknown:
      return error.error is FormatException ? const MalformedResponseFailure() : const NetworkFailure();
  }
}

/// Ánh xạ mã HTTP + body lỗi thành [Failure].
Failure mapStatus(int status, Object? body, {String? retryAfterHeader}) {
  String? message;
  String? code;
  if (body is Map<String, Object?>) {
    final m = body['message'];
    final c = body['code'];
    message = m is String && m.trim().isNotEmpty ? m : null;
    code = c is String ? c : null;
  }
  return switch (status) {
    400 => BadRequestFailure(message: message, code: code),
    401 => UnauthorizedFailure(message: message, code: code),
    403 => ForbiddenFailure(message: message, code: code),
    404 => NotFoundFailure(message: message, code: code),
    409 => ConflictFailure(message: message, code: code),
    410 => ModuleUnavailableFailure(message: message, code: code ?? 'GONE'),
    422 => ValidationFailure(message: message, code: code),
    429 => RateLimitedFailure(message: message, retryAfter: _parseRetryAfter(retryAfterHeader)),
    501 => ModuleUnavailableFailure(message: message, code: code),
    503 => MaintenanceFailure(message: message, code: code),
    >= 500 => ServerFailure(message: message, code: code, statusCode: status),
    _ => UnknownFailure(message: message),
  };
}

Duration? _parseRetryAfter(String? header) {
  if (header == null) return null;
  final seconds = int.tryParse(header.trim());
  return seconds == null ? null : Duration(seconds: seconds);
}
