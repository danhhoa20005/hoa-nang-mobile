import '../../../../core/network/api_response.dart';
import '../../domain/entities/notification_item.dart';

/// Mapper DTO `/notifications/*`.
abstract final class NotificationsMapper {
  static const _safeMetaKeys = [
    'announcementId',
    'attendanceId',
    'careReportId',
    'dailyReportId',
    'feedbackId',
    'profileChangeRequestId',
    'leaveRequestId',
    'pickupRecordId',
    'otpChallengeId',
    'timesheetId',
    'invoiceId',
    'paymentId',
    'taskId',
    'conversationId',
    'tab',
    'studentId',
    'classroomId',
  ];

  static AppNotification item(JsonMap json) {
    final rawMeta = json.obj('metadata');
    final meta = <String, String>{};
    if (rawMeta != null) {
      for (final key in _safeMetaKeys) {
        final value = rawMeta.id(key) ?? rawMeta.str(key);
        if (value != null && value.isNotEmpty) meta[key] = value;
      }
    }
    return AppNotification(
      id: json.id('_id') ?? '',
      title: json.strOr('title'),
      message: json.strOr('message'),
      type: json.strOr('type', 'info'),
      link: json.strOr('link'),
      isRead: json.boolOr('isRead'),
      createdAt: json.dateTime('createdAt'),
      metadata: Map.unmodifiable(meta),
    );
  }
}
