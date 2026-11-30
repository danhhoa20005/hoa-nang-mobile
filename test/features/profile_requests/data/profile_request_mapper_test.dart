import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/features/profile_requests/data/mappers/profile_request_mapper.dart';
import 'package:school_mobile/features/profile_requests/domain/entities/profile_change_request.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';

void main() {
  group('ProfileRequestMapper', () {
    test('map yêu cầu có nhiều kiểu giá trị trong changes (string, list string, object, list object)', () {
      final req = ProfileRequestMapper.fromJson({
        '_id': 'r1',
        'studentId': {'_id': 's1'},
        'studentName': 'Bé A',
        'className': 'Mầm 1',
        'status': 'rejected',
        'reviewNote': 'Vui lòng bổ sung số điện thoại',
        'createdAt': '2026-11-30T04:00:00.000Z',
        'changes': {
          'address': 'Số 2 Cầu Giấy',
          'allergies': [
            'Tôm',
            {'allergen': 'Sữa bò', 'note': 'Nhẹ'},
          ],
          'emergencyContact': {'name': 'Bố bé', 'phone': '0909111222'},
          'authorizedPickers': [
            {'fullName': 'Ông Nội', 'relationship': 'Ông', 'phone': '0912345678'},
          ],
        },
      });

      expect(req.id, 'r1');
      expect(req.studentId, 's1');
      expect(req.status, 'rejected');
      expect(req.reviewNote, 'Vui lòng bổ sung số điện thoại');
      expect(req.changes.length, 4);
      expect(req.changes.firstWhere((e) => e.field == 'address').displayValue, 'Số 2 Cầu Giấy');
      expect(req.changes.firstWhere((e) => e.field == 'allergies').displayValue, contains('Tôm'));
      expect(req.changes.firstWhere((e) => e.field == 'emergencyContact').displayValue, 'Bố bé · 0909111222');
      expect(req.changes.firstWhere((e) => e.field == 'authorizedPickers').displayValue, 'Ông Nội · Ông · 0912345678');
    });

    test('map an toàn khi changes null', () {
      final req = ProfileRequestMapper.fromJson({'_id': 'r2', 'studentId': 's1', 'changes': null});
      expect(req.changes, isEmpty);
      expect(req.status, 'pending');
    });
  });

  group('buildProfileChangesDiff', () {
    const baseline = StudentDetail(
      summary: StudentSummary(id: 's1', fullName: 'Bé A'),
      address: 'Địa chỉ cũ',
      bloodType: 'O+',
      allergies: ['Tôm'],
      diseaseNote: '',
      emergencyContactName: 'Mẹ',
      emergencyContactPhone: '0900000001',
      authorizedPickers: [AuthorizedPicker(id: 'p1', fullName: 'Mẹ', phone: '0900000001', relationship: 'Mẹ')],
    );

    test('chỉ trả các trường thực sự thay đổi so với baseline', () {
      final changes = buildProfileChangesDiff(
        baseline: baseline,
        input: const ProfileChangeFormInput(
          address: 'Địa chỉ mới',
          bloodType: 'o+',
          allergiesRaw: 'Tôm',
          diseaseNote: '',
          emergencyName: 'Mẹ',
          emergencyPhone: '0900000001',
          authorizedPickers: [EditablePickerInput(fullName: 'Mẹ', phone: '0900000001', relationship: 'Mẹ')],
        ),
      );
      expect(changes.keys, ['address']);
      expect(changes['address'], 'Địa chỉ mới');
    });

    test('không thay đổi gì → trả map rỗng', () {
      final changes = buildProfileChangesDiff(
        baseline: baseline,
        input: const ProfileChangeFormInput(
          address: 'Địa chỉ cũ',
          bloodType: 'O+',
          allergiesRaw: 'Tôm',
          diseaseNote: '',
          emergencyName: 'Mẹ',
          emergencyPhone: '0900000001',
          authorizedPickers: [EditablePickerInput(fullName: 'Mẹ', phone: '0900000001', relationship: 'Mẹ')],
        ),
      );
      expect(changes, isEmpty);
    });
  });
}
