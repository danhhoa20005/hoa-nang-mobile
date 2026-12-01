import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/features/notifications/data/mappers/notifications_mapper.dart';

void main() {
  group('NotificationsMapper', () {
    test('ánh xạ đầy đủ thông báo và chỉ giữ metadata ID an toàn', () {
      final item = NotificationsMapper.item({
        '_id': 'n1',
        'title': 'Lịch đón mới',
        'message': 'Ông nội đón bé lúc 16:30',
        'type': 'info',
        'link': '/pickups',
        'isRead': false,
        'createdAt': '2026-11-30T04:01:32.263Z',
        'metadata': {
          'pickupRecordId': 'p1',
          'studentId': {'_id': 's1'},
          'attendanceId': 'att-1',
          'dailyReportId': 'dr-1',
          'timesheetId': 'ts-1',
          'unknownSecret': 'ignored',
        },
      });

      expect(item.id, 'n1');
      expect(item.title, 'Lịch đón mới');
      expect(item.message, 'Ông nội đón bé lúc 16:30');
      expect(item.type, 'info');
      expect(item.link, '/pickups');
      expect(item.isRead, isFalse);
      expect(item.createdAt, DateTime.parse('2026-11-30T04:01:32.263Z'));
      expect(item.metadata, {
        'pickupRecordId': 'p1',
        'studentId': 's1',
        'attendanceId': 'att-1',
        'dailyReportId': 'dr-1',
        'timesheetId': 'ts-1',
      });
    });

    test('chịu được trường null và kiểu sai nhẹ', () {
      final item = NotificationsMapper.item({
        '_id': 'n2',
        'title': null,
        'message': null,
        'type': null,
        'link': null,
        'isRead': 'yes',
        'createdAt': 'bad',
        'metadata': null,
      });

      expect(item.id, 'n2');
      expect(item.title, '');
      expect(item.type, 'info');
      expect(item.isRead, isFalse);
      expect(item.createdAt, isNull);
      expect(item.metadata, isEmpty);
    });
  });
}
