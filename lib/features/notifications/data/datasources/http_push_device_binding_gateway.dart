import 'package:flutter/foundation.dart';

import '../../../../core/config/app_build_info.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/logging/redacted_logger.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/platform/fcm_push_messaging_adapter.dart';

/// Adapter REST chuẩn hợp đồng M2 cho liên kết thiết bị nhận thông báo đẩy (`HN9-012` / `FR-012`).
///
/// INVARIANTS:
/// - Ủy quyền đường dẫn trực tiếp cho [ApiEndpoints.pushDeviceCurrent] (`/push/devices/current`) và
///   [ApiEndpoints.pushDeviceById] (`/push/devices/:id`), khớp 100% với `backend/src/saas/routes/schoolPushRoutes.js`
///   được kiểm chứng tự động qua cổng `MTEST-07`.
/// - Chỉ được kích hoạt qua DI khi cả `FCM_ENABLED=true` VÀ `FCM_PROD_APPROVED=true`; mặc định khi chưa cấp
///   cấu hình Firebase/APNs vẫn dùng [UnavailablePushDeviceBindingGateway].
/// - Khi máy chủ trả `404` ([NotFoundFailure]) hoặc `501`/`410` ([ModuleUnavailableFailure]),
///   hạ cấp trung thực về [PushBackendBindingStatus.unavailable] (tuyệt đối không báo `linked` giả).
/// - Chỉ giữ `_activeBindingId` trong RAM của phiên hiện tại và xóa ngay lập tức khi [revokeCurrentDevice].
/// - Thu hồi chưa được xác nhận giữ trạng thái `pending`; không retry mutation và không dùng token phiên khác.
class HttpPushDeviceBindingGateway implements PushDeviceBindingGateway {
  HttpPushDeviceBindingGateway(this._api, {TargetPlatform? platformOverride}) : _platformOverride = platformOverride;

  static const String currentDevicePath = ApiEndpoints.pushDeviceCurrent;

  static String deviceByIdPath(String bindingId) => ApiEndpoints.pushDeviceById(bindingId);

  static final RegExp _safeBindingId = RegExp(r'^[A-Za-z0-9._:-]{3,128}$');

  final ApiClient _api;
  final TargetPlatform? _platformOverride;

  String? _activeBindingId;
  int? _activeBindingGeneration;
  int _operationSequence = 0;
  int? _pendingUpsert;
  bool _hasPendingRevocation = false;
  bool _detectedEndpointUnavailable = false;

  @visibleForTesting
  String? get activeBindingId => _activeBindingId;

  @override
  bool get isBackendSupported => !_detectedEndpointUnavailable;

  String _resolvePlatformWire() => switch (_platformOverride ?? defaultTargetPlatform) {
    TargetPlatform.iOS => 'ios',
    TargetPlatform.android => 'android',
    TargetPlatform.macOS => 'macos',
    TargetPlatform.linux => 'linux',
    TargetPlatform.windows => 'windows',
    TargetPlatform.fuchsia => 'fuchsia',
  };

  @override
  Future<PushBackendBindingStatus> upsertCurrentDevice({
    required String registrationId,
    required String localeCode,
    required bool notificationsAuthorized,
  }) async {
    final cleanFid = registrationId.trim();
    if (cleanFid.isEmpty) return PushBackendBindingStatus.failure;
    if (_detectedEndpointUnavailable) return PushBackendBindingStatus.unavailable;

    final cleanLocale = localeCode.trim().toLowerCase() == 'en' ? 'en' : 'vi';
    final generation = _api.sessionGeneration;
    final operation = ++_operationSequence;
    _pendingUpsert = operation;
    try {
      final raw = await _api.put(
        currentDevicePath,
        body: <String, Object?>{
          'registrationId': cleanFid,
          'platform': _resolvePlatformWire(),
          'locale': cleanLocale,
          'notificationsAuthorized': notificationsAuthorized,
          'appVersion': AppBuildInfo.fullVersion,
        },
      );
      if (operation != _operationSequence || generation != _api.sessionGeneration) {
        // PUT có thể đã commit trước khi phiên thay đổi; không gắn kết quả trễ vào phiên mới.
        _hasPendingRevocation = true;
        return PushBackendBindingStatus.revocationPending;
      }
      final resolvedId = _extractBindingId(raw);
      if (resolvedId == null) {
        _hasPendingRevocation = true;
        _activeBindingId = null;
        _activeBindingGeneration = null;
        return PushBackendBindingStatus.failure;
      }
      _activeBindingId = resolvedId;
      _activeBindingGeneration = generation;
      return _hasPendingRevocation ? PushBackendBindingStatus.revocationPending : PushBackendBindingStatus.linked;
    } on AppException catch (e) {
      if (e.failure is NotFoundFailure || e.failure is ModuleUnavailableFailure) {
        _detectedEndpointUnavailable = true;
        if (_activeBindingId != null) _hasPendingRevocation = true;
        _activeBindingId = null;
        _activeBindingGeneration = null;
        return PushBackendBindingStatus.unavailable;
      }
      if (e.failure
          case NetworkFailure() ||
              TimeoutFailure() ||
              ServerFailure() ||
              CancelledFailure() ||
              MalformedResponseFailure() ||
              UnknownFailure()) {
        _hasPendingRevocation = true;
      }
      return PushBackendBindingStatus.failure;
    } on Object catch (e) {
      _hasPendingRevocation = true;
      RedactedLogger.log('Push device binding upsert failed: ${e.runtimeType}', name: 'push');
      return PushBackendBindingStatus.failure;
    } finally {
      if (_pendingUpsert == operation) _pendingUpsert = null;
    }
  }

  @override
  Future<PushBackendRevocationStatus> revokeCurrentDevice() async {
    final bindingId = _activeBindingId;
    final generation = _activeBindingGeneration;
    final hadUnconfirmedWrite = _pendingUpsert != null;
    _operationSequence++;
    _activeBindingId = null;
    _activeBindingGeneration = null;
    if (hadUnconfirmedWrite) _hasPendingRevocation = true;
    if (bindingId == null || bindingId.isEmpty) {
      if (_hasPendingRevocation) return PushBackendRevocationStatus.pending;
      return _detectedEndpointUnavailable
          ? PushBackendRevocationStatus.unavailable
          : PushBackendRevocationStatus.confirmed;
    }
    if (_detectedEndpointUnavailable || generation != _api.sessionGeneration) {
      // Không giữ JWT cũ và không dùng token của phiên B để thu hồi binding của A.
      _hasPendingRevocation = true;
      return PushBackendRevocationStatus.pending;
    }

    try {
      await _api.delete(deviceByIdPath(bindingId));
      // Xác nhận hiện tại không tự xóa một lần thu hồi khác chưa được backend đối soát.
      return _hasPendingRevocation ? PushBackendRevocationStatus.pending : PushBackendRevocationStatus.confirmed;
    } on AppException catch (e) {
      if (e.failure is NotFoundFailure || e.failure is ModuleUnavailableFailure) {
        _detectedEndpointUnavailable = true;
      }
      _hasPendingRevocation = true;
      RedactedLogger.log('Push device binding revoke unconfirmed: ${e.failure.runtimeType}', name: 'push');
      return PushBackendRevocationStatus.pending;
    } on Object catch (e) {
      _hasPendingRevocation = true;
      RedactedLogger.log('Push device binding revoke unconfirmed: ${e.runtimeType}', name: 'push');
      return PushBackendRevocationStatus.pending;
    }
  }

  static String? _extractBindingId(Object? raw) {
    if (raw is! Map) return null;
    final Object? payload = raw['data'] is Map ? raw['data'] : raw;
    if (payload is! Map) return null;
    final candidate = (payload['bindingId'] ?? payload['id'] ?? payload['_id'])?.toString().trim() ?? '';
    if (candidate.isEmpty || !_safeBindingId.hasMatch(candidate)) return null;
    return candidate;
  }
}
