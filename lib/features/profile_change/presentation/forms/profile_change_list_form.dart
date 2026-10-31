import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../bloc/profile_change_bloc.dart';
import '../bloc/profile_change_event.dart';
import '../bloc/profile_change_state.dart';
import '../widgets/profile_change_request_card.dart';

/// Biểu mẫu danh sách yêu cầu chỉnh sửa hồ sơ học sinh (`ProfileChangeListForm`).
class ProfileChangeListForm extends StatelessWidget {
  const ProfileChangeListForm({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  final String studentId;
  final String studentName;

  void _reload(BuildContext context) {
    context.read<ProfileChangeBloc>().add(
      ProfileChangeRequestsRequested(studentId: studentId),
    );
  }

  Future<void> _openCreate(BuildContext context) async {
    final created = await Navigator.of(context).pushNamed(
      AppRoutes.createProfileChange,
      arguments: {'studentId': studentId, 'studentName': studentName},
    );
    if (created == true && context.mounted) {
      _reload(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileChangeBloc, ProfileChangeState>(
      builder: (context, state) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                0,
              ),
              child: AppPrimaryButton(
                label: 'Tạo yêu cầu cập nhật hồ sơ mới',
                icon: Icons.add_circle_outline_rounded,
                onPressed: () => _openCreate(context),
              ),
            ),
            Expanded(
              child: switch (state.status) {
                ProfileChangeStatus.initial ||
                ProfileChangeStatus.loading => const AppLoadingView(
                  message: 'Đang tải danh sách yêu cầu cập nhật...',
                ),
                ProfileChangeStatus.failure => AppErrorView(
                  message:
                      state.errorMessage ??
                      'Không thể tải danh sách yêu cầu cập nhật hồ sơ.',
                  onRetry: () => _reload(context),
                ),
                ProfileChangeStatus.empty => const AppEmptyView(
                  title: 'Chưa có yêu cầu cập nhật hồ sơ nào.',
                  subtitle:
                      'Phụ huynh có thể gửi yêu cầu chỉnh sửa địa chỉ, dị ứng, bệnh lý hoặc số điện thoại khẩn cấp để nhà trường phê duyệt.',
                  icon: Icons.assignment_outlined,
                ),
                ProfileChangeStatus.success => RefreshIndicator(
                  onRefresh: () async => _reload(context),
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    children: [
                      for (final item in state.requests)
                        ProfileChangeRequestCard(request: item),
                    ],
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
