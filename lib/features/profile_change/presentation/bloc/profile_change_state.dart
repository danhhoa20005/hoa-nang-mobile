import 'package:equatable/equatable.dart';
import '../../domain/entities/profile_change_request.dart';

/// Trạng thái tải danh sách yêu cầu cập nhật hồ sơ.
enum ProfileChangeStatus { initial, loading, success, empty, failure }

/// Trạng thái bất biến của [ProfileChangeBloc].
class ProfileChangeState extends Equatable {
  const ProfileChangeState({
    this.status = ProfileChangeStatus.initial,
    this.activeStudentId = '',
    this.requests = const [],
    this.requestGeneration = 0,
    this.isSubmitting = false,
    this.actionMessage,
    this.errorMessage,
  });

  /// Trạng thái tải danh sách hiện tại.
  final ProfileChangeStatus status;

  /// Mã học sinh đang xem để chống rò rỉ dữ liệu khi đổi con.
  final String activeStudentId;

  /// Danh sách yêu cầu chỉnh sửa hồ sơ đã gửi.
  final List<ProfileChangeRequest> requests;

  /// Bộ đếm thế hệ yêu cầu nhằm loại bỏ phản hồi cũ đến muộn.
  final int requestGeneration;

  /// Cờ chặn gửi trùng khi đang gửi yêu cầu mới.
  final bool isSubmitting;

  /// Thông báo thành công sau khi gửi yêu cầu duyệt hồ sơ.
  final String? actionMessage;

  /// Thông báo lỗi tiếng Việt hiển thị cho phụ huynh.
  final String? errorMessage;

  ProfileChangeState copyWith({
    ProfileChangeStatus? status,
    String? activeStudentId,
    List<ProfileChangeRequest>? requests,
    int? requestGeneration,
    bool? isSubmitting,
    String? actionMessage,
    String? errorMessage,
    bool clearAction = false,
    bool clearError = false,
  }) {
    return ProfileChangeState(
      status: status ?? this.status,
      activeStudentId: activeStudentId ?? this.activeStudentId,
      requests: requests ?? this.requests,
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
    requests,
    requestGeneration,
    isSubmitting,
    actionMessage,
    errorMessage,
  ];
}
