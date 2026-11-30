import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/student.dart';
import '../repositories/student_repository.dart';

class GetMyChildren {
  const GetMyChildren(this._repository);

  final StudentRepository _repository;

  Future<Result<List<StudentSummary>>> call({Cancellation? cancellation}) =>
      _repository.getMyChildren(cancellation: cancellation);
}

class GetClassStudents {
  const GetClassStudents(this._repository);

  final StudentRepository _repository;

  Future<Result<StudentPage>> call({
    required String classroomId,
    String search = '',
    int page = 1,
    Cancellation? cancellation,
  }) => _repository.getClassStudents(
    classroomId: classroomId,
    search: search.trim(),
    page: page,
    cancellation: cancellation,
  );
}

class GetStudentDetail {
  const GetStudentDetail(this._repository);

  final StudentRepository _repository;

  Future<Result<StudentDetail>> call(String studentId, {Cancellation? cancellation}) =>
      _repository.getStudentDetail(studentId, cancellation: cancellation);
}
