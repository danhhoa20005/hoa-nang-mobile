import 'package:equatable/equatable.dart';
import '../../../domain/entities/student_summary.dart';

/// Trạng thái tải danh sách học sinh.
enum StudentListStatus { initial, loading, success, empty, failure }

/// Trạng thái bất biến của `StudentListBloc`.
final class StudentListState extends Equatable {
  const StudentListState({
    this.status = StudentListStatus.initial,
    this.students = const [],
    this.selectedStudent,
    this.activeClassroomId,
    this.searchQuery = '',
    this.page = 1,
    this.totalPages = 1,
    this.totalCount = 0,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  /// Trạng thái tải danh sách học sinh hiện tại.
  final StudentListStatus status;

  /// Danh sách học sinh đã tải.
  final List<StudentSummary> students;

  /// Học sinh đang được Phụ huynh chọn xem (mặc định là bé đầu tiên trong danh sách).
  final StudentSummary? selectedStudent;

  /// Mã lớp học đang lọc (dành cho Giáo viên; đổi lớp sẽ xóa ngay danh sách cũ).
  final String? activeClassroomId;

  /// Từ khóa tìm kiếm theo tên hoặc mã `HS-YYYY-XXXXXX`.
  final String searchQuery;

  /// Trang hiện tại đã tải.
  final int page;

  /// Tổng số trang từ máy chủ.
  final int totalPages;

  /// Tổng số học sinh khớp bộ lọc.
  final int totalCount;

  /// Cờ đang tải thêm trang tiếp theo.
  final bool isLoadingMore;

  /// Thông báo lỗi tiếng Việt.
  final String? errorMessage;

  bool get hasMore => page < totalPages;

  StudentListState copyWith({
    StudentListStatus? status,
    List<StudentSummary>? students,
    StudentSummary? selectedStudent,
    String? activeClassroomId,
    String? searchQuery,
    int? page,
    int? totalPages,
    int? totalCount,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearSelectedStudent = false,
    bool clearError = false,
  }) {
    return StudentListState(
      status: status ?? this.status,
      students: students ?? this.students,
      selectedStudent: clearSelectedStudent
          ? null
          : (selectedStudent ?? this.selectedStudent),
      activeClassroomId: activeClassroomId ?? this.activeClassroomId,
      searchQuery: searchQuery ?? this.searchQuery,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      totalCount: totalCount ?? this.totalCount,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    students,
    selectedStudent,
    activeClassroomId,
    searchQuery,
    page,
    totalPages,
    totalCount,
    isLoadingMore,
    errorMessage,
  ];
}
