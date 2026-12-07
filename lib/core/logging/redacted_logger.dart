import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Bộ lọc che toàn bộ bí mật và PII trước khi ghi log chẩn đoán (HN-A09).
///
/// SECURITY: Không bao giờ ghi JWT, header Authorization, mật khẩu, mã OTP,
/// SĐT Việt Nam, số CCCD 12 chữ số hay email plaintext vào console/crash report.
abstract final class RedactedLogger {
  static final RegExp _jwtPattern = RegExp(r'eyJ[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}');
  static final RegExp _bearerPattern = RegExp(r'Bearer\s+[A-Za-z0-9._~+/-]+=*', caseSensitive: false);
  static final RegExp _secretFieldPattern = RegExp(
    r'((?:password|currentPassword|newPassword|token|fcmToken|apnsToken|devicePushToken|fid|installationId|registrationId|private_key|privateKey|authorization|otp|pickupCode|pickupQrPayload|cookie|secret)\s*["=: ]+\s*)("[^"]*"|[^\s,&}]+)',
    caseSensitive: false,
  );
  static final RegExp _otpPhrasePattern = RegExp(
    r'((?:m\u00e3\s*(?:otp|x\u00e1c\s*nh\u1eadn|b\u00e0n\s*giao|\u0111\u00f3n)|otp\s*code|verification\s*code|pickup\s*code)[^0-9\n]{0,36})(?<!\d)\d{6}(?!\d)',
    caseSensitive: false,
  );
  static final RegExp _vnPhonePattern = RegExp(r'(?<!\d)(?:\+84|84|0)[35789]\d{8}(?!\d)');
  static final RegExp _cccdPattern = RegExp(r'(?<!\d)\d{12}(?!\d)');
  static final RegExp _emailPattern = RegExp(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}');

  static const Set<String> _sensitiveQueryKeys = {
    'token',
    'access_token',
    'fcm_token',
    'fid',
    'installation_id',
    'registration_id',
    'authorization',
    'password',
    'otp',
    'phone',
    'email',
    'idcard',
    'cccd',
  };

  /// Thay thế mọi chuỗi nhạy cảm trong [input] bằng thẻ che chuẩn hóa.
  static String redact(String input) {
    if (input.isEmpty) return input;
    var out = input.replaceAll(_bearerPattern, 'Bearer [REDACTED_JWT]');
    out = out.replaceAll(_jwtPattern, '[REDACTED_JWT]');
    out = out.replaceAllMapped(_secretFieldPattern, (m) => '${m.group(1)}[REDACTED]');
    out = out.replaceAllMapped(_otpPhrasePattern, (m) => '${m.group(1)}[REDACTED_OTP]');
    out = out.replaceAll(_emailPattern, '[REDACTED_EMAIL]');
    out = out.replaceAll(_vnPhonePattern, '[REDACTED_PHONE]');
    out = out.replaceAll(_cccdPattern, '[REDACTED_ID]');
    return out;
  }

  /// Loại bỏ giá trị nhạy cảm trong query string của [uri] trước khi ghi log.
  static String redactUri(Uri uri) {
    if (uri.queryParameters.isEmpty) return redact(uri.toString());
    final cleanQuery = <String, String>{};
    uri.queryParameters.forEach((key, value) {
      cleanQuery[key] = _sensitiveQueryKeys.contains(key.toLowerCase()) ? '[REDACTED]' : redact(value);
    });
    return uri.replace(queryParameters: cleanQuery).toString();
  }

  /// Hook chẩn đoán chỉ dùng trong test để xác minh dữ liệu đã được che PII/secrets trước khi ghi log.
  @visibleForTesting
  static void Function({required String message, required String name, String? error, StackTrace? stackTrace})?
  debugSink;

  /// Ghi log chẩn đoán đã được che PII/secrets (chỉ chạy ở debug/profile, không in ở release).
  static void log(String message, {String name = 'app', Object? error, StackTrace? stackTrace}) {
    if (kReleaseMode) return;
    final safeMessage = redact(message);
    final safeError = error == null ? null : redact(error.toString());
    final sink = debugSink;
    if (sink != null) {
      sink(message: safeMessage, name: name, error: safeError, stackTrace: stackTrace);
      return;
    }
    developer.log(safeMessage, name: name, error: safeError, stackTrace: stackTrace);
  }

  /// Gắn bộ bắt lỗi toàn cục ([FlutterError.onError] & [PlatformDispatcher.onError]) đi qua [RedactedLogger] (HN-011).
  static void installGlobalErrorHandlers() {
    FlutterError.onError = (details) {
      log(
        'FlutterError: ${details.exceptionAsString()}',
        name: 'app',
        error: details.exception,
        stackTrace: details.stack,
      );
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      log('PlatformError: ${error.runtimeType}', name: 'app', error: error, stackTrace: stack);
      return true;
    };
  }
}
