import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/features/students/data/models/student_detail_model.dart';
import 'package:hoa_nang_mobile/features/students/data/models/student_summary_model.dart';
import 'package:hoa_nang_mobile/features/students/domain/entities/student_health_info.dart';

void main() {
  group('StudentSummaryModel & StudentDetailModel', () {
    test('StudentSummaryModel giải mã đúng dữ liệu mode=list', () {
      final json = <String, dynamic>{
        '_id': 'st_01',
        'studentCode': 'HS-2026-0001',
        'fullName': 'Bé Nguyễn Minh An',
        'birthDate': '2022-05-12',
        'gender': 'female',
        'currentClassroomId': 'cls_mam_1',
        'currentClassName': 'Lớp Mầm 1',
        'status': 'enrolled',
      };

      final summary = StudentSummaryModel.fromJson(json).toEntity();

      expect(summary.id, 'st_01');
      expect(summary.studentCode, 'HS-2026-0001');
      expect(summary.fullName, 'Bé Nguyễn Minh An');
      expect(summary.classroomId, 'cls_mam_1');
      expect(summary.className, 'Lớp Mầm 1');
      expect(summary.genderLabel, 'Bé gái');
      expect(summary.isEnrolled, isTrue);
    });

    test(
      'StudentDetailModel giải mã đầy đủ sức khỏe và người đón hợp lệ ở mode=detail',
      () {
        final json = <String, dynamic>{
          '_id': 'st_01',
          'studentCode': 'HS-2026-0001',
          'fullName': 'Bé Nguyễn Minh An',
          'birthDate': '2022-05-12',
          'gender': 'female',
          'currentClassroomId': 'cls_mam_1',
          'currentClassName': 'Lớp Mầm 1',
          'status': 'enrolled',
          'schoolYear': '2025-2026',
          'notes': 'Bé thích vẽ tranh và nghe kể chuyện',
          'allergies': <dynamic>[
            <String, dynamic>{
              'allergen': 'Hải sản',
              'severity': 'high',
              'note': 'Nổi mề đay',
            },
            <String, dynamic>{'allergen': 'Đậu phộng', 'severity': 'moderate'},
          ],
          'emergencyContact': <String, dynamic>{
            'name': 'Nguyễn Thị Lan',
            'phone': '0901234567',
            'relationship': 'Mẹ',
          },
          'authorizedPickers': <dynamic>[
            <String, dynamic>{
              '_id': 'pk_01',
              'fullName': 'Trần Văn Nam',
              'relationship': 'Ông ngoại',
              'phone': '0912345678',
              'vehiclePlate': '59A-123.45',
            },
          ],
        };

        final detail = StudentDetailModel.fromJson(json).toEntity();

        expect(detail.summary.id, 'st_01');
        expect(detail.schoolYear, '2025-2026');
        expect(detail.notes, 'Bé thích vẽ tranh và nghe kể chuyện');
        expect(detail.healthInfo.allergies, const [
          StudentAllergyItem(
            allergen: 'Hải sản',
            severity: 'high',
            note: 'Nổi mề đay',
          ),
          StudentAllergyItem(allergen: 'Đậu phộng', severity: 'moderate'),
        ]);
        expect(detail.healthInfo.emergencyContactName, 'Nguyễn Thị Lan');
        expect(detail.authorizedPickers.length, 1);
        expect(detail.authorizedPickers.first.fullName, 'Trần Văn Nam');
        expect(detail.authorizedPickers.first.relationship, 'Ông ngoại');
      },
    );
  });
}
