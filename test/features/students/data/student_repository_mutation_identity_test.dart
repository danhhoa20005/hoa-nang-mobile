import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/students/data/repositories/student_repository_impl.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';

class _MockApiClient extends Mock implements ApiClient {}

Map<String, Object?> _studentEnvelope(String id, {String fullName = 'Bé An'}) => {
  'success': true,
  'data': {'_id': id, 'fullName': fullName, 'status': 'enrolled'},
};

void main() {
  late _MockApiClient client;
  late StudentRepositoryImpl repo;

  setUp(() {
    client = _MockApiClient();
    repo = StudentRepositoryImpl(client);
  });

  group('HN9-007 — StudentRepositoryImpl Post-Mutation studentId Identity Guard', () {
    test('từ chối studentId rỗng trước khi gọi API trên cả 5 thao tác ghi hồ sơ & sức khỏe', () async {
      const editInput = UpdateStudentTeacherInput(notes: 'Cập nhật');
      const growthInput = UpsertGrowthRecordInput(month: '2026-12', weightKg: 15, heightCm: 98);
      const vaxInput = CreateVaccinationInput(vaccineName: 'Cúm mùa');

      expect((await repo.updateStudentByTeacher('   ', editInput)).failureOrNull, isA<ValidationFailure>());
      expect((await repo.upsertGrowthRecord('   ', growthInput)).failureOrNull, isA<ValidationFailure>());
      expect((await repo.deleteGrowthRecord('   ', 'g1')).failureOrNull, isA<ValidationFailure>());
      expect((await repo.deleteGrowthRecord('s1', '   ')).failureOrNull, isA<ValidationFailure>());
      expect((await repo.addVaccination('   ', vaxInput)).failureOrNull, isA<ValidationFailure>());
      expect((await repo.deleteVaccination('   ', 'v1')).failureOrNull, isA<ValidationFailure>());
      expect((await repo.deleteVaccination('s1', '   ')).failureOrNull, isA<ValidationFailure>());

      verifyZeroInteractions(client);
    });

    test('chấp nhận khi cả 5 thao tác ghi trả về đúng detail.summary.id == targetStudentId', () async {
      when(() => client.put(ApiEndpoints.student('s1'), body: any(named: 'body')))
          .thenAnswer((_) async => _studentEnvelope('s1'));
      when(() => client.post(ApiEndpoints.studentGrowthRecords('s1'), body: any(named: 'body')))
          .thenAnswer((_) async => _studentEnvelope('s1'));
      when(() => client.delete(ApiEndpoints.studentGrowthRecordById('s1', 'g1')))
          .thenAnswer((_) async => _studentEnvelope('s1'));
      when(() => client.post(ApiEndpoints.studentVaccinations('s1'), body: any(named: 'body')))
          .thenAnswer((_) async => _studentEnvelope('s1'));
      when(() => client.delete(ApiEndpoints.studentVaccinationById('s1', 'v1')))
          .thenAnswer((_) async => _studentEnvelope('s1'));

      expect(
        (await repo.updateStudentByTeacher(
          ' s1 ',
          const UpdateStudentTeacherInput(notes: 'OK'),
        )).valueOrNull?.summary.id,
        's1',
      );
      expect(
        (await repo.upsertGrowthRecord(
          's1',
          const UpsertGrowthRecordInput(month: '2026-12', weightKg: 15, heightCm: 98),
        )).valueOrNull?.summary.id,
        's1',
      );
      expect((await repo.deleteGrowthRecord('s1', 'g1')).valueOrNull?.summary.id, 's1');
      expect(
        (await repo.addVaccination('s1', const CreateVaccinationInput(vaccineName: 'Cúm mùa'))).valueOrNull?.summary.id,
        's1',
      );
      expect((await repo.deleteVaccination('s1', 'v1')).valueOrNull?.summary.id, 's1');
    });

    test(
      'ném MalformedResponseFailure khi bất kỳ thao tác ghi nào trả về hồ sơ của học sinh khác (s2 != s1)',
      () async {
        when(() => client.put(ApiEndpoints.student('s1'), body: any(named: 'body')))
            .thenAnswer((_) async => _studentEnvelope('s2-other-student', fullName: 'Bé Khác'));
        when(() => client.post(ApiEndpoints.studentGrowthRecords('s1'), body: any(named: 'body')))
            .thenAnswer((_) async => _studentEnvelope('s2-other-student', fullName: 'Bé Khác'));
        when(() => client.delete(ApiEndpoints.studentGrowthRecordById('s1', 'g1')))
            .thenAnswer((_) async => _studentEnvelope('s2-other-student', fullName: 'Bé Khác'));
        when(() => client.post(ApiEndpoints.studentVaccinations('s1'), body: any(named: 'body')))
            .thenAnswer((_) async => _studentEnvelope('s2-other-student', fullName: 'Bé Khác'));
        when(() => client.delete(ApiEndpoints.studentVaccinationById('s1', 'v1')))
            .thenAnswer((_) async => _studentEnvelope('s2-other-student', fullName: 'Bé Khác'));

        final r1 = await repo.updateStudentByTeacher('s1', const UpdateStudentTeacherInput(notes: 'OK'));
        final r2 = await repo.upsertGrowthRecord(
          's1',
          const UpsertGrowthRecordInput(month: '2026-12', weightKg: 15, heightCm: 98),
        );
        final r3 = await repo.deleteGrowthRecord('s1', 'g1');
        final r4 = await repo.addVaccination('s1', const CreateVaccinationInput(vaccineName: 'Cúm mùa'));
        final r5 = await repo.deleteVaccination('s1', 'v1');

        expect(r1.failureOrNull, isA<MalformedResponseFailure>());
        expect(r2.failureOrNull, isA<MalformedResponseFailure>());
        expect(r3.failureOrNull, isA<MalformedResponseFailure>());
        expect(r4.failureOrNull, isA<MalformedResponseFailure>());
        expect(r5.failureOrNull, isA<MalformedResponseFailure>());
      },
    );
  });
}
