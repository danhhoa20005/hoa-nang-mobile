import 'package:equatable/equatable.dart';
import '../entities/parent_feedback_item.dart';
import '../repositories/feedback_repository.dart';

/// Tham số truy vấn [GetParentFeedbacksUseCase].
class GetParentFeedbacksParams extends Equatable {
  const GetParentFeedbacksParams({this.studentId, this.status});

  final String? studentId;
  final String? status;

  @override
  List<Object?> get props => [studentId, status];
}

/// Tác vụ nghiệp vụ: Tải danh sách phản hồi của Phụ huynh (`GET /api/parent-feedback`).
class GetParentFeedbacksUseCase {
  const GetParentFeedbacksUseCase(this._repository);

  final FeedbackRepository _repository;

  Future<List<ParentFeedbackItem>> call([
    GetParentFeedbacksParams params = const GetParentFeedbacksParams(),
  ]) {
    return _repository.getParentFeedbacks(
      studentId: params.studentId,
      status: params.status,
    );
  }
}
