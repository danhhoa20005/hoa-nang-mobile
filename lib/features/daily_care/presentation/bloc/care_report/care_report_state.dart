import 'package:equatable/equatable.dart';
import '../../../domain/entities/class_care_report.dart';
import '../../../domain/entities/student_daily_report.dart';

/// Trạng thái tải danh sách sổ chăm sóc theo chuẩn 6 trạng thái màn hình (R11).
enum CareReportLoadStatus { initial, loading, success, empty, failure }

/// Trạng thái gửi biểu mẫu lưu sổ chăm sóc của giáo viên.
enum CareReportSubmissionStatus { initial, submitting, success, failure }

/// Trạng thái bất biến của [CareReportBloc].
final class CareReportState extends Equatable {
  const CareReportState({
    this.loadStatus = CareReportLoadStatus.initial,
    this.submissionStatus = CareReportSubmissionStatus.initial,
    this.activeStudentId,
    this.activeClassroomId,
    this.requestGeneration = 0,
    this.studentReports = const [],
    this.classReports = const [],
    this.reportDate = '',
    this.activities = '',
    this.meals = '',
    this.sleep = '',
    this.health = '',
    this.studentNotes = const [],
    this.errorMessage,
  });

  /// Trạng thái tải danh sách sổ chăm sóc.
  final CareReportLoadStatus loadStatus;

  /// Trạng thái tiến trình lưu báo cáo chăm sóc.
  final CareReportSubmissionStatus submissionStatus;

  /// Định danh học sinh đang được chọn (chống rò rỉ dữ liệu khi đổi con).
  final String? activeStudentId;

  /// Định danh lớp học đang được chọn (chống rò rỉ dữ liệu khi đổi lớp).
  final String? activeClassroomId;

  /// Bộ đếm thế hệ truy vấn để bỏ qua phản hồi của yêu cầu cũ đến muộn (R06).
  final int requestGeneration;

  /// Danh sách báo cáo chăm sóc cá nhân của học sinh đang chọn.
  final List<StudentDailyReport> studentReports;

  /// Danh sách báo cáo chăm sóc chung của lớp đang chọn.
  final List<ClassCareReport> classReports;

  /// Ngày báo cáo trên biểu mẫu (`YYYY-MM-DD`).
  final String reportDate;

  /// Nội dung nhận xét hoạt động trên biểu mẫu.
  final String activities;

  /// Nội dung nhận xét bữa ăn trên biểu mẫu.
  final String meals;

  /// Nội dung nhận xét giấc ngủ trên biểu mẫu.
  final String sleep;

  /// Nội dung nhận xét sức khỏe trên biểu mẫu.
  final String health;

  /// Danh sách lưu ý riêng cho từng học sinh khi ghi sổ lớp.
  final List<StudentPrivateNote> studentNotes;

  /// Thông báo lỗi tiếng Việt hiển thị cho người dùng.
  final String? errorMessage;

  /// Kiểm tra biểu mẫu đang ở chế độ ghi sổ cá nhân hay sổ lớp.
  bool get isPersonalMode =>
      activeStudentId != null && activeStudentId!.trim().isNotEmpty;

  /// Kiểm tra biểu mẫu đã đủ điều kiện cơ bản để nhấn nút Lưu.
  bool get canSubmit =>
      reportDate.trim().isNotEmpty &&
      activities.trim().isNotEmpty &&
      meals.trim().isNotEmpty &&
      sleep.trim().isNotEmpty &&
      health.trim().isNotEmpty &&
      submissionStatus != CareReportSubmissionStatus.submitting;

  /// Tạo bản sao trạng thái mới với các trường được cập nhật.
  CareReportState copyWith({
    CareReportLoadStatus? loadStatus,
    CareReportSubmissionStatus? submissionStatus,
    String? activeStudentId,
    String? activeClassroomId,
    int? requestGeneration,
    List<StudentDailyReport>? studentReports,
    List<ClassCareReport>? classReports,
    String? reportDate,
    String? activities,
    String? meals,
    String? sleep,
    String? health,
    List<StudentPrivateNote>? studentNotes,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CareReportState(
      loadStatus: loadStatus ?? this.loadStatus,
      submissionStatus: submissionStatus ?? this.submissionStatus,
      activeStudentId: activeStudentId ?? this.activeStudentId,
      activeClassroomId: activeClassroomId ?? this.activeClassroomId,
      requestGeneration: requestGeneration ?? this.requestGeneration,
      studentReports: studentReports ?? this.studentReports,
      classReports: classReports ?? this.classReports,
      reportDate: reportDate ?? this.reportDate,
      activities: activities ?? this.activities,
      meals: meals ?? this.meals,
      sleep: sleep ?? this.sleep,
      health: health ?? this.health,
      studentNotes: studentNotes ?? this.studentNotes,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    loadStatus,
    submissionStatus,
    activeStudentId,
    activeClassroomId,
    requestGeneration,
    studentReports,
    classReports,
    reportDate,
    activities,
    meals,
    sleep,
    health,
    studentNotes,
    errorMessage,
  ];
}
