import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/features/nutrition/data/mappers/nutrition_mapper.dart';

void main() {
  group('NutritionMapper', () {
    test('map thực đơn đầy đủ hỗ trợ cả items[] và dishName đơn, sắp xếp thứ tự ngày', () {
      final menu = NutritionMapper.weeklyMenu({
        '_id': 'm1',
        'classroomId': {'_id': 'c1', 'name': 'Mầm 1'},
        'className': 'Lớp Mầm 1',
        'weekNumber': 47,
        'startDate': '2026-11-16T00:00:00.000Z',
        'endDate': '2026-11-22T00:00:00.000Z',
        'status': 'published',
        'dietaryType': 'allergy_adjusted',
        'days': [
          {
            'dayOfWeek': 'wednesday',
            'breakfast': {'dishName': 'Phở gà', 'calories': 250},
            'lunch': {
              'mainDish': {'dishName': 'Thịt kho trứng'},
              'soupDish': {'dishName': 'Canh cải'},
            },
            'totalCalories': 600,
          },
          {
            'dayOfWeek': 'monday',
            'date': '2026-11-16T00:00:00.000Z',
            'breakfast': {
              'dishName': 'Cháo thịt',
              'items': [
                {'dishName': 'Cháo thịt bằm'},
                {'dishName': 'Sữa hạt'},
              ],
            },
            'morningSnack': {'dishName': 'Chuối tiêu'},
            'lunch': {
              'mainDishes': [
                {'dishName': 'Cá hồi sốt cam'},
              ],
              'stirFryDishes': [
                {'dishName': 'Su su xào'},
              ],
              'soupDishes': [
                {'dishName': 'Canh bí đỏ'},
              ],
              'desserts': [
                {'dishName': 'Cam tươi'},
              ],
            },
            'afternoonSnack': {
              'items': [
                {'dishName': 'Sữa chua'},
              ],
            },
            'totalCalories': 920,
          },
        ],
      });

      expect(menu.id, 'm1');
      expect(menu.classroomId, 'c1');
      expect(menu.days.length, 2);
      expect(menu.days.first.dayOfWeek, 'monday');
      expect(menu.days.first.breakfast.dishes, ['Cháo thịt bằm', 'Sữa hạt']);
      expect(menu.days.first.morningSnack.dishes, ['Chuối tiêu']);
      expect(menu.days.first.lunch.mainDishes, ['Cá hồi sốt cam']);
      expect(menu.days.first.lunch.stirFryDishes, ['Su su xào']);
      expect(menu.days.first.lunch.soupDishes, ['Canh bí đỏ']);
      expect(menu.days.first.lunch.desserts, ['Cam tươi']);
      expect(menu.days.first.afternoonSnack.dishes, ['Sữa chua']);
      expect(menu.days.first.totalCalories, 920);
      expect(menu.days.last.dayOfWeek, 'wednesday');
      expect(menu.days.last.breakfast.dishes, ['Phở gà']);
      expect(menu.days.last.lunch.mainDishes, ['Thịt kho trứng']);
    });

    test('map phòng thủ khi days rỗng hoặc trường null', () {
      final menu = NutritionMapper.weeklyMenu({
        '_id': 'm2',
        'classroomId': 'c2',
        'className': 'Lớp Chồi 1',
        'days': null,
      });
      expect(menu.id, 'm2');
      expect(menu.days, isEmpty);
      expect(menu.status, 'published');
    });

    test('map cảnh báo dị ứng lớp từ response top-level', () {
      final alerts = NutritionMapper.dietaryAlerts({
        'success': true,
        'classroomName': 'Lớp Mầm 1',
        'count': 1,
        'blockedAllergens': ['shrimp', 'peanut'],
        'data': [
          {
            'studentId': 's1',
            'studentName': 'Bé A',
            'allergies': [
              {'allergen': 'Tôm', 'severity': 'severe', 'note': 'Nổi mẩn'},
            ],
            'medicalReviewRequired': true,
            'medicalNote': 'Hạn chế đường',
          },
        ],
      });

      expect(alerts.classroomName, 'Lớp Mầm 1');
      expect(alerts.count, 1);
      expect(alerts.blockedAllergens, ['shrimp', 'peanut']);
      expect(alerts.alerts.single.studentName, 'Bé A');
      expect(alerts.alerts.single.allergies.single.severity, 'severe');
      expect(alerts.alerts.single.medicalReviewRequired, isTrue);
    });
  });
}
