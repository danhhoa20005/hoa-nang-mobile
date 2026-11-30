import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/features/daily_care/data/mappers/care_mapper.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';

void main() {
  group('CareMapper', () {
    test('parse ClassCareReport đủ trường, populate studentId và bỏ note thiếu studentId', () {
      final report = CareMapper.classReport({
        '_id': 'rep1',
        'classroomId': {'_id': 'cls1', 'name': 'Mầm 1'},
        'className': 'Lớp Mầm 1',
        'dateKey': '2026-11-30',
        'reportDate': '2026-11-30T00:00:00.000Z',
        'activities': 'Vẽ tranh',
        'meals': 'Ăn hết suất',
        'sleep': '2h',
        'health': 'Ổn định',
        'studentNotes': [
          {'studentId': 'st1', 'studentName': 'Bé A', 'note': 'Ăn ngon'},
          {
            'studentId': {'_id': 'st2', 'fullName': 'Bé B'},
            'note': 'Ngủ sâu',
          },
          {'studentId': '', 'note': 'Không hợp lệ'},
        ],
        'recordedByName': 'Cô Mai',
        'sentAt': '2026-11-30T09:30:00.000Z',
      });

      expect(report.id, 'rep1');
      expect(report.classroomId, 'cls1');
      expect(report.dateKey, '2026-11-30');
      expect(report.content.activities, 'Vẽ tranh');
      expect(report.studentNotes.length, 2);
      expect(report.studentNotes[0].studentId, 'st1');
      expect(report.studentNotes[1].studentId, 'st2');
      expect(report.studentNotes[1].studentName, 'Bé B');
      expect(report.noteFor('st1')?.note, 'Ăn ngon');
      expect(report.noteFor('st3'), isNull);
    });

    test('parse StudentDailyReport lấy dateKey từ 10 ký tự đầu của reportDate UTC và chịu null', () {
      final report = CareMapper.dailyReport({
        '_id': 'dr1',
        'reportDate': '2026-11-29T00:00:00.000Z',
        'activities': null,
        'meals': 'Cháo gà',
        'sleep': null,
        'health': 'Tốt',
        'photos': ['https://example.com/ignored.jpg'],
        'recordedByName': 'Cô Lan',
        'sentAt': null,
      });

      expect(report.id, 'dr1');
      expect(report.dateKey, '2026-11-29');
      expect(report.content.activities, '');
      expect(report.content.meals, 'Cháo gà');
      expect(report.sentAt, isNull);
    });

    test('draftBody cắt khoảng trắng, bỏ lưu ý rỗng và giữ đúng ánh xạ studentId', () {
      const draft = CareReportDraft(
        classroomId: 'cls1',
        dateKey: '2026-11-30',
        content: CareContent(activities: '  Chơi bóng  ', meals: '', sleep: 'Ngủ ngoan', health: 'Tốt'),
        notes: {'st1': '  Cần uống nhiều nước  ', 'st2': '   '},
      );

      final body = CareMapper.draftBody(draft);
      expect(body['classroomId'], 'cls1');
      expect(body['reportDate'], '2026-11-30');
      expect(body['activities'], 'Chơi bóng');
      expect(body['studentNotes'], [
        {'studentId': 'st1', 'note': 'Cần uống nhiều nước'},
      ]);
    });

    test('P1-07: dateKeyOf quy đổi ISO UTC sang ngày giờ trường VN thay vì cắt substring(0, 10)', () {
      expect(CareMapper.parseDateKey('2026-11-29T18:30:00.000Z'), '2026-11-30');
      expect(CareMapper.dateKeyOf({'reportDate': '2026-11-29T18:30:00.000Z'}), '2026-11-30');
      expect(CareMapper.dateKeyOf({'dateKey': '2026-11-29T18:30:00.000Z'}), '2026-11-30');
      expect(CareMapper.dateKeyOf({'dateKey': '2026-11-30'}), '2026-11-30');

      final report = CareMapper.dailyReport({'_id': 'dr2', 'reportDate': '2026-11-29T18:30:00.000Z'});
      expect(report.dateKey, '2026-11-30');
    });
  });
}
