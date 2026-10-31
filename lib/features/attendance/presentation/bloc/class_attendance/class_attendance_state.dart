import 'package:equatable/equatable.dart';
import '../../../../students/domain/entities/student_summary.dart';
import '../../../domain/entities/attendance_draft_item.dart';

/// Trạng thái tải bảng điểm danh lớp theo ngày.
enum ClassAttendanceLoadStatus {
  /// Trạng thái khởi tạo ban đầu.
  initial,

  /// Đang tải danh sách điểm danh ngày của lớp.
  loading,

  /// Đã tải thành công và có danh sách học sinh để điểm danh.
  success,

  /// Lớp chưa có học sinh hoặc chưa có dữ liệu điểm danh.
  empty,

  /// Lỗi khi tải dữ liệu điểm danh lớp.
  failure,
}

/// Trạng thái gửi lưu điểm danh lớp lên máy chủ.
enum ClassAttendanceSubmissionStatus {
  /// Chưa gửi hoặc đang chỉnh sửa trên bảng nháp.
  idle,

  /// Đang gửi yêu cầu lưu điểm danh lên máy chủ (khóa nút bấm).
  submitting,

  /// Đã lưu điểm danh thành công.
  success,

  /// Lưu điểm danh thất bại.
  failure,
}

/// Trạng thái bất biến của [ClassAttendanceBloc].
///
/// Quản lý khóa phạm vi [activeClassroomId], ngày [selectedDate], bộ đếm [requestGeneration]
/// và tách biệt rõ [loadStatus] với [submissionStatus].
final class ClassAttendanceState extends Equatable {
  const ClassAttendanceState({
    this.activeClassroomId = '',
    this.selectedDate = '',
    this.roster = const [],
    this.items = const [],
    this.loadStatus = ClassAttendanceLoadStatus.initial,
    this.submissionStatus = ClassAttendanceSubmissionStatus.idle,
    this.errorMessage,
    this.successMessage,
    this.requestGeneration = 0,
  });

  /// Mã định danh lớp học đang điểm danh.
  final String activeClassroomId;

  /// Ngày điểm danh đang chọn (`YYYY-MM-DD`).
  final String selectedDate;

  /// Danh sách học sinh của lớp dùng để ghép trạng thái điểm danh.
  final List<StudentSummary> roster;

  /// Danh sách nháp điểm danh của từng học sinh trong lớp.
  final List<AttendanceDraftItem> items;

  /// Trạng thái tải dữ liệu màn hình.
  final ClassAttendanceLoadStatus loadStatus;

  /// Trạng thái gửi lưu điểm danh.
  final ClassAttendanceSubmissionStatus submissionStatus;

  /// Thông báo lỗi tiếng Việt (khi tải hoặc khi lưu thất bại).
  final String? errorMessage;

  /// Thông báo xác nhận lưu điểm danh thành công.
  final String? successMessage;

  /// Bộ đếm thế hệ truy vấn chống rò rỉ dữ liệu khi đổi lớp hoặc đổi ngày.
  final int requestGeneration;

  /// Kiểm tra có thể nhấn nút "Lưu điểm danh" hay không.
  bool get canSubmit =>
      items.isNotEmpty &&
      submissionStatus != ClassAttendanceSubmissionStatus.submitting;

  /// Tạo bản sao trạng thái mới với các trường cập nhật.
  ClassAttendanceState copyWith({
    String? activeClassroomId,
    String? selectedDate,
    List<StudentSummary>? roster,
    List<AttendanceDraftItem>? items,
    ClassAttendanceLoadStatus? loadStatus,
    ClassAttendanceSubmissionStatus? submissionStatus,
    String? errorMessage,
    String? successMessage,
    int? requestGeneration,
    bool clearMessages = false,
  }) {
    return ClassAttendanceState(
      activeClassroomId: activeClassroomId ?? this.activeClassroomId,
      selectedDate: selectedDate ?? this.selectedDate,
      roster: roster ?? this.roster,
      items: items ?? this.items,
      loadStatus: loadStatus ?? this.loadStatus,
      submissionStatus: submissionStatus ?? this.submissionStatus,
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearMessages
          ? null
          : (successMessage ?? this.successMessage),
      requestGeneration: requestGeneration ?? this.requestGeneration,
    );
  }

  @override
  List<Object?> get props => [
    activeClassroomId,
    selectedDate,
    roster,
    items,
    loadStatus,
    submissionStatus,
    errorMessage,
    successMessage,
    requestGeneration,
  ];
}
