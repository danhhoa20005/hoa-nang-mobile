import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../errors/app_exception.dart';
import '../errors/failure.dart';
import 'pending_write_marker_tracker.dart';

export 'pending_write_marker_tracker.dart';

/// Lưu trữ bền vững dấu vết thao tác ghi chưa xác minh không chứa PII trong Keychain/Keystore (`KX-03`).
///
/// SECURITY (`03-security-and-privacy.md` §2 & Constitution Principle I):
/// - Phân vùng khóa chặt theo `pending_write.v1.<tenantId>.<userId>.<domain>`.
/// - Không đồng bộ qua iCloud Keychain / Android Auto Backup (`first_unlock_this_device`).
/// - Tuần tự hóa mọi thao tác đọc/ghi/xóa và fail-closed ([StorageFailure]) khi gặp lỗi giải mã hoặc hỏng JSON.
class SecurePendingWriteMarkerStorage implements PendingWriteMarkerStorage {
  SecurePendingWriteMarkerStorage([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions.defaultOptions,
            iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
          );

  final FlutterSecureStorage _storage;
  Future<void> _tail = Future<void>.value();

  Future<T> _serialize<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    final prev = _tail;
    _tail = prev.catchError((Object _) {}).then((_) async {
      try {
        completer.complete(await action());
      } on Object catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  Never _throwStorageFailure(Object error, String fallbackCode) {
    if (error is AppException) throw error;
    final code = error is PlatformException && error.code.isNotEmpty ? error.code : fallbackCode;
    throw AppException(StorageFailure(code: code));
  }

  @override
  Future<PendingWriteMarker?> read({
    required String tenantId,
    required String userId,
    required PendingWriteDomain domain,
  }) {
    final cleanTenant = tenantId.trim();
    final cleanUser = userId.trim();
    final key = InMemoryPendingWriteMarkerStorage.storageKey(tenantId: cleanTenant, userId: cleanUser, domain: domain);
    return _serialize(() async {
      final String? raw;
      try {
        raw = await _storage.read(key: key);
      } on Object catch (error) {
        _throwStorageFailure(error, 'PENDING_MARKER_READ_FAILED');
      }
      if (raw == null || raw.isEmpty) return null;
      try {
        return PendingWriteMarker.fromJsonString(
          raw,
          expectedTenantId: cleanTenant,
          expectedUserId: cleanUser,
          expectedDomain: domain,
        );
      } on Object catch (error) {
        _throwStorageFailure(error, 'PENDING_MARKER_CORRUPT');
      }
    });
  }

  @override
  Future<void> write(PendingWriteMarker marker) {
    final key = InMemoryPendingWriteMarkerStorage.storageKey(
      tenantId: marker.tenantId,
      userId: marker.userId,
      domain: marker.domain,
    );
    final payload = marker.toJsonString();
    return _serialize(() async {
      try {
        await _storage.write(key: key, value: payload);
      } on Object catch (error) {
        _throwStorageFailure(error, 'PENDING_MARKER_WRITE_FAILED');
      }
    });
  }

  @override
  Future<void> clear({required String tenantId, required String userId, required PendingWriteDomain domain}) {
    final key = InMemoryPendingWriteMarkerStorage.storageKey(tenantId: tenantId, userId: userId, domain: domain);
    return _serialize(() async {
      try {
        await _storage.delete(key: key);
      } on Object catch (error) {
        _throwStorageFailure(error, 'PENDING_MARKER_CLEAR_FAILED');
      }
    });
  }
}
