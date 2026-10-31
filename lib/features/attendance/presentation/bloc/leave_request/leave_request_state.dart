import 'package:equatable/equatable.dart';
import '../../../domain/entities/student_leave_request.dart';

/// Trạng thái tải danh sách đơn xin nghỉ học.
enum LeaveRequestLoadStatus {
  /// Trạng thái khởi tạo ban đầu.
  initial,

  /// Đang tải danh sách đơn xin nghỉ từ máy chủ.
  loading,

  /// Đã tải thành công và có dữ liệu.
  success,

  /// Danh sách đơn xin nghỉ rỗng.
  empty,

  /// Lỗi khi tải danh sách đơn xin nghỉ.
  failure,
}

/// Trạng thái gửi đơn xin nghỉ học mới.
enum LeaveRequestSubmissionStatus {
  /// Trạng thái ban đầu hoặc đang nhập biểu mẫu.
  initial,

  /// Đang gửi đơn xin nghỉ lên máy chủ (vô hiệu hóa nút gửi).
  submitting,

  /// Gửi đơn xin nghỉ thành công.
  success,

  /// Gửi đơn thất bại do lỗi đầu vào, trùng đơn (`409`) hoặc lỗi kết nối.
  failure,
}

/// Trạng thái bất biến của [LeaveRequestBloc].
///
/// Phục vụ cả màn hình danh sách đơn nghỉ ([LeaveRequestListForm]) và màn hình
/// tạo đơn nghỉ mới ([CreateLeaveRequestForm]), có [requestGeneration] chống rò rỉ dữ liệu.
final class LeaveRequestState extends Equatable {
  const LeaveRequestState({
    this.activeStudentId,
    this.statusFilter,
    this.requests = const [],
    this.loadStatus = LeaveRequestLoadStatus.initial,
    this.startDate = '',
    this.endDate = '',
    this.reason = '',
    this.submissionStatus = LeaveRequestSubmissionStatus.initial,
    this.createdRequest,
    this.errorMessage,
    this.requestGeneration = 0,
  });

  /// Mã học sinh đang được lọc danh sách đơn nghỉ (nếu có).
  final String? activeStudentId;

  /// Bộ lọc trạng thái đơn (`pending`, `approved`, `rejected` hoặc `null`).
  final String? statusFilter;

  /// Danh sách đơn xin nghỉ học hiện tại.
  final List<StudentLeaveRequest> requests;

  /// Trạng thái tải danh sách đơn xin nghỉ.
  final LeaveRequestLoadStatus loadStatus;

  /// Ngày bắt đầu nghỉ trên biểu mẫu tạo đơn (`YYYY-MM-DD`).
  final String startDate;

  /// Ngày kết thúc nghỉ trên biểu mẫu tạo đơn (`YYYY-MM-DD`).
  final String endDate;

  /// Lý do xin nghỉ học trên biểu mẫu tạo đơn.
  final String reason;

  /// Trạng thái gửi biểu mẫu tạo đơn xin nghỉ.
  final LeaveRequestSubmissionStatus submissionStatus;

  /// Đơn xin nghỉ vừa được tạo thành công.
  final StudentLeaveRequest? createdRequest;

  /// Thông báo lỗi tiếng Việt hiển thị cho người dùng.
  final String? errorMessage;

  /// Bộ đếm thế hệ truy vấn giúp bỏ qua kết quả cũ đến muộn.
  final int requestGeneration;

  /// Kiểm tra biểu mẫu tạo đơn nghỉ đã sẵn sàng để nhấn gửi hay chưa.
  bool get canSubmit =>
      startDate.isNotEmpty &&
      endDate.isNotEmpty &&
      reason.trim().isNotEmpty &&
      submissionStatus != LeaveRequestSubmissionStatus.submitting;

  /// Tạo bản sao trạng thái mới với các trường được cập nhật.
  LeaveRequestState copyWith({
    String? activeStudentId,
    String? statusFilter,
    bool clearStatusFilter = false,
    List<StudentLeaveRequest>? requests,
    LeaveRequestLoadStatus? loadStatus,
    String? startDate,
    String? endDate,
    String? reason,
    LeaveRequestSubmissionStatus? submissionStatus,
    StudentLeaveRequest? createdRequest,
    String? errorMessage,
    int? requestGeneration,
    bool clearError = false,
  }) {
    return LeaveRequestState(
      activeStudentId: activeStudentId ?? this.activeStudentId,
      statusFilter: clearStatusFilter
          ? null
          : (statusFilter ?? this.statusFilter),
      requests: requests ?? this.requests,
      loadStatus: loadStatus ?? this.loadStatus,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      reason: reason ?? this.reason,
      submissionStatus: submissionStatus ?? this.submissionStatus,
      createdRequest: createdRequest ?? this.createdRequest,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      requestGeneration: requestGeneration ?? this.requestGeneration,
    );
  }

  @override
  List<Object?> get props => [
    activeStudentId,
    statusFilter,
    requests,
    loadStatus,
    startDate,
    endDate,
    reason,
    submissionStatus,
    createdRequest,
    errorMessage,
    requestGeneration,
  ];
}
