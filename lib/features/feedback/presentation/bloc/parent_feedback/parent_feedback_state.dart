import 'package:equatable/equatable.dart';
import '../../../domain/entities/parent_feedback_item.dart';

/// Trạng thái tải danh sách phản hồi của Phụ huynh.
enum ParentFeedbackStatus { initial, loading, success, empty, failure }

/// Trạng thái bất biến của [ParentFeedbackBloc].
class ParentFeedbackState extends Equatable {
  const ParentFeedbackState({
    this.status = ParentFeedbackStatus.initial,
    this.activeStudentId = '',
    this.feedbacks = const [],
    this.selectedCategory = 'general',
    this.requestGeneration = 0,
    this.isSubmitting = false,
    this.actionMessage,
    this.errorMessage,
  });

  /// Trạng thái tải danh sách phản hồi hiện tại.
  final ParentFeedbackStatus status;

  /// Mã học sinh đang chọn để chống rò rỉ dữ liệu khi đổi con.
  final String activeStudentId;

  /// Danh sách các phản hồi đã gửi.
  final List<ParentFeedbackItem> feedbacks;

  /// Nhóm phản hồi đang được chọn trên biểu mẫu tạo mới.
  final String selectedCategory;

  /// Bộ đếm thế hệ yêu cầu nhằm hủy phản hồi cũ đến muộn.
  final int requestGeneration;

  /// Cờ chặn gửi trùng khi đang gửi phản hồi lên máy chủ.
  final bool isSubmitting;

  /// Thông báo thành công sau khi gửi phản hồi.
  final String? actionMessage;

  /// Thông báo lỗi tiếng Việt hiển thị cho phụ huynh.
  final String? errorMessage;

  ParentFeedbackState copyWith({
    ParentFeedbackStatus? status,
    String? activeStudentId,
    List<ParentFeedbackItem>? feedbacks,
    String? selectedCategory,
    int? requestGeneration,
    bool? isSubmitting,
    String? actionMessage,
    String? errorMessage,
    bool clearAction = false,
    bool clearError = false,
  }) {
    return ParentFeedbackState(
      status: status ?? this.status,
      activeStudentId: activeStudentId ?? this.activeStudentId,
      feedbacks: feedbacks ?? this.feedbacks,
      selectedCategory: selectedCategory ?? this.selectedCategory,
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
    feedbacks,
    selectedCategory,
    requestGeneration,
    isSubmitting,
    actionMessage,
    errorMessage,
  ];
}
