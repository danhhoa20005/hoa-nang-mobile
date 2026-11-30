import '../../../../core/network/api_response.dart';
import '../../domain/entities/student.dart';

/// Mapper DTO học sinh — đối chiếu response `/students` và `/students/:id`
/// đã kiểm chứng runtime (xem docs/02_API_CONTRACT.md).
abstract final class StudentMapper {
  static StudentSummary summary(JsonMap json) => StudentSummary(
    id: json.id('_id') ?? '',
    fullName: json.strOr('fullName'),
    studentCode: json.strOr('studentCode'),
    classroomId: json.id('currentClassroomId') ?? json.id('classroomId'),
    className: json.str('currentClassName') ?? json.strOr('className'),
    birthDate: json.dateTime('birthDate'),
    gender: json.strOr('gender'),
    status: json.strOr('status'),
  );

  static StudentDetail detail(JsonMap json) {
    final disease = json.obj('disease') ?? const <String, Object?>{};
    final emergency = json.obj('emergencyContact') ?? const <String, Object?>{};
    final diseaseParts = [
      disease.str('name'),
      disease.str('description'),
      disease.str('medication'),
      disease.str('note'),
    ].whereType<String>().where((s) => s.trim().isNotEmpty);
    return StudentDetail(
      summary: summary(json),
      address: json.strOr('address'),
      bloodType: json.strOr('bloodType'),
      allergies: _allergies(json),
      diseaseNote: diseaseParts.join(' · '),
      notes: json.strOr('notes'),
      growthRecords: json.objList('growthRecords').map(_growth).toList(growable: false)
        ..sort((a, b) => (a.date ?? DateTime(0)).compareTo(b.date ?? DateTime(0))),
      vaccinations: json.objList('vaccinations').map(_vaccination).toList(growable: false),
      authorizedPickers: json.objList('authorizedPickers').map(picker).where((p) => p.isActive).toList(growable: false),
      emergencyContactName: emergency.strOr('name'),
      emergencyContactPhone: emergency.strOr('phone'),
    );
  }

  static AuthorizedPicker picker(JsonMap json) => AuthorizedPicker(
    id: json.id('_id') ?? json.strOr('pickerId'),
    fullName: json.strOr('fullName'),
    phone: json.strOr('phone'),
    relationship: json.strOr('relationship'),
    isActive: json.boolOr('isActive', true),
  );

  /// `allergies` có thể là mảng string hoặc mảng `{allergen, severity, note}`.
  static List<String> _allergies(JsonMap json) {
    final raw = json['allergies'];
    if (raw is! List<Object?>) return const [];
    return raw
        .map(
          (e) => switch (e) {
            final String s => s,
            final Map<String, Object?> m => [
              m.str('allergen'),
              m.str('note'),
            ].whereType<String>().where((s) => s.isNotEmpty).join(' — '),
            _ => '',
          },
        )
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
  }

  static GrowthRecord _growth(JsonMap json) {
    final month = json.str('month');
    final measured = json.dateTime('measuredAt') ?? (month == null ? null : DateTime.tryParse('$month-01'));
    double? toDouble(String key) => switch (json[key]) {
      final num n => n.toDouble(),
      _ => null,
    };
    return GrowthRecord(
      id: json.id('_id'),
      date: measured,
      heightCm: toDouble('heightCm'),
      weightKg: toDouble('weightKg'),
      note: json.strOr('note'),
    );
  }

  static VaccinationRecord _vaccination(JsonMap json) {
    final dose = json.integer('doseNumber');
    final name = json.str('vaccineName') ?? json.strOr('name');
    return VaccinationRecord(
      id: json.id('_id'),
      name: dose == null ? name : '$name (mũi $dose)',
      date: json.dateTime('vaccinatedDate') ?? json.dateTime('date'),
      note: json.strOr('note'),
    );
  }
}
