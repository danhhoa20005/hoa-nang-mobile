import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:hoa_nang_mobile/features/notifications/domain/repositories/notification_repository.dart';
import 'package:hoa_nang_mobile/features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'package:hoa_nang_mobile/features/notifications/domain/usecases/mark_all_notifications_read_usecase.dart';
import 'package:hoa_nang_mobile/features/notifications/domain/usecases/mark_notification_read_usecase.dart';
import 'package:hoa_nang_mobile/features/notifications/presentation/bloc/notification_bloc.dart';
import 'package:hoa_nang_mobile/features/notifications/presentation/bloc/notification_event.dart';
import 'package:hoa_nang_mobile/features/notifications/presentation/bloc/notification_state.dart';
import 'package:hoa_nang_mobile/shared/models/paginated_result.dart';

class _FakeNotificationRepository implements NotificationRepository {
  List<AppNotification> items = [
    const AppNotification(
      id: 'notif_1',
      title: 'Thông báo nghỉ lễ',
      message: 'Nhà trường thông báo lịch nghỉ lễ 30/4 - 1/5.',
      type: 'announcement',
      isRead: false,
      createdAt: '2026-10-29T08:00:00.000Z',
    ),
    const AppNotification(
      id: 'notif_2',
      title: 'Xác nhận đón trẻ',
      message: 'Bé Nguyễn Minh An đã được bàn giao cho Mẹ.',
      type: 'pickup',
      isRead: false,
      createdAt: '2026-10-29T09:00:00.000Z',
    ),
  ];

  @override
  Future<NotificationPageResult> getNotifications({
    int page = 1,
    int limit = 15,
    bool unreadOnly = false,
  }) async {
    final filtered = unreadOnly
        ? items.where((item) => !item.isRead).toList()
        : items;
    final unread = items.where((item) => !item.isRead).length;
    return NotificationPageResult(
      paginated: PaginatedResult<AppNotification>(
        items: filtered,
        page: page,
        limit: limit,
        total: filtered.length,
        totalPages: 1,
      ),
      unreadCount: unread,
    );
  }

  @override
  Future<AppNotification> markRead(String notificationId) async {
    items = items
        .map((n) => n.id == notificationId ? n.copyWith(isRead: true) : n)
        .toList();
    return items.firstWhere((n) => n.id == notificationId);
  }

  @override
  Future<void> markAllRead() async {
    items = items.map((n) => n.copyWith(isRead: true)).toList();
  }
}

void main() {
  group('NotificationBloc', () {
    late _FakeNotificationRepository fakeRepo;

    setUp(() {
      fakeRepo = _FakeNotificationRepository();
    });

    blocTest<NotificationBloc, NotificationState>(
      'tải danh sách thông báo và giảm số chưa đọc khi đánh dấu đã đọc',
      build: () => NotificationBloc(
        getNotificationsUseCase: GetNotificationsUseCase(fakeRepo),
        markNotificationReadUseCase: MarkNotificationReadUseCase(fakeRepo),
        markAllNotificationsReadUseCase: MarkAllNotificationsReadUseCase(
          fakeRepo,
        ),
      ),
      act: (bloc) async {
        bloc.add(const NotificationsRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const NotificationMarkedRead('notif_1'));
      },
      expect: () => [
        isA<NotificationState>().having(
          (s) => s.status,
          'status',
          NotificationStatus.loading,
        ),
        isA<NotificationState>()
            .having((s) => s.status, 'status', NotificationStatus.success)
            .having((s) => s.unreadCount, 'unreadCount', 2),
        isA<NotificationState>()
            .having((s) => s.unreadCount, 'unreadCount', 1)
            .having(
              (s) => s.notifications.first.isRead,
              'first.isRead',
              isTrue,
            ),
      ],
    );

    blocTest<NotificationBloc, NotificationState>(
      'đánh dấu tất cả thông báo là đã đọc đưa unreadCount về 0',
      build: () => NotificationBloc(
        getNotificationsUseCase: GetNotificationsUseCase(fakeRepo),
        markNotificationReadUseCase: MarkNotificationReadUseCase(fakeRepo),
        markAllNotificationsReadUseCase: MarkAllNotificationsReadUseCase(
          fakeRepo,
        ),
      ),
      act: (bloc) async {
        bloc.add(const NotificationsRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const AllNotificationsMarkedRead());
      },
      verify: (bloc) {
        expect(bloc.state.unreadCount, 0);
        expect(bloc.state.notifications.every((n) => n.isRead), isTrue);
      },
    );
  });
}
