import '../../domain/entities/teacher_evaluation.dart';

/// Mô hình dữ liệu giải mã JSON của ngữ cảnh và bản ghi Đánh giá Giáo viên (`ParentTeacherEvaluation`).
class TeacherEvaluationModel {
  const TeacherEvaluationModel({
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

  factory TeacherEvaluationModel.fromJson(Map<String, dynamic> json) {
    final criteria = json['criteria'] is Map<String, dynamic>
        ? json['criteria'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return TeacherEvaluationModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      studentId: (json['studentId'] ?? '').toString(),
      teacherId: (json['teacherId'] ?? '').toString(),
      period: (json['period'] ?? '').toString(),
      careRating: (criteria['care'] as num?)?.toInt() ?? 5,
      teachingRating: (criteria['teaching'] as num?)?.toInt() ?? 5,
      communicationRating: (criteria['communication'] as num?)?.toInt() ?? 5,
      overallRating: (json['overallRating'] as num?)?.toInt() ?? 5,
      feedback: (json['feedback'] ?? '').toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  TeacherEvaluationRecord toEntity() {
    return TeacherEvaluationRecord(
      id: id,
      studentId: studentId,
      teacherId: teacherId,
      period: period,
      careRating: careRating,
      teachingRating: teachingRating,
      communicationRating: communicationRating,
      overallRating: overallRating,
      feedback: feedback,
      createdAt: createdAt,
    );
  }

  static EligibleEvaluationTarget parseTarget(Map<String, dynamic> json) {
    return EligibleEvaluationTarget(
      studentId: (json['studentId'] ?? '').toString(),
      studentName: (json['studentName'] ?? '').toString(),
      className: (json['className'] ?? '').toString(),
      teacherId: (json['teacherId'] ?? '').toString(),
      teacherName: (json['teacherName'] ?? 'Giáo viên').toString(),
      currentPeriod: (json['currentPeriod'] ?? '').toString(),
      alreadyEvaluated: json['alreadyEvaluated'] == true,
    );
  }
}
