import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import 'facebook_menu_catalog.dart';

typedef _K = HoaNangKitAssets;
typedef _TK = StaffTimekeepingPaths;
typedef _PR = StaffPayrollPaths;

/// Danh mục thẻ 2 cột "Tất cả lối tắt" chuẩn Facebook Menu cho Phụ huynh và 6 vai trò Nhân sự.
abstract final class FacebookAllShortcutsCatalog {
  static List<FacebookMenuShortcut> forRole(BuildContext c, UserRole role) => switch (role) {
    UserRole.unsupported => const [],
    UserRole.parent => _parent(c),
    _ => _staff(c, role),
  };

  static List<FacebookMenuShortcut> _parent(BuildContext c) {
    final l = c.l10n;
    bool has(String m) => isTenantModuleEnabled(c, m);
    FacebookMenuShortcut item(String t, String g, IconData i, String img, Color col, String path, String kw) =>
        FacebookMenuShortcut(
          title: t,
          group: g,
          icon: i,
          imageAsset: img,
          accentColor: col,
          keywords: kw,
          onTap: () => c.push(path),
        );

    return [
      if (has(TenantModules.students)) ...[
        item(
          l.settingsChildProfile,
          'Hồ sơ của bé',
          Icons.child_care_rounded,
          _K.moduleProfile,
          AppPalette.macawBlue,
          '/parent/profile',
          'be hoc sinh thong tin',
        ),
        item(
          l.settingsChildHealth,
          'Theo dõi y tế',
          Icons.health_and_safety_rounded,
          _K.moduleHealth,
          AppPalette.cardinalRed,
          '/parent/health',
          'suc khoe di ung',
        ),
      ],
      if (has(TenantModules.attendance))
        item(
          l.leaveRequestsTitle,
          'Chuyên cần',
          Icons.event_busy_rounded,
          _K.moduleCalendar,
          AppPalette.orange,
          LeaveRequestsPaths.parentList,
          'xin nghi phep',
        ),
      if (isAnyTenantModuleEnabled(c, TenantModules.profileRequestsAnyOf))
        item(
          l.settingsProfileRequests,
          'Hành chính',
          Icons.edit_note_rounded,
          _K.stickerBook,
          AppPalette.purple,
          ProfileRequestsPaths.list,
          'cap nhat ho so',
        ),
      if (has(TenantModules.feedback))
        item(
          l.settingsFeedback,
          'Trao đổi trường',
          Icons.rate_review_rounded,
          _K.moduleMessages,
          AppPalette.actionStrong,
          FeedbackPaths.parentList,
          'gop y phan hoi',
        ),
      if (has(TenantModules.finance))
        item(
          l.settingsTuition,
          'Tài chính',
          Icons.receipt_long_rounded,
          _K.moduleFees,
          AppPalette.brandGreen,
          TuitionPaths.parentList,
          'hoc phi hoa don',
        ),
      if (has(TenantModules.notifications))
        item(
          l.settingsNotifications,
          'Cập nhật mới',
          Icons.notifications_rounded,
          _K.moduleNotifications,
          AppPalette.orange,
          NotificationsPaths.parent,
          'thong bao',
        ),
      if (isAnyTenantModuleEnabled(c, TenantModules.announcementsAnyOf))
        item(
          l.settingsClassAnnouncements,
          'Bản tin lớp',
          Icons.campaign_rounded,
          _K.moduleSchool,
          AppPalette.macawBlue,
          AnnouncementsPaths.parentList,
          'thong bao lop',
        ),
      if (has(TenantModules.attendance))
        item(
          'Điểm danh tháng',
          'Chuyên cần',
          Icons.fact_check_rounded,
          _K.moduleAttendance,
          AppPalette.featherGreen,
          AttendancePaths.parent,
          'diem danh',
        ),
      if (has(TenantModules.nutrition))
        item(
          'Thực đơn & Dinh dưỡng',
          'Bán trú',
          Icons.restaurant_menu_rounded,
          _K.moduleMeal,
          AppPalette.beeDepth,
          '/parent/menu',
          'thuc don bua an',
        ),
    ];
  }

  static List<FacebookMenuShortcut> _staff(BuildContext c, UserRole role) {
    final l = c.l10n;
    bool has(String m) => isTenantModuleEnabled(c, m);
    FacebookMenuShortcut item(String t, String g, IconData i, String img, Color col, VoidCallback onTap, String kw) =>
        FacebookMenuShortcut(
          title: t,
          group: g,
          icon: i,
          imageAsset: img,
          accentColor: col,
          keywords: kw,
          onTap: onTap,
        );

    return [
      if (has(TenantModules.timekeeping))
        item(
          l.settingsTimekeeping,
          'Chấm công & Bù công',
          Icons.fingerprint_rounded,
          _K.moduleGrowth,
          AppPalette.brandGreen,
          () => c.push(_TK.timekeepingFor(role)),
          'cham cong bu cong',
        ),
      if (has(TenantModules.hr))
        item(
          l.settingsSchedule,
          'Lịch phân công',
          Icons.calendar_month_rounded,
          _K.moduleCalendar,
          AppPalette.macawBlue,
          () => c.push(_TK.scheduleFor(role)),
          'lich lam viec phan cong',
        ),
      if (isAnyTenantModuleEnabled(c, TenantModules.hrInternalAnyOf))
        item(
          l.settingsTimesheets,
          'Đối chiếu công',
          Icons.fact_check_rounded,
          _K.moduleAttendance,
          AppPalette.actionStrong,
          () => c.push(_TK.timesheetsFor(role)),
          'bang cong',
        ),
      if (has(TenantModules.hr)) ...[
        item(
          l.settingsPayroll,
          'Lương của tôi',
          Icons.payments_rounded,
          _K.moduleFees,
          AppPalette.beeDepth,
          () => c.push(_PR.payrollFor(role)),
          'phieu luong',
        ),
        item(
          l.settingsStaffLeave,
          'Nghỉ phép cá nhân',
          Icons.event_busy_rounded,
          _K.moduleCalendar,
          AppPalette.cardinalRed,
          () => c.push(_PR.staffLeaveFor(role)),
          'don nghi ca nhan',
        ),
      ],
      if (isAnyTenantModuleEnabled(c, TenantModules.hrInternalAnyOf))
        item(
          l.settingsInternalNotices,
          'Bản tin trường',
          Icons.announcement_rounded,
          _K.moduleSchool,
          AppPalette.purple,
          () => c.push(_TK.internalNoticesFor(role)),
          'thong bao noi bo',
        ),
      if (has(TenantModules.reports))
        item(
          role == UserRole.principal ? 'Giao việc các bộ phận' : 'Nhiệm vụ Ban Giám hiệu',
          'Công việc nội bộ',
          Icons.assignment_turned_in_rounded,
          _K.moduleLearning,
          AppPalette.macawBlue,
          () => role == UserRole.chef ? c.go(AppPaths.chefTasks) : c.push(StaffTasksPaths.forRole(role)),
          'nhiem vu giao viec',
        ),
      if ((role == UserRole.teacher || role == UserRole.principal) &&
          isAnyTenantModuleEnabled(c, TenantModules.announcementsAnyOf))
        item(
          l.settingsClassAnnouncements,
          'Truyền thông lớp',
          Icons.campaign_rounded,
          _K.moduleSchool,
          AppPalette.orange,
          () => c.push(AnnouncementsPaths.forRole(role)),
          'thong bao lop',
        ),
      if (has(TenantModules.notifications))
        item(
          l.settingsNotifications,
          'Trung tâm tin',
          Icons.notifications_rounded,
          _K.moduleNotifications,
          AppPalette.featherGreen,
          () => c.push(NotificationsPaths.forRole(role)),
          'thong bao',
        ),
      if (role == UserRole.teacher) ...[
        if (has(TenantModules.attendance))
          item(
            'Điểm danh lớp',
            'Học sinh & Lớp học',
            Icons.fact_check_rounded,
            _K.moduleAttendance,
            AppPalette.brandGreen,
            () => c.push(AttendancePaths.teacher),
            'diem danh si so',
          ),
        if (has(TenantModules.pickups))
          item(
            'Đón trả trẻ',
            'Học sinh & Lớp học',
            Icons.how_to_reg_rounded,
            _K.moduleSchool,
            AppPalette.orange,
            () => c.push('/teacher/pickups'),
            'don tra tre otp',
          ),
        if (has(TenantModules.nutrition))
          item(
            'Thực đơn & Dị ứng lớp',
            'Học sinh & Lớp học',
            Icons.restaurant_menu_rounded,
            _K.moduleMeal,
            AppPalette.beeDepth,
            () => c.push('/teacher/menu'),
            'thuc don di ung',
          ),
        if (has(TenantModules.attendance))
          item(
            'Đơn xin nghỉ học sinh',
            'Học sinh & Lớp học',
            Icons.mail_outline_rounded,
            _K.moduleMessages,
            AppPalette.purple,
            () => c.push(LeaveRequestsPaths.teacherList),
            'don xin nghi',
          ),
      ],
    ];
  }
}
