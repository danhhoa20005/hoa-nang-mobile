import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/features/feedback/domain/entities/parent_feedback_item.dart';
import 'package:hoa_nang_mobile/features/feedback/domain/entities/teacher_evaluation.dart';
import 'package:hoa_nang_mobile/features/feedback/domain/repositories/feedback_repository.dart';
import 'package:hoa_nang_mobile/features/feedback/domain/usecases/create_parent_feedback_usecase.dart';
import 'package:hoa_nang_mobile/features/feedback/domain/usecases/create_teacher_evaluation_usecase.dart';
import 'package:hoa_nang_mobile/features/feedback/domain/usecases/get_evaluation_context_usecase.dart';
import 'package:hoa_nang_mobile/features/feedback/domain/usecases/get_parent_feedbacks_usecase.dart';
import 'package:hoa_nang_mobile/features/feedback/presentation/bloc/parent_feedback/parent_feedback_bloc.dart';
import 'package:hoa_nang_mobile/features/feedback/presentation/bloc/parent_feedback/parent_feedback_event.dart';
import 'package:hoa_nang_mobile/features/feedback/presentation/bloc/parent_feedback/parent_feedback_state.dart';
import 'package:hoa_nang_mobile/features/feedback/presentation/bloc/teacher_evaluation/teacher_evaluation_bloc.dart';
import 'package:hoa_nang_mobile/features/feedback/presentation/bloc/teacher_evaluation/teacher_evaluation_event.dart';
import 'package:hoa_nang_mobile/features/feedback/presentation/bloc/teacher_evaluation/teacher_evaluation_state.dart';

class _FakeFeedbackRepository implements FeedbackRepository {
  @override
  Future<List<ParentFeedbackItem>> getParentFeedbacks({
    String? studentId,
    String? status,
  }) async {
    return [
      ParentFeedbackItem(
        id: 'fb_1',
        studentId: studentId ?? 'stu_1',
        studentName: 'Bé Minh An',
        className: 'Mầm 1',
        category: 'health',
        subject: 'Thực đơn bữa phụ',
        message: 'Đề xuất bổ sung thêm sữa chua vào bữa chiều cho các bé.',
        status: 'responded',
        response: 'Nhà trường đã tiếp nhận và điều chỉnh thực đơn tuần tới.',
      ),
    ];
  }

  @override
  Future<ParentFeedbackItem> createParentFeedback({
    required String studentId,
    required String category,
    required String subject,
    required String message,
  }) async {
    return ParentFeedbackItem(
      id: 'fb_2',
      studentId: studentId,
      studentName: 'Bé Minh An',
      className: 'Mầm 1',
      category: category,
      subject: subject,
      message: message,
      status: 'pending',
    );
  }

  @override
  Future<TeacherEvaluationContext> getEvaluationContext({
    String? studentId,
    String? period,
  }) async {
    return const TeacherEvaluationContext(
      currentPeriod: 'HK1-2026',
      eligibleTargets: [
        EligibleEvaluationTarget(
          studentId: 'stu_1',
          studentName: 'Bé Minh An',
          className: 'Mầm 1',
          teacherId: 'teacher_1',
          teacherName: 'Cô Nguyễn Thị Lan',
          currentPeriod: 'HK1-2026',
          alreadyEvaluated: false,
        ),
      ],
      evaluations: [],
    );
  }

  @override
  Future<TeacherEvaluationRecord> createTeacherEvaluation({
    required String studentId,
    required String teacherId,
    required String period,
    required int careRating,
    required int teachingRating,
    required int communicationRating,
    required int overallRating,
    String feedback = '',
  }) async {
    return TeacherEvaluationRecord(
      id: 'eval_1',
      studentId: studentId,
      teacherId: teacherId,
      period: period,
      careRating: careRating,
      teachingRating: teachingRating,
      communicationRating: communicationRating,
      overallRating: overallRating,
      feedback: feedback,
    );
  }
}

void main() {
  late _FakeFeedbackRepository repository;

  setUp(() {
    repository = _FakeFeedbackRepository();
  });

  group('ParentFeedbackBloc & TeacherEvaluationBloc (P1-03)', () {
    blocTest<ParentFeedbackBloc, ParentFeedbackState>(
      'tải danh sách góp ý và gửi góp ý mới thành công',
      build: () => ParentFeedbackBloc(
        getFeedbacksUseCase: GetParentFeedbacksUseCase(repository),
        createFeedbackUseCase: CreateParentFeedbackUseCase(repository),
      ),
      act: (bloc) async {
        bloc.add(const ParentFeedbacksRequested(studentId: 'stu_1'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const ParentFeedbackSubmitted(
            studentId: 'stu_1',
            subject: 'Góp ý hoạt động ngoại khóa',
            message: 'Mong nhà trường tổ chức thêm buổi dã ngoại cuối tháng.',
          ),
        );
      },
      expect: () => [
        isA<ParentFeedbackState>().having(
          (s) => s.status,
          'status',
          ParentFeedbackStatus.loading,
        ),
        isA<ParentFeedbackState>()
            .having((s) => s.status, 'status', ParentFeedbackStatus.success)
            .having((s) => s.feedbacks.length, 'feedbacks.length', 1),
        isA<ParentFeedbackState>().having(
          (s) => s.isSubmitting,
          'isSubmitting',
          true,
        ),
        isA<ParentFeedbackState>()
            .having((s) => s.isSubmitting, 'isSubmitting', false)
            .having((s) => s.feedbacks.length, 'feedbacks.length', 2),
      ],
    );

    blocTest<TeacherEvaluationBloc, TeacherEvaluationState>(
      'tải ngữ cảnh đánh giá giáo viên và gửi phiếu đánh giá 5 sao',
      build: () => TeacherEvaluationBloc(
        getContextUseCase: GetEvaluationContextUseCase(repository),
        createEvaluationUseCase: CreateTeacherEvaluationUseCase(repository),
      ),
      act: (bloc) async {
        bloc.add(const TeacherEvaluationContextRequested(studentId: 'stu_1'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const TeacherEvaluationSubmitted(
            studentId: 'stu_1',
            teacherId: 'teacher_1',
            period: 'HK1-2026',
            feedback: 'Cô giáo rất tận tâm và yêu thương trẻ.',
          ),
        );
      },
      expect: () => [
        isA<TeacherEvaluationState>().having(
          (s) => s.status,
          'status',
          TeacherEvaluationStatus.loading,
        ),
        isA<TeacherEvaluationState>()
            .having((s) => s.status, 'status', TeacherEvaluationStatus.success)
            .having((s) => s.eligibleTargets.length, 'targets.length', 1),
        isA<TeacherEvaluationState>().having(
          (s) => s.isSubmitting,
          'isSubmitting',
          true,
        ),
        isA<TeacherEvaluationState>()
            .having((s) => s.isSubmitting, 'isSubmitting', false)
            .having((s) => s.evaluations.length, 'evaluations.length', 1)
            .having(
              (s) => s.eligibleTargets.first.alreadyEvaluated,
              'alreadyEvaluated',
              true,
            ),
      ],
    );
  });
}
