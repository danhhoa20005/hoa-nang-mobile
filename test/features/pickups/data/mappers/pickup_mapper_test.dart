import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/features/pickups/data/mappers/pickup_mapper.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';

void main() {
  group('PickupMapper', () {
    test('parse PickupRecord chịu populate, null và KHÔNG giữ pickupQrPayload/pickupCode', () {
      final rec = PickupMapper.record({
        '_id': 'p1',
        'studentId': {'_id': 's1', 'fullName': 'Bé Gia Hân'},
        'classroomId': {'_id': 'c1', 'name': 'Lớp Mầm 1'},
        'pickupDate': '2026-11-30',
        'expectedPickupTime': '16:45',
        'status': 'scheduled',
        'note': 'Đón cổng chính',
        'pickupCode': 'SECRET123',
        'pickupQrPayload': 'PICKUP:SECRET123',
        'picker': {
          'pickerId': 'pk1',
          'fullName': 'Chị Ngọc',
          'phone': '0909888777',
          'relationship': 'Mẹ',
          'photoURL': 'https://example.com/a.jpg',
          'vehicleType': 'Xe máy',
          'vehiclePlate': '59A-123.45',
        },
      });

      expect(rec.id, 'p1');
      expect(rec.studentId, 's1');
      expect(rec.studentName, 'Bé Gia Hân');
      expect(rec.className, 'Lớp Mầm 1');
      expect(rec.expectedPickupTime, '16:45');
      expect(rec.picker.hasPhoto, isTrue);
      expect(rec.picker.photoUrl, 'https://example.com/a.jpg');
      expect(rec.picker.vehiclePlate, '59A-123.45');
      expect(rec.toString().contains('SECRET123'), isFalse);
      expect(rec.toString().contains('PICKUP:'), isFalse);
    });

    test('parse classRoster gồm summary, pickerOptions (có và không pickerId), scheduledPickup', () {
      final roster = PickupMapper.classRoster({
        'classroom': {'_id': 'c1', 'name': 'Lớp Mầm 1'},
        'pickupDate': '2026-11-30',
        'summary': {'totalStudents': 2, 'presentCount': 1, 'departedCount': 0, 'waitingCount': 1},
        'roster': [
          {
            'studentId': 's1',
            'studentCode': 'HS01',
            'fullName': 'Bé A',
            'attendanceStatus': 'present',
            'isPresentToday': true,
            'pickerOptions': [
              {'key': 'pk1', 'pickerId': 'pk1', 'fullName': 'Mẹ A', 'phone': '0901', 'relationship': 'Mẹ'},
              {'key': 'parent-0-0902', 'pickerId': '', 'fullName': 'Bố A', 'phone': '0902', 'relationship': 'Bố'},
            ],
            'scheduledPickup': {
              '_id': 'sp1',
              'studentId': 's1',
              'status': 'scheduled',
              'picker': {'pickerId': 'pk1', 'fullName': 'Mẹ A', 'relationship': 'Mẹ'},
            },
            'departed': false,
          },
          {
            'studentId': 's2',
            'fullName': 'Bé B',
            'attendanceStatus': 'absent',
            'isPresentToday': false,
            'departed': false,
          },
        ],
      });

      expect(roster.classroomId, 'c1');
      expect(roster.summary.totalStudents, 2);
      expect(roster.roster.length, 2);
      expect(roster.roster[0].pickerOptions.length, 2);
      expect(roster.roster[0].pickerOptions[1].key, 'parent-0-0902');
      expect(roster.roster[0].pickerOptions[1].pickerId, '');
      expect(roster.roster[0].hasActiveSchedule, isTrue);
      expect(roster.roster[1].isAbsent, isTrue);
    });

    test('confirmBody và directHandoverBody chỉ gắn forceAbsentHandover khi true', () {
      final normal = PickupMapper.confirmBody(const ConfirmPickupParams(pickupId: 'p1', photoCompared: true));
      expect(normal.containsKey('forceAbsentHandover'), isFalse);
      expect(normal['photoCompared'], isTrue);

      final forced = PickupMapper.directHandoverBody(
        const DirectHandoverParams(
          studentId: 's1',
          pickupDate: '2026-11-30',
          pickerKey: 'parent-0',
          forceAbsentHandover: true,
        ),
      );
      expect(forced['forceAbsentHandover'], isTrue);
      expect(forced['pickerKey'], 'parent-0');
      expect(forced.containsKey('pickerId'), isFalse);
    });

    test('pickerInfo chỉ chấp nhận photoURL dạng http/https hợp lệ và bảo toàn rawHasPhoto', () {
      final validHttp = PickupMapper.pickerInfo({'photoURL': '  http://cdn.school.vn/p1.png  '});
      expect(validHttp.photoUrl, 'http://cdn.school.vn/p1.png');
      expect(validHttp.hasPhoto, isTrue);

      final invalidScheme = PickupMapper.pickerInfo({'photoURL': 'javascript:alert(1)'});
      expect(invalidScheme.photoUrl, isNull);
      expect(invalidScheme.hasPhoto, isFalse);

      final relativePath = PickupMapper.pickerInfo({'photoURL': '/uploads/picker.jpg'});
      expect(relativePath.photoUrl, isNull);
      expect(relativePath.hasPhoto, isFalse);

      final rawFlagOnly = PickupMapper.pickerInfo({'photoURL': 'file:///tmp/x.png', 'hasPhoto': true});
      expect(rawFlagOnly.photoUrl, isNull);
      expect(rawFlagOnly.hasPhoto, isTrue);
    });
  });
}
