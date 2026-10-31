import 'package:equatable/equatable.dart';
import '../../../domain/entities/attendance_record.dart';

/// Trạng thái tải dữ liệu lịch sử điểm danh của học sinh.
enum StudentAttendanceLoadStatus {
  /// Trạng thái khởi tạo ban đầu.
  initial,

  /// Đang tải dữ liệu từ máy chủ.
  loading,

  /// Tải thành công và có ít nhất 1 bản ghi điểm danh.
  success,

  /// Tải thành công nhưng không có bản ghi điểm danh nào trong khoảng ngày đã chọn.
  empty,

  /// Xảy ra lỗi khi tải dữ liệu từ máy chủ.
  failure,
}

/// Trạng thái bất biến của [StudentAttendanceBloc].
///
/// Lưu khóa phạm vi [activeStudentId] và bộ đếm [requestGeneration] theo quy tắc `R06`
/// để chống rò rỉ dữ liệu khi phụ huynh chuyển đổi giữa các con.
final class StudentAttendanceState extends Equatable {
  const StudentAttendanceState({
    this.activeStudentId = '',
    this.startDate,
    this.endDate,
    this.records = const [],
    this.status = StudentAttendanceLoadStatus.initial,
    this.errorMessage,
    this.requestGeneration = 0,
  });

  /// Mã học sinh đang được xem lịch sử điểm danh.
  final String activeStudentId;

  /// Ngày bắt đầu lọc (`YYYY-MM-DD`).
  final String? startDate;

  /// Ngày kết thúc lọc (`YYYY-MM-DD`).
  final String? endDate;

  /// Danh sách bản ghi điểm danh của học sinh hiện tại.
  final List<AttendanceRecord> records;

  /// Trạng thái tải dữ liệu của màn hình.
  final StudentAttendanceLoadStatus status;

  /// Thông báo lỗi tiếng Việt hiển thị khi [status] là [StudentAttendanceLoadStatus.failure].
  final String? errorMessage;

  /// Bộ đếm thế hệ truy vấn giúp loại bỏ phản hồi đến muộn của lần chọn trước.
  final int requestGeneration;

  /// Tổng số buổi có mặt (`present`).
  int get presentCount =>
      records.where((record) => record.status == 'present').length;

  /// Tổng số buổi đi muộn (`late`).
  int get lateCount =>
      records.where((record) => record.status == 'late').length;

  /// Tổng số buổi nghỉ có phép (`absent_permission`).
  int get permissionCount =>
      records.where((record) => record.status == 'absent_permission').length;

  /// Tổng số buổi vắng không phép (`absent`).
  int get absentCount =>
      records.where((record) => record.status == 'absent').length;

  /// Tạo bản sao trạng thái mới với các trường được cập nhật.
  StudentAttendanceState copyWith({
    String? activeStudentId,
    String? startDate,
    String? endDate,
    List<AttendanceRecord>? records,
    StudentAttendanceLoadStatus? status,
    String? errorMessage,
    int? requestGeneration,
    bool clearError = false,
  }) {
    return StudentAttendanceState(
      activeStudentId: activeStudentId ?? this.activeStudentId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      records: records ?? this.records,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      requestGeneration: requestGeneration ?? this.requestGeneration,
    );
  }

  @override
  List<Object?> get props => [
    activeStudentId,
    startDate,
    endDate,
    records,
    status,
    errorMessage,
    requestGeneration,
  ];
}
