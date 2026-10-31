import '../entities/class_care_report.dart';
import '../entities/classroom_announcement.dart';
import '../entities/student_daily_report.dart';

/// Hợp đồng kho dữ liệu cho phân hệ Sổ chăm sóc hằng ngày và Thông báo lớp.
///
/// Tuân thủ hợp đồng API nhánh `feature/teacher-student-import` của máy chủ
/// `Loc5783/school-management-api`.
abstract interface class DailyCareRepository {
  /// Lấy danh sách sổ chăm sóc cá nhân của một học sinh (`GET /api/students/:id/daily-reports`).
  Future<List<StudentDailyReport>> getStudentDailyReports(String studentId);

  /// Ghi hoặc cập nhật sổ chăm sóc cá nhân trong ngày (`PUT /api/students/:id/daily-reports`).
  ///
  /// Chỉ dành cho vai trò `teacher` hoặc `admin`; không cho phép ghi ngày tương lai.
  Future<StudentDailyReport> saveStudentDailyReport({
    required String studentId,
    required String reportDate,
    required String activities,
    required String meals,
    required String sleep,
    required String health,
  });

  /// Lấy danh sách báo cáo chăm sóc lớp (`GET /api/class-communication/care-reports`).
  Future<List<ClassCareReport>> getClassCareReports({String? classroomId});

  /// Ghi hoặc cập nhật báo cáo chăm sóc lớp kèm lưu ý riêng từng trẻ
  /// (`PUT /api/class-communication/care-reports`).
  Future<ClassCareReport> saveClassCareReport({
    required String classroomId,
    required String reportDate,
    required String activities,
    required String meals,
    required String sleep,
    required String health,
    List<StudentPrivateNote> studentNotes = const [],
  });

  /// Lấy danh sách thông báo lớp (`GET /api/class-communication/announcements`).
  Future<List<ClassroomAnnouncement>> getClassAnnouncements({
    String? classroomId,
  });

  /// Tạo mới thông báo lớp (`POST /api/class-communication/announcements`).
  ///
  /// Ràng buộc máy chủ: [title] tối đa 160 ký tự, [content] tối đa 2000 ký tự.
  Future<ClassroomAnnouncement> createClassAnnouncement({
    required String classroomId,
    required String title,
    required String content,
  });
}
