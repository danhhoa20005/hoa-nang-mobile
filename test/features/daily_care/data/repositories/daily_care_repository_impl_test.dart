import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/daily_care/data/repositories/daily_care_repository_impl.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient client;
  late DailyCareRepositoryImpl repo;

  setUp(() {
    client = _MockApiClient();
    repo = DailyCareRepositoryImpl(client);
  });

  group('DailyCareRepositoryImpl', () {
    test('getClassCareReports trả danh sách khi server 200', () async {
      when(
        () => client.get(
          ApiEndpoints.careReports,
          query: {'classroomId': 'c1'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'success': true,
          'data': [
            {'_id': 'r1', 'classroomId': 'c1', 'dateKey': '2026-11-30', 'activities': 'Hát'},
          ],
        },
      );

      final result = await repo.getClassCareReports('c1');
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull!.single.content.activities, 'Hát');
    });

    test('saveClassCareReport trả ServerFailure khi server 500 (không giả thành công)', () async {
      when(
        () => client.put(ApiEndpoints.careReports, body: any(named: 'body')),
      ).thenThrow(const AppException(ServerFailure(statusCode: 500, message: 'Lỗi máy chủ')));

      const draft = CareReportDraft(
        classroomId: 'c1',
        dateKey: '2026-11-30',
        content: CareContent(activities: 'Vẽ'),
      );
      final result = await repo.saveClassCareReport(draft);
      expect(result.isSuccess, isFalse);
      expect(result.failureOrNull, isA<ServerFailure>());
    });

    test('getStudentDailyReports map AppException thành Failure', () async {
      when(
        () => client.get(ApiEndpoints.studentDailyReports('s1'), cancellation: any(named: 'cancellation')),
      ).thenThrow(const AppException(ForbiddenFailure(message: 'Không có quyền')));

      final result = await repo.getStudentDailyReports('s1');
      expect(result.failureOrNull, isA<ForbiddenFailure>());
    });

    test('saveStudentDailyReport gọi đúng endpoint và trả message', () async {
      when(
        () => client.put(ApiEndpoints.studentDailyReports('s1'), body: any(named: 'body')),
      ).thenAnswer((_) async => {'success': true, 'message': 'Đã lưu nhật ký'});

      final result = await repo.saveStudentDailyReport(
        studentId: 's1',
        dateKey: '2026-11-30',
        content: const CareContent(meals: 'Ăn tốt'),
      );
      expect(result.valueOrNull, 'Đã lưu nhật ký');
    });
  });
}
