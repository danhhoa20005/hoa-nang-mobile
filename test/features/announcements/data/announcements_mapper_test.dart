import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/features/announcements/data/mappers/announcements_mapper.dart';

void main() {
  group('AnnouncementsMapper', () {
    test('ánh xạ đầy đủ và fallback createdAt khi publishedAt vắng mặt', () {
      final a1 = AnnouncementsMapper.item({
        '_id': 'a1',
        'classroomId': {'_id': 'cls1', 'name': 'Lớp Mầm 1'},
        'className': 'Lớp Mầm 1',
        'title': 'Lịch dã ngoại',
        'content': 'Tập trung lúc 7h30',
        'createdByName': 'Cô Mai',
        'publishedAt': '2026-11-30T04:00:33.865Z',
      });
      expect(a1.id, 'a1');
      expect(a1.classroomId, 'cls1');
      expect(a1.className, 'Lớp Mầm 1');
      expect(a1.title, 'Lịch dã ngoại');
      expect(a1.content, 'Tập trung lúc 7h30');
      expect(a1.createdByName, 'Cô Mai');
      expect(a1.publishedAt, DateTime.parse('2026-11-30T04:00:33.865Z'));

      final a2 = AnnouncementsMapper.item({
        '_id': 'a2',
        'classroomId': 'cls2',
        'title': null,
        'content': null,
        'publishedAt': null,
        'createdAt': '2026-11-29T08:00:00.000Z',
      });
      expect(a2.classroomId, 'cls2');
      expect(a2.title, '');
      expect(a2.publishedAt, DateTime.parse('2026-11-29T08:00:00.000Z'));
    });
  });
}
