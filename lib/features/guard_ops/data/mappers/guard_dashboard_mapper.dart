import '../../../../core/network/api_response.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/guard_dashboard_entities.dart';
import 'guard_logs_mapper.dart';

/// Mapper DTO cho tổng quan trực cổng (DTO rút gọn cho `guard`), chế độ khẩn cấp,
/// sự kiện quét mặt Hikvision trực tiếp và biên bản bàn giao ca trực.
abstract final class GuardDashboardMapper {
  static GuardEmergencyMode? emergencyMode(Object? rawData) {
    if (rawData is! Map<String, Object?>) return null;
    final id = rawData.id('_id') ?? rawData.strOr('id');
    if (id.isEmpty) return null;
    return GuardEmergencyMode(
      id: id,
      level: GuardEmergencyLevel.fromApi(rawData.str('level')),
      title: rawData.strOr('title'),
      instructions: rawData.strOr('instructions'),
      status: rawData.strOr('status', 'active'),
      activatedAt: rawData.dateTime('activatedAt'),
      activatedByName: rawData.strOr('activatedByName'),
    );
  }

  static GuardLiveScanEvent liveScanEvent(JsonMap json) => GuardLiveScanEvent(
    id: json.str('id') ?? json.id('_id') ?? '',
    type: json.strOr('type', json.strOr('category', 'CAMPUS_EVENT')),
    tone: json.strOr('tone', 'info'),
    title: json.strOr('title', PureL10n.pGuardLiveScanDefaultTitle()),
    message: json.strOr('message'),
    subjectType: json.strOr('subjectType'),
    personCode: json.strOr('personCode'),
    fullName: json.strOr('fullName'),
    className: json.strOr('className'),
    deviceName: json.strOr('deviceName'),
    occurredAt: json.dateTime('occurredAt'),
  );

  static GuardReceiver receiver(JsonMap json) => GuardReceiver(
    id: json.id('_id') ?? json.strOr('id'),
    name: json.strOr('name', json.strOr('username')),
    role: json.strOr('role'),
  );

  /// Map biên bản bàn giao ca — xử lý an toàn DTO rút gọn không có
  /// `childrenSnapshot` / `childrenRemaining` khi `role == 'guard'`.
  static GuardShiftHandover handover(JsonMap json) => GuardShiftHandover(
    id: json.id('_id') ?? json.strOr('id'),
    handoverDate: json.strOr('handoverDate'),
    shiftName: GuardShiftName.fromApi(json.str('shiftName')),
    receiverId: json.id('receiverId') ?? '',
    receiverName: json.strOr('receiverName'),
    status: json.strOr('status', 'pending'),
    handedOverBy: json.id('handedOverBy') ?? '',
    handedOverByName: json.strOr('handedOverByName'),
    handedOverAt: json.dateTime('handedOverAt'),
    acceptedAt: json.dateTime('acceptedAt'),
    acceptanceNote: json.strOr('acceptanceNote'),
    visitorsRemaining: json.intOr('visitorsRemaining'),
    openIncidents: json.intOr('openIncidents'),
    childrenRemaining: json.integer('childrenRemaining'),
    visitorsSnapshot: json
        .objList('visitorsSnapshot')
        .map(
          (v) => HandoverVisitorSnapshot(
            visitorId: v.id('visitorId') ?? '',
            fullName: v.strOr('fullName'),
            hostName: v.strOr('hostName'),
          ),
        )
        .toList(growable: false),
    incidentsSnapshot: json
        .objList('incidentsSnapshot')
        .map(
          (inc) => HandoverIncidentSnapshot(
            incidentId: inc.id('incidentId') ?? '',
            location: inc.strOr('location'),
            description: inc.strOr('description'),
            status: inc.strOr('status'),
          ),
        )
        .toList(growable: false),
    keysAndEquipment: json.strOr('keysAndEquipment'),
    notes: json.strOr('notes'),
  );

  /// Map tổng quan trực cổng (`GET /guard/dashboard`) — an toàn hoàn toàn với DTO
  /// rút gọn của `guard` khi server lược bỏ `studentsInside`, `pendingPickups` và sĩ số.
  static GuardDashboardSummary dashboard(JsonMap json) {
    final summary = json.obj('summary') ?? const <String, Object?>{};
    final visitors = json.objList('visitorsInside').map(GuardLogsMapper.visitor).toList(growable: false);
    final incidents = json.objList('incidents').map(GuardLogsMapper.incident).toList(growable: false);
    final priorityIncidents = json.objList('priorityIncidents').map(GuardLogsMapper.incident).toList(growable: false);
    final handovers = json.objList('handovers').map(handover).toList(growable: false);

    return GuardDashboardSummary(
      dateKey: json.strOr('date'),
      visitorsInsideCount: summary.integer('visitorsInside') ?? visitors.length,
      openIncidentsCount: summary.integer('openIncidents') ?? incidents.length,
      visitorsInside: visitors,
      incidents: incidents,
      priorityIncidents: priorityIncidents,
      handovers: handovers,
      enrolledCount: summary.integer('enrolled'),
      arrivedCount: summary.integer('arrived'),
      departedCount: summary.integer('departed'),
      remainingCount: summary.integer('remaining'),
    );
  }
}
