import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/nutrition/data/repositories/nutrition_repository_impl.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient client;
  late NutritionRepositoryImpl repo;

  setUp(() {
    client = _MockApiClient();
    repo = NutritionRepositoryImpl(client);
  });

  group('NutritionRepositoryImpl', () {
    test('getMenus thành công trả danh sách WeeklyMenu và gửi query classroomId khi có', () async {
      when(() => client.get(ApiEndpoints.menus, cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'success': true,
          'data': [
            {'_id': 'm1', 'className': 'Mầm 1', 'weekNumber': 47, 'status': 'published', 'days': <Object?>[]},
          ],
        },
      );

      final result = await repo.getMenus();
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull!.single.id, 'm1');
      expect(result.valueOrNull!.single.isPublished, isTrue);

      when(
        () => client.get(
          ApiEndpoints.menus,
          query: {'classroomId': 'c1'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'success': true,
          'data': [
            {
              '_id': 'm2',
              'classroomId': 'c1',
              'className': 'Mầm 1',
              'weekNumber': 48,
              'status': 'published',
              'days': <Object?>[],
            },
          ],
        },
      );
      final scoped = await repo.getMenus(classroomId: 'c1');
      expect(scoped.isSuccess, isTrue);
      expect(scoped.valueOrNull!.single.id, 'm2');
    });

    test('getMenus trả Failure khi ApiClient ném AppException', () async {
      when(
        () => client.get(ApiEndpoints.menus, cancellation: any(named: 'cancellation')),
      ).thenThrow(const AppException(NetworkFailure()));

      final result = await repo.getMenus();
      expect(result.failureOrNull, const NetworkFailure());
    });

    test('getClassroomDietaryAlerts thành công và lỗi 403', () async {
      when(() => client.get(ApiEndpoints.dietaryAlerts('c1'), cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'success': true,
          'classroomName': 'Mầm 1',
          'count': 0,
          'blockedAllergens': <Object?>[],
          'data': <Object?>[],
        },
      );

      final ok = await repo.getClassroomDietaryAlerts('c1');
      expect(ok.isSuccess, isTrue);
      expect(ok.valueOrNull!.classroomName, 'Mầm 1');

      when(
        () => client.get(ApiEndpoints.dietaryAlerts('c2'), cancellation: any(named: 'cancellation')),
      ).thenThrow(const AppException(ForbiddenFailure()));
      final err = await repo.getClassroomDietaryAlerts('c2');
      expect(err.failureOrNull, const ForbiddenFailure());
    });

    test('getMealServings gửi query date và chặn response không phải JSON map', () async {
      when(
        () => client.get(
          ApiEndpoints.mealServingsOperations,
          query: {'date': '2026-11-30'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'success': true,
          'data': [
            {
              '_id': 'ms-1',
              'dateKey': '2026-11-30',
              'classroomId': 'c1',
              'plannedAtCook': 20,
              'cookedCount': 20,
              'deliveredCount': 20,
              'deliveredAt': '2026-11-30T04:00:00.000Z',
            },
          ],
        },
      );

      final ok = await repo.getMealServings(dateKey: '2026-11-30');
      expect(ok.isSuccess, isTrue);
      expect(ok.valueOrNull!.single.canConfirmReceived, isTrue);

      when(
        () => client.get(
          ApiEndpoints.mealServingsOperations,
          query: {'date': '2026-11-29'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => '<html>200</html>');
      final bad = await repo.getMealServings(dateKey: '2026-11-29');
      expect(bad.failureOrNull, isA<MalformedResponseFailure>());
    });

    test('getPlannedClassServings gọi GET /nutrition/servings/daily và trích recommendedServings', () async {
      when(
        () => client.get(
          ApiEndpoints.mealServingsDaily,
          query: {'date': '2026-11-30'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'success': true,
          'data': {
            'dateKey': '2026-11-30',
            'classBreakdown': [
              {'classroomId': 'c1', 'recommendedServings': 23},
            ],
          },
        },
      );

      final planned = await repo.getPlannedClassServings(classroomId: 'c1', dateKey: '2026-11-30');
      expect(planned.isSuccess, isTrue);
      expect(planned.valueOrNull, 23);
    });

    test('confirmMealReceived gửi PUT đúng endpoint, trim note và đọc data map', () async {
      when(
        () => client.put(
          ApiEndpoints.mealServingReceived('c1'),
          body: {'date': '2026-11-30', 'count': 19, 'note': 'Thiếu 1 suất'},
        ),
      ).thenAnswer(
        (_) async => {
          'success': true,
          'data': {
            '_id': 'ms-1',
            'dateKey': '2026-11-30',
            'classroomId': 'c1',
            'plannedAtCook': 20,
            'cookedCount': 20,
            'deliveredCount': 20,
            'deliveredAt': '2026-11-30T04:00:00.000Z',
            'receivedCount': 19,
            'receivedAt': '2026-11-30T04:10:00.000Z',
          },
        },
      );

      final ok = await repo.confirmMealReceived(
        classroomId: 'c1',
        dateKey: '2026-11-30',
        count: 19,
        note: '  Thiếu 1 suất  ',
      );
      expect(ok.isSuccess, isTrue);
      expect(ok.valueOrNull!.isReceived, isTrue);
      expect(ok.valueOrNull!.receivedCount, 19);
    });
  });
}
