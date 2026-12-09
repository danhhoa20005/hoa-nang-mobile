import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/guard_gate_entities.dart';

/// Mapper DTO cho luồng cổng trường: lớp trả trẻ, tìm kiếm học sinh ẩn SĐT/CCCD,
/// sự kiện qua cổng, lịch đón, roster lớp, giải mã QR và OTP đón hộ.
abstract final class GuardGateMapper {
  static GuardClassroom classroom(JsonMap json) {
    final name = json.strOr('name').isNotEmpty ? json.strOr('name') : json.strOr('fullName');
    return GuardClassroom(
      id: json.id('_id') ?? json.strOr('id'),
      name: name,
      campus: json.strOr('campus'),
      ageGroup: json.strOr('ageGroup'),
    );
  }

  static GuardMaskedPicker maskedPicker(JsonMap json) => GuardMaskedPicker(
    id: json.id('_id') ?? json.strOr('id'),
    fullName: json.strOr('fullName'),
    relationship: json.strOr('relationship'),
    phoneLast4: json.strOr('phoneLast4'),
    identityCardLast4: json.str('identityCardLast4') ?? json.strOr('idLast4'),
    photoUrl: _validHttpUrl(json.str('photoURL') ?? json.str('photoUrl')),
    vehicleType: json.strOr('vehicleType'),
    vehiclePlate: json.strOr('vehiclePlate'),
  );

  static GuardStudentSummary studentSummary(JsonMap json) {
    final emergency = json.obj('emergencyContact');
    return GuardStudentSummary(
      id: json.id('_id') ?? json.strOr('id'),
      fullName: json.strOr('fullName'),
      studentCode: json.strOr('studentCode'),
      classroomId: json.id('classroomId') ?? '',
      className: json.strOr('className'),
      emergencyContactName: emergency?.strOr('name') ?? '',
      emergencyContactRelation: emergency?.strOr('relationship') ?? '',
      emergencyPhoneLast4: emergency?.strOr('phoneLast4') ?? '',
      authorizedPickers: json.strictObjList('authorizedPickers').map(maskedPicker).toList(growable: false),
    );
  }

  static GuardGateEvent gateEvent(JsonMap json) => GuardGateEvent(
    id: json.id('_id') ?? json.strOr('id'),
    studentId: json.id('studentId') ?? '',
    studentName: json.strOr('studentName'),
    studentCode: json.strOr('studentCode'),
    className: json.strOr('className'),
    gateDate: json.strOr('gateDate'),
    direction: json.strOr('direction', 'arrival'),
    occurredAt: json.dateTime('occurredAt'),
    method: json.strOr('method', 'manual'),
    note: json.strOr('note'),
    recordedByName: json.strOr('recordedByName'),
  );

  static GuardPickupPicker pickupPicker(JsonMap? json) {
    if (json == null) return const GuardPickupPicker();
    return GuardPickupPicker(
      pickerId: json.id('pickerId') ?? json.id('_id') ?? '',
      fullName: json.strOr('fullName'),
      phone: json.str('phone') ?? json.strOr('phoneLast4'),
      relationship: json.strOr('relationship'),
      identityCardLast4: json.str('identityCardLast4') ?? json.strOr('idLast4'),
      photoUrl: _validHttpUrl(json.str('photoURL') ?? json.str('photoUrl')),
      vehicleType: json.strOr('vehicleType'),
      vehiclePlate: json.strOr('vehiclePlate'),
    );
  }

  static GuardPickupRecord pickupRecord(
    JsonMap json, {
    String fallbackStudentId = '',
    String fallbackDate = '',
    bool isStudentAbsent = false,
  }) => GuardPickupRecord(
    id: json.id('_id') ?? json.strOr('id'),
    studentId: json.id('studentId') ?? fallbackStudentId,
    studentName: json.strOr('studentName'),
    classroomId: json.id('classroomId') ?? '',
    className: json.strOr('className'),
    pickupDate: json.strOr('pickupDate', fallbackDate),
    expectedPickupTime: json.strOr('expectedPickupTime'),
    picker: pickupPicker(json.obj('picker')),
    authorizationMethod: json.strOr('authorizationMethod', 'registered'),
    status: json.strOr('status', 'scheduled'),
    note: json.strOr('note'),
    confirmedByName: json.strOr('confirmedByName'),
    confirmedAt: json.dateTime('confirmedAt'),
    isStudentAbsent: isStudentAbsent || json.boolOr('isStudentAbsent'),
  );

  static GuardPickupRoster pickupRoster(JsonMap json) {
    final classroom = json.obj('classroom') ?? const <String, Object?>{};
    final summary = json.obj('summary') ?? const <String, Object?>{};
    final classroomId = classroom.id('_id') ?? json.id('classroomId') ?? '';
    final classroomName = classroom.strOr('name').isNotEmpty ? classroom.strOr('name') : classroom.strOr('fullName');
    final pickupDate = json.strOr('pickupDate');

    final items = json
        .strictObjList('roster')
        .map((row) {
          final studentId = row.id('studentId') ?? row.id('_id') ?? '';
          final attendanceStatus = row.strOr('attendanceStatus', 'unmarked');
          final rowAbsent =
              attendanceStatus == 'absent' ||
              attendanceStatus == 'absent_permission' ||
              attendanceStatus == 'absent_no_permission';
          final scheduledJson = row.obj('scheduledPickup');
          final scheduled = scheduledJson == null
              ? null
              : pickupRecord(
                  scheduledJson,
                  fallbackStudentId: studentId,
                  fallbackDate: pickupDate,
                  isStudentAbsent: rowAbsent,
                );

          final rawOptions = row.strictObjList('pickerOptions');
          final options = rawOptions
              .map((opt) {
                final optPickerId = opt.strOr('pickerId');
                final optName = opt.strOr('fullName');
                final matchedScheduled =
                    scheduled != null &&
                    ((optPickerId.isNotEmpty && optPickerId == scheduled.picker.pickerId) ||
                        (optName.isNotEmpty && optName.toLowerCase() == scheduled.picker.fullName.toLowerCase()));
                final rawPhoto = _validHttpUrl(opt.str('photoURL') ?? opt.str('photoUrl'));
                final rawPlate = opt.strOr('vehiclePlate');
                return GuardPickerOption(
                  key: opt.strOr('key', optPickerId.isNotEmpty ? optPickerId : optName),
                  pickerId: optPickerId,
                  fullName: optName,
                  phone: opt.strOr('phone'),
                  relationship: opt.strOr('relationship'),
                  photoUrl: rawPhoto.isNotEmpty ? rawPhoto : (matchedScheduled ? scheduled.picker.photoUrl : ''),
                  vehicleType: opt.strOr('vehicleType').isNotEmpty
                      ? opt.strOr('vehicleType')
                      : (matchedScheduled ? scheduled.picker.vehicleType : ''),
                  vehiclePlate: rawPlate.isNotEmpty
                      ? rawPlate
                      : (matchedScheduled ? scheduled.picker.vehiclePlate : ''),
                );
              })
              .toList(growable: false);

          return GuardPickupRosterItem(
            studentId: studentId,
            studentCode: row.strOr('studentCode'),
            fullName: row.strOr('fullName'),
            className: row.strOr('className', classroomName),
            attendanceStatus: row.strOr('attendanceStatus', 'unmarked'),
            isPresentToday: row.boolOr('isPresentToday'),
            pickerOptions: options,
            scheduledPickup: scheduled,
            confirmedPickupId: row.id('confirmedPickupId') ?? row.obj('confirmedPickup')?.id('_id'),
            departed: row.boolOr('departed'),
            departedAt: row.dateTime('departedAt'),
            departedPickerName: row.strOr('departedPickerName'),
            departedRelationship: row.strOr('departedRelationship'),
            departedConfirmedBy: row.strOr('departedConfirmedBy'),
          );
        })
        .toList(growable: false);

    return GuardPickupRoster(
      classroomId: classroomId,
      classroomName: classroomName,
      pickupDate: pickupDate,
      totalStudents: summary.intOr('totalStudents', items.length),
      presentCount: summary.intOr('presentCount'),
      departedCount: summary.intOr('departedCount'),
      waitingCount: summary.intOr('waitingCount'),
      items: items,
    );
  }

  static GuardQrResolveResult qrResolve(JsonMap json) {
    final type = json.strOr('type');
    if (type == 'pickup') {
      final pickupMap = json.obj('pickup');
      return GuardQrResolveResult(type: 'pickup', pickup: pickupMap == null ? null : pickupRecord(pickupMap));
    }
    final student = json.obj('student') ?? const <String, Object?>{};
    return GuardQrResolveResult(
      type: type.isEmpty ? 'student' : type,
      studentId: student.id('_id') ?? student.strOr('id'),
      studentName: student.strOr('fullName'),
      studentCode: student.strOr('studentCode'),
      className: student.strOr('className'),
      gateStatus: student.strOr('gateStatus', 'not_recorded'),
    );
  }

  static GuardPickupOtpChallenge otpChallenge(JsonMap envelope) {
    final data = envelope.obj('data') ?? envelope;
    final challengeId = (data.id('challengeId') ?? data.id('_id') ?? '').trim();
    if (challengeId.isEmpty) {
      throw const AppException(MalformedResponseFailure(message: 'Missing pickup OTP challengeId'));
    }
    return GuardPickupOtpChallenge(
      challengeId: challengeId,
      expiresAt: data.dateTime('expiresAt'),
      phoneLast4: data.strOr('phoneLast4'),
      message: envelope.strOr('message'),
    );
  }

  static String _validHttpUrl(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) return '';
    final uri = Uri.tryParse(trimmed);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https') || !uri.hasAuthority) return '';
    return trimmed;
  }
}
