import '../../../../core/network/api_response.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/principal_alert_detail_entities.dart';
import '../../domain/entities/principal_drilldown_entities.dart';

/// Mapper thuần cho dữ liệu thực đơn chi tiết, lịch sử duyệt, điểm danh lớp và nhân sự (`PR03`, `PR08`, `PR09`, `PR12`).
abstract final class PrincipalDrilldownMapper {
  static double _doubleOf(Object? raw) {
    if (raw is num) return raw.isFinite ? raw.toDouble() : 0;
    final parsed = double.tryParse(raw?.toString().trim() ?? '');
    return parsed != null && parsed.isFinite ? parsed : 0;
  }

  static PrincipalDecisionRecord decisionFromJson(JsonMap json) => PrincipalDecisionRecord(
    id: json.id('id') ?? json.id('_id') ?? '',
    type: json.strOr('type'),
    title: json.strOr('title'),
    subject: json.strOr('subject'),
    actor: json.strOr('actor', PureL10n.pPrinRolePrincipal()),
    status: json.strOr('status'),
    at: json.dateTime('at'),
  );

  static WeeklyMenuDetail menuDetailFromJson(JsonMap json) => WeeklyMenuDetail(
    id: json.id('_id') ?? '',
    className: json.strOr('className'),
    schoolYear: json.strOr('schoolYear'),
    weekNumber: json.intOr('weekNumber'),
    status: json.strOr('status', 'pending_approval'),
    dietaryType: json.strOr('dietaryType', 'standard'),
    createdByName: json.strOr('createdByName'),
    medicalNotes: json.strOr('medicalNotes'),
    allergensExcluded: json.strList('allergensExcluded'),
    allergyWarnings: json.strictObjList('allergyWarnings').map(menuWarningFromJson).toList(growable: false),
    days: json.strictObjList('days').map(_dayMealFromJson).toList(growable: false),
    startDate: json.dateTime('startDate'),
    endDate: json.dateTime('endDate'),
  );

  static MenuAllergyWarningAlert menuWarningFromJson(JsonMap e) => MenuAllergyWarningAlert(
    studentName: e.strOr('studentName'),
    dishName: e.strOr('dishName'),
    allergenMatched: e.strOr('allergenMatched'),
    diseaseMatched: e.strOr('diseaseMatched'),
    dayOfWeek: e.strOr('dayOfWeek'),
    mealType: e.strOr('mealType'),
    resolved: e.boolOr('resolved'),
  );

  static WeeklyMenuDayMeal _dayMealFromJson(JsonMap day) => WeeklyMenuDayMeal(
    dayOfWeek: day.strOr('dayOfWeek'),
    date: day.dateTime('date'),
    breakfast: _mealSlotNames(day.obj('breakfast')),
    morningSnack: _mealSlotNames(day.obj('morningSnack')),
    lunch: _lunchNames(day.obj('lunch')),
    afternoonSnack: _mealSlotNames(day.obj('afternoonSnack')),
    totalCalories: day.intOr('totalCalories'),
  );

  static List<String> _mealSlotNames(JsonMap? slot) {
    if (slot == null) return const [];
    final out = <String>[];
    final single = slot.strOr('dishName').trim();
    if (single.isNotEmpty) out.add(single);
    for (final item in slot.objList('items')) {
      final name = item.strOr('dishName').trim();
      if (name.isNotEmpty && !out.contains(name)) out.add(name);
    }
    return List.unmodifiable(out);
  }

  static List<String> _lunchNames(JsonMap? lunch) {
    if (lunch == null) return const [];
    final out = <String>[];
    for (final key in const ['mainDish', 'stirFryDish', 'soupDish', 'dessert']) {
      final name = lunch.obj(key)?.strOr('dishName').trim() ?? '';
      if (name.isNotEmpty && !out.contains(name)) out.add(name);
    }
    for (final key in const ['mainDishes', 'stirFryDishes', 'soupDishes', 'desserts', 'items']) {
      for (final item in lunch.objList(key)) {
        final name = item.strOr('dishName').trim();
        if (name.isNotEmpty && !out.contains(name)) out.add(name);
      }
    }
    return List.unmodifiable(out);
  }

  static ClassAttendanceReport classAttendanceFromJson(JsonMap json, {required String classroomId}) =>
      ClassAttendanceReport(
        classroomId: classroomId,
        className: json.strOr('className'),
        totalStudents: json.intOr('totalStudents'),
        present: json.intOr('present'),
        absent: json.intOr('absent'),
        late: json.intOr('late'),
        absentPermission: json.intOr('absentPermission'),
        date: json.dateTime('date'),
        details: json
            .objList('details')
            .map(
              (d) => ClassAttendanceStudentRow(
                studentId: d.id('studentId') ?? '',
                studentName: d.strOr('studentName'),
                status: d.strOr('status', 'absent'),
                checkInTime: d.dateTime('checkInTime'),
                note: d.strOr('note'),
              ),
            )
            .toList(growable: false),
      );

  static HrStaffingSnapshot hrStaffingFromJson(JsonMap json) {
    final summary = json.obj('summary') ?? const <String, Object?>{};
    final classrooms = json.objList('classrooms');
    final duties = json.objList('duties').where((d) => d.boolOr('uncovered')).toList(growable: false);
    final replacements = json.objList('replacements');
    return HrStaffingSnapshot(
      date: json.strOr('date'),
      totalClassrooms: summary.intOr('totalClassrooms', classrooms.length),
      missingTeacherTotal: json.intOr('missingTeacherTotal', summary.intOr('teacherShortages')),
      uncoveredShiftsCount: json.intOr('uncoveredShifts', summary.intOr('uncoveredShifts')),
      activeReplacementsCount: summary.intOr('activeReplacements', replacements.length),
      classrooms: classrooms.map(_staffingClassroomFromJson).toList(growable: false),
      teacherShortages: json.objList('teacherShortages').map(teacherShortageFromJson).toList(growable: false),
      uncoveredDuties: duties.map(uncoveredDutyFromJson).toList(growable: false),
      replacements: replacements.map(_replacementFromJson).toList(growable: false),
    );
  }

  static StaffingClassroomItem _staffingClassroomFromJson(JsonMap c) => StaffingClassroomItem(
    classroomId: c.id('_id') ?? c.id('classroomId') ?? '',
    className: c.strOr('name', c.strOr('className')),
    requiredTeachers: c.intOr('requiredTeachers'),
    presentTeachers: c.intOr('presentTeachers'),
    missingTeachers: c.intOr('missingTeachers'),
  );

  static StaffReplacementSummary _replacementFromJson(JsonMap r) {
    final abs = r.obj('absentEmployeeId');
    final rep = r.obj('replacementEmployeeId');
    final cls = r.obj('classroomId');
    final shift = r.obj('shiftId');
    return StaffReplacementSummary(
      id: r.id('_id') ?? '',
      absentEmployeeName: abs?.strOr('fullName') ?? r.strOr('absentEmployeeName'),
      replacementEmployeeName: rep?.strOr('fullName') ?? r.strOr('replacementEmployeeName'),
      className: cls?.strOr('name') ?? '',
      shiftName: shift?.strOr('name') ?? '',
    );
  }

  static DailyTimekeepingSummary dailyTimekeepingFromJson(JsonMap json) => DailyTimekeepingSummary(
    date: json.strOr('date'),
    rows: json.objList('rows').map(_timekeepingRowFromJson).toList(growable: false),
  );

  static DailyTimekeepingRow _timekeepingRowFromJson(JsonMap r) {
    final shift = r.obj('shift');
    final rec = r.obj('record');
    final shiftTime = shift == null ? '' : '${shift.strOr('startTime')} – ${shift.strOr('endTime')}';
    return DailyTimekeepingRow(
      employeeId: r.id('employeeId') ?? '',
      employeeName: r.strOr('employeeName'),
      employeeCode: r.strOr('employeeCode'),
      role: r.strOr('role'),
      shiftName: shift?.strOr('name') ?? '',
      shiftTime: shiftTime == ' – ' ? '' : shiftTime,
      checkInTime: rec?.dateTime('checkInTime'),
      checkOutTime: rec?.dateTime('checkOutTime'),
      recordStatus: rec?.strOr('status') ?? '',
      isLate: rec?.boolOr('isLate') ?? false,
      lateMinutes: r.integer('lateMinutes'),
      missing: r.boolOr('missing'),
    );
  }

  static TeacherShortageAlert teacherShortageFromJson(JsonMap e) => TeacherShortageAlert(
    classroomId: e.id('classroomId') ?? e.id('_id') ?? '',
    className: e.strOr('className', e.strOr('name')),
    schoolYear: e.strOr('schoolYear'),
    requiredTeachers: e.intOr('requiredTeachers'),
    presentTeachers: e.intOr('presentTeachers'),
    missingTeachers: e.intOr('missingTeachers'),
  );

  static UncoveredDutyAlert uncoveredDutyFromJson(JsonMap e) {
    final timeRaw = e.strOr('time');
    final fallbackTime = '${e.strOr('startTime')} – ${e.strOr('endTime')}';
    return UncoveredDutyAlert(
      shiftId: e.id('shiftId') ?? e.id('_id') ?? '',
      shiftType: e.strOr('shiftType', e.strOr('name')),
      employeeName: e.strOr('employeeName'),
      time: timeRaw.isNotEmpty ? timeRaw : (fallbackTime == ' – ' ? '' : fallbackTime),
    );
  }

  static KitchenNearExpiryAlert nearExpiryFromJson(JsonMap e) => KitchenNearExpiryAlert(
    ingredientName: e.strOr('ingredientName'),
    status: e.strOr('status', 'near_expiry'),
    quantity: _doubleOf(e['quantity']),
    unit: e.strOr('unit'),
    lotNumber: e.strOr('lotNumber', e.strOr('batchNumber')),
    expiryDate: e.dateTime('expiryDate'),
  );
}
