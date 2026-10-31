import '../../../../shared/models/paginated_result.dart';
import '../../domain/entities/student_detail.dart';
import '../../domain/entities/student_summary.dart';
import '../../domain/entities/student_transfer_record.dart';
import '../../domain/repositories/student_repository.dart';
import '../datasources/student_remote_data_source.dart';

/// Triển khai [StudentRepository] kết nối với [StudentRemoteDataSource].
class StudentRepositoryImpl implements StudentRepository {
  const StudentRepositoryImpl({required this._remoteDataSource});

  final StudentRemoteDataSource _remoteDataSource;

  @override
  Future<PaginatedResult<StudentSummary>> getStudents({
    String? classroomId,
    String? search,
    String? status,
    int page = 1,
    int limit = 20,
  }) async {
    final result = await _remoteDataSource.getStudents(
      classroomId: classroomId,
      search: search,
      status: status,
      page: page,
      limit: limit,
    );

    return PaginatedResult<StudentSummary>(
      items: result.items.map((item) => item.toEntity()).toList(),
      page: result.page,
      limit: result.limit,
      total: result.total,
      totalPages: result.totalPages,
    );
  }

  @override
  Future<StudentDetail> getStudentDetail(String studentId) async {
    final model = await _remoteDataSource.getStudentDetail(studentId);
    return model.toEntity();
  }

  @override
  Future<StudentDetail> updateStudentTeacherNote({
    required String studentId,
    required String notes,
  }) async {
    final model = await _remoteDataSource.updateStudentTeacherNote(
      studentId: studentId,
      notes: notes,
    );
    return model.toEntity();
  }

  @override
  Future<List<StudentTransferRecord>> getStudentTransferHistory(
    String studentId,
  ) async {
    final models = await _remoteDataSource.getStudentTransferHistory(studentId);
    return models.map((item) => item.toEntity()).toList();
  }
}
