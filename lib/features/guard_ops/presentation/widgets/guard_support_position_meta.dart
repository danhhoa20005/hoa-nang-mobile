import 'package:flutter/material.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../auth/domain/entities/auth_entities.dart';

/// Lối tắt nghiệp vụ hằng ngày cho nhân viên hỗ trợ không trực cổng.
class GuardSupportShortcut {
  const GuardSupportShortcut({
    required this.title,
    required this.subtitle,
    required this.asset,
    required this.tone,
    required this.route,
    this.requiredModule,
    this.requiredAnyOf,
  });

  final String title;
  final String subtitle;
  final String asset;
  final StatusTone tone;
  final String route;
  final String? requiredModule;
  final List<String>? requiredAnyOf;

  static List<GuardSupportShortcut> defaults() => [
    GuardSupportShortcut(
      title: 'Chấm công cá nhân',
      subtitle: 'Ghi nhận giờ vào ca / ra ca hằng ngày',
      asset: HoaNangKitAssets.moduleGrowth,
      tone: StatusTone.primary,
      route: StaffTimekeepingPaths.timekeepingFor(UserRole.guard),
      requiredModule: TenantModules.timekeeping,
    ),
    GuardSupportShortcut(
      title: 'Lịch phân công',
      subtitle: 'Xem ca trực và khu vực phụ trách hôm nay',
      asset: HoaNangKitAssets.moduleCalendar,
      tone: StatusTone.success,
      route: StaffTimekeepingPaths.scheduleFor(UserRole.guard),
      requiredModule: TenantModules.hr,
    ),
    GuardSupportShortcut(
      title: 'Bảng công tháng',
      subtitle: 'Kiểm tra và xác nhận ngày công hằng tháng',
      asset: HoaNangKitAssets.moduleAttendance,
      tone: StatusTone.info,
      route: StaffTimekeepingPaths.timesheetsFor(UserRole.guard),
      requiredAnyOf: TenantModules.hrInternalAnyOf,
    ),
    GuardSupportShortcut(
      title: 'Bảng lương',
      subtitle: 'Tra cứu chi tiết ngày công, phụ cấp và thực lĩnh',
      asset: HoaNangKitAssets.moduleFees,
      tone: StatusTone.primary,
      route: StaffPayrollPaths.payrollFor(UserRole.guard),
      requiredModule: TenantModules.hr,
    ),
    GuardSupportShortcut(
      title: 'Xin nghỉ phép',
      subtitle: 'Gửi đơn nghỉ phép và theo dõi kết quả duyệt',
      asset: HoaNangKitAssets.stickerBook,
      tone: StatusTone.warning,
      route: StaffPayrollPaths.staffLeaveFor(UserRole.guard),
      requiredModule: TenantModules.hr,
    ),
    GuardSupportShortcut(
      title: 'Thông báo nội bộ',
      subtitle: 'Cập nhật bảng tin và hướng dẫn từ nhà trường',
      asset: HoaNangKitAssets.moduleNotifications,
      tone: StatusTone.info,
      route: StaffTimekeepingPaths.internalNoticesFor(UserRole.guard),
      requiredAnyOf: TenantModules.hrInternalAnyOf,
    ),
    GuardSupportShortcut(
      title: 'Nhiệm vụ Ban Giám hiệu',
      subtitle: 'Theo dõi và cập nhật đầu việc được giao',
      asset: HoaNangKitAssets.moduleLearning,
      tone: StatusTone.success,
      route: StaffTasksPaths.forRole(UserRole.guard),
      requiredModule: TenantModules.reports,
    ),
    GuardSupportShortcut(
      title: 'Thông báo',
      subtitle: 'Xem toàn bộ cảnh báo và tin mới của tài khoản',
      asset: HoaNangKitAssets.moduleMessages,
      tone: StatusTone.warning,
      route: NotificationsPaths.forRole(UserRole.guard),
      requiredModule: TenantModules.notifications,
    ),
  ];
}

/// Cấu hình huy hiệu chức danh và nhắc việc hằng ngày theo vị trí nhân viên hỗ trợ.
class GuardSupportPositionMeta {
  const GuardSupportPositionMeta({
    required this.badgeLabel,
    required this.badgeIcon,
    required this.subtitle,
    required this.iconAsset,
    required this.checklistTitle,
    required this.checklist,
  });

  final String badgeLabel;
  final IconData badgeIcon;
  final String subtitle;
  final String iconAsset;
  final String checklistTitle;
  final List<String> checklist;

  static GuardSupportPositionMeta fromPosition(String position) => switch (position) {
    'nurse' => const GuardSupportPositionMeta(
      badgeLabel: 'Y tế học đường',
      badgeIcon: Icons.medical_services_outlined,
      subtitle: 'Theo dõi ca trực phòng y tế, thông báo sức khỏe, chấm công và bảng lương.',
      iconAsset: HoaNangKitAssets.moduleHealth,
      checklistTitle: 'Nhắc việc phòng Y tế hằng ngày',
      checklist: [
        'Kiểm tra tủ thuốc sơ cứu, nhiệt kế và vật tư y tế đầu ca sáng.',
        'Phối hợp giáo viên khi trẻ có biểu hiện sốt hoặc dị ứng thực phẩm.',
        'Chấm công đầu giờ và cuối giờ đầy đủ để hệ thống tính công tự động.',
      ],
    ),
    'maintenance' => const GuardSupportPositionMeta(
      badgeLabel: 'Kỹ thuật / Bảo trì',
      badgeIcon: Icons.build_outlined,
      subtitle: 'Theo dõi lịch trực điện nước - thiết bị, thông báo sửa chữa, chấm công và lương.',
      iconAsset: HoaNangKitAssets.moduleSettings,
      checklistTitle: 'Nhắc việc kiểm tra an toàn kỹ thuật',
      checklist: [
        'Kiểm tra hệ thống điện, chiếu sáng, điều hòa và nguồn nước đầu ngày.',
        'Theo dõi thông báo nội bộ từ Ban Giám hiệu để xử lý yêu cầu bảo trì tại lớp.',
        'Chấm công ca trực và bàn giao thiết bị cuối ngày.',
      ],
    ),
    'driver' => const GuardSupportPositionMeta(
      badgeLabel: 'Tài xế',
      badgeIcon: Icons.directions_bus_outlined,
      subtitle: 'Xem lịch ca chạy trong ngày, thông báo điều hành, chấm công và phiếu lương.',
      iconAsset: HoaNangKitAssets.moduleSchool,
      checklistTitle: 'Quy tắc an toàn trước & sau mỗi chuyến xe',
      checklist: [
        'Kiểm tra kỹ thuật xe, ghế ngồi và dây an toàn trước giờ xuất phát.',
        'Đối chiếu kỹ toàn bộ hàng ghế cuối xe tuyệt đối không để sót trẻ sau mỗi lượt.',
        'Chấm công đầy đủ và cập nhật thông báo mới từ Ban Giám hiệu.',
      ],
    ),
    _ => const GuardSupportPositionMeta(
      badgeLabel: 'Tạp vụ',
      badgeIcon: Icons.cleaning_services_outlined,
      subtitle: 'Chấm công ca làm, xem lịch trực khu vực, xin nghỉ phép và tra cứu phiếu lương.',
      iconAsset: HoaNangKitAssets.moduleHome,
      checklistTitle: 'Nhắc việc vệ sinh khu vực trong ngày',
      checklist: [
        'Vệ sinh khử khuẩn hành lang, khu vui chơi và nhà vệ sinh trước giờ đón trẻ.',
        'Thu gom rác và lau dọn sạch sẽ sau giờ ăn trưa của các lớp.',
        'Kiểm tra chấm công đầu ca / cuối ca hoặc quét mặt tại thiết bị cổng.',
      ],
    ),
  };
}
