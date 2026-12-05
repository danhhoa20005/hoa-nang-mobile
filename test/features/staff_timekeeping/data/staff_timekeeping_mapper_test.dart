import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/features/staff_timekeeping/data/mappers/staff_timekeeping_mapper.dart';

void main() {
  group('StaffTimekeepingMapper', () {
    test('map timekeeping records + corrections chuẩn hóa trạng thái chữ thường', () {
      final data = StaffTimekeepingMapper.myTimekeeping({
        'records': [
          {
            '_id': 'rec1',
            'workDate': '2026-11-28T00:00:00.000Z',
            'checkInTime': '2026-11-28T00:35:00.000Z',
            'checkOutTime': '2026-11-28T10:05:00.000Z',
            'workday': 1,
            'status': 'present',
            'finalized': true,
            'lateMinutes': 5,
            'shift': {'name': 'Ca hành chính', 'startTime': '07:30', 'endTime': '17:00'},
          },
        ],
        'corrections': [
          {
            '_id': 'cor1',
            'workDate': '2026-11-27T00:00:00.000Z',
            'adjustmentType': 'MISSING_CHECK_OUT',
            'requestedTime': '17:00',
            'reason': 'Quên chấm ra',
            'status': 'PENDING',
            'version': 2,
          },
        ],
      });

      expect(data.records.single.id, 'rec1');
      expect(data.records.single.shift?.name, 'Ca hành chính');
      expect(data.records.single.lateMinutes, 5);
      expect(data.corrections.single.status, 'pending');
      expect(data.corrections.single.adjustmentType, 'MISSING_CHECK_OUT');
      expect(data.corrections.single.version, 2);
    });

    test('STT 78: map AttendanceAdjustmentItem đầy đủ trường vòng đời DRAFT/PENDING/CANCELLED', () {
      final adj = StaffTimekeepingMapper.adjustment({
        '_id': 'adj-1',
        'workDate': '2026-11-28T00:00:00.000Z',
        'adjustmentType': 'MISSING_CHECK_IN',
        'requestedTime': '07:35',
        'requestedDayOffset': 0,
        'reason': 'Quên quẹt thẻ sáng',
        'status': 'draft',
        'version': 3,
        'reviewNote': '',
        'cancelReason': 'Tự hủy',
        'submittedAt': '2026-11-28T01:00:00.000Z',
      });

      expect(adj.id, 'adj-1');
      expect(adj.adjustmentType, 'MISSING_CHECK_IN');
      expect(adj.requestedTime, '07:35');
      expect(adj.requestedDayOffset, 0);
      expect(adj.status, 'DRAFT');
      expect(adj.isDraft, isTrue);
      expect(adj.canEdit, isTrue);
      expect(adj.canSubmit, isTrue);
      expect(adj.canCancel, isTrue);
      expect(adj.isTerminal, isFalse);
      expect(adj.version, 3);
      expect(adj.cancelReason, 'Tự hủy');
      expect(adj.submittedAt, isNotNull);
    });

    test('map staffing gồm classrooms, shifts, replacements (populated) và duties', () {
      final data = StaffTimekeepingMapper.myStaffing({
        'date': '2026-11-30',
        'classrooms': [
          {
            '_id': 'c1',
            'name': 'Lớp Mầm 1',
            'isCovering': true,
            'quotaStatus': 'sufficient',
            'assigned': [
              {'_id': 'e1', 'name': 'Cô Mai'},
            ],
          },
        ],
        'shifts': [
          {
            '_id': 'sh1',
            'name': 'Ca sáng',
            'startTime': '07:00',
            'endTime': '12:00',
            'weekdays': [1, 2, 3],
          },
        ],
        'replacements': [
          {
            '_id': 'rep1',
            'date': '2026-11-30',
            'kind': 'classroom',
            'classroomId': {'_id': 'c1', 'name': 'Lớp Mầm 1'},
            'absentEmployeeId': {'_id': 'e2', 'fullName': 'Cô Lan'},
            'note': 'Dạy thay buổi sáng',
          },
        ],
        'duties': [
          {'_id': 'd1', 'name': 'Trực cổng', 'startTime': '07:00', 'endTime': '08:00', 'employeeName': 'Cô Mai'},
        ],
      });

      expect(data.classrooms.single.isCovering, isTrue);
      expect(data.shifts.single.weekdays, [1, 2, 3]);
      expect(data.replacements.single.targetName, 'Lớp Mầm 1');
      expect(data.replacements.single.absentEmployeeName, 'Cô Lan');
      expect(data.duties.single.name, 'Trực cổng');
    });

    test('map timesheet đọc đúng __v thành version và danh sách ngày', () {
      final sheet = StaffTimekeepingMapper.timesheet({
        '_id': 'ts1',
        'period': '2026-10',
        'totalWorkdays': 25.5,
        'status': 'pending',
        'revision': 2,
        '__v': 3,
        'days': [
          {'workDate': '2026-10-01', 'workday': 1, 'status': 'present'},
        ],
      });

      expect(sheet.version, 3);
      expect(sheet.totalWorkdays, 25.5);
      expect(sheet.days.single.workDate, '2026-10-01');
    });

    test('map internal notice', () {
      final notice = StaffTimekeepingMapper.notice({
        '_id': 'n1',
        'category': 'meeting',
        'priority': 'urgent',
        'title': 'Họp giao ban',
        'message': 'Nội dung họp',
        'location': 'Phòng Hội đồng',
      });
      expect(notice.category, 'meeting');
      expect(notice.priority, 'urgent');
      expect(notice.location, 'Phòng Hội đồng');
    });

    test('DATA-03: không mặc định status=present và workday=1.0 khi thiếu trường hoặc NaN', () {
      final data = StaffTimekeepingMapper.myTimekeeping({
        'records': [
          {'_id': 'rec-empty', 'workDate': '2026-11-28', 'workday': double.nan},
          {'_id': 'rec-missing', 'workDate': '2026-11-29'},
        ],
        'corrections': const <Object?>[],
      });
      expect(data.records.first.status, '');
      expect(data.records.first.workday, 0);
      expect(data.records.last.status, '');
      expect(data.records.last.workday, 0);

      final sheet = StaffTimekeepingMapper.timesheet({
        '_id': 'ts-empty',
        'period': '2026-11',
        'days': [
          {'workDate': '2026-11-01'},
        ],
      });
      expect(sheet.days.single.status, '');
      expect(sheet.days.single.workday, 0);
    });
  });
}
