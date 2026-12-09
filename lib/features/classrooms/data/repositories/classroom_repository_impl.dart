import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/allergy_safety_parser.dart';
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
      final studentId = AllergySafetyParser.requireStudentId(json, context: 'classroom dietary alert');
      final allergens = _extractAllergens(json['allergies']);
      final hasMedical = _hasMedicalNote(json);
      final flag = ClassroomStudentDietFlag(allergensSummary: allergens.join(', '), hasMedicalNote: hasMedical);
      if (flag.hasAlert) result[studentId] = flag;
    }
    return Map<String, ClassroomStudentDietFlag>.unmodifiable(result);
  }

  static List<String> _extractAllergens(Object? raw) {
    final entries = AllergySafetyParser.parseStrictAllergyEntries(raw, fieldName: 'classroom dietary allergies');
    final seen = <String>{};
    return [
      for (final entry in entries)
        if (seen.add(entry.allergen)) entry.allergen,
    ];
  }

  static bool _hasMedicalNote(JsonMap json) {
    final medicalNote =
        AllergySafetyParser.strictOptionalString(json, 'medicalNote', context: 'classroom dietary alert') ?? '';
    final diseaseNote =
        AllergySafetyParser.strictOptionalString(json, 'diseaseNote', context: 'classroom dietary alert') ?? '';
    final hasDisease = json['disease'] is List
        ? AllergySafetyParser.parseStrictAllergenStrings(json, 'disease').isNotEmpty
        : AllergySafetyParser.hasStrictMedicalNote(json);
    if (json['disease'] is List && json['medicalNotes'] != null) {
      final notes =
          AllergySafetyParser.strictOptionalString(json, 'medicalNotes', context: 'classroom dietary alert') ?? '';
      if (notes.isNotEmpty) return true;
    }
    return medicalNote.isNotEmpty || diseaseNote.isNotEmpty || hasDisease;
  }
}
