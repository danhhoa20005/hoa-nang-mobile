import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/allergy_safety_parser.dart';
import 'package:school_mobile/features/classrooms/data/repositories/classroom_repository_impl.dart';
import 'package:school_mobile/features/kitchen_ops/data/mappers/kitchen_daily_mapper.dart';
import 'package:school_mobile/features/nutrition/data/mappers/nutrition_mapper.dart';
import 'package:school_mobile/features/principal_ops/data/mappers/principal_dashboard_mapper.dart';
import 'package:school_mobile/features/students/data/mappers/student_mapper.dart';
import 'package:school_mobile/features/teacher_home/data/mappers/teacher_home_mapper.dart';

Matcher _throwsMalformed() =>
    throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>()));

void main() {
  group('AllergySafetyParser — core fail-closed primitives (HN9-004)', () {
    test('chấp nhận dữ liệu hợp lệ (null, mảng rỗng, String, Map với mild/moderate/severe)', () {
      expect(AllergySafetyParser.parseStrictAllergyEntries(null), isEmpty);
      expect(AllergySafetyParser.parseStrictAllergyEntries(const <Object?>[]), isEmpty);

      final entries = AllergySafetyParser.parseStrictAllergyEntries([
        'Đậu phộng',
        {'allergen': 'Hải sản', 'severity': 'SEVERE', 'note': 'Sốc phản vệ'},
        {'name': 'Sữa bò', 'severity': ''},
      ]);
      expect(entries, hasLength(3));
      expect(entries[0].allergen, 'Đậu phộng');
      expect(entries[0].severity, 'moderate');
      expect(entries[1].allergen, 'Hải sản');
      expect(entries[1].severity, 'severe');
      expect(entries[1].note, 'Sốc phản vệ');
      expect(entries[2].allergen, 'Sữa bò');
      expect(entries[2].severity, 'moderate');
    });

    test(
      'từ chối non-list, mixed [valid, 999], blank allergen, sai kiểu allergen/disease, thiếu studentId & severity lạ',
      () {
        expect(() => AllergySafetyParser.parseStrictAllergyEntries('peanut'), _throwsMalformed());
        expect(() => AllergySafetyParser.parseStrictAllergyEntries(['Tôm', 999]), _throwsMalformed());
        expect(() => AllergySafetyParser.parseStrictAllergyEntries(['   ']), _throwsMalformed());
        expect(
          () => AllergySafetyParser.parseStrictAllergyEntries([
            {'allergen': 123},
          ]),
          _throwsMalformed(),
        );
        expect(
          () => AllergySafetyParser.parseStrictAllergyEntries([
            {'allergen': '', 'note': 'Chỉ có ghi chú'},
          ]),
          _throwsMalformed(),
        );
        expect(
          () => AllergySafetyParser.parseStrictAllergyEntries([
            {'allergen': 'Tôm', 'severity': 'unknown_level'},
          ]),
          _throwsMalformed(),
        );
        expect(
          () => AllergySafetyParser.parseStrictAllergyEntries([
            {'allergen': 'Tôm', 'severity': 999},
          ]),
          _throwsMalformed(),
        );
        expect(() => AllergySafetyParser.requireStudentId({'studentName': 'Bé Không Mã'}), _throwsMalformed());
        expect(() => AllergySafetyParser.requireStudentId({'studentId': '   '}), _throwsMalformed());
        expect(() => AllergySafetyParser.parseStrictDiseaseEntry(999), _throwsMalformed());
        expect(() => AllergySafetyParser.parseStrictDiseaseEntry({'name': 999}), _throwsMalformed());
      },
    );
  });

  group('HN9-004 — 6 Allergy & Dietary Mappers Fail-Closed Enforcement', () {
    test('1. ClassroomRepositoryImpl.mapDietaryAlertMap chặn thiếu studentId, mixed [valid, 999], severity lạ & disease hỏng', () {
      // Thiếu studentId không được bỏ qua im lặng
      expect(
        () => ClassroomRepositoryImpl.mapDietaryAlertMap({
          'data': [
            {
              'studentName': 'Bé Thiếu Mã',
              'allergies': ['Đậu phộng'],
            },
          ],
        }),
        _throwsMalformed(),
      );

      // Mixed [valid, 999]
      expect(
        () => ClassroomRepositoryImpl.mapDietaryAlertMap({
          'data': [
            {
              'studentId': 's1',
              'allergies': ['Đậu phộng', 999],
            },
          ],
        }),
        _throwsMalformed(),
      );

      // Blank allergen hoặc chỉ có note không có allergen
      expect(
        () => ClassroomRepositoryImpl.mapDietaryAlertMap({
          'data': [
            {
              'studentId': 's1',
              'allergies': [
                {'allergen': '   ', 'note': 'Dị ứng nặng'},
              ],
            },
          ],
        }),
        _throwsMalformed(),
      );

      // Unknown severity
      expect(
        () => ClassroomRepositoryImpl.mapDietaryAlertMap({
          'data': [
            {
              'studentId': 's1',
              'allergies': [
                {'allergen': 'Tôm', 'severity': 'critical'},
              ],
            },
          ],
        }),
        _throwsMalformed(),
      );

      // Wrong-type disease / medicalNote
      expect(
        () => ClassroomRepositoryImpl.mapDietaryAlertMap({
          'data': [
            {'studentId': 's1', 'allergies': const <Object?>[], 'disease': 999},
          ],
        }),
        _throwsMalformed(),
      );
      expect(
        () => ClassroomRepositoryImpl.mapDietaryAlertMap({
          'data': [
            {'studentId': 's1', 'allergies': const <Object?>[], 'medicalNote': 123},
          ],
        }),
        _throwsMalformed(),
      );
    });

    test('2. StudentMapper.detail chặn non-list, mixed [valid, 999], blank/wrong-type allergen, severity lạ & disease sai kiểu', () {
      expect(
        () => StudentMapper.detail({'_id': 's1', 'fullName': 'Bé A', 'allergies': 'Đậu phộng'}),
        _throwsMalformed(),
      );
      expect(
        () => StudentMapper.detail({
          '_id': 's1',
          'fullName': 'Bé A',
          'allergies': ['Đậu phộng', 999],
        }),
        _throwsMalformed(),
      );
      expect(
        () => StudentMapper.detail({
          '_id': 's1',
          'fullName': 'Bé A',
          'allergies': ['   '],
        }),
        _throwsMalformed(),
      );
      expect(
        () => StudentMapper.detail({
          '_id': 's1',
          'fullName': 'Bé A',
          'allergies': [
            {'allergen': 999, 'severity': 'severe'},
          ],
        }),
        _throwsMalformed(),
      );
      expect(
        () => StudentMapper.detail({
          '_id': 's1',
          'fullName': 'Bé A',
          'allergies': [
            {'allergen': '', 'note': 'Chỉ có note'},
          ],
        }),
        _throwsMalformed(),
      );
      expect(
        () => StudentMapper.detail({
          '_id': 's1',
          'fullName': 'Bé A',
          'allergies': [
            {'allergen': 'Hải sản', 'severity': 'life_threatening'},
          ],
        }),
        _throwsMalformed(),
      );
      expect(() => StudentMapper.detail({'_id': 's1', 'fullName': 'Bé A', 'disease': 404}), _throwsMalformed());
      expect(
        () => StudentMapper.detail({
          '_id': 's1',
          'fullName': 'Bé A',
          'disease': {'name': 123},
        }),
        _throwsMalformed(),
      );
      expect(
        () => StudentMapper.detail({
          '_id': 's1',
          'fullName': 'Bé A',
          'disease': ['Hen nhẹ', 999],
        }),
        _throwsMalformed(),
      );
    });

    test('3. TeacherHomeMapper.dietaryAlerts chặn thiếu studentId, blockedAllergens hỏng, mixed [valid, 999] & severity lạ', () {
      expect(
        () => TeacherHomeMapper.dietaryAlerts({
          'data': [
            {
              'studentName': 'Bé Không Mã',
              'allergies': ['Sữa bò'],
            },
          ],
        }),
        _throwsMalformed(),
      );
      expect(
        () => TeacherHomeMapper.dietaryAlerts({'blockedAllergens': 'peanut', 'data': const <Object?>[]}),
        _throwsMalformed(),
      );
      expect(
        () => TeacherHomeMapper.dietaryAlerts({
          'data': [
            {
              'studentId': 's1',
              'allergies': ['Sữa bò', 999],
            },
          ],
        }),
        _throwsMalformed(),
      );
      expect(
        () => TeacherHomeMapper.dietaryAlerts({
          'data': [
            {
              'studentId': 's1',
              'allergies': [
                {'allergen': 'Đậu phộng', 'severity': 'unknown_level'},
              ],
            },
          ],
        }),
        _throwsMalformed(),
      );
      expect(
        () => TeacherHomeMapper.dietaryAlerts({
          'data': [
            {
              'studentId': 's1',
              'allergies': [
                {'allergen': 999},
              ],
            },
          ],
        }),
        _throwsMalformed(),
      );
      expect(
        () => TeacherHomeMapper.dietaryAlerts({
          'data': [
            {'studentId': 's1', 'allergies': const <Object?>[], 'medicalNote': true},
          ],
        }),
        _throwsMalformed(),
      );
    });

    test('4. NutritionMapper (dietaryAlerts & weeklyMenu) chặn thiếu studentId, severity lạ, allergensExcluded/warnings hỏng', () {
      expect(
        () => NutritionMapper.dietaryAlerts({
          'data': [
            {
              'studentName': 'Bé Thiếu Mã',
              'allergies': ['Tôm'],
            },
          ],
        }),
        _throwsMalformed(),
      );
      expect(
        () => NutritionMapper.dietaryAlerts({
          'blockedAllergens': [999],
          'data': const <Object?>[],
        }),
        _throwsMalformed(),
      );
      expect(
        () => NutritionMapper.dietaryAlerts({
          'data': [
            {
              'studentId': 's1',
              'allergies': ['Tôm', 999],
            },
          ],
        }),
        _throwsMalformed(),
      );
      expect(
        () => NutritionMapper.dietaryAlerts({
          'data': [
            {
              'studentId': 's1',
              'allergies': [
                {'allergen': 'Tôm', 'severity': 'extreme'},
              ],
            },
          ],
        }),
        _throwsMalformed(),
      );
      expect(() => NutritionMapper.weeklyMenu({'_id': 'm1', 'allergensExcluded': 'shrimp'}), _throwsMalformed());
      expect(() => NutritionMapper.weeklyMenu({'_id': 'm1', 'medicalNotes': 12345}), _throwsMalformed());
      expect(
        () => NutritionMapper.weeklyMenu({
          '_id': 'm1',
          'allergyWarnings': [
            {'studentName': 'Bé Thiếu Mã', 'allergenMatched': 'Tôm', 'dishName': 'Cháo tôm'},
          ],
        }),
        _throwsMalformed(),
      );
    });

    test(
      '5. KitchenDailyMapper.dietaryAlerts chặn thiếu studentId, blockedAllergens hỏng, blank allergen & severity lạ',
      () {
        expect(
          () => KitchenDailyMapper.dietaryAlerts('c1', {
            'data': [
              {
                'studentName': 'Bé Thiếu Mã',
                'allergies': ['Trứng'],
              },
            ],
          }),
          _throwsMalformed(),
        );
        expect(
          () => KitchenDailyMapper.dietaryAlerts('c1', {'blockedAllergens': 'egg', 'data': const <Object?>[]}),
          _throwsMalformed(),
        );
        expect(
          () => KitchenDailyMapper.dietaryAlerts('c1', {
            'data': [
              {
                'studentId': 's1',
                'allergies': ['Trứng', 999],
              },
            ],
          }),
          _throwsMalformed(),
        );
        expect(
          () => KitchenDailyMapper.dietaryAlerts('c1', {
            'data': [
              {
                'studentId': 's1',
                'allergies': ['   '],
              },
            ],
          }),
          _throwsMalformed(),
        );
        expect(
          () => KitchenDailyMapper.dietaryAlerts('c1', {
            'data': [
              {
                'studentId': 's1',
                'allergies': [
                  {'allergen': 'Trứng', 'severity': 'unknown_level'},
                ],
              },
            ],
          }),
          _throwsMalformed(),
        );
      },
    );

    test(
      '6. PrincipalDashboardMapper._boardingFromJson chặn allergyStudents sai kiểu, thiếu studentId & allergens hỏng',
      () {
        expect(
          () => PrincipalDashboardMapper.executiveSummaryFromJson({
            'boardingAndKitchen': {'allergyStudents': 'not-a-list'},
          }),
          _throwsMalformed(),
        );
        expect(
          () => PrincipalDashboardMapper.executiveSummaryFromJson({
            'boardingAndKitchen': {
              'allergyStudents': [
                {
                  'studentId': 's1',
                  'allergens': ['Tôm'],
                },
                999,
              ],
            },
          }),
          _throwsMalformed(),
        );
        expect(
          () => PrincipalDashboardMapper.executiveSummaryFromJson({
            'boardingAndKitchen': {
              'allergyStudents': [
                {
                  'studentName': 'Bé Thiếu Mã',
                  'allergens': ['Tôm'],
                },
              ],
            },
          }),
          _throwsMalformed(),
        );
        expect(
          () => PrincipalDashboardMapper.executiveSummaryFromJson({
            'boardingAndKitchen': {
              'allergyStudents': [
                {'studentId': 's1', 'allergens': 'Tôm'},
              ],
            },
          }),
          _throwsMalformed(),
        );
        expect(
          () => PrincipalDashboardMapper.executiveSummaryFromJson({
            'boardingAndKitchen': {
              'allergyStudents': [
                {
                  'studentId': 's1',
                  'allergens': ['Tôm', 999],
                },
              ],
            },
          }),
          _throwsMalformed(),
        );
        expect(
          () => PrincipalDashboardMapper.executiveSummaryFromJson({
            'boardingAndKitchen': {
              'allergyStudents': [
                {
                  'studentId': 's1',
                  'allergens': ['   '],
                },
              ],
            },
          }),
          _throwsMalformed(),
        );
      },
    );
  });
}
