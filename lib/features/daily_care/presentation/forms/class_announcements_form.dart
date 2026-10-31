import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_empty_view.dart';
import '../../../../shared/widgets/app_error_view.dart';
import '../../../../shared/widgets/app_loading_view.dart';
import '../bloc/class_announcement/class_announcement_bloc.dart';
import '../bloc/class_announcement/class_announcement_event.dart';
import '../bloc/class_announcement/class_announcement_state.dart';
import '../widgets/announcement_item_card.dart';

/// Biểu mẫu hiển thị danh sách Thông báo lớp học cho Phụ huynh và Giáo viên.
class ClassAnnouncementsForm extends StatelessWidget {
  const ClassAnnouncementsForm({
    super.key,
    this.classroomId,
    this.className,
    this.canCreate = false,
  });

  final String? classroomId;
  final String? className;
  final bool canCreate;

  Future<void> _openCreateAnnouncement(BuildContext context) async {
    final activeClassroomId = classroomId ?? '';
    if (activeClassroomId.trim().isEmpty) return;

    final created = await Navigator.of(context).pushNamed(
      AppRoutes.createAnnouncement,
      arguments: {
        'classroomId': activeClassroomId,
        'className': className ?? 'Lớp học',
      },
    );
    if (created == true && context.mounted) {
      context.read<ClassAnnouncementBloc>().add(
        ClassAnnouncementsRequested(classroomId: classroomId),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canCreate && (classroomId ?? '').trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              0,
            ),
            child: ElevatedButton.icon(
              onPressed: () => _openCreateAnnouncement(context),
              icon: const Icon(Icons.add_alert_outlined),
              label: const Text('Tạo thông báo lớp mới'),
            ),
          ),
        Expanded(
          child: BlocBuilder<ClassAnnouncementBloc, ClassAnnouncementState>(
            builder: (context, state) {
              if (state.loadStatus == ClassAnnouncementLoadStatus.initial ||
                  state.loadStatus == ClassAnnouncementLoadStatus.loading) {
                return const AppLoadingView(
                  message: 'Đang tải thông báo lớp...',
                );
              }

              if (state.loadStatus == ClassAnnouncementLoadStatus.failure) {
                return AppErrorView(
                  message:
                      state.errorMessage ??
                      'Không thể tải danh sách thông báo lớp.',
                  onRetry: () => context.read<ClassAnnouncementBloc>().add(
                    ClassAnnouncementsRequested(classroomId: classroomId),
                  ),
                );
              }

              if (state.loadStatus == ClassAnnouncementLoadStatus.empty) {
                return AppEmptyView(
                  title: 'Chưa có thông báo lớp nào',
                  subtitle:
                      'Các thông báo và dặn dò từ giáo viên của lớp sẽ xuất hiện tại đây.',
                  icon: Icons.campaign_outlined,
                  actionLabel: 'Làm mới',
                  onAction: () => context.read<ClassAnnouncementBloc>().add(
                    ClassAnnouncementsRequested(classroomId: classroomId),
                  ),
                );
              }

              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async {
                  context.read<ClassAnnouncementBloc>().add(
                    ClassAnnouncementsRequested(classroomId: classroomId),
                  );
                },
                child: ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: state.announcements.length,
                  itemBuilder: (context, index) {
                    return AnnouncementItemCard(
                      announcement: state.announcements[index],
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
