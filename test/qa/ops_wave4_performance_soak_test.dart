import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/app.dart';
import 'package:school_mobile/app/shell/unread_badges_bloc.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/session/session_events.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/chat/domain/usecases/chat_usecases.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_draft_memory.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_thread_bloc.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/domain/repositories/classroom_repository.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/notifications/domain/entities/notification_item.dart';
import 'package:school_mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';

class _EnduranceChildRepo implements StudentRepository {
  int cancelledLoads = 0;
  int completedLoads = 0;

  @override
  Future<Result<List<StudentSummary>>> getMyChildren({Cancellation? cancellation}) async {
    await Future<void>.delayed(const Duration(milliseconds: 2));
    if (cancellation?.isCancelled ?? false) {
      cancelledLoads++;
      return const Result.success([]);
    }
    completedLoads++;
    return const Result.success([
      StudentSummary(id: 'stu_1', fullName: 'Bé Một', classroomId: 'cls_1', status: 'enrolled'),
      StudentSummary(id: 'stu_2', fullName: 'Bé Hai', classroomId: 'cls_2', status: 'enrolled'),
      StudentSummary(id: 'stu_3', fullName: 'Bé Ba', classroomId: 'cls_3', status: 'enrolled'),
    ]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _EnduranceClassRepo implements ClassroomRepository {
  int completedLoads = 0;

  @override
  Future<Result<List<Classroom>>> getMyClassrooms({Cancellation? cancellation}) async {
    completedLoads++;
    return const Result.success([
      Classroom(id: 'cls_1', name: 'Mầm 1', schoolYear: '2026-2027'),
      Classroom(id: 'cls_2', name: 'Chồi 2', schoolYear: '2026-2027'),
      Classroom(id: 'cls_3', name: 'Lá 3', schoolYear: '2026-2027'),
    ]);
  }

  @override
  Future<Result<Map<String, ClassroomStudentDietFlag>>> getClassroomDietaryAlertMap(
    String classroomId, {
    Cancellation? cancellation,
  }) async => const Result.success({});
}

class _EnduranceChatRepo implements ChatRepository {
  int unreadCalls = 0;

  @override
  Future<Result<int>> getUnreadCount({Cancellation? cancellation}) async {
    unreadCalls++;
    return const Result.success(2);
  }

  @override
  Future<Result<ConversationPage>> getConversations({
    int page = 1,
    int limit = 20,
    bool archived = false,
    Cancellation? cancellation,
  }) async => const Result.success(ConversationPage(items: [], page: 1, hasMore: false));

  @override
  Future<Result<Conversation>> getConversation(String id, {Cancellation? cancellation}) async => Result.success(
    Conversation(id: id, otherUserId: 'u_2', otherName: 'Cô Giáo', studentId: 'stu_1', studentName: 'Bé Một'),
  );

  @override
  Future<Result<MessageBatch>> getMessages(
    String conversationId, {
    String? before,
    int limit = 30,
    Cancellation? cancellation,
  }) async => Result.success(
    MessageBatch(
      items: [ChatMessage(id: 'msg_1', senderId: 'u_2', body: 'Xin chào', createdAt: DateTime.utc(2026, 12, 8, 1))],
      hasMore: false,
    ),
  );

  @override
  Future<Result<int>> markRead(String conversationId, {String? upTo}) async => const Result.success(0);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _EnduranceNotifRepo implements NotificationsRepository {
  @override
  Future<Result<NotificationPage>> getNotifications({
    int page = 1,
    int limit = 20,
    bool unreadOnly = false,
    Cancellation? cancellation,
  }) async => const Result.success(NotificationPage(items: [], unreadCount: 1, page: 1, hasMore: false));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('OPS-10 Runtime Endurance (60x Scope/Screen Transitions, Timer Disposal & Cache Bounds)', () {
    test('60x rapid child, classroom & chat thread transitions leave 0 active timers or stale state', () async {
      final childRepo = _EnduranceChildRepo();
      final classRepo = _EnduranceClassRepo();
      final chatRepo = _EnduranceChatRepo();
      final notifRepo = _EnduranceNotifRepo();

      final childBloc = ChildSelectorBloc(GetMyChildren(childRepo))..add(const ChildSelectorStarted());
      final classBloc = ClassSelectorBloc(GetMyClassrooms(classRepo))..add(const ClassSelectorStarted());
      await Future<void>.delayed(const Duration(milliseconds: 15));

      // 1. 60x scope switches across 3 children and 3 classrooms:
      const ids = ['1', '2', '3'];
      for (var i = 0; i < 60; i++) {
        final suffix = ids[i % ids.length];
        childBloc.add(ChildSelected('stu_$suffix'));
        classBloc.add(ClassSelected('cls_$suffix'));
        if (i % 10 == 0) {
          childBloc.add(const ChildSelectorRefreshed());
          classBloc.add(const ClassSelectorRefreshed());
        }
      }
      await Future<void>.delayed(const Duration(milliseconds: 25));

      expect(childBloc.state.selectedId, 'stu_3');
      expect(classBloc.state.selectedId, 'cls_3');
      // restartable() coalesces burst refreshes so completed loads remain bounded (< 20 for 60 transitions).
      expect(childRepo.completedLoads, lessThan(20));

      // 2. ChatThreadBloc & UnreadBadgesBloc polling timers stop immediately on pause/hide & close():
      final chatBloc = ChatThreadBloc(
        getConversation: GetConversation(chatRepo),
        getMessages: GetMessages(chatRepo),
        sendMessage: SendMessage(chatRepo),
        editMessage: EditMessage(chatRepo),
        deleteMessage: DeleteMessage(chatRepo),
        markRead: MarkConversationRead(chatRepo),
        pollInterval: const Duration(milliseconds: 40),
      )..add(const ChatThreadStarted(conversationId: 'conv_1', myUserId: 'u_1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(chatBloc.isPollingActive, isTrue);

      // Simulate app entering background: polling MUST stop completely (0 battery drain in background).
      chatBloc.add(const ChatThreadVisibilityChanged(visible: false));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(chatBloc.isPollingActive, isFalse);

      // Resume then close screen: polling restarts on visible=true and cancels permanently on close().
      chatBloc.add(const ChatThreadVisibilityChanged(visible: true));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(chatBloc.isPollingActive, isTrue);
      await chatBloc.close();
      expect(chatBloc.isPollingActive, isFalse);

      final badgesBloc =
          UnreadBadgesBloc(
              notificationsRepository: notifRepo,
              chatRepository: chatRepo,
              pollInterval: const Duration(milliseconds: 50),
            )
            ..add(
              const UnreadSessionContextUpdated(
                role: UserRole.teacher,
                enabledModules: {'notifications', 'chat'},
                moduleGateConfigured: true,
              ),
            )
            ..add(const UnreadBadgesRefreshed(notificationsEnabled: true, chatEnabled: true));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      final callsBeforeClose = chatRepo.unreadCalls;
      await badgesBloc.close();
      await Future<void>.delayed(const Duration(milliseconds: 120));
      // Zero background polling ticks after UnreadBadgesBloc is closed!
      expect(chatRepo.unreadCalls, callsBeforeClose);

      await childBloc.close();
      await classBloc.close();
    });

    test('Session cache & ImageCache bounds purge 100% of drafts and in-memory caches across 50 session resets', () {
      PaintingBinding.instance.imageCache
        ..maximumSize = 120
        ..maximumSizeBytes = 64 << 20;

      final events = SessionEvents();
      var clearedCount = 0;
      events.registerCacheClearer(() => clearedCount++);

      for (var i = 0; i < 50; i++) {
        ChatDraftMemory.write('c_$i', 'Bản nháp $i');
        events.clearSessionCaches();
        purgeSessionImageCaches();
        expect(ChatDraftMemory.read('c_$i'), isEmpty);
      }

      expect(clearedCount, 50);
      expect(PaintingBinding.instance.imageCache.currentSize, 0);
      expect(PaintingBinding.instance.imageCache.maximumSize, 120);
      expect(PaintingBinding.instance.imageCache.maximumSizeBytes, 64 << 20);
      events.dispose();
    });
  });
}
