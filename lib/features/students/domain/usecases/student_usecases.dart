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
    int limit = 50,
    Cancellation? cancellation,
  }) => _repository.getClassStudents(
    classroomId: classroomId,
    search: search.trim(),
    page: page,
    limit: limit,
    cancellation: cancellation,
  );
}

class GetStudentDetail {
  const GetStudentDetail(this._repository);

  final StudentRepository _repository;

  Future<Result<StudentDetail>> call(String studentId, {Cancellation? cancellation}) =>
      _repository.getStudentDetail(studentId, cancellation: cancellation);
}

class GetStudentTransferHistory {
  const GetStudentTransferHistory(this._repository);

  final StudentRepository _repository;

  Future<Result<List<StudentTransferRecord>>> call(String studentId, {Cancellation? cancellation}) =>
      _repository.getStudentTransferHistory(studentId, cancellation: cancellation);
}

class CreateStudent {
  const CreateStudent(this._repository);

  final StudentRepository _repository;

  Future<Result<StudentDetail>> call(CreateStudentInput input) => _repository.createStudent(input);
}

class UpdateStudentByTeacher {
  const UpdateStudentByTeacher(this._repository);

  final StudentRepository _repository;

  Future<Result<StudentDetail>> call(String studentId, UpdateStudentTeacherInput input) =>
      _repository.updateStudentByTeacher(studentId, input);
}

class UpsertStudentGrowthRecord {
  const UpsertStudentGrowthRecord(this._repository);

  final StudentRepository _repository;

  Future<Result<StudentDetail>> call(String studentId, UpsertGrowthRecordInput input) =>
      _repository.upsertGrowthRecord(studentId, input);
}

class DeleteStudentGrowthRecord {
  const DeleteStudentGrowthRecord(this._repository);

  final StudentRepository _repository;

  Future<Result<StudentDetail>> call(String studentId, String recordId) =>
      _repository.deleteGrowthRecord(studentId, recordId);
}

class AddStudentVaccination {
  const AddStudentVaccination(this._repository);

  final StudentRepository _repository;

  Future<Result<StudentDetail>> call(String studentId, CreateVaccinationInput input) =>
      _repository.addVaccination(studentId, input);
}

class DeleteStudentVaccination {
  const DeleteStudentVaccination(this._repository);

  final StudentRepository _repository;

  Future<Result<StudentDetail>> call(String studentId, String vaxId) => _repository.deleteVaccination(studentId, vaxId);
}
