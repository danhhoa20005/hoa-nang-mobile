import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_empty_view.dart';
import '../../../../shared/widgets/app_error_view.dart';
import '../../../../shared/widgets/app_loading_view.dart';
import '../bloc/notification_bloc.dart';
import '../bloc/notification_event.dart';
import '../bloc/notification_state.dart';
import '../widgets/notification_tile.dart';

/// Biểu mẫu hiển thị bộ lọc và danh sách Thông báo cá nhân (`NotificationListForm`).
class NotificationListForm extends StatelessWidget {
  const NotificationListForm({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationBloc, NotificationState>(
      builder: (context, state) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  FilterChip(
                    selected: state.unreadOnly,
                    label: Text('Chưa đọc (${state.unreadCount})'),
                    onSelected: (selected) {
                      context.read<NotificationBloc>().add(
                        NotificationsRequested(unreadOnly: selected),
                      );
                    },
                  ),
                  const Spacer(),
                  if (state.unreadCount > 0)
                    TextButton.icon(
                      onPressed: state.isMarkingAll
                          ? null
                          : () {
                              context.read<NotificationBloc>().add(
                                const AllNotificationsMarkedRead(),
                              );
                            },
                      icon: const Icon(Icons.done_all_rounded, size: 18),
                      label: const Text('Đọc tất cả'),
                    ),
                ],
              ),
            ),
            Expanded(
              child: switch (state.status) {
                NotificationStatus.initial || NotificationStatus.loading =>
                  const AppLoadingView(message: 'Đang tải thông báo...'),
                NotificationStatus.failure => AppErrorView(
                  message:
                      state.errorMessage ??
                      'Không thể tải danh sách thông báo.',
                  onRetry: () {
                    context.read<NotificationBloc>().add(
                      const NotificationsRequested(),
                    );
                  },
                ),
                NotificationStatus.empty => AppEmptyView(
                  title: state.unreadOnly
                      ? 'Bạn đã đọc hết tất cả thông báo.'
                      : 'Chưa có thông báo nào từ nhà trường.',
                  icon: Icons.notifications_none_rounded,
                ),
                NotificationStatus.success => RefreshIndicator(
                  onRefresh: () async {
                    context.read<NotificationBloc>().add(
                      const NotificationsRequested(),
                    );
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: state.notifications.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final item = state.notifications[index];
                      return NotificationTile(
                        notification: item,
                        onTap: () {
                          if (!item.isRead) {
                            context.read<NotificationBloc>().add(
                              NotificationMarkedRead(item.id),
                            );
                          }
                        },
                      );
                    },
                  ),
                ),
              },
            ),
          ],
        );
      },
    );
  }
}
