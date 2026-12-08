import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/localization/app_locale.dart';
import '../../core/logging/redacted_logger.dart';
import '../../core/platform/system_notification_service.dart';
import '../../core/result/cancellation.dart';
import '../../core/result/result.dart';
import '../../core/storage/preferences_storage.dart';
import '../../features/auth/domain/entities/auth_entities.dart';
import '../../features/chat/domain/entities/chat_entities.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/notifications/domain/entities/notification_item.dart';
import '../../features/notifications/domain/repositories/notifications_repository.dart';
import '../../features/notifications/domain/usecases/notifications_usecases.dart';
import '../../l10n/gen/pure_l10n.dart';
import '../router/app_paths.dart';

part 'unread_badges_event.dart';
part 'unread_badges_state.dart';

typedef _ChatWatermark = ({int count, DateTime? latestAt});

/// Quản lý số chưa đọc cấp phiên cho chuông thông báo, tab tin nhắn và bắn thông báo đẩy ngoài màn hình.
///
/// SECURITY & ISOLATION:
/// - Được tạo mới hoàn toàn trong `SessionScope` mỗi khi đổi tài khoản / tenant,
///   đảm bảo bộ đếm và watermark thông báo không bao giờ rò rỉ giữa hai phiên đăng nhập.
/// - Chỉ gọi API khi phân hệ tương ứng đang bật (`notifications` / `chat`) và vai trò
///   được phép dùng chat (`UserRole.canUseChat`).
/// - Lần tải đầu tiên của phiên chỉ ghi nhận mốc nền (`baseline`) để không bắn hàng loạt
///   thông báo cũ từ các ngày trước; chỉ những tin nhắn / thông báo mới phát sinh sau đó mới đẩy ra ngoài màn hình.
/// - Mọi thông báo có `studentId` ngoài danh sách con của Phụ huynh đều bị chặn và mọi mã OTP
///   6 chữ số đều được che trước khi gửi lên màn hình khóa hệ điều hành.
class UnreadBadgesBloc extends Bloc<UnreadBadgesEvent, UnreadBadgesState> {
  UnreadBadgesBloc({
    required NotificationsRepository notificationsRepository,
    required ChatRepository chatRepository,
    SystemNotificationService? notificationService,
    PreferencesStorage? preferences,
    Duration pollInterval = Duration.zero,
    Duration maxPollInterval = const Duration(seconds: 90),
  }) : _notificationsRepository = notificationsRepository,
       _chatRepository = chatRepository,
       _notificationService = notificationService,
       _preferences = preferences,
       _pollInterval = pollInterval,
       _maxPollInterval = maxPollInterval,
       super(const UnreadBadgesState()) {
    on<UnreadBadgesRefreshed>(_onRefreshed, transformer: restartable());
    on<_UnreadBadgesPollTicked>(_onPollTicked, transformer: droppable());
    on<UnreadSessionContextUpdated>(_onContextUpdated, transformer: sequential());
    on<UnreadNotificationsSynced>(_onNotificationsSynced, transformer: sequential());
    on<UnreadChatSynced>(_onChatSynced, transformer: sequential());
    on<UnreadBadgesLifecycleChanged>(_onLifecycleChanged, transformer: sequential());
  }

  final NotificationsRepository _notificationsRepository;
  final ChatRepository _chatRepository;
  final SystemNotificationService? _notificationService;
  final PreferencesStorage? _preferences;
  final Duration _pollInterval;
  final Duration _maxPollInterval;

  Cancellation? _cancellation;
  Timer? _pollTimer;
  int _consecutiveErrors = 0;
  bool _notificationsEnabled = false;
  bool _chatEnabled = false;
  bool _isPaused = false;
  int _notifSyncGen = 0;
  int _chatSyncGen = 0;

  UserRole _role = UserRole.unsupported;
  String _position = '';
  Set<String>? _allowedStudentIds;
  Set<String> _enabledModules = const {};
  bool _moduleGateConfigured = false;

  bool _hasChatBaseline = false;
  bool _hasNotifBaseline = false;
  final Map<String, _ChatWatermark> _chatWatermarks = <String, _ChatWatermark>{};
  static const int _maxSeenNotificationIds = 256;
  final Set<String> _seenNotificationIds = <String>{};

  void _rememberSeenNotificationId(String id) {
    if (id.isEmpty) return;
    if (_seenNotificationIds.remove(id)) {
      _seenNotificationIds.add(id);
      return;
    }
    while (_seenNotificationIds.length >= _maxSeenNotificationIds) {
      _seenNotificationIds.remove(_seenNotificationIds.first);
    }
    _seenNotificationIds.add(id);
  }

  static final RegExp _sixDigitCodePattern = RegExp(r'(?<!\d)\d{6}(?!\d)');
  static final RegExp _otpKeywordPattern = RegExp(
    '\\b(otp|code|pin)\\b|m\\u00e3\\s*(?:x\\u00e1c|\\u0111\\u00f3n|b\\u00e0n\\s*giao|otp)',
    caseSensitive: false,
  );
  static final RegExp _redactedTokenPattern = RegExp(r'\[REDACTED(?:_[A-Z]+)?\]');

  @visibleForTesting
  bool get isPollingActive => _pollTimer?.isActive ?? false;

  Future<void> _onRefreshed(UnreadBadgesRefreshed event, Emitter<UnreadBadgesState> emit) {
    _notificationsEnabled = event.notificationsEnabled ?? _notificationsEnabled;
    _chatEnabled = event.chatEnabled ?? _chatEnabled;
    return _fetchAndSync(emit);
  }

  Future<void> _onPollTicked(_UnreadBadgesPollTicked event, Emitter<UnreadBadgesState> emit) async {
    if (_isPaused) return;
    await _fetchAndSync(emit);
  }

  void _onLifecycleChanged(UnreadBadgesLifecycleChanged event, Emitter<UnreadBadgesState> emit) {
    if (_isPaused == event.paused) return;
    _isPaused = event.paused;
    if (_isPaused) {
      _pollTimer?.cancel();
      _pollTimer = null;
      _cancellation?.cancel();
      return;
    }
    _scheduleNextPoll();
  }

  void _onContextUpdated(UnreadSessionContextUpdated event, Emitter<UnreadBadgesState> emit) {
    _role = event.role;
    _position = event.position;
    _allowedStudentIds = event.allowedStudentIds;
    _enabledModules = event.enabledModules;
    _moduleGateConfigured = event.moduleGateConfigured;
  }

  Future<void> _fetchAndSync(Emitter<UnreadBadgesState> emit) async {
    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final notifGen = _notifSyncGen;
    final chatGen = _chatSyncGen;

    final notifLimit = _notificationService != null ? 5 : 1;
    final (notifResult, chatResult) = await (
      _notificationsEnabled
          ? _notificationsRepository.getNotifications(page: 1, limit: notifLimit, cancellation: cancellation)
          : Future<Result<NotificationPage>?>.value(),
      _chatEnabled
          ? _chatRepository.getUnreadSnapshotOrFallback(cancellation: cancellation)
          : Future<Result<UnreadChatSnapshot>?>.value(),
    ).wait;
    if (cancellation.isCancelled || emit.isDone) return;

    final notifOk = !_notificationsEnabled || (notifResult?.isSuccess ?? false);
    final chatOk = !_chatEnabled || (chatResult?.isSuccess ?? false);
    _consecutiveErrors = (notifOk && chatOk) ? 0 : (_consecutiveErrors + 1);

    var nextNotif = _notificationsEnabled ? state.notificationsUnread : 0;
    var nextNotifLoaded = !_notificationsEnabled || state.notificationsLoaded;
    if (_notificationsEnabled && notifGen == _notifSyncGen && notifResult != null && notifResult.isSuccess) {
      final page = notifResult.valueOrNull;
      nextNotif = _clampCount(page?.unreadCount ?? 0);
      nextNotifLoaded = true;
      if (page != null) {
        await _processSchoolAlerts(page.items, cancellation);
      }
    }

    var nextChat = _chatEnabled ? state.chatUnread : 0;
    var nextChatLoaded = !_chatEnabled || state.chatLoaded;
    var nextChatTick = state.chatChangeTick;
    if (_chatEnabled && chatGen == _chatSyncGen && chatResult != null && chatResult.isSuccess) {
      final snapshot = chatResult.valueOrNull;
      final clamped = _clampCount(snapshot?.total ?? 0);
      if (state.chatLoaded && clamped != state.chatUnread) {
        nextChatTick = state.chatChangeTick + 1;
      }
      nextChat = clamped;
      nextChatLoaded = true;
      if (snapshot != null) {
        final changed = await _processChatAlerts(snapshot, cancellation);
        if (changed && nextChatTick == state.chatChangeTick) {
          nextChatTick = state.chatChangeTick + 1;
        }
      }
    }

    if (!emit.isDone) {
      emit(
        state.copyWith(
          notificationsUnread: nextNotif,
          chatUnread: nextChat,
          notificationsLoaded: nextNotifLoaded,
          chatLoaded: nextChatLoaded,
          chatChangeTick: nextChatTick,
        ),
      );
    }
    _scheduleNextPoll();
  }

  Future<bool> _processChatAlerts(UnreadChatSnapshot snapshot, Cancellation cancellation) async {
    final nextMap = <String, _ChatWatermark>{
      for (final c in snapshot.conversations)
        if (c.conversationId.isNotEmpty && c.count > 0) c.conversationId: (count: c.count, latestAt: c.latestAt),
    };

    if (!_hasChatBaseline) {
      _hasChatBaseline = true;
      _chatWatermarks
        ..clear()
        ..addAll(nextMap);
      return false;
    }

    var changed = nextMap.length != _chatWatermarks.length;
    final service = _notificationService;
    final prefs = _preferences;
    final canNotify = service != null && (prefs?.pushNotificationsEnabled ?? true) && (prefs?.chatPushEnabled ?? true);

    // Hủy thông báo ngoài màn hình của các cuộc trò chuyện đã được đọc hết.
    for (final oldId in _chatWatermarks.keys) {
      if (isClosed || cancellation.isCancelled) return false;
      if (!nextMap.containsKey(oldId)) {
        changed = true;
        if (service != null) {
          await service.cancelByTag('chat:$oldId');
        }
      }
    }

    final locale = AppLocale.languageCode;
    for (final summary in snapshot.conversations) {
      if (isClosed || cancellation.isCancelled) return false;
      final id = summary.conversationId;
      if (id.isEmpty || summary.count <= 0) continue;
      final prev = _chatWatermarks[id];
      final isNewerTimestamp =
          summary.latestAt != null && (prev?.latestAt == null || summary.latestAt!.isAfter(prev!.latestAt!));
      final isHigherCount = prev == null || summary.count > prev.count;
      if (isNewerTimestamp || isHigherCount) {
        changed = true;
        final isViewingThread = service?.activeConversationId == id;
        if (canNotify && !isViewingThread && _role.canUseChat && !isClosed && !cancellation.isCancelled) {
          final sender = summary.senderName.trim().isEmpty ? PureL10n.pCoreAppName(locale) : summary.senderName.trim();
          final title = PureL10n.pPushChatTitle(sender, locale);
          final student = summary.studentName.trim();
          final body = student.isNotEmpty
              ? PureL10n.pPushChatBodyWithStudent(student, summary.count, locale)
              : PureL10n.pPushChatBodyGeneric(summary.count, locale);
          final tag = 'chat:$id';
          await service.show(
            id: tag.hashCode,
            channel: SystemNotificationChannel.chat,
            title: title,
            body: body,
            route: ChatPaths.threadFor(_role, id),
            tag: tag,
          );
        }
      }
    }

    if (isClosed || cancellation.isCancelled) return false;
    _chatWatermarks
      ..clear()
      ..addAll(nextMap);
    return changed;
  }

  Future<void> _processSchoolAlerts(List<AppNotification> items, Cancellation cancellation) async {
    if (isClosed || cancellation.isCancelled) return;
    if (!_hasNotifBaseline) {
      _hasNotifBaseline = true;
      for (final item in items) {
        _rememberSeenNotificationId(item.id);
      }
      return;
    }

    final service = _notificationService;
    final prefs = _preferences;
    final canNotify =
        service != null && (prefs?.pushNotificationsEnabled ?? true) && (prefs?.schoolPushEnabled ?? true);
    final locale = AppLocale.languageCode;

    for (final item in items.reversed) {
      if (isClosed || cancellation.isCancelled) return;
      if (item.id.isEmpty || _seenNotificationIds.contains(item.id)) continue;
      // SECURITY (ISS-UAT-003): Nếu thông báo gắn studentId cụ thể cho Phụ huynh, chỉ xử lý khi
      // danh sách con đã tải xong và chứa đúng studentId đó.
      final linkedStudentId = (item.metadata['studentId']?.toString() ?? '').trim();
      if (_role == UserRole.parent && linkedStudentId.isNotEmpty) {
        final allowed = _allowedStudentIds;
        if (allowed == null) continue;
        if (!allowed.contains(linkedStudentId)) {
          _rememberSeenNotificationId(item.id);
          continue;
        }
      }
      _rememberSeenNotificationId(item.id);
      if (!canNotify || item.isRead || _role == UserRole.unsupported || isClosed || cancellation.isCancelled) continue;

      final rawTitle = item.title.trim();
      final rawBody = item.message.trim();
      final hasOtpChallenge = (item.metadata['otpChallengeId']?.toString() ?? '').trim().isNotEmpty;
      final redactedTitle = RedactedLogger.redact(rawTitle);
      final redactedBody = RedactedLogger.redact(rawBody);
      final mentionsOtp =
          hasOtpChallenge ||
          item.type.toLowerCase().contains('otp') ||
          _otpKeywordPattern.hasMatch(rawTitle) ||
          _otpKeywordPattern.hasMatch(rawBody);
      final hasSixDigitCode = _sixDigitCodePattern.hasMatch(rawTitle) || _sixDigitCodePattern.hasMatch(rawBody);
      final isOtpNotice =
          hasOtpChallenge ||
          redactedBody.contains('[REDACTED_OTP]') ||
          redactedTitle.contains('[REDACTED_OTP]') ||
          redactedBody.contains('***') ||
          (mentionsOtp && (hasSixDigitCode || _redactedTokenPattern.hasMatch(redactedBody)));
      final body = isOtpNotice ? PureL10n.pPushOtpMaskedNotice(locale) : redactedBody;
      var sanitizedTitle = redactedTitle
          .replaceAll(_redactedTokenPattern, '')
          .replaceAll(isOtpNotice ? _sixDigitCodePattern : RegExp(r'$^'), '')
          .replaceAll(RegExp(r'\s*[-–:|]\s*$'), '')
          .replaceAll(RegExp(r'\s{2,}'), ' ')
          .trim();
      if (sanitizedTitle.isEmpty) {
        sanitizedTitle = PureL10n.pPushSchoolDefaultTitle(locale);
      }
      final title = sanitizedTitle;
      final resolvedTarget = resolveNotificationLink(
        item,
        _role,
        position: _position,
        isModuleEnabled: (key) => !_moduleGateConfigured || _enabledModules.contains(key),
      );
      final fallbackRoute = NotificationsPaths.forRole(_role);
      final pickupRecordId = (item.metadata['pickupRecordId']?.toString() ?? '').trim();
      final requiresInboxDetail = hasOtpChallenge && pickupRecordId.isEmpty;
      final targetRoute = requiresInboxDetail ? fallbackRoute : (resolvedTarget?.path ?? fallbackRoute);
      final tag = 'notif:${item.id}';
      await service.show(
        id: tag.hashCode,
        channel: SystemNotificationChannel.school,
        title: title,
        body: body,
        route: targetRoute,
        tag: tag,
      );
    }
  }

  void _scheduleNextPoll() {
    _pollTimer?.cancel();
    _pollTimer = null;
    if (_isPaused || _pollInterval <= Duration.zero || isClosed || (!_notificationsEnabled && !_chatEnabled)) return;
    final factor = 1 << _consecutiveErrors.clamp(0, 3);
    final delayMs = (_pollInterval.inMilliseconds * factor).clamp(
      _pollInterval.inMilliseconds,
      _maxPollInterval.inMilliseconds,
    );
    _pollTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!isClosed) add(const _UnreadBadgesPollTicked());
    });
  }

  void _onNotificationsSynced(UnreadNotificationsSynced event, Emitter<UnreadBadgesState> emit) {
    _notifSyncGen++;
    final clamped = _clampCount(event.unreadCount);
    if (clamped == 0) {
      final service = _notificationService;
      if (service != null) {
        for (final id in _seenNotificationIds) {
          unawaited(service.cancelByTag('notif:$id'));
        }
      }
    }
    emit(state.copyWith(notificationsUnread: clamped, notificationsLoaded: true));
  }

  void _onChatSynced(UnreadChatSynced event, Emitter<UnreadBadgesState> emit) {
    _chatSyncGen++;
    final clearedId = event.clearedConversationId;
    if (clearedId != null && clearedId.isNotEmpty) {
      _chatWatermarks.remove(clearedId);
      final service = _notificationService;
      if (service != null) {
        unawaited(service.cancelByTag('chat:$clearedId'));
      }
    }
    emit(state.copyWith(chatUnread: _clampCount(event.unreadCount), chatLoaded: true));
  }

  static int _clampCount(int raw) => raw < 0 ? 0 : (raw > 9999 ? 9999 : raw);

  @override
  Future<void> close() {
    _pollTimer?.cancel();
    _pollTimer = null;
    _cancellation?.cancel();
    return super.close();
  }
}
