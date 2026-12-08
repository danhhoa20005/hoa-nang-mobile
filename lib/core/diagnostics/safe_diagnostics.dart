import 'package:flutter/foundation.dart';

import '../config/app_build_info.dart';
import '../errors/failure.dart';
import '../logging/redacted_logger.dart';

/// Phân loại 8 nhóm lỗi chuẩn vận hành hỗ trợ người dùng (`OPS-11`).
enum DiagnosticErrorCategory {
  networkOffline('network_offline'),
  serverUnavailable('server_unavailable'),
  sessionExpired('session_expired'),
  permissionDenied('permission_denied'),
  invalidData('invalid_data'),
  featureUnsupported('feature_unsupported'),
  unknownWriteOutcome('unknown_write_outcome'),
  versionIncompatible('version_incompatible'),
  supportInquiry('support_inquiry');

  const DiagnosticErrorCategory(this.wireCode);
  final String wireCode;
}

/// Bản tóm tắt chẩn đoán an toàn không chứa PII/token (`OPS-11` / `OPS-NEW-014b`).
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
    return SafeDiagnosticSummary(
      appVersion: AppBuildInfo.fullVersion,
      gitShaShort: AppBuildInfo.shortGitSha,
      channel: cleanChannel,
      platform: targetPlatform.name,
      category: classifyFailure(failure),
      errorCode: sanitizeErrorCode(failure?.code),
      routePattern: sanitizeRoutePattern(rawRoute),
      requestId: Failure.sanitizeRequestId(failure?.requestId) ?? 'none',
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

  static final RegExp _objectIdSeg = RegExp(r'^[0-9a-fA-F]{24}$');
  static final RegExp _uuidSeg = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );
  static final RegExp _numericOrMixedIdSeg = RegExp(r'^(?:\d+|[A-Za-z0-9_-]*\d{3,}[A-Za-z0-9_-]*)$');
  static final RegExp _safeSegment = RegExp(r'^[a-zA-Z][a-zA-Z0-9_-]{0,31}$');
  static final RegExp _safeErrorCode = RegExp(r'^[A-Z0-9_.-]{2,48}$');

  /// Ánh xạ [Failure] về đúng 1 trong 8 nhóm lỗi chuẩn `OPS-11` (hoặc `support_inquiry` khi mở từ trang Hỗ trợ).
  static DiagnosticErrorCategory classifyFailure(Failure? failure) => switch (failure) {
    null => DiagnosticErrorCategory.supportInquiry,
    TimeoutFailure(isMutation: true) => DiagnosticErrorCategory.unknownWriteOutcome,
    NetworkFailure() || TimeoutFailure() => DiagnosticErrorCategory.networkOffline,
    MaintenanceFailure() || ServerFailure() || RateLimitedFailure() => DiagnosticErrorCategory.serverUnavailable,
    UnauthorizedFailure() => DiagnosticErrorCategory.sessionExpired,
    ForbiddenFailure() when failure.isSessionInvalidated => DiagnosticErrorCategory.sessionExpired,
    ForbiddenFailure() || NotFoundFailure() => DiagnosticErrorCategory.permissionDenied,
    BadRequestFailure() ||
    ValidationFailure() ||
    ConflictFailure() ||
    MalformedResponseFailure() => DiagnosticErrorCategory.invalidData,
    ModuleUnavailableFailure() => DiagnosticErrorCategory.featureUnsupported,
    VersionIncompatibleFailure() => DiagnosticErrorCategory.versionIncompatible,
    StorageFailure() || UnknownFailure() || CancelledFailure() => DiagnosticErrorCategory.serverUnavailable,
  };

  static String sanitizeErrorCode(String? rawCode) {
    final normalized = (rawCode ?? '').trim().toUpperCase();
    if (normalized.isEmpty || !_safeErrorCode.hasMatch(normalized)) return 'NONE';
    if (normalized.startsWith('EYJ')) return 'NONE';
    return normalized;
  }

  /// Rút gọn đường dẫn về route pattern an toàn (bỏ hoàn toàn query/fragment, thay mọi ID bằng `:id`).
  static String sanitizeRoutePattern(String? rawRoute) {
    final trimmed = (rawRoute ?? '').trim();
    if (trimmed.isEmpty) return '/';
    final withoutQuery = trimmed.split('?').first.split('#').first.trim();
    if (withoutQuery.isEmpty) return '/';
    final rawSegments = withoutQuery.split('/').where((s) => s.isNotEmpty).toList(growable: false);
    if (rawSegments.isEmpty) return '/';
    final sanitized = rawSegments.map((seg) {
      if (seg == ':id') return ':id';
      if (_objectIdSeg.hasMatch(seg) || _uuidSeg.hasMatch(seg) || _numericOrMixedIdSeg.hasMatch(seg)) {
        return ':id';
      }
      if (!_safeSegment.hasMatch(seg)) {
        return ':id';
      }
      return seg.toLowerCase();
    });
    return '/${sanitized.join('/')}';
  }

  /// Văn bản thuần an toàn để hiển thị xem trước và sao chép gửi bộ phận hỗ trợ.
  String formatReport() {
    final raw = [
      'Hoa Nang Mobile Diagnostic Summary',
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
