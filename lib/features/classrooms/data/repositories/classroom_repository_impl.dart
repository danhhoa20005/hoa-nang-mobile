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
      return requireStrictDataList(body).map(mapClassroom).toList(growable: false);
    });
  }

  @override
  Future<Result<Map<String, ClassroomStudentDietFlag>>> getClassroomDietaryAlertMap(
    String classroomId, {
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.dietaryAlerts(classroomId), cancellation: cancellation);
      return mapDietaryAlertMap(body);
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

  static Map<String, ClassroomStudentDietFlag> mapDietaryAlertMap(Object? body) {
    final rows = requireStrictDataList(body);
    final result = <String, ClassroomStudentDietFlag>{};
    for (final json in rows) {
      final studentId = (json.id('studentId') ?? json.id('_id') ?? '').trim();
      if (studentId.isEmpty) continue;
      final allergens = _extractAllergens(json['allergies']);
      final hasMedical = _hasMedicalNote(json);
      final flag = ClassroomStudentDietFlag(allergensSummary: allergens.join(', '), hasMedicalNote: hasMedical);
      if (flag.hasAlert) result[studentId] = flag;
    }
    return Map<String, ClassroomStudentDietFlag>.unmodifiable(result);
  }

  static List<String> _extractAllergens(Object? raw) {
    if (raw == null) return const [];
    if (raw is! List<Object?>) {
      throw const AppException(MalformedResponseFailure(message: 'Expected list for classroom dietary allergies'));
    }
    final seen = <String>{};
    final out = <String>[];
    for (final entry in raw) {
      final label = _allergenLabel(entry);
      if (label.isNotEmpty && seen.add(label)) out.add(label);
    }
    return out;
  }

  static String _allergenLabel(Object? entry) {
    if (entry is String) return entry.trim();
    if (entry is Map<String, Object?>) {
      return (entry.str('allergen') ?? entry.str('name') ?? entry.str('note') ?? '').trim();
    }
    throw const AppException(MalformedResponseFailure(message: 'Corrupted allergy item in classroom dietary alerts'));
  }

  static bool _hasMedicalNote(JsonMap json) {
    if (json.strOr('medicalNote').trim().isNotEmpty) return true;
    if (json.strOr('diseaseNote').trim().isNotEmpty) return true;
    final disease = json['disease'];
    if (disease is String) return disease.trim().isNotEmpty;
    if (disease is List<Object?>) return disease.any((e) => e is String && e.trim().isNotEmpty);
    if (disease is Map<String, Object?>) {
      return const ['name', 'description', 'medication', 'note'].any((k) => disease.strOr(k).trim().isNotEmpty);
    }
    return false;
  }
}
