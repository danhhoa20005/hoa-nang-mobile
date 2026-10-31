import 'package:flutter/material.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_action_grid.dart';
import '../../../../shared/widgets/app_hero_card.dart';
import '../../domain/entities/classroom.dart';

/// Thẻ tổng quan lớp học màu Xanh Nước Biển ([AppHeroCard]) kèm lưới Bento 2 cột ([AppActionGrid])
/// tối ưu cho màn hình điện thoại (`ClassroomSummaryCard`).
class ClassroomSummaryCard extends StatelessWidget {
  const ClassroomSummaryCard({
    super.key,
    required this.classroom,
    required this.onViewStudents,
    required this.onTakeAttendance,
    required this.onOpenCareReports,
    required this.onOpenAnnouncements,
    required this.onOpenPickups,
    this.onOpenChat,
    this.onOpenTimekeeping,
    this.onOpenWeeklyMenu,
    this.onOpenStaffHr,
  });

  final Classroom classroom;
  final VoidCallback onViewStudents;
  final VoidCallback onTakeAttendance;
  final VoidCallback onOpenCareReports;
  final VoidCallback onOpenAnnouncements;
  final VoidCallback onOpenPickups;
  final VoidCallback? onOpenChat;
  final VoidCallback? onOpenTimekeeping;
  final VoidCallback? onOpenWeeklyMenu;
  final VoidCallback? onOpenStaffHr;

  @override
  Widget build(BuildContext context) {
    final rawName = classroom.name.trim();
    final displayTitle = rawName.toLowerCase().startsWith('lớp')
        ? rawName
        : 'Lớp $rawName';
    final rawAge = classroom.ageGroup.trim();
    final ageLabel = rawAge.isEmpty
        ? '3-5 tuổi'
        : (rawAge.toLowerCase().contains('tuổi') ? rawAge : '$rawAge tuổi');

    final actions = <AppActionItem>[
      AppActionItem(
        Icons.people_alt_outlined,
        'Danh sách trẻ',
        onViewStudents,
        'Hồ sơ & ghi chú lớp',
      ),
      AppActionItem(
        Icons.menu_book_outlined,
        'Sổ chăm sóc',
        onOpenCareReports,
        'Ăn, ngủ & sức khỏe',
      ),
      AppActionItem(
        Icons.campaign_outlined,
        'Thông báo lớp',
        onOpenAnnouncements,
        'Bản tin phụ huynh',
      ),
      AppActionItem(
        Icons.transfer_within_a_station_rounded,
        'Bàn giao đón trẻ',
        onOpenPickups,
        'Xác nhận người đón',
      ),
      if (onOpenChat != null)
        AppActionItem(
          Icons.chat_bubble_outline_rounded,
          'Nhắn tin phụ huynh',
          onOpenChat!,
          'Trao đổi trực tiếp',
        ),
      if (onOpenWeeklyMenu != null)
        AppActionItem(
          Icons.restaurant_menu_rounded,
          'Thực đơn & Dị ứng',
          onOpenWeeklyMenu!,
          'Khẩu phần dinh dưỡng',
        ),
      if (onOpenTimekeeping != null)
        AppActionItem(
          Icons.access_time_outlined,
          'Chấm công nhân sự',
          onOpenTimekeeping!,
          'Vào ca & điều chỉnh',
        ),
      if (onOpenStaffHr != null)
        AppActionItem(
          Icons.payments_outlined,
          'Nghỉ phép & Lương',
          onOpenStaffHr!,
          'Phiếu lương cá nhân',
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppHeroCard(
          kicker: 'LỚP HỌC PHỤ TRÁCH',
          badgeText: classroom.headcountLabel,
          title: displayTitle,
          subtitle: 'Năm học: ${classroom.schoolYear} · Độ tuổi: $ageLabel',
          primaryActionLabel: 'Điểm danh ngày hôm nay',
          primaryActionIcon: Icons.fact_check_rounded,
          onPrimaryAction: onTakeAttendance,
        ),
        const SizedBox(height: AppSpacing.md),
        AppActionGrid(kicker: 'NGHIỆP VỤ QUẢN LÝ LỚP HỌC', items: actions),
      ],
    );
  }
}
