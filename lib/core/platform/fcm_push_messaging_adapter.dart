import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../logging/redacted_logger.dart';

/// Trục cấu hình tích hợp Firebase Cloud Messaging cấp ứng dụng (§7.1 / MF-16).
enum PushConfigStatus {
  /// Tắt mặc định (`FCM_ENABLED=false`) hoặc bản production chưa được phê duyệt.
  disabled,

  /// Bản dev/staging đã bật cờ thử nghiệm và khởi tạo SDK thành công.
  devReady,

  /// Bản production đã được phê duyệt hợp đồng Backend Push & DPO/Store.
  productionApproved,

  /// Bật cờ nhưng thiếu cấu hình Firebase native, thiếu Google Play Services hoặc khởi tạo lỗi.
  unavailable,
}

/// Trục trạng thái đăng ký định danh cài đặt (FID) với SDK FCM (§7.1 / MF-15).
enum PushSdkRegistrationStatus { idle, registering, registered, failure, unavailable }

/// Trục trạng thái liên kết thiết bị với máy chủ nghiệp vụ Kindexa (§7.1 / MF-18).
enum PushBackendBindingStatus {
  /// Máy chủ chưa triển khai hợp đồng `/push/devices/*` (trạng thái thực tế ở mốc M1).
  unavailable,

  /// Máy chủ có hỗ trợ nhưng thiết bị/phiên hiện tại chưa liên kết.
  unlinked,

  /// Đang gửi yêu cầu đăng ký thiết bị lên máy chủ.
  linking,

  /// Máy chủ đã xác nhận `bindingId` còn hiệu lực cho phiên hiện tại.
  linked,

  /// Liên kết thiết bị thất bại.
  failure,

  /// Đang chờ thu hồi liên kết thiết bị khi đăng xuất hoặc đổi phiên.
  revocationPending,
}

/// Kết quả thu hồi từ máy chủ; lỗi/timeout không được coi là xác nhận đã thu hồi.
enum PushBackendRevocationStatus { confirmed, pending, unavailable }

/// Gói dữ liệu thô tối giản nhận từ FCM sau khi đã loại bỏ hoàn toàn nội dung hiển thị nhạy cảm.
///
/// SECURITY: Không giữ `notification.title` / `notification.body` trong state hay bộ nhớ ứng dụng
/// để loại trừ nguy cơ ghi log hoặc hiển thị dữ liệu chưa kiểm chứng từ payload.
final class RawPushMessage extends Equatable {
  const RawPushMessage({this.messageId, this.data = const <String, String>{}, this.hasSystemNotification = false});

  factory RawPushMessage.fromRemoteMessage(RemoteMessage message) {
    final normalized = <String, String>{};
    message.data.forEach((key, value) {
      if (value != null) {
        normalized[key] = value.toString();
      }
    });
    return RawPushMessage(
      messageId: message.messageId,
      data: Map<String, String>.unmodifiable(normalized),
      hasSystemNotification: message.notification != null,
    );
  }

  final String? messageId;
  final Map<String, String> data;
  final bool hasSystemNotification;

  @override
  List<Object?> get props => [messageId, data, hasSystemNotification];
}

/// Xử lý tối giản cho background isolate (`MF-20` / `MTEST-10`).
///
/// SECURITY:
/// - Không truy cập UI, `GoRouter`, `AuthBloc` hay `SharedPreferences`.
/// - Không ghi log raw payload hoặc lưu dữ liệu xuống đĩa.
/// - Không tự tạo local notification thứ hai tránh nhân đôi thông báo hệ điều hành.
Future<bool> handleBackgroundPushData({
  required Map<String, Object?> data,
  required Future<void> Function() initializeFirebase,
}) async {
  try {
    await initializeFirebase().timeout(const Duration(seconds: 3));
    final version = data['v']?.toString().trim();
    final eventId = data['eventId']?.toString().trim() ?? '';
    return version == '1' && eventId.isNotEmpty;
  } on Object catch (e) {
    RedactedLogger.log('Background push isolate skipped: ${e.runtimeType}', name: 'push');
    return false;
  }
}

/// Entry-point cấp cao nhất bắt buộc cho FCM background isolate trên bản build release (R8/AOT).
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await handleBackgroundPushData(
    data: message.data,
    initializeFirebase: () async {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
    },
  );
}

/// Hợp đồng trừu tượng hóa tầng vận chuyển FCM (chế độ FID) phục vụ DI và kiểm thử độc lập (`MF-15..20`).
abstract interface class PushMessagingAdapter {
  PushConfigStatus get initialConfigStatus;
  Stream<String> get onRegisteredFid;
  Stream<String> get onUnregisteredFid;
  Stream<RawPushMessage> get onForegroundMessage;
  Stream<RawPushMessage> get onMessageOpenedApp;

  Future<PushConfigStatus> ensureInitialized();
  Future<RawPushMessage?> consumeInitialMessage();
  Future<PushSdkRegistrationStatus> registerInstallation();
  Future<void> unregisterInstallation();
  Future<void> dispose();
}

/// Adapter mặc định khi `FCM_ENABLED=false` hoặc trong unit/widget test không bật Firebase.
class NoopPushMessagingAdapter implements PushMessagingAdapter {
  const NoopPushMessagingAdapter({this.initialConfigStatus = PushConfigStatus.disabled});

  @override
  final PushConfigStatus initialConfigStatus;

  @override
  Stream<String> get onRegisteredFid => const Stream<String>.empty();

  @override
  Stream<String> get onUnregisteredFid => const Stream<String>.empty();

  @override
  Stream<RawPushMessage> get onForegroundMessage => const Stream<RawPushMessage>.empty();

  @override
  Stream<RawPushMessage> get onMessageOpenedApp => const Stream<RawPushMessage>.empty();

  @override
  Future<PushConfigStatus> ensureInitialized() async => initialConfigStatus;

  @override
  Future<RawPushMessage?> consumeInitialMessage() async => null;

  @override
  Future<PushSdkRegistrationStatus> registerInstallation() async => PushSdkRegistrationStatus.idle;

  @override
  Future<void> unregisterInstallation() async {}

  @override
  Future<void> dispose() async {}
}

/// Triển khai FCM thật dùng duy nhất chế độ Firebase Installation ID (`register`/`unregister`/`onRegistered`).
///
/// SECURITY & RELIABILITY:
/// - Không trộn `getToken()`/`onTokenRefresh`/`deleteToken()` đã deprecated (`MF-15`).
/// - Mọi bước khởi tạo/đăng ký/hủy đăng ký đều có timeout ngắn và bắt lỗi an toàn để không bao giờ
///   làm treo cold start hoặc chặn đăng xuất khi thiếu cấu hình / mất mạng / thiếu Google Play Services.
class FcmPushMessagingAdapter implements PushMessagingAdapter {
  FcmPushMessagingAdapter({required bool fcmEnabled, bool productionApproved = false})
    : _fcmEnabled = fcmEnabled,
      _productionApproved = productionApproved;

  final bool _fcmEnabled;
  final bool _productionApproved;

  final StreamController<String> _registeredCtrl = StreamController<String>.broadcast();
  final StreamController<String> _unregisteredCtrl = StreamController<String>.broadcast();
  final StreamController<RawPushMessage> _foregroundCtrl = StreamController<RawPushMessage>.broadcast();
  final StreamController<RawPushMessage> _openedCtrl = StreamController<RawPushMessage>.broadcast();

  StreamSubscription<String>? _regSub;
  StreamSubscription<String>? _unregSub;
  StreamSubscription<RemoteMessage>? _fgSub;
  StreamSubscription<RemoteMessage>? _openSub;

  PushConfigStatus? _resolvedStatus;
  bool _initialConsumed = false;
  static bool _backgroundHandlerRegistered = false;

  @override
  PushConfigStatus get initialConfigStatus {
    if (!_fcmEnabled) return PushConfigStatus.disabled;
    return _productionApproved ? PushConfigStatus.productionApproved : PushConfigStatus.devReady;
  }

  @override
  Stream<String> get onRegisteredFid => _registeredCtrl.stream;

  @override
  Stream<String> get onUnregisteredFid => _unregisteredCtrl.stream;

  @override
  Stream<RawPushMessage> get onForegroundMessage => _foregroundCtrl.stream;

  @override
  Stream<RawPushMessage> get onMessageOpenedApp => _openedCtrl.stream;

  @override
  Future<PushConfigStatus> ensureInitialized() async {
    if (!_fcmEnabled) return _resolvedStatus = PushConfigStatus.disabled;
    if (_resolvedStatus == PushConfigStatus.devReady || _resolvedStatus == PushConfigStatus.productionApproved) {
      return _resolvedStatus!;
    }
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp().timeout(const Duration(seconds: 4));
      }
      if (!_backgroundHandlerRegistered) {
        FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
        _backgroundHandlerRegistered = true;
      }
      final messaging = FirebaseMessaging.instance;
      _attachStreamsIfNeeded(messaging);
      return _resolvedStatus = _productionApproved ? PushConfigStatus.productionApproved : PushConfigStatus.devReady;
    } on Object catch (e) {
      RedactedLogger.log('FCM initialization unavailable: ${e.runtimeType}', name: 'push');
      return _resolvedStatus = PushConfigStatus.unavailable;
    }
  }

  void _attachStreamsIfNeeded(FirebaseMessaging messaging) {
    // MF-15: Đăng ký lắng nghe `onRegistered` / `onUnregistered` TRƯỚC khi gọi `register()`.
    _regSub ??= messaging.onRegistered.listen((fid) {
      final trimmed = fid.trim();
      if (trimmed.isNotEmpty && !_registeredCtrl.isClosed) {
        _registeredCtrl.add(trimmed);
      }
    });
    _unregSub ??= messaging.onUnregistered.listen((fid) {
      if (!_unregisteredCtrl.isClosed) {
        _unregisteredCtrl.add(fid.trim());
      }
    });
    _fgSub ??= FirebaseMessaging.onMessage.listen((msg) {
      if (!_foregroundCtrl.isClosed) {
        _foregroundCtrl.add(RawPushMessage.fromRemoteMessage(msg));
      }
    });
    _openSub ??= FirebaseMessaging.onMessageOpenedApp.listen((msg) {
      if (!_openedCtrl.isClosed) {
        _openedCtrl.add(RawPushMessage.fromRemoteMessage(msg));
      }
    });
  }

  @override
  Future<RawPushMessage?> consumeInitialMessage() async {
    if (_initialConsumed || !_fcmEnabled) return null;
    final status = await ensureInitialized();
    if (status != PushConfigStatus.devReady && status != PushConfigStatus.productionApproved) return null;
    _initialConsumed = true;
    try {
      final initial = await FirebaseMessaging.instance.getInitialMessage().timeout(const Duration(seconds: 2));
      return initial == null ? null : RawPushMessage.fromRemoteMessage(initial);
    } on Object catch (e) {
      RedactedLogger.log('FCM getInitialMessage skipped: ${e.runtimeType}', name: 'push');
      return null;
    }
  }

  @override
  Future<PushSdkRegistrationStatus> registerInstallation() async {
    final status = await ensureInitialized();
    if (status == PushConfigStatus.disabled) return PushSdkRegistrationStatus.idle;
    if (status == PushConfigStatus.unavailable) return PushSdkRegistrationStatus.unavailable;
    try {
      final messaging = FirebaseMessaging.instance;
      final supported = await messaging.isSupported().timeout(const Duration(seconds: 2));
      if (!supported) return PushSdkRegistrationStatus.unavailable;
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        final apnsReady = await _waitForApnsTokenBounded(messaging);
        if (!apnsReady) return PushSdkRegistrationStatus.unavailable;
      }
      await messaging.register().timeout(const Duration(seconds: 4));
      return PushSdkRegistrationStatus.registering;
    } on Object catch (e) {
      RedactedLogger.log('FCM FID registration failed: ${e.runtimeType}', name: 'push');
      return PushSdkRegistrationStatus.failure;
    }
  }

  Future<bool> _waitForApnsTokenBounded(FirebaseMessaging messaging) async {
    for (var attempt = 0; attempt < 3; attempt++) {
      final apns = await messaging.getAPNSToken().timeout(const Duration(seconds: 1));
      if (apns != null && apns.isNotEmpty) return true;
      if (attempt < 2) {
        await Future<void>.delayed(const Duration(milliseconds: 250));
      }
    }
    return false;
  }

  @override
  Future<void> unregisterInstallation() async {
    if (!_fcmEnabled || Firebase.apps.isEmpty) return;
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.setAutoInitEnabled(false).timeout(const Duration(seconds: 2));
      await messaging.unregister().timeout(const Duration(seconds: 2));
    } on Object catch (e) {
      // MF-23: Không bao giờ chặn đăng xuất khi thiết bị offline hoặc SDK báo lỗi thu hồi.
      RedactedLogger.log('FCM FID unregister deferred: ${e.runtimeType}', name: 'push');
    }
  }

  @override
  Future<void> dispose() async {
    await _regSub?.cancel();
    await _unregSub?.cancel();
    await _fgSub?.cancel();
    await _openSub?.cancel();
    await _registeredCtrl.close();
    await _unregisteredCtrl.close();
    await _foregroundCtrl.close();
    await _openedCtrl.close();
  }
}

/// Hợp đồng liên kết thiết bị nhận push với Backend Kindexa (`MF-18` / `§9.1`).
///
/// NOTE: Ở mốc M1 (trước khi Backend bàn giao `/push/devices/*`), dùng [UnavailablePushDeviceBindingGateway]
/// để tuyệt đối không gọi endpoint giả và không báo trạng thái `linked` sai sự thật (`MTEST-07`).
abstract interface class PushDeviceBindingGateway {
  bool get isBackendSupported;

  Future<PushBackendBindingStatus> upsertCurrentDevice({
    required String registrationId,
    required String localeCode,
    required bool notificationsAuthorized,
  });

  /// Thu hồi một lần trong đúng phiên sở hữu; pending không cho phép tự retry mutation.
  Future<PushBackendRevocationStatus> revokeCurrentDevice();
}

/// Cổng mặc định ở mốc M1 khi Backend chưa mở API `/push/devices/current`.
class UnavailablePushDeviceBindingGateway implements PushDeviceBindingGateway {
  const UnavailablePushDeviceBindingGateway();

  @override
  bool get isBackendSupported => false;

  @override
  Future<PushBackendBindingStatus> upsertCurrentDevice({
    required String registrationId,
    required String localeCode,
    required bool notificationsAuthorized,
  }) async => PushBackendBindingStatus.unavailable;

  @override
  Future<PushBackendRevocationStatus> revokeCurrentDevice() async => PushBackendRevocationStatus.unavailable;
}
