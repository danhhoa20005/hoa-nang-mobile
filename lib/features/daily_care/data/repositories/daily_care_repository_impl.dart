import '../../domain/entities/class_care_report.dart';
import '../../domain/entities/classroom_announcement.dart';
import '../../domain/entities/student_daily_report.dart';
import '../../domain/repositories/daily_care_repository.dart';
import '../datasources/daily_care_remote_data_source.dart';

/// Triển khai kho dữ liệu [DailyCareRepository] kết nối qua [DailyCareRemoteDataSource].
class DailyCareRepositoryImpl implements DailyCareRepository {
  const DailyCareRepositoryImpl({required this.remoteDataSource});

  final DailyCareRemoteDataSource remoteDataSource;

  @override
  Future<List<StudentDailyReport>> getStudentDailyReports(
    String studentId,
  ) async {
    final models = await remoteDataSource.getStudentDailyReports(studentId);
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<StudentDailyReport> saveStudentDailyReport({
    required String studentId,
    required String reportDate,
    required String activities,
    required String meals,
    required String sleep,
    required String health,
  }) async {
    final model = await remoteDataSource.saveStudentDailyReport(
      studentId: studentId,
      reportDate: reportDate,
      activities: activities,
      meals: meals,
      sleep: sleep,
      health: health,
    );
    return model.toEntity();
  }

  @override
  Future<List<ClassCareReport>> getClassCareReports({
    String? classroomId,
  }) async {
    final models = await remoteDataSource.getClassCareReports(
      classroomId: classroomId,
    );
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<ClassCareReport> saveClassCareReport({
    required String classroomId,
    required String reportDate,
    required String activities,
    required String meals,
    required String sleep,
    required String health,
    List<StudentPrivateNote> studentNotes = const [],
  }) async {
    final model = await remoteDataSource.saveClassCareReport(
      classroomId: classroomId,
      reportDate: reportDate,
      activities: activities,
      meals: meals,
      sleep: sleep,
      health: health,
      studentNotes: studentNotes,
    );
    return model.toEntity();
  }

  @override
  Future<List<ClassroomAnnouncement>> getClassAnnouncements({
    String? classroomId,
  }) async {
    final models = await remoteDataSource.getClassAnnouncements(
      classroomId: classroomId,
    );
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<ClassroomAnnouncement> createClassAnnouncement({
    required String classroomId,
    required String title,
    required String content,
  }) async {
    final model = await remoteDataSource.createClassAnnouncement(
      classroomId: classroomId,
      title: title,
      content: content,
    );
    return model.toEntity();
  }
}
