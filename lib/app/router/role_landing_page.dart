import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/auth/domain/entities/user.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/classrooms/presentation/bloc/classroom_bloc.dart';
import '../../features/classrooms/presentation/bloc/classroom_event.dart';
import '../../features/guard/presentation/bloc/guard_bloc.dart';
import '../../features/guard/presentation/bloc/guard_event.dart';
import '../../features/notifications/presentation/bloc/notification_bloc.dart';
import '../../features/notifications/presentation/bloc/notification_event.dart';
import '../../features/students/presentation/bloc/student_list/student_list_bloc.dart';
import '../../features/students/presentation/bloc/student_list/student_list_event.dart';
import '../../shared/widgets/app_error_view.dart';
import '../../shared/widgets/app_loading_view.dart';
import '../navigation/navigation_tab_bloc.dart';
import '../navigation/role_shell_form.dart';
import '../session/session_bloc.dart';
import '../session/session_event.dart';
import '../session/session_state.dart';

/// Trang gốc điều phối phiên đăng nhập (`SessionBloc`) và khởi tạo `MultiBlocProvider` cho khung vai trò.
class RoleLandingPage extends StatelessWidget {
  const RoleLandingPage({super.key});

  List<BlocProvider<StateStreamableSource<Object?>>> _buildProviders(
    User u,
  ) => [
    BlocProvider<NavigationTabBloc>(create: (_) => NavigationTabBloc()),
    BlocProvider<NotificationBloc>(
      create: (ctx) => NotificationBloc(
        getNotificationsUseCase: ctx.read(),
        markNotificationReadUseCase: ctx.read(),
        markAllNotificationsReadUseCase: ctx.read(),
      )..add(const NotificationsRequested()),
    ),
    BlocProvider<StudentListBloc>(
      create: (ctx) {
        final b = StudentListBloc(getStudentsUseCase: ctx.read());
        return u.isParent ? (b..add(const StudentListRequested())) : b;
      },
    ),
    BlocProvider<ClassroomBloc>(
      create: (ctx) {
        final b = ClassroomBloc(
          getAssignedClassroomsUseCase: ctx.read(),
          getClassroomDetailUseCase: ctx.read(),
        );
        return u.isTeacher ? (b..add(const AssignedClassroomsRequested())) : b;
      },
    ),
    BlocProvider<GuardBloc>(
      create: (ctx) {
        final b = GuardBloc(
          getDashboardUseCase: ctx.read(),
          createVisitorUseCase: ctx.read(),
          checkoutVisitorUseCase: ctx.read(),
          createIncidentUseCase: ctx.read(),
        );
        return u.isGuard ? (b..add(const GuardDashboardRequested())) : b;
      },
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionBloc, SessionState>(
      builder: (context, state) => switch (state.status) {
        SessionStatus.checking => const Scaffold(
          body: AppLoadingView(message: 'Đang khôi phục phiên đăng nhập...'),
        ),
        SessionStatus.unauthenticated => const LoginPage(),
        SessionStatus.restoreFailed => Scaffold(
          body: AppErrorView(
            message: state.message ?? 'Không thể kết nối máy chủ.',
            onRetry: () => context.read<SessionBloc>().add(
              const SessionRestoreRequested(),
            ),
          ),
        ),
        SessionStatus.authenticated => MultiBlocProvider(
          key: ValueKey('role_shell_${state.user!.id}'),
          providers: _buildProviders(state.user!),
          child: RoleShellForm(user: state.user!),
        ),
      },
    );
  }
}
