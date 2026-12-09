import 'package:flutter/foundation.dart';

import '../config/app_build_info.dart';
import '../errors/failure.dart';
import '../logging/redacted_logger.dart';
import 'redacted_error_reporter.dart';

export 'redacted_error_reporter.dart' show DiagnosticErrorCategory;

/// Bản tóm tắt chẩn đoán an toàn không chứa PII/token (`OPS-11` / `OPS-NEW-014b` / `HN9-019`).
///
/// SECURITY INVARIANT:
/// - Không bao giờ nhận hay xuất JWT, FID, OTP, mật khẩu, tên trẻ, `studentId`, nội dung chat hay số tiền.
/// - Mọi đoạn đường dẫn có ObjectId 24-hex, UUID, chuỗi số hoặc độ dài bất thường đều bị rút gọn thành `:id`.
/// - Người dùng luôn xem trước toàn bộ nội dung [formatReport] trước khi chủ động bấm Sao chép.
class SafeDiagnosticSummary {
  const SafeDiagnosticSummary({
    required this.appVersion,
    required this.gitShaShort,
    required this.channel,
    required this.platform,
    required this.category,
    required this.errorCode,
    required this.routePattern,
    required this.requestId,
  });

  factory SafeDiagnosticSummary.fromContext({
    Failure? failure,
    String? rawRoute,
    String channel = 'store',
    TargetPlatform? platformOverride,
  }) {
    final targetPlatform = platformOverride ?? defaultTargetPlatform;
    final cleanChannel = switch (channel.trim().toLowerCase()) {
      'internal' => 'internal',
      'dev' || 'development' => 'dev',
      _ => 'store',
    };
    final recentFault = failure == null ? RedactedErrorReporter.instance.latest : null;
    final resolvedCategory = failure != null
        ? classifyFailure(failure)
        : (recentFault?.category ?? DiagnosticErrorCategory.supportInquiry);
    final resolvedCode = failure != null ? sanitizeErrorCode(failure.code) : (recentFault?.code ?? 'NONE');
    final hasExplicitRoute = rawRoute != null && rawRoute.trim().isNotEmpty;
    final resolvedRoute = failure != null
        ? (hasExplicitRoute ? sanitizeRoutePattern(rawRoute) : '/')
        : (recentFault != null && recentFault.routePattern != '/'
              ? recentFault.routePattern
              : (hasExplicitRoute ? sanitizeRoutePattern(rawRoute) : (recentFault?.routePattern ?? '/')));
    final resolvedRequestId = failure != null
        ? (Failure.sanitizeRequestId(failure.requestId) ?? 'none')
        : (recentFault?.requestId ?? 'none');
    return SafeDiagnosticSummary(
      appVersion: AppBuildInfo.fullVersion,
      gitShaShort: AppBuildInfo.shortGitSha,
      channel: cleanChannel,
      platform: targetPlatform.name,
      category: resolvedCategory,
      errorCode: resolvedCode,
      routePattern: resolvedRoute,
      requestId: resolvedRequestId,
    );
  }

  final String appVersion;
  final String gitShaShort;
  final String channel;
  final String platform;
  final DiagnosticErrorCategory category;
  final String errorCode;
  final String routePattern;
  final String requestId;

  static DiagnosticErrorCategory classifyFailure(Failure? failure) => DiagnosticSanitizer.classifyFailure(failure);

  static String sanitizeErrorCode(String? rawCode) => DiagnosticSanitizer.sanitizeErrorCode(rawCode);

  static String sanitizeRoutePattern(String? rawRoute) => DiagnosticSanitizer.sanitizeRoutePattern(rawRoute);

  /// Văn bản thuần an toàn để hiển thị xem trước và sao chép gửi bộ phận hỗ trợ.
  String formatReport() {
    final raw = [
      'Kindexa Mobile Diagnostic Summary',
      'version: $appVersion ($gitShaShort)',
      'channel: $channel',
      'platform: $platform',
      'category: ${category.wireCode}',
      'code: $errorCode',
      'route: $routePattern',
      'request_id: $requestId',
    ].join('\n');
    return RedactedLogger.redact(raw);
  }
}
