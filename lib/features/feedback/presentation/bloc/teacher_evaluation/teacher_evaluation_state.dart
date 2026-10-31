import 'package:equatable/equatable.dart';
import '../../../domain/entities/teacher_evaluation.dart';

/// Trạng thái tải ngữ cảnh đánh giá giáo viên.
enum TeacherEvaluationStatus { initial, loading, success, empty, failure }

/// Trạng thái bất biến của [TeacherEvaluationBloc].
class TeacherEvaluationState extends Equatable {
  const TeacherEvaluationState({
    this.status = TeacherEvaluationStatus.initial,
    this.activeStudentId = '',
    this.currentPeriod = '',
    this.eligibleTargets = const [],
    this.evaluations = const [],
    this.careRating = 5,
    this.teachingRating = 5,
    this.communicationRating = 5,
    this.overallRating = 5,
    this.requestGeneration = 0,
    this.isSubmitting = false,
    this.actionMessage,
    this.errorMessage,
  });

  /// Trạng thái tải dữ liệu hiện tại.
  final TeacherEvaluationStatus status;

  /// Mã học sinh đang chọn để chống rò rỉ dữ liệu khi đổi con.
  final String activeStudentId;

  /// Mã kỳ đánh giá đang mở hiện tại (nếu có).
  final String currentPeriod;

  /// Danh sách mục tiêu giáo viên chủ nhiệm đủ điều kiện đánh giá.
  final List<EligibleEvaluationTarget> eligibleTargets;

  /// Lịch sử phiếu đánh giá phụ huynh đã gửi.
  final List<TeacherEvaluationRecord> evaluations;

  /// Điểm tiêu chí Chăm sóc trẻ (1–5 sao).
  final int careRating;

  /// Điểm tiêu chí Giảng dạy & Hoạt động (1–5 sao).
  final int teachingRating;

  /// Điểm tiêu chí Giao tiếp với Phụ huynh (1–5 sao).
  final int communicationRating;

  /// Điểm đánh giá tổng thể (1–5 sao).
  final int overallRating;

  /// Bộ đếm thế hệ yêu cầu nhằm loại bỏ kết quả cũ đến muộn.
  final int requestGeneration;

  /// Cờ chặn gửi trùng khi đang gửi phiếu đánh giá.
  final bool isSubmitting;

  /// Thông báo thành công sau khi gửi phiếu đánh giá.
  final String? actionMessage;

  /// Thông báo lỗi tiếng Việt hiển thị trên giao diện.
  final String? errorMessage;

  TeacherEvaluationState copyWith({
    TeacherEvaluationStatus? status,
    String? activeStudentId,
    String? currentPeriod,
    List<EligibleEvaluationTarget>? eligibleTargets,
    List<TeacherEvaluationRecord>? evaluations,
    int? careRating,
    int? teachingRating,
    int? communicationRating,
    int? overallRating,
    int? requestGeneration,
    bool? isSubmitting,
    String? actionMessage,
    String? errorMessage,
    bool clearAction = false,
    bool clearError = false,
  }) {
    return TeacherEvaluationState(
      status: status ?? this.status,
      activeStudentId: activeStudentId ?? this.activeStudentId,
      currentPeriod: currentPeriod ?? this.currentPeriod,
      eligibleTargets: eligibleTargets ?? this.eligibleTargets,
      evaluations: evaluations ?? this.evaluations,
      careRating: careRating ?? this.careRating,
      teachingRating: teachingRating ?? this.teachingRating,
      communicationRating: communicationRating ?? this.communicationRating,
      overallRating: overallRating ?? this.overallRating,
      requestGeneration: requestGeneration ?? this.requestGeneration,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      actionMessage: clearAction ? null : (actionMessage ?? this.actionMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    activeStudentId,
    currentPeriod,
    eligibleTargets,
    evaluations,
    careRating,
    teachingRating,
    communicationRating,
    overallRating,
    requestGeneration,
    isSubmitting,
    actionMessage,
    errorMessage,
  ];
}
