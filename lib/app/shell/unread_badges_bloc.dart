import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/result/cancellation.dart';
import '../../core/result/result.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/notifications/domain/entities/notification_item.dart';
import '../../features/notifications/domain/repositories/notifications_repository.dart';

part 'unread_badges_event.dart';
part 'unread_badges_state.dart';

/// Quản lý số chưa đọc cấp phiên cho chuông thông báo và tab tin nhắn (HN-021).
///
/// SECURITY & ISOLATION:
/// - Được tạo mới hoàn toàn trong `SessionScope` mỗi khi đổi tài khoản / tenant,
///   đảm bảo bộ đếm không bao giờ rò rỉ giữa hai phiên đăng nhập.
/// - Chỉ gọi API khi phân hệ tương ứng đang bật (`notifications` / `chat`) và vai trò
///   được phép dùng chat (`UserRole.canUseChat`).
/// - Bộ đếm thế hệ `_notifSyncGen`/`_chatSyncGen` ngăn kết quả refresh cũ ghi đè
///   lên số chưa đọc vừa đồng bộ mới nhất (ví dụ sau khi đánh dấu đã đọc tất cả).
class UnreadBadgesBloc extends Bloc<UnreadBadgesEvent, UnreadBadgesState> {
  UnreadBadgesBloc({required NotificationsRepository notificationsRepository, required ChatRepository chatRepository})
    : _notificationsRepository = notificationsRepository,
      _chatRepository = chatRepository,
      super(const UnreadBadgesState()) {
    on<UnreadBadgesRefreshed>(_onRefreshed, transformer: restartable());
    on<UnreadNotificationsSynced>(_onNotificationsSynced, transformer: sequential());
    on<UnreadChatSynced>(_onChatSynced, transformer: sequential());
  }

  final NotificationsRepository _notificationsRepository;
  final ChatRepository _chatRepository;
  Cancellation? _cancellation;
  bool _notificationsEnabled = false;
  bool _chatEnabled = false;
  int _notifSyncGen = 0;
  int _chatSyncGen = 0;

  Future<void> _onRefreshed(UnreadBadgesRefreshed event, Emitter<UnreadBadgesState> emit) async {
    _notificationsEnabled = event.notificationsEnabled ?? _notificationsEnabled;
    _chatEnabled = event.chatEnabled ?? _chatEnabled;

    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final notifGen = _notifSyncGen;
    final chatGen = _chatSyncGen;

    final (notifResult, chatResult) = await (
      _notificationsEnabled
          ? _notificationsRepository.getNotifications(page: 1, limit: 1, cancellation: cancellation)
          : Future<Result<NotificationPage>?>.value(),
      _chatEnabled ? _chatRepository.getUnreadCount(cancellation: cancellation) : Future<Result<int>?>.value(),
    ).wait;
    if (cancellation.isCancelled || emit.isDone) return;

    var nextNotif = _notificationsEnabled ? state.notificationsUnread : 0;
    var nextNotifLoaded = !_notificationsEnabled || state.notificationsLoaded;
    if (_notificationsEnabled && notifGen == _notifSyncGen && notifResult != null && notifResult.isSuccess) {
      nextNotif = _clampCount(notifResult.valueOrNull?.unreadCount ?? 0);
      nextNotifLoaded = true;
    }

    var nextChat = _chatEnabled ? state.chatUnread : 0;
    var nextChatLoaded = !_chatEnabled || state.chatLoaded;
    if (_chatEnabled && chatGen == _chatSyncGen && chatResult != null && chatResult.isSuccess) {
      nextChat = _clampCount(chatResult.valueOrNull ?? 0);
      nextChatLoaded = true;
    }

    emit(
      state.copyWith(
        notificationsUnread: nextNotif,
        chatUnread: nextChat,
        notificationsLoaded: nextNotifLoaded,
        chatLoaded: nextChatLoaded,
      ),
    );
  }

  void _onNotificationsSynced(UnreadNotificationsSynced event, Emitter<UnreadBadgesState> emit) {
    _notifSyncGen++;
    emit(state.copyWith(notificationsUnread: _clampCount(event.unreadCount), notificationsLoaded: true));
  }

  void _onChatSynced(UnreadChatSynced event, Emitter<UnreadBadgesState> emit) {
    _chatSyncGen++;
    emit(state.copyWith(chatUnread: _clampCount(event.unreadCount), chatLoaded: true));
  }

  static int _clampCount(int raw) => raw < 0 ? 0 : (raw > 9999 ? 9999 : raw);

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
