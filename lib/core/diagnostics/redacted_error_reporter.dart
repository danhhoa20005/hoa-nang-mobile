import '../errors/failure.dart';
import '../logging/redacted_logger.dart';

/// Phân loại nhóm lỗi chuẩn vận hành hỗ trợ người dùng (`OPS-11` / `HN9-019`).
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

/// Tiện ích làm sạch mã lỗi và route pattern không chứa PII dùng chung cho hệ thống chẩn đoán (`OPS-11` / `HN9-019`).
abstract final class DiagnosticSanitizer {
  static final RegExp _objectIdSeg = RegExp(r'^[0-9a-fA-F]{24}$');
  static final RegExp _uuidSeg = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );
  static final RegExp _numericOrMixedIdSeg = RegExp(r'^(?:\d+|[A-Za-z0-9_-]*\d{3,}[A-Za-z0-9_-]*)$');
  static final RegExp _safeSegment = RegExp(r'^[a-zA-Z][a-zA-Z0-9_-]{0,31}$');
  static final RegExp _safeErrorCode = RegExp(r'^[A-Z0-9_.-]{2,48}$');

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
}

/// Bản ghi sự cố đã được lọc sạch 100% PII/token, lưu giới hạn trong RAM (`HN9-019`).
class SanitizedFaultRecord {
  const SanitizedFaultRecord({
    required this.recordedAtUtc,
    required this.category,
    required this.code,
    required this.routePattern,
    required this.requestId,
  });

  final DateTime recordedAtUtc;
  final DiagnosticErrorCategory category;
  final String code;
  final String routePattern;
  final String requestId;
}

/// Bộ ghi nhận sự cố an toàn chỉ lưu trong RAM có giới hạn (`maxEntries = 20`, `0` ghi đĩa)
/// hoạt động ở cả chế độ `kReleaseMode` để hỗ trợ bảng chẩn đoán người dùng (`HN9-019`).
class RedactedErrorReporter {
  RedactedErrorReporter._();

  static final RedactedErrorReporter instance = RedactedErrorReporter._();

  /// Gắn bộ ghi nhận sự cố vào [RedactedLogger.unhandledFaultHook] mà không tạo vòng phụ thuộc tệp.
  static void installGlobalHook() {
    RedactedLogger.unhandledFaultHook = instance.recordUnhandledException;
  }

  static const int maxEntries = 20;

  final List<SanitizedFaultRecord> _buffer = <SanitizedFaultRecord>[];

  List<SanitizedFaultRecord> get records => List.unmodifiable(_buffer);

  SanitizedFaultRecord? get latest => _buffer.isEmpty ? null : _buffer.last;

  /// Ghi nhận một [Failure] nghiệp vụ/mạng đã chuẩn hóa (bỏ qua các request chủ động hủy do đổi màn/phiên).
  void recordFailure(Failure failure, {String? rawRoute, DateTime? nowUtc}) {
    if (failure is CancelledFailure) return;
    final rawCode =
        failure.code ??
        switch (failure) {
          TimeoutFailure(isMutation: true) => 'MUTATION_TIMEOUT',
          TimeoutFailure() => 'READ_TIMEOUT',
          NetworkFailure() => 'NETWORK_OFFLINE',
          MalformedResponseFailure() => 'MALFORMED_RESPONSE',
          StorageFailure() => 'STORAGE_FAULT',
          _ => null,
        };
    _push(
      SanitizedFaultRecord(
        recordedAtUtc: (nowUtc ?? DateTime.now()).toUtc(),
        category: DiagnosticSanitizer.classifyFailure(failure),
        code: DiagnosticSanitizer.sanitizeErrorCode(rawCode),
        routePattern: DiagnosticSanitizer.sanitizeRoutePattern(rawRoute),
        requestId: Failure.sanitizeRequestId(failure.requestId) ?? 'none',
      ),
    );
  }

  /// Ghi nhận ngoại lệ không bắt được từ `FlutterError`, `PlatformDispatcher` hoặc `runZonedGuarded` ở cả release.
  void recordUnhandledException(Object error, {String source = 'UNHANDLED_ERROR', String? rawRoute, DateTime? nowUtc}) {
    final cleanSource = DiagnosticSanitizer.sanitizeErrorCode(source);
    final kindTag = switch (error) {
      FormatException() => 'FORMAT_EXCEPTION',
      StateError() => 'STATE_ERROR',
      ArgumentError() => 'ARGUMENT_ERROR',
      TypeError() => 'TYPE_ERROR',
      AssertionError() => 'ASSERTION_ERROR',
      _ => '',
    };
    final combinedCode = kindTag.isEmpty
        ? cleanSource
        : DiagnosticSanitizer.sanitizeErrorCode('${cleanSource}_$kindTag');
    _push(
      SanitizedFaultRecord(
        recordedAtUtc: (nowUtc ?? DateTime.now()).toUtc(),
        category: DiagnosticErrorCategory.serverUnavailable,
        code: combinedCode == 'NONE' ? 'RUNTIME_FAULT' : combinedCode,
        routePattern: DiagnosticSanitizer.sanitizeRoutePattern(rawRoute),
        requestId: 'none',
      ),
    );
  }

  void _push(SanitizedFaultRecord record) {
    if (_buffer.length >= maxEntries) {
      _buffer.removeAt(0);
    }
    _buffer.add(record);
  }

  /// Xóa sạch bộ đệm sự cố trong RAM khi kết thúc/thu hồi phiên hoặc đổi tài khoản/trường học.
  void clear() {
    _buffer.clear();
  }
}
