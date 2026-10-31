import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/idempotency_key_generator.dart';
import '../../domain/entities/class_care_report.dart';
import '../models/class_care_report_model.dart';
import '../models/classroom_announcement_model.dart';
import '../models/student_daily_report_model.dart';

/// Nguồn dữ liệu từ xa cho Sổ chăm sóc hằng ngày và Thông báo lớp.
abstract interface class DailyCareRemoteDataSource {
  Future<List<StudentDailyReportModel>> getStudentDailyReports(
    String studentId,
  );
  Future<StudentDailyReportModel> saveStudentDailyReport({
    required String studentId,
    required String reportDate,
    required String activities,
    required String meals,
    required String sleep,
    required String health,
  });
  Future<List<ClassCareReportModel>> getClassCareReports({String? classroomId});
  Future<ClassCareReportModel> saveClassCareReport({
    required String classroomId,
    required String reportDate,
    required String activities,
    required String meals,
    required String sleep,
    required String health,
    List<StudentPrivateNote> studentNotes = const [],
  });
  Future<List<ClassroomAnnouncementModel>> getClassAnnouncements({
    String? classroomId,
  });
  Future<ClassroomAnnouncementModel> createClassAnnouncement({
    required String classroomId,
    required String title,
    required String content,
  });
}

/// Triển khai [DailyCareRemoteDataSource] sử dụng [ApiClient].
class DailyCareRemoteDataSourceImpl implements DailyCareRemoteDataSource {
  const DailyCareRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<StudentDailyReportModel>> getStudentDailyReports(
    String studentId,
  ) async {
    final raw = await _apiClient.get(
      ApiEndpoints.studentDailyReports(studentId),
    );
    return _extractMaps(raw).map(StudentDailyReportModel.fromJson).toList();
  }

  @override
  Future<StudentDailyReportModel> saveStudentDailyReport({
    required String studentId,
    required String reportDate,
    required String activities,
    required String meals,
    required String sleep,
    required String health,
  }) async {
    final raw = await _apiClient.put(
      ApiEndpoints.studentDailyReports(studentId),
      data: _careBody(reportDate, activities, meals, sleep, health),
    );
    return StudentDailyReportModel.fromJson(_extractObject(raw));
  }

  @override
  Future<List<ClassCareReportModel>> getClassCareReports({
    String? classroomId,
  }) async {
    final raw = await _apiClient.get(
      ApiEndpoints.classCareReports,
      queryParameters: _classroomQuery(classroomId),
    );
    return _extractMaps(raw).map(ClassCareReportModel.fromJson).toList();
  }

  @override
  Future<ClassCareReportModel> saveClassCareReport({
    required String classroomId,
    required String reportDate,
    required String activities,
    required String meals,
    required String sleep,
    required String health,
    List<StudentPrivateNote> studentNotes = const [],
  }) async {
    final raw = await _apiClient.put(
      ApiEndpoints.classCareReports,
      data: {
        'classroomId': classroomId,
        ..._careBody(reportDate, activities, meals, sleep, health),
        'studentNotes': studentNotes
            .map((e) => {'studentId': e.studentId, 'note': e.note})
            .toList(),
      },
    );
    return ClassCareReportModel.fromJson(_extractObject(raw));
  }

  @override
  Future<List<ClassroomAnnouncementModel>> getClassAnnouncements({
    String? classroomId,
  }) async {
    final raw = await _apiClient.get(
      ApiEndpoints.classAnnouncements,
      queryParameters: _classroomQuery(classroomId),
    );
    return _extractMaps(raw).map(ClassroomAnnouncementModel.fromJson).toList();
  }

  @override
  Future<ClassroomAnnouncementModel> createClassAnnouncement({
    required String classroomId,
    required String title,
    required String content,
  }) async {
    final raw = await _apiClient.post(
      ApiEndpoints.classAnnouncements,
      data: {'classroomId': classroomId, 'title': title, 'content': content},
      idempotencyKey: IdempotencyKeyGenerator.generate(prefix: 'ann'),
    );
    return ClassroomAnnouncementModel.fromJson(_extractObject(raw));
  }

  Map<String, dynamic> _careBody(
    String d,
    String a,
    String m,
    String s,
    String h,
  ) => {'reportDate': d, 'activities': a, 'meals': m, 'sleep': s, 'health': h};

  Map<String, dynamic>? _classroomQuery(String? id) =>
      (id != null && id.trim().isNotEmpty) ? {'classroomId': id.trim()} : null;

  Iterable<Map<String, dynamic>> _extractMaps(dynamic raw) {
    const keys = [
      'data',
      'dailyReports',
      'careReports',
      'reports',
      'announcements',
      'items',
    ];
    final list = raw is Map<String, dynamic>
        ? keys.map((k) => raw[k]).firstWhere((v) => v is List, orElse: () => [])
        : raw;
    return list is List ? list.whereType<Map<String, dynamic>>() : const [];
  }

  Map<String, dynamic> _extractObject(dynamic raw) {
    const keys = [
      'data',
      'careReport',
      'dailyReport',
      'report',
      'announcement',
    ];
    if (raw is Map<String, dynamic>) {
      for (final k in keys) {
        final v = raw[k];
        if (v is Map<String, dynamic>) return v;
      }
      return raw;
    }
    throw const AppException(
      code: AppErrorCode.server,
      userMessage: 'Dữ liệu phản hồi từ máy chủ không đúng định dạng.',
    );
  }
}
