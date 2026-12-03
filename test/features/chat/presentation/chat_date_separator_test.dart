import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_thread_bloc.dart';
import 'package:school_mobile/features/chat/presentation/pages/chat_thread_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockThreadBloc extends MockBloc<ChatThreadEvent, ChatThreadState> implements ChatThreadBloc {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  testWidgets(
    'P21/T15: ChatThreadView chèn chip ngăn cách ngày Hôm nay / Hôm qua / dd/MM/yyyy giữa các tin nhắn khác ngày',
    (tester) async {
      final threadBloc = _MockThreadBloc();
      final authBloc = _MockAuthBloc();
      final now = SchoolTime.now();
      final today = DateTime.utc(now.year, now.month, now.day, 2, 0);
      final yesterday = today.subtract(const Duration(days: 1));
      final older = DateTime.utc(2026, 11, 10, 2, 0);

      when(() => authBloc.state).thenReturn(const AuthState());
      when(() => threadBloc.state).thenReturn(
        ChatThreadState(
          status: LoadStatus.success,
          conversationId: 'conv1',
          myUserId: 'u1',
          items: [
            ThreadItem(
              key: 'm0',
              message: ChatMessage(id: 'm0', senderId: 'u2', body: 'Tin cũ', createdAt: older),
            ),
            ThreadItem(
              key: 'm1',
              message: ChatMessage(id: 'm1', senderId: 'u2', body: 'Tin hôm qua', createdAt: yesterday),
            ),
            ThreadItem(
              key: 'm2',
              message: ChatMessage(id: 'm2', senderId: 'u1', body: 'Tin hôm nay 1', createdAt: today),
            ),
            ThreadItem(
              key: 'm3',
              message: ChatMessage(
                id: 'm3',
                senderId: 'u2',
                body: 'Tin hôm nay 2',
                createdAt: today.add(const Duration(minutes: 5)),
              ),
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<ChatThreadBloc>.value(value: threadBloc),
            ],
            child: const ChatThreadView(conversationId: 'conv1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hôm nay'), findsOneWidget);
      expect(find.text('Hôm qua'), findsOneWidget);
      expect(find.text('10/11/2026'), findsOneWidget);
    },
  );
}
