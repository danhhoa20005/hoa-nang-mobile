import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/shell/selection_scope.dart';
import 'package:school_mobile/app/shell/unread_badges_bloc.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/notifications/domain/entities/notification_item.dart';
import 'package:school_mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockNotifRepo extends Mock implements NotificationsRepository {}

class _MockChatRepo extends Mock implements ChatRepository {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _ThrowingPrefs implements PreferencesStorage {
  @override
  String? get themeMode => 'system';

  @override
  String? get localeCode => 'vi';

  @override
  String? get textScale => 'medium';

  @override
  bool get hapticsEnabled => true;

  @override
  String? get lastSchoolCode => null;

  @override
  bool get onboardingSeen => true;

  @override
  Future<void> setThemeMode(String value) => Future.error(StateError('disk full'));

  @override
  Future<void> setLocaleCode(String value) => Future.error(StateError('disk full'));

  @override
  Future<void> setTextScale(String value) => Future.error(StateError('disk full'));

  @override
  Future<void> setHapticsEnabled(bool value) => Future.error(StateError('disk full'));

  @override
  Future<void> setLastSchoolCode(String? value) => Future.error(StateError('disk full'));

  @override
  Future<void> setOnboardingSeen(bool value) => Future.error(StateError('disk full'));
}

void main() {
  group('STATE-02: UnreadBadgesBloc sync generation guard', () {
    test('refresh chậm không ghi đè số 0 vừa được sync từ màn hình thông báo/chat', () async {
      final notifRepo = _MockNotifRepo();
      final chatRepo = _MockChatRepo();
      final slowNotif = Completer<Result<NotificationPage>>();
      final slowChat = Completer<Result<int>>();

      when(
        () => notifRepo.getNotifications(page: 1, limit: 1, cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => slowNotif.future);
      when(() => chatRepo.getUnreadCount(cancellation: any(named: 'cancellation'))).thenAnswer((_) => slowChat.future);

      final bloc = UnreadBadgesBloc(notificationsRepository: notifRepo, chatRepository: chatRepo);
      bloc.add(const UnreadBadgesRefreshed(notificationsEnabled: true, chatEnabled: true));
      await Future<void>.delayed(Duration.zero);

      // Trong lúc refresh đang bay, người dùng đọc hết thông báo & tin nhắn.
      bloc
        ..add(const UnreadNotificationsSynced(0))
        ..add(const UnreadChatSynced(0));
      await Future<void>.delayed(Duration.zero);

      slowNotif.complete(const Result.success(NotificationPage(items: [], unreadCount: 9, page: 1, hasMore: false)));
      slowChat.complete(const Result.success(7));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.notificationsUnread, 0);
      expect(bloc.state.chatUnread, 0);
      await bloc.close();
    });
  });

  group('STATE-02: ChildScope & ClassSelectionListener', () {
    testWidgets('ChildScope gọi onChanged khi cùng bé nhưng đổi classroomId', (tester) async {
      final childBloc = _MockChildSelectorBloc();
      final ctrl = StreamController<ChildSelectorState>.broadcast();
      const childRoomA = StudentSummary(id: 's1', fullName: 'Bé An', classroomId: 'c1', className: 'Mầm 1');
      const childRoomB = StudentSummary(id: 's1', fullName: 'Bé An', classroomId: 'c2', className: 'Chồi 1');

      const initial = ChildSelectorState(status: LoadStatus.success, children: [childRoomA], selectedId: 's1');
      whenListen(childBloc, ctrl.stream, initialState: initial);

      final changedRooms = <String?>[];
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<ChildSelectorBloc>.value(
            value: childBloc,
            child: ChildScope(
              onChanged: (child) => changedRooms.add(child.classroomId),
              builder: (_, child) => Text(child.className),
            ),
          ),
        ),
      );

      ctrl.add(const ChildSelectorState(status: LoadStatus.success, children: [childRoomB], selectedId: 's1'));
      await tester.pump();

      expect(changedRooms, ['c2']);
      await ctrl.close();
    });

    testWidgets('ClassSelectionListener gọi onCleared khi selectedId về null', (tester) async {
      final classBloc = _MockClassSelectorBloc();
      final ctrl = StreamController<ClassSelectorState>.broadcast();
      const room = Classroom(id: 'c1', name: 'Mầm 1');
      const initial = ClassSelectorState(status: LoadStatus.success, classrooms: [room], selectedId: 'c1');
      whenListen(classBloc, ctrl.stream, initialState: initial);

      var cleared = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<ClassSelectorBloc>.value(
            value: classBloc,
            child: ClassSelectionListener(
              onSelected: (_, _) {},
              onCleared: (_) => cleared++,
              child: const SizedBox.shrink(),
            ),
          ),
        ),
      );

      ctrl.add(const ClassSelectorState(status: LoadStatus.empty, classrooms: [], selectedId: null));
      await tester.pump();

      expect(cleared, 1);
      await ctrl.close();
    });
  });

  group('SettingsBloc resilience', () {
    test('không crash khi PreferencesStorage ném lỗi ghi', () async {
      final bloc = SettingsBloc(_ThrowingPrefs());
      bloc
        ..add(const SettingsThemeModeChanged(ThemeMode.dark))
        ..add(const SettingsLocaleChanged('en'))
        ..add(const SettingsHapticsToggled(false));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.themeMode, ThemeMode.light);
      expect(bloc.state.locale, const Locale('en'));
      expect(bloc.state.hapticsEnabled, isFalse);
      await bloc.close();
    });
  });
}
