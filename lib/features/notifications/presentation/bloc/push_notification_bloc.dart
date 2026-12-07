import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/app_locale.dart';
import '../../../../core/logging/redacted_logger.dart';
import '../../../../core/platform/fcm_push_messaging_adapter.dart';
import '../../../../core/platform/system_notification_service.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/storage/preferences_storage.dart';
import '../../domain/usecases/push_payload_parser.dart';

part 'push_notification_event.dart';
part 'push_notification_state.dart';

/// Điều phối vòng đời thông báo đẩy theo phiên xác thực (`MF-16..MF-24`):
/// - Tách độc lập 5 trục trạng thái: Cấu hình FCM, Quyền OS, Đăng ký FID SDK, Liên kết Backend và Thế hệ phiên.
/// - Chỉ giữ FID trong RAM riêng tư (`_registeredFid`), không lưu vào `SharedPreferences`, state hay log.
/// - Mọi sự kiện push đều xác thực schema `v=1`, TTL, phạm vi `tenantId`/`studentId`, khử trùng `eventId` theo phiên
///   và chỉ kích hoạt làm mới REST chuẩn xác (tuyệt đối không tự cộng badge `+1` hay tạo bản ghi giả).
class PushNotificationBloc extends Bloc<PushNotificationEvent, PushNotificationState> {
  PushNotificationBloc({
    required SystemNotificationService notificationService,
    required PreferencesStorage preferences,
    PushMessagingAdapter messagingAdapter = const NoopPushMessagingAdapter(),
    PushDeviceBindingGateway bindingGateway = const UnavailablePushDeviceBindingGateway(),
    PushConversationAccessVerifier? verifyConversationAccess,
    PushDevFidClipboardWriter? copyDevFidToClipboard,
    DateTime Function()? clock,
  }) : _service = notificationService,
       _prefs = preferences,
       _messaging = messagingAdapter,
       _bindingGateway = bindingGateway,
       _verifyConversationAccess = verifyConversationAccess,
       _copyDevFid = copyDevFidToClipboard,
       _clock = clock ?? DateTime.now,
       super(
         PushNotificationState.fromPrefs(
           preferences,
           configStatus: messagingAdapter.initialConfigStatus,
           backendBindingStatus: bindingGateway.isBackendSupported
               ? PushBackendBindingStatus.unlinked
               : PushBackendBindingStatus.unavailable,
         ),
       ) {
    on<PushNotificationStarted>(_onStarted, transformer: restartable());
    on<PushNotificationStatusRefreshed>(_onStatusRefreshed, transformer: restartable());
    on<PushNotificationPermissionRequested>(_onPermissionRequested, transformer: droppable());
    on<PushNotificationOpenSettingsRequested>(_onOpenSettings, transformer: droppable());
    on<PushNotificationPromptDismissed>(_onPromptDismissed, transformer: sequential());
    on<PushNotificationMasterToggled>(_onMasterToggled, transformer: sequential());
    on<PushNotificationChannelToggled>(_onChannelToggled, transformer: sequential());
    on<PushNotificationPendingRouteConsumed>(_onRouteConsumed);
    on<PushNotificationSessionUpdated>(_onSessionUpdated, transformer: sequential());
    on<PushNotificationSessionCleared>(_onSessionCleared, transformer: sequential());
    on<PushTransportEvent>(_onTransportEvent, transformer: sequential());

    _tapSub = _service.onNotificationTapRoute.listen((route) {
      if (!isClosed) add(PushLocalRouteTapReceived(route));
    });
    _regSub = _messaging.onRegisteredFid.listen((fid) {
      if (!isClosed) add(PushRegistrationChanged(fid: fid, observedGeneration: _deduplicator.generation));
    });
    _unregSub = _messaging.onUnregisteredFid.listen((_) {
      if (!isClosed) add(PushRegistrationChanged(fid: null, observedGeneration: _deduplicator.generation));
    });
    _fgSub = _messaging.onForegroundMessage.listen((msg) {
      if (!isClosed) add(PushForegroundMessageReceived(msg));
    });
    _openSub = _messaging.onMessageOpenedApp.listen((msg) {
      if (!isClosed) add(PushRemoteTapReceived(msg));
    });
  }

  static final RegExp _unsafeLocalRoutePattern = RegExp(
    r'(?:://|^//|\.\.|%2e%2e|%2f%2f|^javascript:|^data:|/admin\b|/superadmin\b)',
    caseSensitive: false,
  );

  final SystemNotificationService _service;
  final PreferencesStorage _prefs;
  final PushMessagingAdapter _messaging;
  final PushDeviceBindingGateway _bindingGateway;
  final PushConversationAccessVerifier? _verifyConversationAccess;
  final PushDevFidClipboardWriter? _copyDevFid;
  final DateTime Function() _clock;
  final PushEventDeduplicator _deduplicator = PushEventDeduplicator();

  StreamSubscription<String>? _tapSub;
  StreamSubscription<String>? _regSub;
  StreamSubscription<String>? _unregSub;
  StreamSubscription<RawPushMessage>? _fgSub;
  StreamSubscription<RawPushMessage>? _openSub;

  PushSessionContext? _session;
  bool _authResolved = false;
  bool _hasInitializedDeviceStatus = false;
  bool _wasClearedSinceLastSession = false;
  String? _registeredFid;
  PushPayloadEnvelope? _deferredTapEnvelope;
  int _deferredTapGeneration = -1;

  Future<void> _onStarted(PushNotificationStarted event, Emitter<PushNotificationState> emit) async {
    final tapGeneration = _deduplicator.generation;
    final permission = await _service.getPermissionStatus();
    final localInitialRoute = await _service.consumeInitialRoute();
    final configStatus = await _messaging.ensureInitialized();
    RawPushMessage? remoteInitial;
    if (configStatus == PushConfigStatus.devReady || configStatus == PushConfigStatus.productionApproved) {
      remoteInitial = await _messaging.consumeInitialMessage();
    }
    if (emit.isDone) return;
    _hasInitializedDeviceStatus = true;

    String? resolvedRoute;
    var nextRefreshTick = state.badgeRefreshTick;
    if (tapGeneration == _deduplicator.generation) {
      resolvedRoute = _sanitizeLocalPushRoute(localInitialRoute);
      if (remoteInitial != null) {
        final parsed = PushPayloadParser.parse(remoteInitial.data, now: _clock());
        final envelope = parsed.envelope;
        if (parsed.isValid && envelope != null && _deduplicator.tryMarkSeen(tapGeneration, 'tap:${envelope.eventId}')) {
          if (!_authResolved) {
            _deferredTapEnvelope = envelope;
            _deferredTapGeneration = tapGeneration;
          } else if (_session != null && _session!.isAuthenticated) {
            resolvedRoute = await _resolveAuthorizedTapPath(envelope, _session!, tapGeneration);
            if (emit.isDone) return;
            if (resolvedRoute != null) nextRefreshTick++;
          }
        }
      }
    }

    final currentGen = _deduplicator.generation;
    final regStatus = await _syncRegistrationIfEligible(
      configStatus: configStatus,
      permission: permission,
      pushEnabled: state.pushEnabled,
      generation: currentGen,
    );
    if (emit.isDone) return;

    RedactedLogger.log(
      'Push initialized: config=${configStatus.name}, permission=${permission.name}, sdk=${regStatus.name}',
      name: 'push',
    );
    emit(
      state.copyWith(
        configStatus: configStatus,
        permission: permission,
        sdkRegistrationStatus: regStatus,
        pendingRoute: resolvedRoute,
        badgeRefreshTick: nextRefreshTick,
      ),
    );
  }

  Future<void> _onStatusRefreshed(PushNotificationStatusRefreshed event, Emitter<PushNotificationState> emit) async {
    final generation = _deduplicator.generation;
    final permission = await _service.getPermissionStatus();
    final configStatus = await _messaging.ensureInitialized();
    if (emit.isDone || generation != _deduplicator.generation) return;

    final regStatus = await _syncRegistrationIfEligible(
      configStatus: configStatus,
      permission: permission,
      pushEnabled: state.pushEnabled,
      generation: generation,
    );
    if (emit.isDone || generation != _deduplicator.generation) return;

    final lostPermission = !permission.isGranted && state.hasActiveRegistration;
    if (lostPermission) {
      _registeredFid = null;
      unawaited(_messaging.unregisterInstallation());
    }

    emit(
      state.copyWith(
        configStatus: configStatus,
        permission: permission,
        sdkRegistrationStatus: lostPermission ? PushSdkRegistrationStatus.idle : regStatus,
        hasActiveRegistration: lostPermission ? false : state.hasActiveRegistration,
        clearMaskedRegistrationTail: lostPermission,
      ),
    );
  }

  Future<void> _onPermissionRequested(
    PushNotificationPermissionRequested event,
    Emitter<PushNotificationState> emit,
  ) async {
    if (state.requesting) return;
    final generation = _deduplicator.generation;
    emit(state.copyWith(requesting: true));
    final permission = await _service.requestPermission();
    if (emit.isDone || generation != _deduplicator.generation) return;
    if (permission.isGranted) {
      await _persistPushPref(() => _prefs.setPushNotificationsEnabled(true), 'pushEnabled');
      await _persistPushPref(() => _prefs.setPushPromptDismissed(true), 'pushPromptDismissed');
      final regStatus = await _syncRegistrationIfEligible(
        configStatus: state.configStatus,
        permission: permission,
        pushEnabled: true,
        generation: generation,
      );
      if (emit.isDone || generation != _deduplicator.generation) return;
      emit(
        state.copyWith(
          permission: permission,
          sdkRegistrationStatus: regStatus,
          requesting: false,
          pushEnabled: true,
          promptDismissed: true,
          grantedTick: state.grantedTick + 1,
        ),
      );
      return;
    }
    emit(state.copyWith(permission: permission, requesting: false));
  }

  Future<void> _onOpenSettings(PushNotificationOpenSettingsRequested event, Emitter<PushNotificationState> emit) async {
    await _service.openNotificationSettings();
  }

  Future<void> _onPromptDismissed(PushNotificationPromptDismissed event, Emitter<PushNotificationState> emit) async {
    emit(state.copyWith(promptDismissed: true));
    await _persistPushPref(() => _prefs.setPushPromptDismissed(true), 'pushPromptDismissed');
  }

  Future<void> _onMasterToggled(PushNotificationMasterToggled event, Emitter<PushNotificationState> emit) async {
    if (!event.enabled) {
      _registeredFid = null;
      emit(
        state.copyWith(
          pushEnabled: false,
          sdkRegistrationStatus: PushSdkRegistrationStatus.idle,
          hasActiveRegistration: false,
          clearMaskedRegistrationTail: true,
          backendBindingStatus: _defaultBindingStatusFor(_bindingGateway),
        ),
      );
      await _persistPushPref(() => _prefs.setPushNotificationsEnabled(false), 'pushEnabled');
      await _service.cancelAll();
      await _messaging.unregisterInstallation();
      if (_bindingGateway.isBackendSupported) {
        await _bindingGateway.revokeCurrentDevice();
      }
      return;
    }
    if (state.permission.canRequestDialog) {
      await _onPermissionRequested(const PushNotificationPermissionRequested(), emit);
      return;
    }
    if (state.permission.needsSystemSettings) {
      await _service.openNotificationSettings();
      return;
    }
    final generation = _deduplicator.generation;
    await _persistPushPref(() => _prefs.setPushNotificationsEnabled(true), 'pushEnabled');
    final regStatus = await _syncRegistrationIfEligible(
      configStatus: state.configStatus,
      permission: state.permission,
      pushEnabled: true,
      generation: generation,
    );
    if (emit.isDone || generation != _deduplicator.generation) return;
    emit(state.copyWith(pushEnabled: true, sdkRegistrationStatus: regStatus));
  }

  Future<void> _onChannelToggled(PushNotificationChannelToggled event, Emitter<PushNotificationState> emit) async {
    final nextChat = event.chatEnabled ?? state.chatPushEnabled;
    final nextSchool = event.schoolEnabled ?? state.schoolPushEnabled;
    emit(state.copyWith(chatPushEnabled: nextChat, schoolPushEnabled: nextSchool));
    if (event.chatEnabled != null) {
      await _persistPushPref(() => _prefs.setChatPushEnabled(nextChat), 'chatPushEnabled');
    }
    if (event.schoolEnabled != null) {
      await _persistPushPref(() => _prefs.setSchoolPushEnabled(nextSchool), 'schoolPushEnabled');
    }
  }

  void _onRouteConsumed(PushNotificationPendingRouteConsumed event, Emitter<PushNotificationState> emit) {
    emit(state.copyWith(clearPendingRoute: true));
  }

  Future<void> _onSessionUpdated(PushNotificationSessionUpdated event, Emitter<PushNotificationState> emit) async {
    final prev = _session;
    final next = event.session;
    _authResolved = true;

    if (next == null || !next.isAuthenticated) {
      _session = null;
      _deferredTapEnvelope = null;
      _deferredTapGeneration = -1;
      return;
    }

    final switchedActiveAccount =
        prev != null && (prev.tenantId != next.tenantId || prev.userId != next.userId || prev.role != next.role);
    final reloginAfterClear = prev == null && _wasClearedSinceLastSession;
    _wasClearedSinceLastSession = false;

    // Bảo toàn _deferredTapEnvelope nếu đây là lần xác thực đầu tiên ngay sau cold-start Splash (`prev == null`).
    final deferredFromColdStart =
        prev == null && !reloginAfterClear && _deferredTapGeneration == _deduplicator.generation
        ? _deferredTapEnvelope
        : null;
    _deferredTapEnvelope = null;
    _deferredTapGeneration = -1;

    var generation = _deduplicator.generation;
    var clearPending = false;
    if (switchedActiveAccount || reloginAfterClear) {
      generation = _deduplicator.advanceGeneration();
      if (switchedActiveAccount) {
        _registeredFid = null;
        clearPending = true;
        await _service.cancelAll();
      }
    }

    _session = next;
    final chatEnabled = next.role.canUseChat && next.isModuleEnabled(TenantModules.chat);
    final notifEnabled = next.isModuleEnabled(TenantModules.notifications);
    if (!chatEnabled && (state.pendingRoute?.contains('/messages') ?? false)) {
      clearPending = true;
    }
    if (!notifEnabled && (state.pendingRoute?.endsWith('/notifications') ?? false)) {
      clearPending = true;
    }

    String? deferredRoute;
    var nextRefreshTick = state.badgeRefreshTick;
    if (deferredFromColdStart != null) {
      deferredRoute = await _resolveAuthorizedTapPath(deferredFromColdStart, next, generation);
      if (emit.isDone || generation != _deduplicator.generation) return;
      if (deferredRoute != null) nextRefreshTick++;
    }

    if (!chatEnabled && !notifEnabled) {
      _registeredFid = null;
      unawaited(_messaging.unregisterInstallation());
      emit(
        state.copyWith(
          sessionGeneration: generation,
          sdkRegistrationStatus: PushSdkRegistrationStatus.idle,
          hasActiveRegistration: false,
          clearMaskedRegistrationTail: true,
          backendBindingStatus: _defaultBindingStatusFor(_bindingGateway),
          pendingRoute: deferredRoute,
          clearPendingRoute: clearPending && deferredRoute == null,
          badgeRefreshTick: nextRefreshTick,
        ),
      );
      return;
    }

    // Nếu `_onStarted` vẫn đang đọc quyền OS/cấu hình lần đầu, để `_onStarted` hoàn tất đăng ký ngay khi xong.
    final regStatus = _hasInitializedDeviceStatus
        ? await _syncRegistrationIfEligible(
            configStatus: state.configStatus,
            permission: state.permission,
            pushEnabled: state.pushEnabled,
            generation: generation,
          )
        : state.sdkRegistrationStatus;
    if (emit.isDone || generation != _deduplicator.generation) return;

    emit(
      state.copyWith(
        sessionGeneration: generation,
        sdkRegistrationStatus: regStatus,
        hasActiveRegistration: _registeredFid != null,
        clearMaskedRegistrationTail: _registeredFid == null,
        pendingRoute: deferredRoute,
        clearPendingRoute: clearPending && deferredRoute == null,
        badgeRefreshTick: nextRefreshTick,
      ),
    );
  }

  Future<void> _onSessionCleared(PushNotificationSessionCleared event, Emitter<PushNotificationState> emit) async {
    final nextGen = _deduplicator.advanceGeneration();
    _session = null;
    _authResolved = true;
    _wasClearedSinceLastSession = true;
    _registeredFid = null;
    _deferredTapEnvelope = null;
    _deferredTapGeneration = -1;
    _service.activeConversationId = null;
    await _service.cancelAll();
    unawaited(_messaging.unregisterInstallation());
    if (_bindingGateway.isBackendSupported) {
      unawaited(_bindingGateway.revokeCurrentDevice());
    }
    if (emit.isDone) return;
    emit(
      state.copyWith(
        sessionGeneration: nextGen,
        sdkRegistrationStatus: PushSdkRegistrationStatus.idle,
        hasActiveRegistration: false,
        clearMaskedRegistrationTail: true,
        backendBindingStatus: _defaultBindingStatusFor(_bindingGateway),
        clearPendingRoute: true,
        clearLastInvalidatedConversationId: true,
      ),
    );
  }

  Future<void> _onTransportEvent(PushTransportEvent event, Emitter<PushNotificationState> emit) async {
    switch (event) {
      case PushRegistrationChanged(:final fid, :final observedGeneration):
        await _handleRegistrationChanged(fid, observedGeneration, emit);
      case PushForegroundMessageReceived(:final message):
        _handleForegroundMessage(message, emit);
      case PushRemoteTapReceived(:final message):
        await _handleRemoteTap(message, emit);
      case PushLocalRouteTapReceived(:final route):
        final safe = _sanitizeLocalPushRoute(route);
        if (safe != null) emit(state.copyWith(pendingRoute: safe));
      case PushDevFidCopyRequested():
        final fid = _registeredFid;
        final writer = _copyDevFid;
        if (fid != null && fid.isNotEmpty && writer != null) {
          await writer(fid);
          if (!emit.isDone) emit(state.copyWith(devFidCopiedTick: state.devFidCopiedTick + 1));
        }
    }
  }

  Future<void> _handleRegistrationChanged(
    String? fid,
    int observedGeneration,
    Emitter<PushNotificationState> emit,
  ) async {
    if (observedGeneration != _deduplicator.generation) return;
    final cleanFid = fid?.trim() ?? '';
    if (cleanFid.isEmpty) {
      _registeredFid = null;
      emit(
        state.copyWith(
          sdkRegistrationStatus: PushSdkRegistrationStatus.idle,
          hasActiveRegistration: false,
          clearMaskedRegistrationTail: true,
          backendBindingStatus: _defaultBindingStatusFor(_bindingGateway),
        ),
      );
      return;
    }
    final session = _session;
    if (session == null || !session.isAuthenticated || !state.pushEnabled || !state.permission.isGranted) {
      return;
    }
    _registeredFid = cleanFid;
    final maskedTail = _maskFidTail(cleanFid);
    var bindingStatus = _defaultBindingStatusFor(_bindingGateway);
    if (_bindingGateway.isBackendSupported) {
      emit(
        state.copyWith(
          sdkRegistrationStatus: PushSdkRegistrationStatus.registered,
          hasActiveRegistration: true,
          maskedRegistrationTail: maskedTail,
          backendBindingStatus: PushBackendBindingStatus.linking,
        ),
      );
      bindingStatus = await _bindingGateway.upsertCurrentDevice(
        registrationId: cleanFid,
        localeCode: AppLocale.languageCode,
        notificationsAuthorized: state.permission.isGranted,
      );
      if (emit.isDone || observedGeneration != _deduplicator.generation) return;
    }
    RedactedLogger.log('Push installation active: tail=$maskedTail, backend=${bindingStatus.name}', name: 'push');
    emit(
      state.copyWith(
        sdkRegistrationStatus: PushSdkRegistrationStatus.registered,
        hasActiveRegistration: true,
        maskedRegistrationTail: maskedTail,
        backendBindingStatus: bindingStatus,
      ),
    );
  }

  void _handleForegroundMessage(RawPushMessage message, Emitter<PushNotificationState> emit) {
    final session = _session;
    if (session == null || !session.isAuthenticated) return;
    final parsed = PushPayloadParser.parse(message.data, now: _clock());
    final envelope = parsed.envelope;
    if (!parsed.isValid || envelope == null) return;
    if (!isPushEnvelopeAllowedInSession(envelope, session)) return;

    if (envelope.isChatEvent) {
      if (!session.role.canUseChat || !session.isModuleEnabled(TenantModules.chat)) return;
    } else if (!session.isModuleEnabled(TenantModules.notifications)) {
      return;
    }

    final generation = _deduplicator.generation;
    if (!_deduplicator.tryMarkSeen(generation, 'recv:${envelope.eventId}')) return;

    if (envelope.isChatEvent) {
      emit(
        state.copyWith(
          badgeRefreshTick: state.badgeRefreshTick + 1,
          chatInvalidationTick: state.chatInvalidationTick + 1,
          lastInvalidatedConversationId: envelope.conversationId,
          clearLastInvalidatedConversationId: envelope.conversationId == null,
        ),
      );
      return;
    }
    emit(state.copyWith(badgeRefreshTick: state.badgeRefreshTick + 1));
  }

  Future<void> _handleRemoteTap(RawPushMessage message, Emitter<PushNotificationState> emit) async {
    final generation = _deduplicator.generation;
    final parsed = PushPayloadParser.parse(message.data, now: _clock());
    final envelope = parsed.envelope;
    if (!parsed.isValid || envelope == null) return;
    if (!_deduplicator.tryMarkSeen(generation, 'tap:${envelope.eventId}')) return;

    if (!_authResolved) {
      _deferredTapEnvelope = envelope;
      _deferredTapGeneration = generation;
      return;
    }
    final session = _session;
    if (session == null || !session.isAuthenticated) return;

    final path = await _resolveAuthorizedTapPath(envelope, session, generation);
    if (emit.isDone || generation != _deduplicator.generation || path == null) return;
    emit(state.copyWith(pendingRoute: path, badgeRefreshTick: state.badgeRefreshTick + 1));
  }

  Future<String?> _resolveAuthorizedTapPath(
    PushPayloadEnvelope envelope,
    PushSessionContext session,
    int generation,
  ) async {
    final target = resolvePushTarget(envelope, session);
    if (target == null) return null;

    final convId = envelope.conversationId;
    final verify = _verifyConversationAccess;
    if (envelope.isChatEvent && convId != null && target.path.endsWith('/$convId') && verify != null) {
      final access = await verify(convId);
      if (generation != _deduplicator.generation) return null;
      return switch (access) {
        PushTargetAccessResult.allowed => target.path,
        PushTargetAccessResult.sessionInvalidated => null,
        PushTargetAccessResult.forbiddenOrMissing => _chatListOrInboxFallbackPath(session),
      };
    }
    return target.path;
  }

  Future<PushSdkRegistrationStatus> _syncRegistrationIfEligible({
    required PushConfigStatus configStatus,
    required SystemNotificationPermission permission,
    required bool pushEnabled,
    required int generation,
  }) async {
    final fcmReady = configStatus == PushConfigStatus.devReady || configStatus == PushConfigStatus.productionApproved;
    final session = _session;
    if (!fcmReady || session == null || !session.isAuthenticated || !permission.isGranted || !pushEnabled) {
      return _registeredFid != null ? PushSdkRegistrationStatus.registered : PushSdkRegistrationStatus.idle;
    }
    final anyPushModuleOn =
        session.isModuleEnabled(TenantModules.notifications) ||
        (session.role.canUseChat && session.isModuleEnabled(TenantModules.chat));
    if (!anyPushModuleOn) return PushSdkRegistrationStatus.idle;
    if (_registeredFid != null && state.sdkRegistrationStatus == PushSdkRegistrationStatus.registered) {
      return PushSdkRegistrationStatus.registered;
    }
    final next = await _messaging.registerInstallation();
    if (generation != _deduplicator.generation) return PushSdkRegistrationStatus.idle;
    // Nếu callback `onRegistered` đã bắn đồng bộ trong lúc `registerInstallation()` thực thi, giữ nguyên `registered`.
    if (_registeredFid != null) return PushSdkRegistrationStatus.registered;
    return next;
  }

  @override
  Future<void> close() async {
    await _tapSub?.cancel();
    await _regSub?.cancel();
    await _unregSub?.cancel();
    await _fgSub?.cancel();
    await _openSub?.cancel();
    return super.close();
  }
}

PushBackendBindingStatus _defaultBindingStatusFor(PushDeviceBindingGateway gateway) =>
    gateway.isBackendSupported ? PushBackendBindingStatus.unlinked : PushBackendBindingStatus.unavailable;

String _maskFidTail(String fid) => fid.length >= 8 ? '••••${fid.substring(fid.length - 4)}' : '••••';

String? _sanitizeLocalPushRoute(String? raw) {
  final cleaned = raw?.trim() ?? '';
  if (cleaned.isEmpty || !cleaned.startsWith('/') || PushNotificationBloc._unsafeLocalRoutePattern.hasMatch(cleaned)) {
    return null;
  }
  return cleaned;
}

String? _chatListOrInboxFallbackPath(PushSessionContext session) {
  if (session.role.canUseChat && session.isModuleEnabled(TenantModules.chat)) {
    return session.role.name == 'teacher' ? '/teacher/messages' : '/parent/messages';
  }
  return resolvePushTarget(
    const PushPayloadEnvelope(version: '1', type: 'notification.refresh', eventId: 'fallback_evt'),
    session,
  )?.path;
}

Future<void> _persistPushPref(Future<void> Function() write, String key) async {
  try {
    await write();
  } on Object catch (e, st) {
    RedactedLogger.log('Failed to persist push preference: $key', name: 'push', error: e, stackTrace: st);
  }
}
