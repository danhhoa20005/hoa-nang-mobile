import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/chat/domain/usecases/chat_usecases.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_contacts_bloc.dart';
import 'package:school_mobile/features/chat/presentation/bloc/conversations_bloc.dart';
import 'package:school_mobile/features/chat/presentation/pages/chat_contacts_page.dart';
import 'package:school_mobile/features/chat/presentation/pages/conversations_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockChatRepo extends Mock implements ChatRepository {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockConversationsBloc extends MockBloc<ConversationsEvent, ConversationsState> implements ConversationsBloc {}

class _MockContactsBloc extends MockBloc<ChatContactsEvent, ChatContactsState> implements ChatContactsBloc {}

class _MockChildBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

const _archivedConv = Conversation(
  id: 'c-arch',
  otherUserId: 't1',
  otherName: 'Cô Mai',
  studentId: 's1',
  studentName: 'Bé Gia Hân',
  className: 'Lớp Mầm 1',
  lastMessageText: 'Tin nhắn cũ đã lưu trữ',
);

const _convClass1 = Conversation(
  id: 'c1',
  otherUserId: 'p1',
  otherName: 'Phụ huynh Bé Hân',
  studentId: 's1',
  studentName: 'Bé Gia Hân',
  className: 'Lớp Mầm 1',
);

const _convClass2 = Conversation(
  id: 'c2',
  otherUserId: 'p2',
  otherName: 'Phụ huynh Bé Khôi',
  studentId: 's2',
  studentName: 'Bé Minh Khôi',
  className: 'Lớp Chồi 1',
);

void main() {
  setUpAll(() {
    registerFallbackValue(const ConversationsArchiveFilterChanged(false));
    registerFallbackValue(const ConversationArchiveRequested('c-arch', archived: false));
    registerFallbackValue(const ConversationsStudentFilterChanged(null));
    registerFallbackValue(const ConversationsClassFilterChanged(null));
    registerFallbackValue(const ChatContactsClassFilterChanged(null));
  });

  group('STT 39, 43, 86 — ChatRepository & BLoC', () {
    test('ChatRepositoryImpl gửi query archived=true khi archived == true', () async {
      final client = _MockApiClient();
      final repo = ChatRepositoryImpl(client);

      when(
        () => client.get(
          ApiEndpoints.conversations,
          query: {'page': 1, 'limit': 20, 'archived': 'true'},
          cancellation: null,
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {
              '_id': 'c-arch',
              'otherUser': {
                '_id': 't1',
                'profile': {'fullName': 'Cô Mai'},
              },
              'student': {'_id': 's1', 'fullName': 'Bé Gia Hân', 'className': 'Lớp Mầm 1'},
            },
          ],
          'pagination': {'page': 1, 'limit': 20, 'total': 1, 'totalPages': 1},
        },
      );

      final res = await GetConversations(repo)(archived: true);
      expect(res.valueOrNull?.items.single.id, 'c-arch');
    });

    blocTest<ConversationsBloc, ConversationsState>(
      'chuyển sang Đã lưu trữ tải archived=true và bỏ lưu trữ xóa khỏi danh sách lưu trữ',
      build: () {
        final repo = _MockChatRepo();
        when(() => repo.getConversations(page: 1, archived: true, cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(ConversationPage(items: [_archivedConv], page: 1, hasMore: false)),
        );
        when(() => repo.setArchived('c-arch', archived: false)).thenAnswer((_) async => const Result.success(false));
        return ConversationsBloc(GetConversations(repo), chatRepository: repo);
      },
      act: (b) async {
        b.add(const ConversationsArchiveFilterChanged(true));
        await Future<void>.delayed(Duration.zero);
        expect(b.state.showArchived, isTrue);
        expect(b.state.items, [_archivedConv]);
        b.add(const ConversationArchiveRequested('c-arch', archived: false));
      },
      wait: const Duration(milliseconds: 20),
      verify: (b) {
        expect(b.state.status, LoadStatus.empty);
        expect(b.state.items, isEmpty);
        expect(b.state.lastArchivedState, isFalse);
      },
    );

    test('ConversationsState và ChatContactsState lọc đúng theo tên bé và tên lớp', () {
      const state = ConversationsState(
        status: LoadStatus.success,
        items: [_convClass1, _convClass2],
        studentFilter: 'Bé Minh Khôi',
      );
      expect(state.visible, [_convClass2]);
      expect(state.availableClasses, ['Lớp Chồi 1', 'Lớp Mầm 1']);

      const contactsState = ChatContactsState(
        status: LoadStatus.success,
        classFilter: 'Lớp Mầm 1',
        contacts: [
          ChatContact(
            userId: 'p1',
            fullName: 'Chị Ngọc',
            studentId: 's1',
            studentName: 'Bé Hân',
            className: 'Lớp Mầm 1',
          ),
          ChatContact(
            userId: 'p2',
            fullName: 'Anh Nam',
            studentId: 's2',
            studentName: 'Bé Khôi',
            className: 'Lớp Chồi 1',
          ),
        ],
      );
      expect(contactsState.visible.map((c) => c.userId), ['p1']);
    });
  });

  group('STT 39, 43, 86 — ConversationsView & ChatContactsView', () {
    late _MockAuthBloc authBloc;
    late _MockConversationsBloc convBloc;
    late _MockContactsBloc contactsBloc;
    late _MockChildBloc childBloc;

    setUp(() {
      authBloc = _MockAuthBloc();
      convBloc = _MockConversationsBloc();
      contactsBloc = _MockContactsBloc();
      childBloc = _MockChildBloc();
    });

    testWidgets('Phụ huynh nhiều con thấy chip lọc bé và mục Đã lưu trữ cho phép Bỏ lưu trữ', (tester) async {
      when(() => authBloc.state).thenReturn(
        const AuthState(
          status: AuthStatus.authenticated,
          session: AuthSession(
            user: AuthUser(id: 'u1', username: 'p1', role: UserRole.parent, rawRole: 'parent', fullName: 'Chị Ngọc'),
            tenant: Tenant(id: 't1', code: 'HN', name: 'Hoa Nắng', status: 'active'),
          ),
        ),
      );
      when(() => childBloc.state).thenReturn(
        const ChildSelectorState(
          status: LoadStatus.success,
          children: [
            StudentSummary(id: 's1', fullName: 'Bé Gia Hân', className: 'Lớp Mầm 1'),
            StudentSummary(id: 's2', fullName: 'Bé Minh Khôi', className: 'Lớp Chồi 1'),
          ],
          selectedId: 's1',
        ),
      );
      when(
        () => convBloc.state,
      ).thenReturn(const ConversationsState(status: LoadStatus.success, showArchived: true, items: [_archivedConv]));

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ConversationsBloc>.value(value: convBloc),
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const ConversationsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hộp thư'), findsOneWidget);
      expect(find.text('Đã lưu trữ'), findsOneWidget);
      expect(find.text('Tất cả các bé'), findsOneWidget);
      expect(find.text('Bé Gia Hân'), findsOneWidget);
      expect(find.text('Bé Minh Khôi'), findsOneWidget);
      expect(find.text('Bỏ lưu trữ'), findsOneWidget);

      await tester.tap(find.text('Bỏ lưu trữ'));
      verify(() => convBloc.add(const ConversationArchiveRequested('c-arch', archived: false))).called(1);
    });

    testWidgets('Giáo viên thấy chip lọc Lớp và nhóm lớp trên cả ConversationsView và ChatContactsView', (
      tester,
    ) async {
      when(() => authBloc.state).thenReturn(
        const AuthState(
          status: AuthStatus.authenticated,
          session: AuthSession(
            user: AuthUser(id: 't1', username: 't1', role: UserRole.teacher, rawRole: 'teacher', fullName: 'Cô Mai'),
            tenant: Tenant(id: 't1', code: 'HN', name: 'Hoa Nắng', status: 'active'),
          ),
        ),
      );
      when(
        () => convBloc.state,
      ).thenReturn(const ConversationsState(status: LoadStatus.success, items: [_convClass1, _convClass2]));
      when(() => contactsBloc.state).thenReturn(
        const ChatContactsState(
          status: LoadStatus.success,
          contacts: [
            ChatContact(
              userId: 'p1',
              fullName: 'Chị Ngọc',
              studentId: 's1',
              studentName: 'Bé Gia Hân',
              className: 'Lớp Mầm 1',
            ),
            ChatContact(
              userId: 'p2',
              fullName: 'Anh Nam',
              studentId: 's2',
              studentName: 'Bé Minh Khôi',
              className: 'Lớp Chồi 1',
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ConversationsBloc>.value(value: convBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const ConversationsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tất cả các lớp'), findsOneWidget);
      expect(find.text('Lớp Mầm 1'), findsWidgets);
      expect(find.text('Lớp Chồi 1'), findsWidgets);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ChatContactsBloc>.value(value: contactsBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const ChatContactsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tất cả các lớp'), findsOneWidget);
      expect(find.text('Lớp Mầm 1'), findsWidgets);
      expect(find.text('Lớp Chồi 1'), findsWidgets);
    });
  });
}
