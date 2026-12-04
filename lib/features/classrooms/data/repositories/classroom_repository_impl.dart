import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/classroom.dart';
import '../../domain/repositories/classroom_repository.dart';

class ClassroomRepositoryImpl implements ClassroomRepository {
  const ClassroomRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<Result<List<Classroom>>> getMyClassrooms({Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.classrooms, cancellation: cancellation);
      return requireDataList(body).map(mapClassroom).toList(growable: false);
    });
  }

  static Classroom mapClassroom(JsonMap json) {
    final id = json.id('_id')?.trim() ?? '';
    if (id.isEmpty) {
      throw const AppException(MalformedResponseFailure(message: 'Missing classroom _id'));
    }
    return Classroom(
      id: id,
      name: json.strOr('name'),
      fullName: json.strOr('fullName'),
      ageGroup: json.strOr('ageGroup'),
      campus: json.strOr('campus'),
      schoolYear: json.strOr('schoolYear'),
      studentCount: json.obj('statistics')?.intOr('currentStudents') ?? 0,
    );
  }
}
