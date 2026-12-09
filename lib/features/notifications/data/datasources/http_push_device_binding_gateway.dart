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
class HttpPushDeviceBindingGateway implements PushDeviceBindingGateway {
  HttpPushDeviceBindingGateway(this._api, {TargetPlatform? platformOverride}) : _platformOverride = platformOverride;

  static const String currentDevicePath = ApiEndpoints.pushDeviceCurrent;

  static String deviceByIdPath(String bindingId) => ApiEndpoints.pushDeviceById(bindingId);

  static final RegExp _safeBindingId = RegExp(r'^[A-Za-z0-9._:-]{3,128}$');

  final ApiClient _api;
  final TargetPlatform? _platformOverride;

  String? _activeBindingId;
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
      final resolvedId = _extractBindingId(raw);
      if (resolvedId == null) {
        _activeBindingId = null;
        return PushBackendBindingStatus.failure;
      }
      _activeBindingId = resolvedId;
      return PushBackendBindingStatus.linked;
    } on AppException catch (e) {
      if (e.failure is NotFoundFailure || e.failure is ModuleUnavailableFailure) {
        _detectedEndpointUnavailable = true;
        _activeBindingId = null;
        return PushBackendBindingStatus.unavailable;
      }
      return PushBackendBindingStatus.failure;
    } on Object catch (e) {
      RedactedLogger.log('Push device binding upsert failed: ${e.runtimeType}', name: 'push');
      return PushBackendBindingStatus.failure;
    }
  }

  @override
  Future<void> revokeCurrentDevice() async {
    final bindingId = _activeBindingId;
    _activeBindingId = null;
    if (_detectedEndpointUnavailable || bindingId == null || bindingId.isEmpty) return;

    try {
      await _api.delete(deviceByIdPath(bindingId));
    } on AppException catch (e) {
      if (e.failure is NotFoundFailure || e.failure is ModuleUnavailableFailure) {
        _detectedEndpointUnavailable = true;
        return;
      }
      RedactedLogger.log('Push device binding revoke deferred: ${e.failure.runtimeType}', name: 'push');
    } on Object catch (e) {
      RedactedLogger.log('Push device binding revoke deferred: ${e.runtimeType}', name: 'push');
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
