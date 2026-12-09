import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../theme/app_tokens.dart';

/// Bộ lọc che toàn bộ bí mật và PII trước khi ghi log chẩn đoán (`HN-A09` / `OPS-02` / `OPS-11`).
///
/// SECURITY: Không bao giờ ghi JWT, header Authorization, mật khẩu, mã OTP,
/// SĐT Việt Nam, số CCCD 12 chữ số, email, UUID, Mongo ObjectId 24-hex hay IP nội bộ vào console/UI lỗi.
abstract final class RedactedLogger {
  static final RegExp _jwtPattern = RegExp(r'eyJ[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}');
  static final RegExp _bearerPattern = RegExp(r'Bearer\s+[A-Za-z0-9._~+/-]+=*', caseSensitive: false);
  static final RegExp _bhytPattern = RegExp(r'(?<![A-Za-z0-9])[A-Z]{2}\d{13}(?![A-Za-z0-9])');
  static final RegExp _privateIpv4Pattern = RegExp(
    r'(?<!\d)(?:127(?:\.\d{1,3}){3}|10(?:\.\d{1,3}){3}|192\.168(?:\.\d{1,3}){2}|172\.(?:1[6-9]|2\d|3[01])(?:\.\d{1,3}){2})(?!\d)',
  );
  static final RegExp _secretFieldPattern = RegExp(
    r'((?:password|currentPassword|newPassword|token|fcmToken|apnsToken|devicePushToken|fid|installationId|registrationId|private_key|privateKey|authorization|otp|pickupCode|pickupQrPayload|cookie|secret|healthInsuranceCode|idCard|taxCode|socialInsuranceNumber|bankAccountNumber|accountNumber)\s*["=: ]+\s*)("[^"]*"|[^\s,&}]+)',
    caseSensitive: false,
  );
  static final RegExp _otpPhrasePattern = RegExp(
    r'((?:m\u00e3\s*(?:otp|x\u00e1c\s*nh\u1eadn|b\u00e0n\s*giao|\u0111\u00f3n)|otp\s*code|verification\s*code|pickup\s*code)[^0-9\n]{0,36})(?<!\d)\d{6}(?!\d)',
    caseSensitive: false,
  );
  static final RegExp _uuidPattern = RegExp(
    r'\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b',
  );
  static final RegExp _objectIdPattern = RegExp(r'(?<![0-9a-fA-F])[0-9a-fA-F]{24}(?![0-9a-fA-F])');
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
    'bhyt',
    'healthinsurancecode',
    'taxcode',
    'tax_code',
    'socialinsurancenumber',
    'bankaccountnumber',
    'account_number',
    'studentid',
    'student_id',
  };

  /// Thay thế mọi chuỗi nhạy cảm trong [input] bằng thẻ che chuẩn hóa.
  static String redact(String input) {
    if (input.isEmpty) return input;
    var out = input.replaceAll(_bearerPattern, 'Bearer [REDACTED_JWT]');
    out = out.replaceAll(_jwtPattern, '[REDACTED_JWT]');
    out = out.replaceAll(_bhytPattern, '[REDACTED_BHYT]');
    out = out.replaceAllMapped(_secretFieldPattern, (m) => '${m.group(1)}[REDACTED]');
    out = out.replaceAllMapped(_otpPhrasePattern, (m) => '${m.group(1)}[REDACTED_OTP]');
    out = out.replaceAll(_emailPattern, '[REDACTED_EMAIL]');
    out = out.replaceAll(_uuidPattern, '[REDACTED_UUID]');
    out = out.replaceAll(_objectIdPattern, '[REDACTED_OID]');
    out = out.replaceAll(_privateIpv4Pattern, '[REDACTED_IP]');
    out = out.replaceAll(_vnPhonePattern, '[REDACTED_PHONE]');
    out = out.replaceAll(_cccdPattern, '[REDACTED_ID]');
    return out;
  }

  /// Loại bỏ giá trị nhạy cảm và định danh trong đường dẫn/query của [uri] trước khi ghi log.
  static String redactUri(Uri uri) {
    final cleanHost = _privateIpv4Pattern.hasMatch(uri.host) ? 'redacted-lan-host' : uri.host;
    final cleanSegments = uri.pathSegments
        .map((seg) {
          if (_objectIdPattern.hasMatch(seg) || _uuidPattern.hasMatch(seg)) return ':id';
          return redact(seg);
        })
        .toList(growable: false);
    final cleanQuery = <String, String>{};
    uri.queryParameters.forEach((key, value) {
      cleanQuery[key] = _sensitiveQueryKeys.contains(key.toLowerCase()) ? '[REDACTED]' : redact(value);
    });
    return uri
        .replace(host: cleanHost, pathSegments: cleanSegments, queryParameters: cleanQuery.isEmpty ? null : cleanQuery)
        .toString();
  }

  /// Hook chẩn đoán chỉ dùng trong test để xác minh dữ liệu đã được che PII/secrets trước khi ghi log.
  @visibleForTesting
  static void Function({required String message, required String name, String? error, StackTrace? stackTrace})?
  debugSink;

  /// Hook ghi nhận sự cố không chứa PII ở cả chế độ `kReleaseMode` (`HN9-019`).
  static void Function(Object error, {required String source})? unhandledFaultHook;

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

  /// Gắn bộ bắt lỗi toàn cục ([FlutterError.onError], [PlatformDispatcher.onError], [ErrorWidget.builder])
  /// đi qua [RedactedLogger] và không bao giờ hiển thị stack trace, URL nội bộ hay PII lên màn hình (`OPS-02`).
  static void installGlobalErrorHandlers() {
    FlutterError.onError = (details) {
      unhandledFaultHook?.call(details.exception, source: 'FLUTTER_ERROR');
      log(
        'FlutterError: ${details.exceptionAsString()}',
        name: 'app',
        error: details.exception,
        stackTrace: details.stack,
      );
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      unhandledFaultHook?.call(error, source: 'PLATFORM_ERROR');
      log('PlatformError: ${error.runtimeType}', name: 'app', error: error, stackTrace: stack);
      return true;
    };
    ErrorWidget.builder = _buildSafeErrorWidget;
  }

  static Widget _buildSafeErrorWidget(FlutterErrorDetails details) {
    unhandledFaultHook?.call(details.exception, source: 'UI_WIDGET_ERROR');
    log(
      'ErrorWidget: ${details.exception.runtimeType}',
      name: 'ui_error',
      error: details.exception,
      stackTrace: details.stack,
    );
    return Builder(
      builder: (context) {
        final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
        final scheme = Theme.of(context).colorScheme;
        final text = l10n?.errorWidgetFallbackMessage ?? 'UI component unavailable.';
        return Semantics(
          liveRegion: true,
          label: text,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(color: scheme.errorContainer, borderRadius: AppRadius.card),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.info_outline, size: AppSizes.iconSm, color: scheme.onErrorContainer),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(text, style: TextStyle(color: scheme.onErrorContainer)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
