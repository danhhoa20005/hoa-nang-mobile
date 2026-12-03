import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/notifications/domain/entities/notification_item.dart';
import 'package:school_mobile/features/notifications/domain/usecases/notifications_usecases.dart';

AppNotification _notif(String link, [Map<String, String> metadata = const {}]) =>
    AppNotification(id: 'n1', title: 'T', message: 'M', link: link, metadata: metadata);

void main() {
  group('resolveNotificationLink', () {
    test('ánh xạ link nội bộ hợp lệ theo đúng vai trò (parent, teacher và 5 vai trò mới)', () {
      expect(
        resolveNotificationLink(_notif('/pickups'), UserRole.parent),
        const NotificationNavTarget(path: '/parent/pickup', action: NotificationNavAction.go),
      );
      expect(
        resolveNotificationLink(_notif('/pickups'), UserRole.teacher),
        const NotificationNavTarget(path: '/teacher/pickups', action: NotificationNavAction.push),
      );
      expect(
        resolveNotificationLink(_notif('/pickups'), UserRole.guard),
        const NotificationNavTarget(path: '/guard/gate', action: NotificationNavAction.go),
      );
      expect(
        resolveNotificationLink(_notif('/pickups'), UserRole.principal),
        const NotificationNavTarget(path: '/principal/operations', action: NotificationNavAction.go),
      );
      expect(
        resolveNotificationLink(_notif('/attendance/leave-requests'), UserRole.parent),
        const NotificationNavTarget(path: '/parent/leave-requests', action: NotificationNavAction.push),
      );
      expect(
        resolveNotificationLink(_notif('/attendance/leaves'), UserRole.teacher),
        const NotificationNavTarget(path: '/teacher/leave-requests', action: NotificationNavAction.push),
      );
      expect(
        resolveNotificationLink(_notif('/attendance/leave-requests'), UserRole.principal),
        const NotificationNavTarget(path: '/principal/approvals', action: NotificationNavAction.go),
      );
      expect(
        resolveNotificationLink(_notif('/chat'), UserRole.parent),
        const NotificationNavTarget(path: '/parent/messages', action: NotificationNavAction.go),
      );
      expect(
        resolveNotificationLink(_notif('/chat'), UserRole.teacher),
        const NotificationNavTarget(path: '/teacher/messages', action: NotificationNavAction.go),
      );
      expect(
        resolveNotificationLink(_notif('/nutrition'), UserRole.chef),
        const NotificationNavTarget(path: '/chef/home', action: NotificationNavAction.go),
      );
      expect(
        resolveNotificationLink(_notif('/finance'), UserRole.accountant),
        const NotificationNavTarget(path: '/accountant/home', action: NotificationNavAction.go),
      );
      expect(
        resolveNotificationLink(_notif('/hr?tab=payroll'), UserRole.accountant),
        const NotificationNavTarget(path: '/accountant/expenses', action: NotificationNavAction.go),
      );
      expect(
        resolveNotificationLink(_notif('/hr'), UserRole.hr),
        const NotificationNavTarget(path: '/hr/home', action: NotificationNavAction.go),
      );
      expect(
        resolveNotificationLink(_notif('/guard'), UserRole.guard),
        const NotificationNavTarget(path: '/guard/safety', action: NotificationNavAction.go),
      );
      expect(
        resolveNotificationLink(_notif('/principal', {'taskId': 't1'}), UserRole.chef),
        const NotificationNavTarget(path: '/chef/tasks', action: NotificationNavAction.go),
      );
      expect(
        resolveNotificationLink(_notif('/principal', {'taskId': 't1'}), UserRole.hr),
        const NotificationNavTarget(path: '/hr/tasks', action: NotificationNavAction.push),
      );
      expect(
        resolveNotificationLink(_notif('/internal-notices?tab=timesheets'), UserRole.accountant),
        const NotificationNavTarget(path: '/accountant/timesheets', action: NotificationNavAction.push),
      );
      expect(
        resolveNotificationLink(_notif('/my-staffing'), UserRole.guard),
        const NotificationNavTarget(path: '/guard/schedule', action: NotificationNavAction.push),
      );
      expect(
        resolveNotificationLink(_notif('/parent-portal', {'announcementId': 'a1'}), UserRole.parent),
        const NotificationNavTarget(path: '/parent/announcements', action: NotificationNavAction.push),
      );
      expect(
        resolveNotificationLink(_notif('/parent-portal', {'careReportId': 'c1'}), UserRole.parent),
        const NotificationNavTarget(path: '/parent/care', action: NotificationNavAction.go),
      );
      expect(
        resolveNotificationLink(_notif('/parent-portal', {'dailyReportId': 'dr1'}), UserRole.parent),
        const NotificationNavTarget(path: '/parent/care', action: NotificationNavAction.go),
      );
      expect(
        resolveNotificationLink(_notif('/parent-portal?dailyReportId=dr1'), UserRole.parent),
        const NotificationNavTarget(path: '/parent/care', action: NotificationNavAction.go),
      );
      expect(
        resolveNotificationLink(_notif('/parent-portal', {'attendanceId': 'att1'}), UserRole.parent),
        const NotificationNavTarget(path: '/parent/attendance', action: NotificationNavAction.push),
      );
      expect(
        resolveNotificationLink(_notif('/parent-portal?attendanceId=att1'), UserRole.parent),
        const NotificationNavTarget(path: '/parent/attendance', action: NotificationNavAction.push),
      );
      expect(
        resolveNotificationLink(_notif('/internal-notices?tab=timesheets'), UserRole.teacher),
        const NotificationNavTarget(path: '/teacher/timesheets', action: NotificationNavAction.push),
      );
      expect(
        resolveNotificationLink(_notif('/internal-notices', {'timesheetId': 'ts1'}), UserRole.teacher),
        const NotificationNavTarget(path: '/teacher/timesheets', action: NotificationNavAction.push),
      );
      expect(
        resolveNotificationLink(_notif('/internal-notices'), UserRole.teacher),
        const NotificationNavTarget(path: '/teacher/internal-notices', action: NotificationNavAction.push),
      );
      expect(
        resolveNotificationLink(_notif('/my-staffing'), UserRole.teacher),
        const NotificationNavTarget(path: '/teacher/schedule', action: NotificationNavAction.push),
      );
    });

    test('chặn tuyệt đối link web lạ, scheme ngoài, /chat cho 5 vai trò mới và link trái vai trò', () {
      expect(resolveNotificationLink(_notif('https://evil.example/pickups'), UserRole.parent), isNull);
      expect(resolveNotificationLink(_notif('//evil.example/pickups'), UserRole.parent), isNull);
      expect(resolveNotificationLink(_notif('javascript:alert(1)'), UserRole.parent), isNull);
      expect(resolveNotificationLink(_notif('/hr?tab=payroll'), UserRole.teacher), isNull);
      expect(resolveNotificationLink(_notif('/guard'), UserRole.teacher), isNull);
      expect(resolveNotificationLink(_notif('/parent-feedback'), UserRole.teacher), isNull);
      expect(resolveNotificationLink(_notif('/internal-notices'), UserRole.parent), isNull);
      expect(resolveNotificationLink(_notif('/internal-notices?tab=timesheets'), UserRole.parent), isNull);
      expect(resolveNotificationLink(_notif('/my-staffing'), UserRole.parent), isNull);
      expect(resolveNotificationLink(_notif('/pickups'), UserRole.unsupported), isNull);

      for (final r in [UserRole.principal, UserRole.chef, UserRole.accountant, UserRole.hr, UserRole.guard]) {
        expect(resolveNotificationLink(_notif('/chat'), r), isNull, reason: '${r.name} không có Chat');
      }
      expect(resolveNotificationLink(_notif('/finance'), UserRole.chef), isNull);
      expect(resolveNotificationLink(_notif('/guard'), UserRole.hr), isNull);
    });
  });
}
