import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/chat/domain/usecases/chat_usecases.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_thread_bloc.dart';

class _MockChatRepo extends Mock implements ChatRepository {}

const _conv = Conversation(
  id: 'c1',
  otherUserId: 't1',
  otherName: 'Cô Mai',
  studentId: 's1',
  studentName: 'Bé Gia Hân',
  className: 'Lớp Mầm 1',
  unreadCount: 1,
);

final _m1 = ChatMessage(id: 'm1', senderId: 't1', body: 'Xin chào', createdAt: DateTime.utc(2026, 11, 30, 8));
final _m2 = ChatMessage(id: 'm2', senderId: 'u1', body: 'Chào cô', createdAt: DateTime.utc(2026, 11, 30, 8, 5));
final _m0 = ChatMessage(id: 'm0', senderId: 'u1', body: 'Tin cũ hơn', createdAt: DateTime.utc(2026, 11, 29, 9));

void main() {
  late _MockChatRepo repo;

  setUp(() {
    repo = _MockChatRepo();
    when(
      () => repo.getConversation('c1', cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success(_conv));
    when(() => repo.markRead('c1', upTo: any(named: 'upTo'))).thenAnswer((_) async => const Result.success(0));
  });

  ChatThreadBloc build({
    Duration pollInterval = const Duration(seconds: 10),
    Duration maxPollInterval = const Duration(seconds: 60),
  }) => ChatThreadBloc(
    getConversation: GetConversation(repo),
    getMessages: GetMessages(repo),
    sendMessage: SendMessage(repo),
    editMessage: EditMessage(repo),
    deleteMessage: DeleteMessage(repo),
    markRead: MarkConversationRead(repo),
    pollInterval: pollInterval,
    maxPollInterval: maxPollInterval,
  );

  group('ChatThreadBloc — tải & phân trang cursor', () {
    blocTest<ChatThreadBloc, ChatThreadState>(
      'mở luồng tải header + tin nhắn, đánh dấu đã đọc và bật timer polling',
      setUp: () => when(
        () => repo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => Result.success(MessageBatch(items: [_m1, _m2], hasMore: true))),
      build: build,
      act: (b) async {
        b.add(const ChatThreadStarted(conversationId: 'c1', myUserId: 'u1'));
        await Future<void>.delayed(Duration.zero);
        expect(b.isPollingActive, isTrue);
      },
      verify: (b) {
        expect(b.state.status, LoadStatus.success);
        expect(b.state.conversation, _conv);
        expect(b.state.items.map((i) => i.message.id), ['m1', 'm2']);
        expect(b.state.hasMore, isTrue);
        // NOTE: blocTest gọi close() trước verify() nên timer polling phải đã tắt.
        expect(b.isPollingActive, isFalse);
        verify(() => repo.markRead('c1', upTo: 'm2')).called(1);
      },
    );

    blocTest<ChatThreadBloc, ChatThreadState>(
      'cuộn lên tải tin cũ theo cursor before = oldestServerId và ghép đúng thứ tự',
      setUp: () {
        when(
          () => repo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => Result.success(MessageBatch(items: [_m1, _m2], hasMore: true)));
        when(
          () => repo.getMessages(
            'c1',
            before: 'm1',
            limit: 30,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => Result.success(MessageBatch(items: [_m0, _m1], hasMore: false)));
      },
      build: build,
      act: (b) async {
        b.add(const ChatThreadStarted(conversationId: 'c1', myUserId: 'u1'));
        await Future<void>.delayed(Duration.zero);
        b.add(const ChatOlderRequested());
      },
      verify: (b) {
        expect(b.state.items.map((i) => i.message.id), ['m0', 'm1', 'm2']);
        expect(b.state.hasMore, isFalse);
        verify(
          () => repo.getMessages(
            'c1',
            before: 'm1',
            limit: 30,
            cancellation: any(named: 'cancellation'),
          ),
        ).called(1);
      },
    );
  });

  group('ChatThreadBloc — gửi tin, lỗi không tự retry, chặn double submit', () {
    blocTest<ChatThreadBloc, ChatThreadState>(
      'gửi thất bại → hiện trạng thái failed, KHÔNG tự gửi lại; chỉ gửi lại khi bấm thủ công',
      setUp: () {
        when(
          () => repo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => Result.success(MessageBatch(items: [_m1], hasMore: false)));
        var attempt = 0;
        when(() => repo.sendMessage('c1', 'Tin thử')).thenAnswer((_) async {
          attempt++;
          if (attempt == 1) return const Result.failure(NetworkFailure());
          return const Result.success(ChatMessage(id: 'm99', senderId: 'u1', body: 'Tin thử'));
        });
      },
      build: build,
      act: (b) async {
        b.add(const ChatThreadStarted(conversationId: 'c1', myUserId: 'u1'));
        await Future<void>.delayed(Duration.zero);
        b.add(const ChatMessageSubmitted('Tin thử'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
        // Xác nhận sau khi chờ vẫn KHÔNG tự gửi lại.
        verify(() => repo.sendMessage('c1', 'Tin thử')).called(1);
        final failedKey = b.state.items.last.key;
        expect(b.state.items.last.delivery, DeliveryState.failed);
        expect(b.state.items.last.failure, const NetworkFailure());

        // Người dùng bấm gửi lại thủ công → thành công.
        b.add(ChatMessageRetried(failedKey));
      },
      wait: const Duration(milliseconds: 20),
      verify: (b) {
        expect(b.state.items.last.delivery, DeliveryState.sent);
        expect(b.state.items.last.message.id, 'm99');
        verify(() => repo.sendMessage('c1', 'Tin thử')).called(1);
      },
    );

    blocTest<ChatThreadBloc, ChatThreadState>(
      'bấm gửi liên tiếp khi đang gửi chỉ gửi 1 request (droppable)',
      setUp: () {
        when(
          () => repo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => Result.success(MessageBatch(items: [_m1], hasMore: false)));
        when(() => repo.sendMessage('c1', any())).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 30));
          return const Result.success(ChatMessage(id: 'm3', senderId: 'u1', body: 'Một lần'));
        });
      },
      build: build,
      act: (b) async {
        b.add(const ChatThreadStarted(conversationId: 'c1', myUserId: 'u1'));
        await Future<void>.delayed(Duration.zero);
        b
          ..add(const ChatMessageSubmitted('Một lần'))
          ..add(const ChatMessageSubmitted('Lần hai bị bỏ'));
      },
      wait: const Duration(milliseconds: 60),
      verify: (b) {
        verify(() => repo.sendMessage('c1', 'Một lần')).called(1);
        verifyNever(() => repo.sendMessage('c1', 'Lần hai bị bỏ'));
      },
    );

    blocTest<ChatThreadBloc, ChatThreadState>(
      'sửa và xóa tin của mình cập nhật đúng item trong luồng',
      setUp: () {
        when(
          () => repo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => Result.success(MessageBatch(items: [_m1, _m2], hasMore: false)));
        when(() => repo.editMessage('c1', 'm2', 'Chào cô Mai')).thenAnswer(
          (_) async => const Result.success(ChatMessage(id: 'm2', senderId: 'u1', body: 'Chào cô Mai', edited: true)),
        );
        when(
          () => repo.deleteMessage('c1', 'm2'),
        ).thenAnswer((_) async => const Result.success(ChatMessage(id: 'm2', senderId: 'u1', body: '', deleted: true)));
      },
      build: build,
      act: (b) async {
        b.add(const ChatThreadStarted(conversationId: 'c1', myUserId: 'u1'));
        await Future<void>.delayed(Duration.zero);
        b.add(const ChatMessageEdited('m2', 'Chào cô Mai'));
        await Future<void>.delayed(Duration.zero);
        expect(b.state.items.last.message.body, 'Chào cô Mai');
        expect(b.state.items.last.message.edited, isTrue);
        b.add(const ChatMessageDeleted('m2'));
      },
      verify: (b) {
        expect(b.state.items.last.message.deleted, isTrue);
        expect(b.state.items.last.message.body, '');
      },
    );
  });

  group('ChatThreadBloc — polling vòng đời & đóng timer', () {
    test('dừng polling khi app xuống nền, tiếp tục khi quay lại và hủy sạch khi close()', () async {
      when(
        () => repo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => Result.success(MessageBatch(items: [_m1], hasMore: false)));

      final bloc = build(pollInterval: const Duration(milliseconds: 40));
      bloc.add(const ChatThreadStarted(conversationId: 'c1', myUserId: 'u1'));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(bloc.isPollingActive, isTrue);

      // Ẩn màn hình / xuống nền → dừng timer ngay.
      bloc.add(const ChatThreadVisibilityChanged(visible: false));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(bloc.isPollingActive, isFalse);

      clearInteractions(repo);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      verifyNever(
        () => repo.getMessages(
          any(),
          before: any(named: 'before'),
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      );

      // Quay lại foreground → poll ngay và bật lại timer.
      bloc.add(const ChatThreadVisibilityChanged(visible: true));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      verify(() => repo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation'))).called(1);
      expect(bloc.isPollingActive, isTrue);

      // Đóng BLoC → hủy timer.
      await bloc.close();
      expect(bloc.isPollingActive, isFalse);
    });

    test('polling lỗi kích hoạt backoff và không thay màn bằng lỗi', () async {
      var calls = 0;
      when(() => repo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation'))).thenAnswer((
        _,
      ) async {
        calls++;
        if (calls == 1) return Result.success(MessageBatch(items: [_m1], hasMore: false));
        return const Result.failure(NetworkFailure());
      });

      final bloc = build(
        pollInterval: const Duration(milliseconds: 30),
        maxPollInterval: const Duration(milliseconds: 120),
      );
      bloc.add(const ChatThreadStarted(conversationId: 'c1', myUserId: 'u1'));
      await Future<void>.delayed(const Duration(milliseconds: 55));

      expect(calls, greaterThanOrEqualTo(2));
      expect(bloc.state.status, LoadStatus.success);
      expect(bloc.state.items.single.message.id, 'm1');
      expect(bloc.isPollingActive, isTrue);

      await bloc.close();
      expect(bloc.isPollingActive, isFalse);
    });
  });
}
