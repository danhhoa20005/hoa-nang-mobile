import '../../../../core/network/api_response.dart';
import '../../domain/entities/pickup_entities.dart';

/// Mapper DTO đón trả trẻ — đối chiếu response thực tế từ `/pickups/*`.
///
/// SECURITY: cố ý bỏ qua `pickupQrPayload` và `pickupCode` để không bao giờ rò
/// rỉ hoặc hiển thị mã QR/OTP trên giao diện phụ huynh/giáo viên.
abstract final class PickupMapper {
  static PickerInfo pickerInfo(JsonMap? json) {
    if (json == null) return const PickerInfo();
    final photoUrl = json.strOr('photoURL').trim();
    return PickerInfo(
      pickerId: json.id('pickerId') ?? json.id('_id') ?? '',
      fullName: json.strOr('fullName'),
      phone: json.strOr('phone'),
      relationship: json.strOr('relationship'),
      hasPhoto: photoUrl.isNotEmpty,
      vehicleType: json.strOr('vehicleType'),
      vehiclePlate: json.strOr('vehiclePlate'),
    );
  }

  static PickupRecord record(JsonMap json, {String fallbackDate = ''}) => PickupRecord(
    id: json.id('_id') ?? '',
    studentId: json.id('studentId') ?? '',
    studentName: json.str('studentName') ?? json.obj('studentId')?.str('fullName') ?? '',
    className: json.str('className') ?? json.obj('classroomId')?.str('name') ?? '',
    pickupDate: _dateKey(json.str('pickupDate')) ?? fallbackDate,
    expectedPickupTime: json.strOr('expectedPickupTime'),
    picker: pickerInfo(json.obj('picker')),
    status: json.strOr('status'),
    note: json.strOr('note'),
    confirmedByName: json.strOr('confirmedByName'),
    confirmedAt: json.dateTime('confirmedAt'),
    cancellationReason: json.strOr('cancellationReason'),
    authorizationMethod: json.strOr('authorizationMethod', 'registered'),
  );

  static PickupOption option(JsonMap json) => PickupOption(
    key: json.str('key') ?? json.id('pickerId') ?? json.id('_id') ?? '',
    pickerId: json.id('pickerId') ?? '',
    fullName: json.strOr('fullName'),
    phone: json.strOr('phone'),
    relationship: json.strOr('relationship'),
  );

  static PickupRosterItem rosterItem(JsonMap json, {required String pickupDate}) {
    final scheduledJson = json.obj('scheduledPickup');
    final confirmedJson = json.obj('confirmedPickup');
    return PickupRosterItem(
      studentId: json.id('studentId') ?? json.id('_id') ?? '',
      studentCode: json.strOr('studentCode'),
      fullName: json.strOr('fullName'),
      className: json.strOr('className'),
      attendanceStatus: json.strOr('attendanceStatus', 'unmarked'),
      isPresentToday: json.boolOr('isPresentToday'),
      checkInTime: json.dateTime('checkInTime'),
      pickerOptions: json
          .objList('pickerOptions')
          .map(option)
          .where((o) => o.key.isNotEmpty || o.pickerId.isNotEmpty)
          .toList(growable: false),
      scheduledPickup: scheduledJson == null ? null : record(scheduledJson, fallbackDate: pickupDate),
      confirmedPickup: confirmedJson == null ? null : record(confirmedJson, fallbackDate: pickupDate),
      confirmedPickupId: json.id('confirmedPickupId') ?? confirmedJson?.id('_id'),
      departed: json.boolOr('departed'),
      departedAt: json.dateTime('departedAt'),
      departedPickerName: json.strOr('departedPickerName'),
      departedRelationship: json.strOr('departedRelationship'),
      departedConfirmedBy: json.strOr('departedConfirmedBy'),
    );
  }

  static PickupClassRoster classRoster(JsonMap data, {String fallbackClassroomId = ''}) {
    final classroom = data.obj('classroom');
    final summaryJson = data.obj('summary') ?? const <String, Object?>{};
    final pickupDate = _dateKey(data.str('pickupDate')) ?? '';
    final items = data
        .objList('roster')
        .map((item) => rosterItem(item, pickupDate: pickupDate))
        .where((i) => i.studentId.isNotEmpty)
        .toList(growable: false);
    return PickupClassRoster(
      classroomId: classroom?.id('_id') ?? fallbackClassroomId,
      classroomName: classroom?.strOr('name') ?? '',
      pickupDate: pickupDate,
      summary: PickupRosterSummary(
        totalStudents: summaryJson.intOr('totalStudents', items.length),
        presentCount: summaryJson.intOr('presentCount'),
        departedCount: summaryJson.intOr('departedCount'),
        waitingCount: summaryJson.intOr('waitingCount'),
      ),
      roster: items,
    );
  }

  static JsonMap createBody(CreatePickupParams params) => {
    'studentId': params.studentId,
    'pickerId': params.pickerId,
    'pickupDate': params.pickupDate,
    if (params.expectedPickupTime.isNotEmpty) 'expectedPickupTime': params.expectedPickupTime,
    if (params.note.isNotEmpty) 'note': params.note,
  };

  static JsonMap confirmBody(ConfirmPickupParams params) => {
    'confirmationNote': params.confirmationNote,
    'photoCompared': params.photoCompared,
    'vehicleCompared': params.vehicleCompared,
    if (params.forceAbsentHandover) 'forceAbsentHandover': true,
  };

  static JsonMap directHandoverBody(DirectHandoverParams params) => {
    'studentId': params.studentId,
    'pickupDate': params.pickupDate,
    if (params.pickerId.isNotEmpty) 'pickerId': params.pickerId,
    if (params.pickerKey.isNotEmpty) 'pickerKey': params.pickerKey,
    if (params.note.isNotEmpty) 'note': params.note,
    if (params.forceAbsentHandover) 'forceAbsentHandover': true,
  };

  static String? _dateKey(String? raw) {
    if (raw == null || raw.length < 10) return null;
    return raw.substring(0, 10);
  }
}
