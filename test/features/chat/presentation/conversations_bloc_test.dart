import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/chat/domain/usecases/chat_usecases.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_contacts_bloc.dart';
import 'package:school_mobile/features/chat/presentation/bloc/conversations_bloc.dart';

class _MockChatRepo extends Mock implements ChatRepository {}

const _c1 = Conversation(
  id: 'c1',
  otherUserId: 't1',
  otherName: 'Cô Mai',
  studentId: 's1',
  studentName: 'Bé Gia Hân',
  className: 'Lớp Mầm 1',
  lastMessageText: 'Chào phụ huynh',
  unreadCount: 2,
);

const _c2 = Conversation(
  id: 'c2',
  otherUserId: 't2',
  otherName: 'Cô Lan',
  studentId: 's2',
  studentName: 'Bé Minh Khôi',
  className: 'Lớp Chồi 1',
  lastMessageText: 'Cảm ơn chị',
);

const _contact1 = ChatContact(
  userId: 't1',
  fullName: 'Cô Mai',
  studentId: 's1',
  studentName: 'Bé Gia Hân',
  className: 'Lớp Mầm 1',
);

void main() {
  late _MockChatRepo repo;

  setUp(() {
    repo = _MockChatRepo();
  });

  group('ConversationsBloc', () {
    ConversationsBloc build() => ConversationsBloc(GetConversations(repo));

    blocTest<ConversationsBloc, ConversationsState>(
      'tải danh sách thành công và lọc tìm kiếm phía client',
      setUp: () => when(
        () => repo.getConversations(page: 1, cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(ConversationPage(items: [_c1, _c2], page: 1, hasMore: true))),
      build: build,
      act: (b) async {
        b.add(const ConversationsStarted());
        await Future<void>.delayed(Duration.zero);
        b.add(const ConversationsSearchChanged('chồi'));
      },
      verify: (b) {
        expect(b.state.status, LoadStatus.success);
        expect(b.state.items, [_c1, _c2]);
        expect(b.state.visible, [_c2]);
      },
    );

    blocTest<ConversationsBloc, ConversationsState>(
      'danh sách rỗng → LoadStatus.empty',
      setUp: () => when(
        () => repo.getConversations(page: 1, cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(ConversationPage(items: [], page: 1, hasMore: false))),
      build: build,
      act: (b) => b.add(const ConversationsStarted()),
      verify: (b) => expect(b.state.status, LoadStatus.empty),
    );

    blocTest<ConversationsBloc, ConversationsState>(
      'refresh lỗi khi đã có dữ liệu → giữ danh sách cũ và đặt failure',
      setUp: () => when(
        () => repo.getConversations(page: 1, cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure())),
      build: build,
      seed: () => const ConversationsState(status: LoadStatus.success, items: [_c1]),
      act: (b) => b.add(const ConversationsRefreshed()),
      verify: (b) {
        expect(b.state.status, LoadStatus.success);
        expect(b.state.items, [_c1]);
        expect(b.state.failure, const NetworkFailure());
      },
    );

    blocTest<ConversationsBloc, ConversationsState>(
      'tải thêm trang tiếp theo và loại trùng ID',
      setUp: () => when(
        () => repo.getConversations(page: 2, cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(ConversationPage(items: [_c1, _c2], page: 2, hasMore: false))),
      build: build,
      seed: () => const ConversationsState(status: LoadStatus.success, items: [_c1], page: 1, hasMore: true),
      act: (b) => b.add(const ConversationsMoreRequested()),
      verify: (b) {
        expect(b.state.items, [_c1, _c2]);
        expect(b.state.page, 2);
        expect(b.state.hasMore, isFalse);
      },
    );

    test('P-11 & T-11: ConversationsState.visible ưu tiên hội thoại chưa đọc (unreadCount > 0) lên trước đã đọc', () {
      const state = ConversationsState(status: LoadStatus.success, items: [_c2, _c1]);
      expect(state.visible.map((c) => c.id).toList(), ['c1', 'c2']);
    });
  });

  group('ChatContactsBloc', () {
    ChatContactsBloc build() => ChatContactsBloc(GetChatContacts(repo), OpenConversation(repo));

    blocTest<ChatContactsBloc, ChatContactsState>(
      'tải danh bạ và mở hội thoại (chặn double submit bằng droppable)',
      setUp: () {
        when(
          () => repo.getContacts(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([_contact1]));
        when(() => repo.openConversation(userId: 't1', studentId: 's1')).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return const Result.success('c1');
        });
      },
      build: build,
      act: (b) async {
        b.add(const ChatContactsStarted());
        await Future<void>.delayed(Duration.zero);
        b
          ..add(const ChatContactOpened(_contact1))
          ..add(const ChatContactOpened(_contact1));
      },
      wait: const Duration(milliseconds: 50),
      verify: (b) {
        expect(b.state.openStatus, SubmitStatus.success);
        expect(b.state.openedConversationId, 'c1');
        verify(() => repo.openConversation(userId: 't1', studentId: 's1')).called(1);
      },
    );
  });
}
