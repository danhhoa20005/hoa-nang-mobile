import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/shell/session_scope.dart';
import 'package:school_mobile/app/shell/unread_badges_bloc.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/domain/repositories/classroom_repository.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/notifications/domain/entities/notification_item.dart';
import 'package:school_mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockClassroomRepo extends Mock implements ClassroomRepository {}

class _MockNotifRepo extends Mock implements NotificationsRepository {}

class _MockChatRepo extends Mock implements ChatRepository {}

const _tenant = Tenant(id: 'tn-hn', code: 'HOANANG-A', name: 'Hoa Nắng Cơ Sở A', status: 'active');

const _parent1Session = AuthSession(
  user: AuthUser(
    id: 'u-p1',
    username: '0912000001',
    role: UserRole.parent,
    rawRole: 'parent',
    fullName: 'Trần Văn Minh',
  ),
  tenant: _tenant,
);

const _teacherSession = AuthSession(
  user: AuthUser(
    id: 'u-t1',
    username: 'gv.hoanang',
    role: UserRole.teacher,
    rawRole: 'teacher',
    fullName: 'Phạm Thị Thu Hà',
  ),
  tenant: _tenant,
);

const _parent2Session = AuthSession(
  user: AuthUser(
    id: 'u-p2',
    username: '0912000002',
    role: UserRole.parent,
    rawRole: 'parent',
    fullName: 'Nguyễn Thị Ngọc',
  ),
  tenant: _tenant,
);

void main() {
  tearDown(sl.reset);

  testWidgets(
    'STT 07.4, 44.4, 98, 108: SessionScope xóa sạch dữ liệu cũ khi đổi Phụ huynh 1 -> Giáo viên -> Phụ huynh 2',
    (tester) async {
      await sl.reset();
      final authBloc = _MockAuthBloc();
      final authStream = StreamController<AuthState>.broadcast();
      addTearDown(authStream.close);

      final studentRepo = _MockStudentRepo();
      final classroomRepo = _MockClassroomRepo();
      final notifRepo = _MockNotifRepo();
      final chatRepo = _MockChatRepo();

      var currentUserId = 'u-p1';
      when(() => studentRepo.getMyChildren(cancellation: any(named: 'cancellation'))).thenAnswer((_) async {
        if (currentUserId == 'u-p1') {
          return const Result.success([StudentSummary(id: 's1', fullName: 'Nguyễn Minh Anh', className: 'MGB3C')]);
        }
        return const Result.success([StudentSummary(id: 's3', fullName: 'Trần Bảo An', className: 'MGB3C')]);
      });
      when(
        () => classroomRepo.getMyClassrooms(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([Classroom(id: 'cls-3c', name: 'MGB3C', studentCount: 3)]));
      when(() => notifRepo.getNotifications(page: 1, limit: 1, cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => Result.success(
          NotificationPage(items: const [], unreadCount: currentUserId == 'u-p1' ? 5 : 0, page: 1, hasMore: false),
        ),
      );
      when(
        () => chatRepo.getUnreadCount(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => Result.success(currentUserId == 'u-p1' ? 3 : 0));

      sl
        ..registerFactory<ChildSelectorBloc>(() => ChildSelectorBloc(GetMyChildren(studentRepo)))
        ..registerFactory<ClassSelectorBloc>(() => ClassSelectorBloc(GetMyClassrooms(classroomRepo)))
        ..registerFactory<UnreadBadgesBloc>(
          () => UnreadBadgesBloc(notificationsRepository: notifRepo, chatRepository: chatRepo),
        );

      const initialAuth = AuthState(status: AuthStatus.authenticated, session: _parent1Session);
      whenListen(authBloc, authStream.stream, initialState: initialAuth);
      when(() => authBloc.state).thenReturn(initialAuth);

      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: MaterialApp(
            home: SessionScope(
              child: Builder(
                builder: (ctx) {
                  final childName = ctx.watch<ChildSelectorBloc>().state.selected?.fullName ?? 'NO_CHILD';
                  final className = ctx.watch<ClassSelectorBloc>().state.selected?.name ?? 'NO_CLASS';
                  final unread = watchNotificationUnreadCount(ctx);
                  return Scaffold(body: Text('$childName|$className|$unread'));
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Phụ huynh 1 thấy đúng Bé Minh Anh, không có lớp giáo viên, unread = 5.
      expect(find.text('Nguyễn Minh Anh|NO_CLASS|5'), findsOneWidget);

      // 2. Đăng xuất rồi đăng nhập Giáo viên: ChildSelectorBloc phải được làm sạch hoàn toàn!
      currentUserId = 'u-t1';
      const loggedOut = AuthState(status: AuthStatus.unauthenticated);
      when(() => authBloc.state).thenReturn(loggedOut);
      authStream.add(loggedOut);
      await tester.pumpAndSettle();
      expect(find.text('NO_CHILD|NO_CLASS|0'), findsOneWidget);

      const teacherAuth = AuthState(status: AuthStatus.authenticated, session: _teacherSession);
      when(() => authBloc.state).thenReturn(teacherAuth);
      authStream.add(teacherAuth);
      await tester.pumpAndSettle();
      expect(find.text('NO_CHILD|MGB3C|0'), findsOneWidget);

      // 3. Đổi tiếp sang Phụ huynh 2: ClassSelectorBloc bị xóa sạch, chỉ còn Bé Trần Bảo An (không lộ Nguyễn Minh Anh).
      currentUserId = 'u-p2';
      const parent2Auth = AuthState(status: AuthStatus.authenticated, session: _parent2Session);
      when(() => authBloc.state).thenReturn(parent2Auth);
      authStream.add(parent2Auth);
      await tester.pumpAndSettle();
      expect(find.text('Trần Bảo An|NO_CLASS|0'), findsOneWidget);
    },
  );
}
