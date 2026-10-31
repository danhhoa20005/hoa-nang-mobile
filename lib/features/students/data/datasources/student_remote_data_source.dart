import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../../shared/models/paginated_result.dart';
import '../models/student_detail_model.dart';
import '../models/student_summary_model.dart';
import '../models/transfer_history_model.dart';

/// Hợp đồng nguồn dữ liệu từ xa cho phân hệ Học sinh (`students`).
abstract interface class StudentRemoteDataSource {
  Future<PaginatedResult<StudentSummaryModel>> getStudents({
    String? classroomId,
    String? search,
    String? status,
    int page = 1,
    int limit = 20,
  });

  Future<StudentDetailModel> getStudentDetail(String studentId);

  Future<StudentDetailModel> updateStudentTeacherNote({
    required String studentId,
    required String notes,
  });

  Future<List<TransferHistoryModel>> getStudentTransferHistory(
    String studentId,
  );
}

/// Triển khai [StudentRemoteDataSource] gọi [ApiClient].
class StudentRemoteDataSourceImpl implements StudentRemoteDataSource {
  const StudentRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<PaginatedResult<StudentSummaryModel>> getStudents({
    String? classroomId,
    String? search,
    String? status,
    int page = 1,
    int limit = 20,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (classroomId != null && classroomId.isNotEmpty)
        'classroomId': classroomId,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (status != null && status.isNotEmpty) 'status': status,
    };

    final response = await _apiClient.get(
      ApiEndpoints.students,
      queryParameters: query,
    );

    if (response is! Map<String, dynamic>) {
      throw const AppException(
        code: AppErrorCode.server,
        userMessage: 'Phản hồi danh sách học sinh không hợp lệ.',
      );
    }

    final rawList = response['data'];
    final items = <StudentSummaryModel>[];
    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          items.add(StudentSummaryModel.fromJson(item));
        }
      }
    }

    final pagination = response['pagination'] is Map<String, dynamic>
        ? response['pagination'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return PaginatedResult<StudentSummaryModel>(
      items: items,
      page: (pagination['page'] as num?)?.toInt() ?? page,
      limit: (pagination['limit'] as num?)?.toInt() ?? limit,
      total: (pagination['total'] as num?)?.toInt() ?? items.length,
      totalPages: (pagination['totalPages'] as num?)?.toInt() ?? 1,
    );
  }

  @override
  Future<StudentDetailModel> getStudentDetail(String studentId) async {
    final response = await _apiClient.get(ApiEndpoints.studentById(studentId));
    if (response is! Map<String, dynamic> ||
        response['data'] is! Map<String, dynamic>) {
      throw const AppException(
        code: AppErrorCode.server,
        userMessage: 'Phản hồi chi tiết học sinh không hợp lệ.',
      );
    }
    return StudentDetailModel.fromJson(
      response['data'] as Map<String, dynamic>,
    );
  }

  @override
  Future<StudentDetailModel> updateStudentTeacherNote({
    required String studentId,
    required String notes,
  }) async {
    final response = await _apiClient.put(
      ApiEndpoints.studentById(studentId),
      data: {'notes': notes.trim()},
    );
    if (response is! Map<String, dynamic> ||
        response['data'] is! Map<String, dynamic>) {
      throw const AppException(
        code: AppErrorCode.server,
        userMessage: 'Phản hồi cập nhật ghi chú học sinh không hợp lệ.',
      );
    }
    return StudentDetailModel.fromJson(
      response['data'] as Map<String, dynamic>,
    );
  }

  @override
  Future<List<TransferHistoryModel>> getStudentTransferHistory(
    String studentId,
  ) async {
    final response = await _apiClient.get(
      ApiEndpoints.studentTransferHistory(studentId),
    );
    if (response is! Map<String, dynamic>) {
      throw const AppException(
        code: AppErrorCode.server,
        userMessage: 'Phản hồi lịch sử chuyển lớp không hợp lệ.',
      );
    }
    final rawList = response['data'];
    final records = <TransferHistoryModel>[];
    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          records.add(TransferHistoryModel.fromJson(item));
        }
      }
    }
    return records;
  }
}
