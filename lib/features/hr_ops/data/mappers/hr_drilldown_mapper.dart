import '../../../../core/network/api_response.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/hr_drilldown_entities.dart';
import 'hr_staffing_mapper.dart';

/// Chuyển đổi JSON cho các màn drill-down HR (`HR10` lịch nhiều ngày & `HR13` chi tiết kiểm toán).
abstract final class HrDrilldownMapper {
  static HrTimetableReport timetableFromJson(JsonMap envelope) {
    final data = envelope.obj('data') ?? envelope;
    final days = data.objList('timetable').map(_timetableDayFromJson).toList(growable: false);
    return HrTimetableReport(
      startDate: data.strOr('startDate'),
      daysCount: data.intOr('daysCount', days.length),
      dates: data.strList('dates'),
      days: days,
    );
  }

  static HrTimetableDay _timetableDayFromJson(JsonMap json) {
    final classrooms = json
        .objList('classrooms')
        .map(HrStaffingMapper.classroomStaffingFromJson)
        .toList(growable: false);
    final duties = json.objList('duties').map(HrStaffingMapper.shiftFromJson).toList(growable: false);
    return HrTimetableDay(
      date: json.strOr('date'),
      weekday: json.intOr('weekday', 1),
      classrooms: classrooms,
      duties: duties,
      shortages: json.intOr('shortages', 0),
    );
  }

  static HrAuditDetail auditDetailFromJson(JsonMap data) {
    final rawChanges = data['changes'];
    final changes = <HrAuditChangeField>[];
    if (rawChanges is List<Object?>) {
      for (final item in rawChanges) {
        if (item is Map<Object?, Object?>) {
          final map = Map<String, Object?>.from(item);
          changes.add(
            HrAuditChangeField(
              field: map.strOr('field'),
              beforeValue: _formatAuditValue(map['before']),
              afterValue: _formatAuditValue(map['after']),
            ),
          );
        }
      }
    }
    return HrAuditDetail(
      id: data.strOr('_id'),
      source: data.strOr('source'),
      category: data.strOr('category'),
      operation: data.strOr('operation'),
      action: data.strOr('action'),
      actorName: data.strOr('actorName', PureL10n.pHrSystemTask()),
      actorRole: data.strOr('actorRole'),
      targetType: data.strOr('targetType'),
      targetLabel: data.strOr('targetLabel'),
      reason: data.strOr('reason'),
      result: data.strOr('result', 'allowed'),
      occurredAt: data.dateTime('occurredAt'),
      changes: changes,
      beforeEntries: _flattenSnapshot(data.obj('before')),
      afterEntries: _flattenSnapshot(data.obj('after')),
    );
  }

  static Map<String, String> _flattenSnapshot(JsonMap? raw) {
    if (raw == null || raw.isEmpty) return const {};
    final out = <String, String>{};
    for (final entry in raw.entries) {
      if (entry.key == '_id' || entry.key == '__v') continue;
      out[entry.key] = _formatAuditValue(entry.value);
    }
    return out;
  }

  static String _formatAuditValue(Object? value) {
    if (value == null) return '—';
    if (value is bool) return value ? PureL10n.pHrBoolYes() : PureL10n.pHrBoolNo();
    if (value is List<Object?>) {
      return value.isEmpty ? PureL10n.pHrAuditValueEmpty() : value.map(_formatAuditValue).join(', ');
    }
    if (value is Map<Object?, Object?>) {
      if (value.isEmpty) return PureL10n.pHrAuditValueEmpty();
      return value.entries.map((e) => '${e.key}: ${_formatAuditValue(e.value)}').join(' · ');
    }
    final text = '$value'.trim();
    return text.isEmpty ? '—' : text;
  }
}
