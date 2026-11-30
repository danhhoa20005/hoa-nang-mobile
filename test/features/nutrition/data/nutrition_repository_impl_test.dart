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
    test('getMenus thành công trả danh sách WeeklyMenu', () async {
      when(() => client.get(ApiEndpoints.menus, cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'success': true,
          'data': [
            {'_id': 'm1', 'className': 'Mầm 1', 'weekNumber': 47, 'days': <Object?>[]},
          ],
        },
      );

      final result = await repo.getMenus();
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull!.single.id, 'm1');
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
  });
}
