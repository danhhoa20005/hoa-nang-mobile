import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../bloc/parent_feedback/parent_feedback_bloc.dart';
import '../bloc/parent_feedback/parent_feedback_event.dart';
import '../bloc/parent_feedback/parent_feedback_state.dart';
import '../widgets/parent_feedback_card.dart';

/// Biểu mẫu danh sách góp ý/phản hồi của Phụ huynh (`ParentFeedbackForm`).
class ParentFeedbackForm extends StatelessWidget {
  const ParentFeedbackForm({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  final String studentId;
  final String studentName;

  void _reload(BuildContext context) {
    context.read<ParentFeedbackBloc>().add(
      ParentFeedbacksRequested(studentId: studentId),
    );
  }

  Future<void> _openCreate(BuildContext context) async {
    final created = await Navigator.of(context).pushNamed(
      AppRoutes.createParentFeedback,
      arguments: {'studentId': studentId, 'studentName': studentName},
    );
    if (created == true && context.mounted) {
      _reload(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ParentFeedbackBloc, ParentFeedbackState>(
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
                label: 'Gửi góp ý / phản hồi mới',
                icon: Icons.add_comment_outlined,
                onPressed: () => _openCreate(context),
              ),
            ),
            Expanded(
              child: switch (state.status) {
                ParentFeedbackStatus.initial ||
                ParentFeedbackStatus.loading => const AppLoadingView(
                  message: 'Đang tải danh sách phản hồi...',
                ),
                ParentFeedbackStatus.failure => AppErrorView(
                  message:
                      state.errorMessage ??
                      'Không thể tải danh sách phản hồi của phụ huynh.',
                  onRetry: () => _reload(context),
                ),
                ParentFeedbackStatus.empty => const AppEmptyView(
                  title: 'Chưa có góp ý hoặc phản hồi nào.',
                  subtitle:
                      'Mọi ý kiến đóng góp của phụ huynh đều được gửi trực tiếp tới Ban giám hiệu nhà trường.',
                  icon: Icons.feedback_outlined,
                ),
                ParentFeedbackStatus.success => RefreshIndicator(
                  onRefresh: () async => _reload(context),
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    children: [
                      for (final item in state.feedbacks)
                        ParentFeedbackCard(item: item),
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
