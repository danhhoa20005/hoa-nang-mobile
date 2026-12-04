import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/features/personal_profile/data/mappers/personal_profile_mapper.dart';

void main() {
  group('PersonalProfileMapper — HN-027-M2 linkedChildren nested classroomId', () {
    test('trích xuất tên lớp từ classroomId.fullName và classroomId.name khi thiếu currentClassName/className', () {
      final profile = PersonalProfileMapper.fromData({
        'user': {'_id': 'u-p1', 'username': 'ph_an', 'role': 'parent'},
        'personal': {'fullName': 'Chị An'},
        'linkedChildren': [
          {
            '_id': 'stu-1',
            'fullName': 'Bé Gia Hân',
            'studentCode': 'HS001',
            'classroomId': {'_id': 'cls-1', 'fullName': 'Lớp Mầm 1 — Cơ sở A', 'name': 'Mầm 1'},
          },
          {
            '_id': 'stu-2',
            'fullName': 'Bé Minh Khôi',
            'studentCode': 'HS002',
            'currentClassName': '',
            'classroomId': {'_id': 'cls-2', 'name': 'Chồi 2'},
          },
          {
            '_id': 'stu-3',
            'fullName': 'Bé Bảo Ngọc',
            'studentCode': 'HS003',
            'currentClassName': 'Lá 1',
            'classroomId': {'_id': 'cls-3', 'fullName': 'Lớp Lá 1 (cũ)'},
          },
          {
            '_id': 'stu-4',
            'fullName': 'Bé An Nhiên',
            'studentCode': 'HS004',
            'className': 'Nhà trẻ 1',
            'classroomId': {'_id': 'cls-4', 'fullName': 'Lớp Nhà trẻ'},
          },
        ],
      });

      expect(profile.linkedChildren, hasLength(4));
      expect(profile.linkedChildren[0].subtitle, 'Lớp Mầm 1 — Cơ sở A · HS001');
      expect(profile.linkedChildren[1].subtitle, 'Chồi 2 · HS002');
      expect(profile.linkedChildren[2].subtitle, 'Lá 1 · HS003');
      expect(profile.linkedChildren[3].subtitle, 'Nhà trẻ 1 · HS004');
    });
  });
}
