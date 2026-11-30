import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/students/data/mappers/student_mapper.dart';
import 'package:school_mobile/features/students/data/repositories/student_repository_impl.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  group('StudentMapper', () {
    test('đọc đầy đủ summary & detail với cả dạng string và object populate', () {
      final detail = StudentMapper.detail({
        '_id': 's1',
        'studentCode': '09',
        'fullName': 'Bé Trần Gia Hân',
        'birthDate': '2023-03-15T00:00:00.000Z',
        'gender': 'female',
        'currentClassroomId': {'_id': 'c1', 'name': 'Lớp Mầm 1'},
        'currentClassName': 'Lớp Mầm 1',
        'status': 'enrolled',
        'address': 'Cầu Giấy, Hà Nội',
        'bloodType': 'O+',
        'allergies': [
          'Đậu phộng',
          {'allergen': 'Tôm', 'severity': 'severe', 'note': 'Nổi mẩn'},
          123,
        ],
        'disease': {'name': 'Hen nhẹ', 'medication': 'Ventolin', 'note': ''},
        'emergencyContact': {'name': 'Ông Nội', 'phone': '0909111222'},
        'growthRecords': [
          {'_id': 'g2', 'month': '2026-11', 'heightCm': 98.5, 'weightKg': 15.2, 'note': 'Tốt'},
          {'_id': 'g1', 'measuredAt': '2026-10-05T00:00:00.000Z', 'heightCm': 97, 'weightKg': 14.8},
        ],
        'vaccinations': [
          {'_id': 'v1', 'vaccineName': 'Cúm mùa', 'doseNumber': 2, 'vaccinatedDate': '2026-09-01T00:00:00.000Z'},
          {'_id': 'v2', 'name': 'Sởi', 'note': 'Đã tiêm'},
        ],
        'authorizedPickers': [
          {'_id': 'p1', 'fullName': 'Mẹ', 'phone': '0909888777', 'relationship': 'Mẹ', 'isActive': true},
          {'_id': 'p2', 'fullName': 'Đã gỡ', 'isActive': false},
        ],
      });

      expect(detail.summary.id, 's1');
      expect(detail.summary.classroomId, 'c1');
      expect(detail.allergies, ['Đậu phộng', 'Tôm — Nổi mẩn']);
      expect(detail.diseaseNote, 'Hen nhẹ · Ventolin');
      expect(detail.hasHealthAlert, isTrue);
      expect(detail.emergencyContactName, 'Ông Nội');
      expect(detail.growthRecords.map((g) => g.id), ['g1', 'g2']);
      expect(detail.growthRecords.last.heightCm, 98.5);
      expect(detail.vaccinations.first.name, 'Cúm mùa (mũi 2)');
      expect(detail.vaccinations.last.name, 'Sởi');
      expect(detail.authorizedPickers, hasLength(1));
      expect(detail.authorizedPickers.single.id, 'p1');
    });

    test('xử lý dữ liệu thiếu / null an toàn', () {
      final detail = StudentMapper.detail({'_id': 's2', 'fullName': 'Bé B'});
      expect(detail.allergies, isEmpty);
      expect(detail.hasHealthAlert, isFalse);
      expect(detail.growthRecords, isEmpty);
      expect(detail.authorizedPickers, isEmpty);
    });
  });

  group('StudentRepositoryImpl', () {
    late _MockApiClient client;
    late StudentRepositoryImpl repo;

    setUp(() {
      client = _MockApiClient();
      repo = StudentRepositoryImpl(client);
    });

    test('getMyChildren & getClassStudents & getStudentDetail', () async {
      when(
        () => client.get(
          ApiEndpoints.students,
          query: {'limit': 50},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 's1', 'fullName': 'Bé A'},
          ],
        },
      );
      final kids = await repo.getMyChildren();
      expect(kids.valueOrNull, hasLength(1));

      when(
        () => client.get(
          ApiEndpoints.students,
          query: {'classroomId': 'c1', 'search': 'an', 'page': 1, 'limit': 50},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 's1', 'fullName': 'Bé An'},
          ],
          'pagination': {'page': 1, 'limit': 50, 'total': 2, 'totalPages': 2},
        },
      );
      final page = await repo.getClassStudents(classroomId: 'c1', search: 'an');
      expect(page.valueOrNull?.hasMore, isTrue);
      expect(page.valueOrNull?.total, 2);

      when(
        () => client.get(ApiEndpoints.student('s-other'), cancellation: any(named: 'cancellation')),
      ).thenThrow(const AppException(NotFoundFailure()));
      final err = await repo.getStudentDetail('s-other');
      expect(err.failureOrNull, isA<NotFoundFailure>());
    });
  });
}
