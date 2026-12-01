import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/classroom.dart';

/// Lớp được giao cho giáo viên (backend lọc theo homeroom/teachers/staffing).
abstract interface class ClassroomRepository {
  Future<Result<List<Classroom>>> getMyClassrooms({Cancellation? cancellation});
}

class GetMyClassrooms {
  const GetMyClassrooms(this._repository);

  final ClassroomRepository _repository;

  Future<Result<List<Classroom>>> call({Cancellation? cancellation}) =>
      _repository.getMyClassrooms(cancellation: cancellation);
}
