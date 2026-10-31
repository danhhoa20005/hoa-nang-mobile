import 'package:equatable/equatable.dart';
import '../../../../shared/models/paginated_result.dart';
import '../entities/student_summary.dart';
import '../repositories/student_repository.dart';

/// Tham số truy vấn danh sách học sinh [GetStudentsUseCase].
class GetStudentsParams extends Equatable {
  const GetStudentsParams({
    this.classroomId,
    this.search,
    this.status,
    this.page = 1,
    this.limit = 20,
  });

  final String? classroomId;
  final String? search;
  final String? status;
  final int page;
  final int limit;

  @override
  List<Object?> get props => [classroomId, search, status, page, limit];
}

/// Tác vụ nghiệp vụ: Tải danh sách học sinh được liên kết (Phụ huynh)
/// hoặc thuộc lớp phụ trách (Giáo viên) qua `GET /api/students`.
class GetStudentsUseCase {
  const GetStudentsUseCase(this._repository);

  final StudentRepository _repository;

  Future<PaginatedResult<StudentSummary>> call([
    GetStudentsParams params = const GetStudentsParams(),
  ]) {
    return _repository.getStudents(
      classroomId: params.classroomId,
      search: params.search,
      status: params.status,
      page: params.page,
      limit: params.limit,
    );
  }
}
