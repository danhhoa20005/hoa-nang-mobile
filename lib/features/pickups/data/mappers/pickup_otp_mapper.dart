import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/pickup_entities.dart';

/// Mapper DTO cho các endpoint đón hộ OTP mới trên nhánh Khoa (`011f72c`).
abstract final class PickupOtpMapper {
  static PickupStudentSearchPage searchPage(JsonMap body) {
    final list = requireStrictDataList(body);
    final pagination = body.obj('pagination') ?? const <String, Object?>{};
    final items = list.map(_studentItem).where((e) => e.id.isNotEmpty).toList(growable: false);
    return PickupStudentSearchPage(
      items: items,
      page: pagination.intOr('page', 1),
      total: pagination.intOr('total', items.length),
      totalPages: pagination.intOr('totalPages', 1),
    );
  }

  static PickupStudentSearchItem _studentItem(JsonMap json) {
    final emergency = json.obj('emergencyContact') ?? const <String, Object?>{};
    final pickers = json
        .strictObjList('authorizedPickers')
        .map(
          (p) => PickupMaskedPicker(
            id: p.id('_id') ?? p.strOr('id'),
            fullName: p.strOr('fullName'),
            relationship: p.strOr('relationship'),
            phoneLast4: p.strOr('phoneLast4'),
            identityCardLast4: p.strOr('identityCardLast4'),
            photoUrl: _sanitizePhoto(p.strOr('photoURL')),
            vehicleType: p.strOr('vehicleType'),
            vehiclePlate: p.strOr('vehiclePlate'),
          ),
        )
        .toList(growable: false);
    return PickupStudentSearchItem(
      id: json.id('_id') ?? json.strOr('id'),
      fullName: json.strOr('fullName'),
      studentCode: json.strOr('studentCode'),
      classroomId: json.id('classroomId') ?? '',
      className: json.strOr('className'),
      emergencyContactName: emergency.strOr('name'),
      emergencyContactRelation: emergency.strOr('relationship'),
      emergencyPhoneLast4: emergency.strOr('phoneLast4'),
      authorizedPickers: pickers,
    );
  }

  static JsonMap requestOtpBody(RequestPickupOtpParams params) => {
    'studentId': params.studentId,
    'fullName': params.fullName,
    'phone': params.phone,
    if (params.relationship.isNotEmpty) 'relationship': params.relationship,
    if (params.identityCardLast4.isNotEmpty) 'identityCardLast4': params.identityCardLast4,
    if (params.vehicleType.isNotEmpty) 'vehicleType': params.vehicleType,
    if (params.vehiclePlate.isNotEmpty) 'vehiclePlate': params.vehiclePlate,
  };

  static PickupOtpChallenge challenge(JsonMap body) {
    final data = requireDataMap(body);
    final challengeId = data.strOr('challengeId').trim();
    if (challengeId.isEmpty) {
      throw const AppException(MalformedResponseFailure(message: 'Missing pickup OTP challengeId'));
    }
    return PickupOtpChallenge(
      challengeId: challengeId,
      expiresAt: data.dateTime('expiresAt'),
      phoneLast4: data.strOr('phoneLast4'),
      message: body.strOr('message'),
    );
  }

  static String? _sanitizePhoto(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https') || uri.host.isEmpty) return null;
    return trimmed;
  }
}
