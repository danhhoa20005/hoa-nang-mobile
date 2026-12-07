import 'dart:io';

import 'package:dio/dio.dart';

import '../errors/app_exception.dart';
import '../errors/failure.dart';

/// Chuyển [DioException] thành [Failure] đã chuẩn hóa.
///
/// NOTE: Module bị tắt bởi `SAAS_MODE` trả 404 (router `next('router')`), còn
/// tenant tắt module trả 403 `MODULE_DISABLED_BY_SUPERADMIN`. Cả hai được phân
/// biệt để UI không hiển thị "rỗng" thay cho "không có quyền".
Failure mapDioException(DioException error, {DateTime Function()? now}) {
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
      return const NetworkFailure(message: 'Invalid server TLS certificate');
    case DioExceptionType.badResponse:
      return mapStatus(
        error.response?.statusCode ?? 0,
        error.response?.data,
        retryAfterHeader: error.response?.headers.value('retry-after'),
        now: now,
      );
    case DioExceptionType.unknown:
      final inner = error.error;
      if (inner is AppException) return inner.failure;
      return inner is FormatException ? const MalformedResponseFailure() : const NetworkFailure();
  }
}

/// Ánh xạ mã HTTP + body lỗi thành [Failure].
Failure mapStatus(int status, Object? body, {String? retryAfterHeader, DateTime Function()? now}) {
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
    429 => RateLimitedFailure(
      message: message,
      retryAfter: parseRetryAfterHeader(retryAfterHeader, now: now),
    ),
    501 => ModuleUnavailableFailure(message: message, code: code),
    503 => MaintenanceFailure(message: message, code: code),
    >= 500 => ServerFailure(message: message, code: code, statusCode: status),
    _ => UnknownFailure(message: message),
  };
}

/// Giải mã header `Retry-After` chuẩn RFC 9110: hỗ trợ cả delta-seconds và HTTP-date (HN-R10).
Duration? parseRetryAfterHeader(String? header, {DateTime Function()? now}) {
  if (header == null) return null;
  final trimmed = header.trim();
  if (trimmed.isEmpty) return null;
  final seconds = int.tryParse(trimmed);
  if (seconds != null) {
    return Duration(seconds: seconds < 0 ? 0 : seconds);
  }
  try {
    final target = HttpDate.parse(trimmed).toUtc();
    final diff = target.difference((now ?? DateTime.now)().toUtc());
    return diff.isNegative ? Duration.zero : diff;
  } on HttpException {
    return null;
  } on FormatException {
    return null;
  }
}
