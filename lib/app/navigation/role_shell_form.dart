import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../features/auth/domain/entities/user.dart';
import '../../features/auth/presentation/forms/profile_form.dart';
import '../../features/auth/presentation/forms/unsupported_role_form.dart';
import '../../features/classrooms/presentation/forms/teacher_classrooms_form.dart';
import '../../features/guard/presentation/forms/guard_dashboard_form.dart';
import '../../features/notifications/presentation/bloc/notification_bloc.dart';
import '../../features/notifications/presentation/bloc/notification_event.dart';
import '../../features/notifications/presentation/forms/notification_list_form.dart';
import '../../features/students/presentation/forms/student_list_form.dart';
import '../../shared/widgets/app_status_badge.dart';
import '../../shared/widgets/connectivity_banner.dart';
import '../connectivity/connectivity_bloc.dart';
import '../connectivity/connectivity_state.dart';
import 'navigation_tab_bloc.dart';
import 'navigation_tab_event.dart';
import 'navigation_tab_state.dart';
import 'parent_dashboard_form.dart';

/// Biểu mẫu Khung điều hướng chính (`NavigationBar` + `ConnectivityBanner`)
/// phân nhánh theo vai trò (`parent`, `teacher`, `guard`).
///
/// Tuân thủ Apple HIG (`branding.md › Best practices` & `tab-bars.md`):
/// thanh tiêu đề gọn sạch kèm huy hiệu vai trò (`.role-pill-*`), không lặp lại logo.
class RoleShellForm extends StatelessWidget {
  const RoleShellForm({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    if (!user.role.isSupportedInMvp) {
      return Scaffold(
        appBar: AppBar(title: const Text('Thông báo phân quyền')),
        body: const SafeArea(child: UnsupportedRoleForm()),
      );
    }

    return BlocListener<ConnectivityBloc, ConnectivityState>(
      listenWhen: (previous, current) =>
          !previous.hasRecovered && current.hasRecovered,
      listener: (context, _) {
        context.read<NotificationBloc>().add(const NotificationsRequested());
      },
      child: BlocBuilder<NavigationTabBloc, NavigationTabState>(
        builder: (context, tabState) {
          final unreadCount = context.select<NotificationBloc, int>(
            (bloc) => bloc.state.unreadCount,
          );
          final isOnline = context.select<ConnectivityBloc, bool>(
            (bloc) => bloc.state.isOnline,
          );

          final titles = user.isParent
              ? const ['Trang chủ', 'Con của tôi', 'Thông báo', 'Tài khoản']
              : user.isGuard
              ? const ['Trực cổng', 'Thông báo', 'Tài khoản']
              : const ['Lớp học', 'Thông báo', 'Tài khoản'];

          final pages = user.isParent
              ? const <Widget>[
                  ParentDashboardForm(),
                  StudentListForm(canEditTeacherNote: false),
                  NotificationListForm(),
                  ProfileForm(),
                ]
              : user.isGuard
              ? const <Widget>[
                  GuardDashboardForm(),
                  NotificationListForm(),
                  ProfileForm(),
                ]
              : const <Widget>[
                  TeacherClassroomsForm(),
                  NotificationListForm(),
                  ProfileForm(),
                ];

          final safeIndex = tabState.selectedIndex.clamp(0, pages.length - 1);

          Widget buildNotificationIcon(IconData iconData) {
            if (unreadCount <= 0) return Icon(iconData);
            return Badge(
              label: Text(unreadCount > 99 ? '99+' : '$unreadCount'),
              child: Icon(iconData),
            );
          }

          final firstTabDestination = user.isParent
              ? const NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Trang chủ',
                )
              : user.isGuard
              ? const NavigationDestination(
                  icon: Icon(Icons.shield_outlined),
                  selectedIcon: Icon(Icons.shield_rounded),
                  label: 'Trực cổng',
                )
              : const NavigationDestination(
                  icon: Icon(Icons.meeting_room_outlined),
                  selectedIcon: Icon(Icons.meeting_room_rounded),
                  label: 'Lớp học',
                );

          final destinations = <NavigationDestination>[
            firstTabDestination,
            if (user.isParent)
              const NavigationDestination(
                icon: Icon(Icons.child_care_outlined),
                selectedIcon: Icon(Icons.child_care_rounded),
                label: 'Con của tôi',
              ),
            NavigationDestination(
              icon: buildNotificationIcon(Icons.notifications_outlined),
              selectedIcon: buildNotificationIcon(Icons.notifications_rounded),
              label: 'Thông báo',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Tài khoản',
            ),
          ];

          final (roleBg, roleFg) = user.isParent
              ? (AppColors.toneBlueBg, AppColors.toneBlueFg)
              : user.isGuard
              ? (AppColors.toneVioletBg, AppColors.toneVioletFg)
              : (AppColors.toneGreenBg, AppColors.toneGreenFg);

          return Scaffold(
            appBar: AppBar(
              title: Text(titles[safeIndex]),
              actions: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
                  child: AppStatusBadge(
                    label: user.role.vietnameseLabel,
                    backgroundColor: roleBg,
                    foregroundColor: roleFg,
                  ),
                ),
              ],
            ),
            body: SafeArea(
              child: Column(
                children: [
                  ConnectivityBanner(isOnline: isOnline),
                  Expanded(
                    child: IndexedStack(index: safeIndex, children: pages),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: safeIndex,
              onDestinationSelected: (index) => context
                  .read<NavigationTabBloc>()
                  .add(NavigationTabSelected(index)),
              destinations: destinations,
            ),
          );
        },
      ),
    );
  }
}
