import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_thread_bloc.dart';
import 'package:school_mobile/features/chat/presentation/bloc/conversations_bloc.dart';
import 'package:school_mobile/features/chat/presentation/pages/chat_thread_page.dart';
import 'package:school_mobile/features/chat/presentation/pages/conversations_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockConversationsBloc extends MockBloc<ConversationsEvent, ConversationsState> implements ConversationsBloc {}

class _MockChatThreadBloc extends MockBloc<ChatThreadEvent, ChatThreadState> implements ChatThreadBloc {}

const _session = AuthSession(
  user: AuthUser(id: 'u1', username: 'parent', role: UserRole.parent, rawRole: 'parent', fullName: 'Chị Ngọc'),
  tenant: Tenant(id: 't1', code: 'HOANANG-A', name: 'Hoa Nắng A', status: 'active'),
);

void main() {
  late _MockAuthBloc authBloc;
  late _MockConversationsBloc conversationsBloc;
  late _MockChatThreadBloc threadBloc;

  setUp(() {
    authBloc = _MockAuthBloc();
    conversationsBloc = _MockConversationsBloc();
    threadBloc = _MockChatThreadBloc();
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _session));
  });

  Widget wrap(Widget child) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('vi'),
    home: MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: authBloc),
        BlocProvider<ConversationsBloc>.value(value: conversationsBloc),
        BlocProvider<ChatThreadBloc>.value(value: threadBloc),
      ],
      child: child,
    ),
  );

  testWidgets('ConversationsView hiển thị danh sách hội thoại, badge chưa đọc và nút tin nhắn mới', (tester) async {
    when(() => conversationsBloc.state).thenReturn(
      ConversationsState(
        status: LoadStatus.success,
        items: [
          Conversation(
            id: 'c1',
            otherUserId: 't1',
            otherName: 'Cô Nguyễn Thị Mai',
            studentId: 's1',
            studentName: 'Bé Trần Gia Hân',
            className: 'Lớp Mầm 1',
            lastMessageText: 'Chiều nay đón sớm nhé',
            lastMessageAt: DateTime.utc(2026, 11, 30, 8),
            unreadCount: 3,
          ),
        ],
        lastUpdated: DateTime(2026, 11, 30, 9),
      ),
    );

    await tester.pumpWidget(wrap(const ConversationsView()));
    await tester.pumpAndSettle();

    expect(find.text('Cô Nguyễn Thị Mai'), findsOneWidget);
    expect(find.text('Bé Trần Gia Hân · Lớp Mầm 1'), findsOneWidget);
    expect(find.text('Chiều nay đón sớm nhé'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Tin nhắn mới'), findsOneWidget);
  });

  testWidgets('ChatThreadView hiển thị tin thất bại và bấm Gửi lại phát ChatMessageRetried', (tester) async {
    const failedItem = ThreadItem(
      key: 'local-1',
      message: ChatMessage(id: '', senderId: 'u1', body: 'Tin lỗi mạng'),
      delivery: DeliveryState.failed,
      failure: NetworkFailure(),
    );
    when(() => threadBloc.state).thenReturn(
      const ChatThreadState(
        conversationId: 'c1',
        myUserId: 'u1',
        status: LoadStatus.success,
        conversation: Conversation(
          id: 'c1',
          otherUserId: 't1',
          otherName: 'Cô Mai',
          studentId: 's1',
          studentName: 'Bé Hân',
          className: 'Lớp Mầm 1',
        ),
        items: [failedItem],
      ),
    );

    await tester.pumpWidget(wrap(const ChatThreadView(conversationId: 'c1')));
    await tester.pumpAndSettle();

    expect(find.text('Cô Mai'), findsOneWidget);
    expect(find.text('Tin lỗi mạng'), findsOneWidget);
    expect(find.text('Gửi lại'), findsOneWidget);

    await tester.tap(find.text('Gửi lại'));
    verify(() => threadBloc.add(const ChatMessageRetried('local-1'))).called(1);
    expect(find.text('Đã gửi'), findsNothing);
  });

  testWidgets('P-11 & T-11: ChatThreadView chỉ hiện nhãn Đã gửi trên tin gửi đi đã xác nhận mới nhất', (tester) async {
    when(() => threadBloc.state).thenReturn(
      ChatThreadState(
        conversationId: 'c1',
        myUserId: 'u1',
        status: LoadStatus.success,
        items: [
          ThreadItem(
            key: 'm1',
            message: ChatMessage(
              id: 'm1',
              senderId: 'u1',
              body: 'Tin cũ của tôi',
              createdAt: DateTime.utc(2026, 12, 1, 2),
            ),
          ),
          ThreadItem(
            key: 'm2',
            message: ChatMessage(
              id: 'm2',
              senderId: 't1',
              body: 'Tin của cô giáo',
              createdAt: DateTime.utc(2026, 12, 1, 3),
            ),
          ),
          ThreadItem(
            key: 'm3',
            message: ChatMessage(
              id: 'm3',
              senderId: 'u1',
              body: 'Tin mới nhất của tôi',
              createdAt: DateTime.utc(2026, 12, 1, 4),
            ),
          ),
        ],
      ),
    );

    await tester.pumpWidget(wrap(const ChatThreadView(conversationId: 'c1')));
    await tester.pumpAndSettle();

    expect(find.text('Tin mới nhất của tôi'), findsOneWidget);
    expect(find.text('Đã gửi'), findsOneWidget);
  });
}
