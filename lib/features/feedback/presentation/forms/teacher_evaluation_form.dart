import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../domain/entities/teacher_evaluation.dart';
import '../bloc/teacher_evaluation/teacher_evaluation_bloc.dart';
import '../bloc/teacher_evaluation/teacher_evaluation_event.dart';
import '../bloc/teacher_evaluation/teacher_evaluation_state.dart';
import '../widgets/teacher_evaluation_history_card.dart';
import '../widgets/teacher_evaluation_target_card.dart';

/// Biểu mẫu đánh giá giáo viên chủ nhiệm theo kỳ (`TeacherEvaluationForm`).
class TeacherEvaluationForm extends StatefulWidget {
  const TeacherEvaluationForm({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  final String studentId;
  final String studentName;

  @override
  State<TeacherEvaluationForm> createState() => _TeacherEvaluationFormState();
}

class _TeacherEvaluationFormState extends State<TeacherEvaluationForm> {
  final _feedbackCtrl = TextEditingController();

  @override
  void dispose() {
    _feedbackCtrl.dispose();
    super.dispose();
  }

  void _reload() {
    context.read<TeacherEvaluationBloc>().add(
      TeacherEvaluationContextRequested(studentId: widget.studentId),
    );
  }

  Future<void> _submit(EligibleEvaluationTarget target) async {
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: 'Gửi phiếu đánh giá giáo viên',
      message:
          'Phiếu đánh giá cô/thầy ${target.teacherName} kỳ ${target.currentPeriod} sẽ được ghi nhận vào hệ thống. Bạn có chắc chắn muốn gửi?',
      confirmLabel: 'Gửi đánh giá',
    );
    if (!confirmed || !mounted) return;

    context.read<TeacherEvaluationBloc>().add(
      TeacherEvaluationSubmitted(
        studentId: target.studentId,
        teacherId: target.teacherId,
        period: target.currentPeriod,
        feedback: _feedbackCtrl.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TeacherEvaluationBloc, TeacherEvaluationState>(
      listenWhen: (prev, curr) =>
          prev.actionMessage != curr.actionMessage ||
          prev.errorMessage != curr.errorMessage,
      listener: (context, state) {
        final msg = state.actionMessage ?? state.errorMessage;
        if (msg != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(msg)));
          if (state.actionMessage != null) {
            _feedbackCtrl.clear();
          }
        }
      },
      builder: (context, state) {
        return switch (state.status) {
          TeacherEvaluationStatus.initial ||
          TeacherEvaluationStatus.loading => const AppLoadingView(
            message: 'Đang tải thông tin kỳ đánh giá giáo viên...',
          ),
          TeacherEvaluationStatus.failure => AppErrorView(
            message:
                state.errorMessage ??
                'Không thể tải thông tin đánh giá giáo viên.',
            onRetry: _reload,
          ),
          TeacherEvaluationStatus.empty => AppEmptyView(
            title: 'Chưa có đợt đánh giá giáo viên nào đang mở.',
            subtitle:
                'Khi nhà trường mở kỳ lấy ý kiến đánh giá giáo viên chủ nhiệm, phụ huynh có thể thực hiện ngay tại đây.',
            icon: Icons.stars_outlined,
            actionLabel: 'Kiểm tra lại',
            onAction: _reload,
          ),
          TeacherEvaluationStatus.success => RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                for (final target in state.eligibleTargets)
                  TeacherEvaluationTargetCard(
                    target: target,
                    careRating: state.careRating,
                    teachingRating: state.teachingRating,
                    communicationRating: state.communicationRating,
                    overallRating: state.overallRating,
                    feedbackController: _feedbackCtrl,
                    isSubmitting: state.isSubmitting,
                    onCriterionChanged: (criterion, rating) {
                      context.read<TeacherEvaluationBloc>().add(
                        TeacherEvaluationRatingChanged(
                          criterion: criterion,
                          rating: rating,
                        ),
                      );
                    },
                    onSubmit: () => _submit(target),
                  ),
                if (state.evaluations.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    child: Text(
                      'Phiếu đánh giá đã gửi (${state.evaluations.length})',
                      style: AppTextStyles.titleMedium,
                    ),
                  ),
                  for (final record in state.evaluations)
                    TeacherEvaluationHistoryCard(record: record),
                ],
              ],
            ),
          ),
        };
      },
    );
  }
}
