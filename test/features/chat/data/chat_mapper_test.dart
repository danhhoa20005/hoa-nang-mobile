import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/features/chat/data/mappers/chat_mapper.dart';

void main() {
  group('ChatMapper', () {
    test('conversation ánh xạ đầy đủ khi otherUser và student được populate', () {
      final conv = ChatMapper.conversation({
        '_id': 'c1',
        'otherUser': {
          '_id': 't1',
          'username': 'teacher1',
          'profile': {'fullName': 'Cô Mai'},
        },
        'student': {'_id': 's1', 'fullName': 'Bé Gia Hân', 'className': 'Lớp Mầm 1'},
        'lastMessageText': 'Chào phụ huynh',
        'lastMessageAt': '2026-11-30T04:00:00.000Z',
        'unreadCount': 3,
      });

      expect(conv.id, 'c1');
      expect(conv.otherUserId, 't1');
      expect(conv.otherName, 'Cô Mai');
      expect(conv.studentId, 's1');
      expect(conv.studentName, 'Bé Gia Hân');
      expect(conv.className, 'Lớp Mầm 1');
      expect(conv.lastMessageText, 'Chào phụ huynh');
      expect(conv.lastMessageAt, DateTime.parse('2026-11-30T04:00:00.000Z'));
      expect(conv.unreadCount, 3);
    });

    test('conversation fallback username và chịu được null / chưa populate', () {
      final conv = ChatMapper.conversation({
        '_id': 'c2',
        'otherUser': {'_id': 't2', 'username': 'teacher_b', 'profile': null},
        'student': 's2',
        'lastMessageText': null,
        'lastMessageAt': 'invalid-date',
        'unreadCount': '2',
      });

      expect(conv.otherUserId, 't2');
      expect(conv.otherName, 'teacher_b');
      expect(conv.studentId, 's2');
      expect(conv.studentName, '');
      expect(conv.lastMessageText, '');
      expect(conv.lastMessageAt, isNull);
      expect(conv.unreadCount, 2);
    });

    test('contact ánh xạ chuẩn và xử lý thiếu trường', () {
      final contact = ChatMapper.contact({
        'userId': 'u1',
        'fullName': 'Phụ huynh An',
        'studentId': 's1',
        'studentName': 'Bé An',
        'className': null,
      });

      expect(contact.userId, 'u1');
      expect(contact.fullName, 'Phụ huynh An');
      expect(contact.studentId, 's1');
      expect(contact.studentName, 'Bé An');
      expect(contact.className, '');
      expect(contact.key, 'u1:s1');
    });

    test('message ánh xạ cờ edited và ẩn hoàn toàn body khi đã xóa', () {
      final edited = ChatMapper.message({
        '_id': 'm1',
        'senderId': {'_id': 'u1'},
        'body': 'Đã chỉnh sửa',
        'createdAt': '2026-11-30T04:01:00.000Z',
        'editedAt': '2026-11-30T04:02:00.000Z',
      });
      expect(edited.id, 'm1');
      expect(edited.senderId, 'u1');
      expect(edited.body, 'Đã chỉnh sửa');
      expect(edited.edited, isTrue);
      expect(edited.deleted, isFalse);

      final deleted = ChatMapper.message({
        '_id': 'm2',
        'senderId': 'u1',
        'body': 'Nội dung nhạy cảm cũ',
        'deletedAt': '2026-11-30T04:03:00.000Z',
      });
      expect(deleted.deleted, isTrue);
      expect(deleted.body, '');
    });
  });
}
