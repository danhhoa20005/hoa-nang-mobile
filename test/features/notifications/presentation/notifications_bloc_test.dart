import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/notifications/domain/entities/notification_item.dart';
import 'package:school_mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:school_mobile/features/notifications/domain/usecases/notifications_usecases.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';

class _MockNotificationsRepo extends Mock implements NotificationsRepository {}

const _n1 = AppNotification(id: 'n1', title: 'Đón trẻ', message: 'Lịch đón mới', link: '/pickups', isRead: false);
const _n2 = AppNotification(id: 'n2', title: 'Sổ bé', message: 'Cập nhật sổ', link: '/parent-portal', isRead: false);

void main() {
  late _MockNotificationsRepo repo;

  setUp(() {
    repo = _MockNotificationsRepo();
  });

  NotificationsBloc build() => NotificationsBloc(
    getNotifications: GetNotifications(repo),
    markRead: MarkNotificationRead(repo),
    markAllRead: MarkAllNotificationsRead(repo),
  );

  group('NotificationsBloc', () {
    blocTest<NotificationsBloc, NotificationsState>(
      'chỉ đổi isRead = true SAU khi server trả thành công (không optimistic update)',
      build: build,
      seed: () => const NotificationsState(status: LoadStatus.success, items: [_n1, _n2], unreadCount: 2),
      setUp: () {},
      act: (b) async {
        final completer = Completer<Result<void>>();
        when(() => repo.markRead('n1')).thenAnswer((_) => completer.future);
        b.add(const NotificationMarkedRead(_n1));
        await Future<void>.delayed(Duration.zero);
        // Đang chờ server: UI vẫn phải giữ isRead = false và unreadCount = 2.
        expect(b.state.markingIds, {'n1'});
        expect(b.state.items.first.isRead, isFalse);
        expect(b.state.unreadCount, 2);

        completer.complete(const Result.success(null));
      },
      verify: (b) {
        expect(b.state.markingIds, isEmpty);
        expect(b.state.items.first.isRead, isTrue);
        expect(b.state.items.last.isRead, isFalse);
        expect(b.state.unreadCount, 1);
        expect(b.state.openedNotification?.id, 'n1');
        expect(b.state.openSeq, 1);
      },
    );

    blocTest<NotificationsBloc, NotificationsState>(
      'markRead thất bại → GIỮ NGUYÊN isRead = false, không giảm unreadCount',
      setUp: () => when(() => repo.markRead('n1')).thenAnswer((_) async => const Result.failure(NetworkFailure())),
      build: build,
      seed: () => const NotificationsState(status: LoadStatus.success, items: [_n1], unreadCount: 1),
      act: (b) => b.add(const NotificationMarkedRead(_n1)),
      verify: (b) {
        expect(b.state.items.single.isRead, isFalse);
        expect(b.state.unreadCount, 1);
        expect(b.state.actionFailure, const NetworkFailure());
        expect(b.state.openSeq, 0);
        // Offline markRead thất bại vẫn bật failedMarkSeq để mở chi tiết cached mà không đổi isRead.
        expect(b.state.failedMarkSeq, 1);
        expect(b.state.failedMarkNotification, _n1);
      },
    );

    blocTest<NotificationsBloc, NotificationsState>(
      'unreadOnly=true: markRead loại item khỏi danh sách và chuyển LoadStatus.empty khi hết',
      setUp: () => when(() => repo.markRead('n1')).thenAnswer((_) async => const Result.success(null)),
      build: build,
      seed: () => const NotificationsState(status: LoadStatus.success, items: [_n1], unreadCount: 1, unreadOnly: true),
      act: (b) => b.add(const NotificationMarkedRead(_n1)),
      verify: (b) {
        expect(b.state.items, isEmpty);
        expect(b.state.status, LoadStatus.empty);
        expect(b.state.unreadCount, 0);
      },
    );

    blocTest<NotificationsBloc, NotificationsState>(
      'markAllRead bị generation guard chặn khi danh sách vừa refresh xong',
      build: build,
      seed: () => const NotificationsState(status: LoadStatus.success, items: [_n1, _n2], unreadCount: 2),
      act: (b) async {
        final markAllCompleter = Completer<Result<void>>();
        when(() => repo.markAllRead()).thenAnswer((_) => markAllCompleter.future);
        when(
          () => repo.getNotifications(page: 1, limit: 20, unreadOnly: false, cancellation: any(named: 'cancellation')),
        ).thenAnswer(
          (_) async => const Result.success(NotificationPage(items: [_n2], unreadCount: 1, page: 1, hasMore: false)),
        );

        b.add(const NotificationsAllMarkedRead());
        await Future<void>.delayed(Duration.zero);
        b.add(const NotificationsRefreshed());
        await Future<void>.delayed(Duration.zero);
        markAllCompleter.complete(const Result.success(null));
      },
      wait: const Duration(milliseconds: 20),
      verify: (b) {
        expect(b.state.markAllStatus, SubmitStatus.idle);
        expect(b.state.items, [_n2]);
        expect(b.state.unreadCount, 1);
      },
    );

    blocTest<NotificationsBloc, NotificationsState>(
      'markAllRead thành công đánh dấu tất cả đã đọc và đặt unreadCount = 0',
      setUp: () => when(() => repo.markAllRead()).thenAnswer((_) async => const Result.success(null)),
      build: build,
      seed: () => const NotificationsState(status: LoadStatus.success, items: [_n1, _n2], unreadCount: 2),
      act: (b) => b.add(const NotificationsAllMarkedRead()),
      verify: (b) {
        expect(b.state.markAllStatus, SubmitStatus.success);
        expect(b.state.items.every((n) => n.isRead), isTrue);
        expect(b.state.unreadCount, 0);
      },
    );

    blocTest<NotificationsBloc, NotificationsState>(
      'lọc chưa đọc gửi unreadOnly = true và phân trang không trùng',
      setUp: () {
        when(
          () => repo.getNotifications(page: 1, limit: 20, unreadOnly: true, cancellation: any(named: 'cancellation')),
        ).thenAnswer(
          (_) async => const Result.success(NotificationPage(items: [_n1], unreadCount: 2, page: 1, hasMore: true)),
        );
        when(
          () => repo.getNotifications(page: 2, limit: 20, unreadOnly: true, cancellation: any(named: 'cancellation')),
        ).thenAnswer(
          (_) async =>
              const Result.success(NotificationPage(items: [_n1, _n2], unreadCount: 2, page: 2, hasMore: false)),
        );
      },
      build: build,
      act: (b) async {
        b.add(const NotificationsFilterChanged(unreadOnly: true));
        await Future<void>.delayed(Duration.zero);
        b.add(const NotificationsMoreRequested());
      },
      verify: (b) {
        expect(b.state.unreadOnly, isTrue);
        expect(b.state.items, [_n1, _n2]);
        expect(b.state.hasMore, isFalse);
      },
    );

    blocTest<NotificationsBloc, NotificationsState>(
      'bỏ qua loadMore khi đang refreshing và chống trùng ID',
      build: build,
      seed: () =>
          const NotificationsState(status: LoadStatus.refreshing, items: [_n1], unreadCount: 2, page: 1, hasMore: true),
      act: (b) => b.add(const NotificationsMoreRequested()),
      expect: () => const <NotificationsState>[],
      verify: (_) => verifyNever(
        () => repo.getNotifications(
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          unreadOnly: any(named: 'unreadOnly'),
          cancellation: any(named: 'cancellation'),
        ),
      ),
    );

    blocTest<NotificationsBloc, NotificationsState>(
      'refresh hủy _loadMoreCancellation và bỏ qua response trang 2 cũ (generation guard)',
      build: build,
      seed: () =>
          const NotificationsState(status: LoadStatus.success, items: [_n1], unreadCount: 2, page: 1, hasMore: true),
      act: (b) async {
        final loadMoreCompleter = Completer<Result<NotificationPage>>();
        Cancellation? loadMoreCancel;
        when(
          () => repo.getNotifications(page: 2, limit: 20, unreadOnly: false, cancellation: any(named: 'cancellation')),
        ).thenAnswer((inv) {
          loadMoreCancel = inv.namedArguments[#cancellation] as Cancellation?;
          return loadMoreCompleter.future;
        });
        when(
          () => repo.getNotifications(page: 1, limit: 20, unreadOnly: false, cancellation: any(named: 'cancellation')),
        ).thenAnswer(
          (_) async =>
              const Result.success(NotificationPage(items: [_n1, _n1], unreadCount: 1, page: 1, hasMore: false)),
        );

        b.add(const NotificationsMoreRequested());
        await Future<void>.delayed(Duration.zero);
        b.add(const NotificationsRefreshed());
        await Future<void>.delayed(Duration.zero);
        expect(loadMoreCancel?.isCancelled, isTrue);
        loadMoreCompleter.complete(
          const Result.success(NotificationPage(items: [_n2], unreadCount: 5, page: 2, hasMore: false)),
        );
      },
      wait: const Duration(milliseconds: 20),
      verify: (b) {
        expect(b.state.status, LoadStatus.success);
        expect(b.state.items, [_n1]);
        expect(b.state.unreadCount, 1);
        expect(b.state.loadingMore, isFalse);
      },
    );

    blocTest<NotificationsBloc, NotificationsState>(
      'markRead bị generation guard chặn khi danh sách vừa refresh xong',
      build: build,
      seed: () => const NotificationsState(status: LoadStatus.success, items: [_n1, _n2], unreadCount: 2),
      act: (b) async {
        final markCompleter = Completer<Result<void>>();
        when(() => repo.markRead('n1')).thenAnswer((_) => markCompleter.future);
        when(
          () => repo.getNotifications(page: 1, limit: 20, unreadOnly: false, cancellation: any(named: 'cancellation')),
        ).thenAnswer(
          (_) async => const Result.success(NotificationPage(items: [_n2], unreadCount: 1, page: 1, hasMore: false)),
        );

        b.add(const NotificationMarkedRead(_n1));
        await Future<void>.delayed(Duration.zero);
        b.add(const NotificationsRefreshed());
        await Future<void>.delayed(Duration.zero);
        markCompleter.complete(const Result.success(null));
      },
      wait: const Duration(milliseconds: 20),
      verify: (b) {
        expect(b.state.markingIds, isEmpty);
        expect(b.state.items, [_n2]);
        expect(b.state.unreadCount, 1);
        expect(b.state.openSeq, 0);
      },
    );
  });
}
