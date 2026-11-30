import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/care_entities.dart';

/// Sổ chăm sóc lớp & nhật ký riêng của trẻ.
///
/// NOTE: Backend tự giới hạn phạm vi: phụ huynh chỉ nhận lưu ý của con liên
/// kết, giáo viên chỉ ghi cho lớp được giao.
abstract interface class DailyCareRepository {
  /// Tối đa 60 sổ lớp gần nhất (mới nhất trước).
  Future<Result<List<ClassCareReport>>> getClassCareReports(String classroomId, {Cancellation? cancellation});

  /// Lưu (upsert) sổ lớp theo ngày; trả thông điệp server (ví dụ số phụ huynh đã nhận).
  Future<Result<String?>> saveClassCareReport(CareReportDraft draft);

  Future<Result<List<StudentDailyReport>>> getStudentDailyReports(String studentId, {Cancellation? cancellation});

  /// Lưu nhật ký riêng của một trẻ theo ngày.
  Future<Result<String?>> saveStudentDailyReport({
    required String studentId,
    required String dateKey,
    required CareContent content,
  });
}
