import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/features/profile_requests/domain/entities/profile_change_request.dart';
import 'package:school_mobile/features/students/data/mappers/student_mapper.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';

void main() {
  test('StudentMapper đọc đủ healthInsuranceCode, ethnicity, birthPlace, emergencyContact.relationship từ Khoa', () {
    final detail = StudentMapper.detail({
      '_id': 's1',
      'fullName': 'Bé Minh Khôi',
      'healthInsuranceCode': 'TE1790123456789',
      'ethnicity': 'Kinh',
      'nationality': 'Việt Nam',
      'birthPlace': 'TP. Hồ Chí Minh',
      'emergencyContact': {'name': 'Mẹ Lan', 'phone': '0901234567', 'relationship': 'Mẹ'},
    });

    expect(detail.healthInsuranceCode, 'TE1790123456789');
    expect(detail.ethnicity, 'Kinh');
    expect(detail.birthPlace, 'TP. Hồ Chí Minh');
    expect(detail.emergencyContactRelationship, 'Mẹ');
  });

  test('buildProfileChangesDiff bảo toàn emergencyContact.relationship và diff healthInsuranceCode', () {
    const baseline = StudentDetail(
      summary: StudentSummary(id: 's1', fullName: 'Bé Minh Khôi'),
      address: '123 Lê Lợi',
      healthInsuranceCode: 'TE1790000000001',
      emergencyContactName: 'Mẹ Lan',
      emergencyContactPhone: '0901234567',
      emergencyContactRelationship: 'Mẹ',
    );

    final diff = buildProfileChangesDiff(
      baseline: baseline,
      input: const ProfileChangeFormInput(
        address: '123 Lê Lợi',
        bloodType: '',
        allergiesRaw: '',
        diseaseNote: '',
        emergencyName: 'Mẹ Lan',
        emergencyPhone: '0909998888',
        healthInsuranceCode: 'te1790000000999',
        authorizedPickers: [],
      ),
    );

    expect(diff['healthInsuranceCode'], 'TE1790000000999');
    expect(diff['emergencyContact'], {'name': 'Mẹ Lan', 'phone': '0909998888', 'relationship': 'Mẹ'});
  });
}
