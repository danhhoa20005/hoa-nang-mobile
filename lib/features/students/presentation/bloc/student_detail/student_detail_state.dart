import 'package:equatable/equatable.dart';
import '../../../domain/entities/student_detail.dart';
import '../../../domain/entities/student_transfer_record.dart';

/// Trạng thái tải hồ sơ chi tiết học sinh.
enum StudentDetailStatus { initial, loading, success, failure }

/// Trạng thái bất biến của `StudentDetailBloc`.
final class StudentDetailState extends Equatable {
  const StudentDetailState({
    this.status = StudentDetailStatus.initial,
    this.activeStudentId,
    this.detail,
    this.transferHistory = const [],
    this.isSavingNote = false,
    this.feedbackMessage,
    this.errorMessage,
  });

  /// Trạng thái tải hồ sơ.
  final StudentDetailStatus status;

  /// Định danh `studentId` đang hiển thị (chống rò rỉ dữ liệu khi đổi học sinh).
  final String? activeStudentId;

  /// Hồ sơ chi tiết học sinh.
  final StudentDetail? detail;

  /// Danh sách lịch sử chuyển lớp của học sinh.
  final List<StudentTransferRecord> transferHistory;

  /// Cờ đang gửi cập nhật ghi chú của Giáo viên.
  final bool isSavingNote;

  /// Thông báo phản hồi khi lưu ghi chú thành công.
  final String? feedbackMessage;

  /// Thông báo lỗi tiếng Việt khi tải hoặc lưu thất bại.
  final String? errorMessage;

  StudentDetailState copyWith({
    StudentDetailStatus? status,
    String? activeStudentId,
    StudentDetail? detail,
    List<StudentTransferRecord>? transferHistory,
    bool? isSavingNote,
    String? feedbackMessage,
    String? errorMessage,
    bool clearDetail = false,
    bool clearFeedback = false,
    bool clearError = false,
  }) {
    return StudentDetailState(
      status: status ?? this.status,
      activeStudentId: activeStudentId ?? this.activeStudentId,
      detail: clearDetail ? null : (detail ?? this.detail),
      transferHistory: transferHistory ?? this.transferHistory,
      isSavingNote: isSavingNote ?? this.isSavingNote,
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    activeStudentId,
    detail,
    transferHistory,
    isSavingNote,
    feedbackMessage,
    errorMessage,
  ];
}
