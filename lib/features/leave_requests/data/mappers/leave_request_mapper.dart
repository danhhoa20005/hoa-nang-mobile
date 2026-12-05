import '../../../../core/formatting/formatters.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/leave_request.dart';

/// Mapper `/attendance/leave-requests` đã kiểm chứng với backend local.
abstract final class LeaveRequestMapper {
  static LeaveRequest fromJson(JsonMap json) {
    final studentObj = json.obj('studentId');
    final classroomObj = json.obj('classroomId');
    return LeaveRequest(
      id: json.id('_id') ?? '',
      studentId: json.id('studentId') ?? '',
      studentName: json.strOr('studentName', studentObj?.strOr('fullName') ?? '').trim(),
      classroomId: json.id('classroomId'),
      className: json.strOr('className', classroomObj?.strOr('name') ?? '').trim(),
      requesterId: json.id('requesterId') ?? json.id('requestedBy') ?? json.id('createdBy') ?? '',
      requesterName: json.strOr('requesterName').trim(),
      startDate: _normalizeDateKey(json.str('startDate')),
      endDate: _normalizeDateKey(json.str('endDate')),
      reason: json.strOr('reason').trim(),
      status: json.strOr('status', 'pending'),
      reviewNote: json.strOr('reviewNote').trim(),
      reviewerName: json.strOr('reviewerName').trim(),
      reviewedAt: json.dateTime('reviewedAt'),
      createdAt: json.dateTime('createdAt'),
    );
  }

  static JsonMap toJson(LeaveRequestDraft draft) => {
    'studentId': draft.studentId,
    'startDate': SchoolTime.dateKey(draft.startDate),
    'endDate': SchoolTime.dateKey(draft.endDate),
    'reason': draft.reason,
  };

  static String _normalizeDateKey(String? raw) {
    if (raw == null) return '';
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.contains('T') || trimmed.contains('t')) {
      final parsed = DateTime.tryParse(trimmed);
      if (parsed != null) return SchoolTime.dateKey(parsed);
    }
    final parsed = SchoolTime.parseDateKey(trimmed);
    return parsed != null ? SchoolTime.dateKey(parsed) : trimmed;
  }
}
