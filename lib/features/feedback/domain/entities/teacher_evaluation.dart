import 'package:equatable/equatable.dart';

/// Mục tiêu giáo viên chủ nhiệm đủ điều kiện để Phụ huynh đánh giá trong kỳ (`eligibleTargets`).
class EligibleEvaluationTarget extends Equatable {
  const EligibleEvaluationTarget({
    required this.studentId,
    required this.studentName,
    required this.className,
    required this.teacherId,
    required this.teacherName,
    required this.currentPeriod,
    required this.alreadyEvaluated,
  });

  final String studentId;
  final String studentName;
  final String className;
  final String teacherId;
  final String teacherName;
  final String currentPeriod;
  final bool alreadyEvaluated;

  @override
  List<Object?> get props => [
    studentId,
    studentName,
    className,
    teacherId,
    teacherName,
    currentPeriod,
    alreadyEvaluated,
  ];
}

/// Bản ghi phiếu đánh giá giáo viên chủ nhiệm đã gửi (`ParentTeacherEvaluation`).
class TeacherEvaluationRecord extends Equatable {
  const TeacherEvaluationRecord({
    required this.id,
    required this.studentId,
    required this.teacherId,
    required this.period,
    required this.careRating,
    required this.teachingRating,
    required this.communicationRating,
    required this.overallRating,
    this.feedback = '',
    this.createdAt,
  });

  final String id;
  final String studentId;
  final String teacherId;
  final String period;
  final int careRating;
  final int teachingRating;
  final int communicationRating;
  final int overallRating;
  final String feedback;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
    id,
    studentId,
    teacherId,
    period,
    careRating,
    teachingRating,
    communicationRating,
    overallRating,
    feedback,
    createdAt,
  ];
}

/// Ngữ cảnh kỳ đánh giá giáo viên dành cho Phụ huynh (`GET /api/parent-teacher-evaluations/context`).
class TeacherEvaluationContext extends Equatable {
  const TeacherEvaluationContext({
    required this.currentPeriod,
    required this.eligibleTargets,
    required this.evaluations,
  });

  final String currentPeriod;
  final List<EligibleEvaluationTarget> eligibleTargets;
  final List<TeacherEvaluationRecord> evaluations;

  @override
  List<Object?> get props => [currentPeriod, eligibleTargets, evaluations];
}
