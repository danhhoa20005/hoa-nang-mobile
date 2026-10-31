import 'package:flutter/material.dart';
import '../../core/theme/app_spacing.dart';
import '../../features/students/domain/entities/student_summary.dart';
import '../../shared/widgets/app_action_grid.dart';
import '../router/app_routes.dart';

/// Lưới 2 cột (Mobile Bento Grid) các chức năng chính dành cho Phụ huynh theo đúng bé [student]
/// đang chọn, sử dụng [AppActionGrid] để chữ không bao giờ bị ép rớt dòng trên điện thoại.
class ParentDashboardActionGrid extends StatelessWidget {
  const ParentDashboardActionGrid({super.key, required this.student});

  final StudentSummary student;

  void _goStudent(
    BuildContext context,
    String route, [
    Map<String, dynamic> extra = const {},
  ]) {
    Navigator.of(context).pushNamed(
      route,
      arguments: {
        'studentId': student.id,
        'studentName': student.fullName,
        ...extra,
      },
    );
  }

  void _goClass(
    BuildContext context,
    String route, [
    Map<String, dynamic> extra = const {},
  ]) {
    Navigator.of(context).pushNamed(
      route,
      arguments: {
        'classroomId': student.classroomId,
        'className': student.className,
        ...extra,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final careArgs = {
      'classroomId': student.classroomId,
      'className': student.className,
      'canEdit': false,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppActionGrid(
          kicker: 'CHĂM SÓC & THEO DÕI HẰNG NGÀY',
          items: [
            AppActionItem(
              Icons.badge_outlined,
              'Hồ sơ của bé',
              () => _goStudent(context, AppRoutes.studentDetail, {
                'canEditTeacherNote': false,
              }),
              'Dị ứng, y tế & người đón',
            ),
            AppActionItem(
              Icons.event_available_outlined,
              'Điểm danh',
              () => _goStudent(context, AppRoutes.studentAttendance),
              'Chuyên cần theo ngày',
            ),
            AppActionItem(
              Icons.favorite_border_rounded,
              'Sổ chăm sóc',
              () => _goStudent(context, AppRoutes.dailyCare, careArgs),
              'Ăn, ngủ & sức khỏe',
            ),
            AppActionItem(
              Icons.restaurant_menu_rounded,
              'Thực đơn tuần',
              () => _goClass(context, AppRoutes.weeklyMenu, {
                'includeDietaryAlerts': false,
              }),
              'Khẩu phần dinh dưỡng',
            ),
            AppActionItem(
              Icons.note_add_outlined,
              'Đơn xin nghỉ',
              () => _goStudent(context, AppRoutes.leaveRequestList),
              'Gửi & theo dõi nghỉ phép',
            ),
            AppActionItem(
              Icons.directions_car_filled_outlined,
              'Lịch đón trẻ',
              () => _goStudent(context, AppRoutes.pickupList, {
                'canConfirm': false,
              }),
              'Đăng ký người đón hợp lệ',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        AppActionGrid(
          kicker: 'TƯƠNG TÁC & HỒ SƠ NHÀ TRƯỜNG',
          items: [
            AppActionItem(
              Icons.receipt_long_outlined,
              'Học phí',
              () => _goStudent(context, AppRoutes.studentTuition),
              'Phải thu, đã thu & công nợ',
            ),
            AppActionItem(
              Icons.campaign_outlined,
              'Thông báo lớp',
              () => _goClass(context, AppRoutes.classAnnouncements, {
                'canCreate': false,
              }),
              'Bản tin từ giáo viên lớp',
            ),
            AppActionItem(
              Icons.chat_bubble_outline_rounded,
              'Nhắn tin GV',
              () => Navigator.of(context).pushNamed(AppRoutes.chatList),
              'Trao đổi trực tiếp GVCN',
            ),
            AppActionItem(
              Icons.edit_note_rounded,
              'Sửa hồ sơ con',
              () => _goStudent(context, AppRoutes.profileChangeList),
              'Cập nhật địa chỉ & y tế',
            ),
            AppActionItem(
              Icons.rate_review_outlined,
              'Góp ý trường',
              () => _goStudent(context, AppRoutes.parentFeedback),
              'Phản hồi tới Ban giám hiệu',
            ),
            AppActionItem(
              Icons.stars_outlined,
              'Đánh giá GV',
              () => _goStudent(context, AppRoutes.teacherEvaluation),
              'Khảo sát định kỳ GVCN',
            ),
          ],
        ),
      ],
    );
  }
}
