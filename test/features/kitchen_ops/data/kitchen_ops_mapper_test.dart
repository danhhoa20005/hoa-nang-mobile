import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/features/kitchen_ops/data/mappers/kitchen_daily_mapper.dart';
import 'package:school_mobile/features/kitchen_ops/data/mappers/kitchen_inventory_mapper.dart';
import 'package:school_mobile/features/kitchen_ops/data/mappers/kitchen_menu_mapper.dart';
import 'package:school_mobile/features/kitchen_ops/data/mappers/kitchen_safety_mapper.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_menu_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_safety_entities.dart';

void main() {
  group('KitchenDailyMapper', () {
    test('đọc kế hoạch suất ăn ngày, lớp chưa điểm danh xong, vận hành và đối soát', () {
      final plan = KitchenDailyMapper.dailyServingPlan({
        'success': true,
        'data': {
          'dateKey': '2026-12-03',
          'totalEnrolledStudents': 50,
          'totalStudentsPresent': 44,
          'totalAbsentStudents': 3,
          'totalUnmarkedStudents': 3,
          'totalRecommendedServings': 44,
          'classBreakdown': [
            {
              'classroomId': 'c1',
              'className': 'Lớp Mầm 1',
              'totalEnrolledStudents': 25,
              'actualPresentStudents': 22,
              'lateStudents': 1,
              'absentCount': 3,
              'unmarkedCount': 0,
              'recommendedServings': 22,
              'attendanceComplete': true,
            },
            {
              'classroomId': 'c2',
              'className': 'Lớp Chồi 1',
              'totalEnrolledStudents': 25,
              'actualPresentStudents': 22,
              'lateStudents': 0,
              'absentCount': 0,
              'unmarkedCount': 3,
              'recommendedServings': 22,
              'attendanceComplete': false,
            },
          ],
        },
      });

      expect(plan.dateKey, '2026-12-03');
      expect(plan.totalRecommendedServings, 44);
      expect(plan.missingAttendanceClasses.length, 1);
      expect(plan.missingAttendanceClasses.first.className, 'Lớp Chồi 1');

      final ops = KitchenDailyMapper.servingOperations({
        'success': true,
        'data': [
          {
            '_id': 'op1',
            'dateKey': '2026-12-03',
            'classroomId': 'c1',
            'plannedAtCook': 22,
            'cookedCount': 22,
            'deliveredCount': 22,
            'deliveredAt': '2026-12-03T04:00:00.000Z',
            'receivedCount': 22,
            'receivedAt': '2026-12-03T04:10:00.000Z',
          },
        ],
      });
      expect(ops.single.isDelivered, isTrue);
      expect(ops.single.isReceived, isTrue);

      final rec = KitchenDailyMapper.reconciliation({
        'success': true,
        'data': {
          'dateKey': '2026-12-03',
          'rows': [
            {
              'classroomId': 'c1',
              'className': 'Lớp Mầm 1',
              'planned': 22,
              'cooked': 22,
              'delivered': 20,
              'received': 20,
            },
          ],
          'blockers': <String>[],
          'hasVariance': true,
          'totals': {'planned': 22, 'cooked': 22, 'delivered': 20, 'received': 20},
          'closing': null,
        },
      });
      expect(rec.canClose, isTrue);
      expect(rec.undeliveredCookedCount, 2);
      expect(rec.hasVariance, isTrue);
    });
  });

  group('KitchenSafetyMapper & FoodSample 24h lock', () {
    test('đọc kiểm thực 3 bước theo 4 bữa và quy tắc khóa hủy mẫu trước 24h', () {
      final report = KitchenSafetyMapper.safetyDay({
        'success': true,
        'data': {
          'date': '2026-12-03',
          'missingMenus': 0,
          'expected': {
            'breakfast': ['Phở gà'],
            'morningSnack': ['Sữa tươi'],
            'lunch': ['Cá hồi áp chảo', 'Canh bí đỏ'],
            'afternoonSnack': ['Cháo thịt bằm'],
          },
          'allergyConflicts': {'breakfast': 0, 'morningSnack': 0, 'lunch': 1, 'afternoonSnack': 0},
          'inspections': [
            {
              '_id': 'insp1',
              'mealDateKey': '2026-12-03',
              'mealType': 'lunch',
              'stage': 'raw_checked',
              'inspectorName': 'Bếp trưởng Lan',
              'step1Check': {
                'sourceVerified': true,
                'packagingPassed': true,
                'sensoryPassed': true,
                'checkTime': '2026-12-03T01:00:00.000Z',
              },
            },
          ],
          'samples': [
            {
              '_id': 'smp1',
              'sampleCode': 'MAU-001',
              'mealType': 'lunch',
              'dishName': 'Cá hồi áp chảo',
              'sampleWeightGram': 120,
              'sampleUnit': 'g',
              'storageTemperature': 4,
              'storageFridge': 'Tủ 01',
              'storedAt': '2026-12-03T04:00:00.000Z',
              'status': 'stored',
            },
          ],
        },
      });

      final lunchInsp = report.inspectionFor(KitchenMealSlot.lunch)!;
      expect(lunchInsp.step1?.passed, isTrue);
      expect(lunchInsp.canEditStep(1), isTrue);
      expect(lunchInsp.canEditStep(2), isTrue);
      expect(lunchInsp.canEditStep(3), isFalse);
      expect(report.allergyConflictsFor(KitchenMealSlot.lunch), 1);

      final sample = report.samples.single;
      final before24h = DateTime.utc(2026, 12, 4, 3, 0);
      final after24h = DateTime.utc(2026, 12, 4, 4, 5);
      expect(sample.canDisposeNormal(before24h), isFalse);
      expect(sample.remainingUntil24h(before24h), const Duration(hours: 1));
      expect(sample.canDisposeNormal(after24h), isTrue);
      expect(sample.remainingUntil24h(after24h), Duration.zero);
    });
  });

  group('KitchenInventoryMapper & KitchenMenuMapper', () {
    test('đọc tồn kho FEFO, cảnh báo cận hạn/tồn thấp và phiếu giao dịch có lotAllocations', () {
      final lots = KitchenInventoryMapper.inventoryLots({
        'success': true,
        'data': [
          {
            '_id': 'lot1',
            'ingredientId': {'_id': 'ing1', 'category': 'meat', 'minStockAlert': 5},
            'ingredientName': 'Thịt thăn heo',
            'batchNumber': 'LOT-20261203-01',
            'quantity': 8.5,
            'unit': 'kg',
            'costPerUnit': 140000,
            'expiryDate': '2026-12-05T00:00:00.000Z',
            'supplierName': 'Thực phẩm Sạch ABC',
            'storageLocation': 'Tủ đông 01',
            'status': 'near_expiry',
          },
        ],
      });
      expect(lots.single.ingredientId, 'ing1');
      expect(lots.single.quantity, 8.5);
      expect(lots.single.canDispose, isTrue);

      final alerts = KitchenInventoryMapper.inventoryAlerts({
        'success': true,
        'data': {
          'expiredItems': <Object?>[],
          'expiringItems': [
            {
              '_id': 'lot1',
              'ingredientId': 'ing1',
              'ingredientName': 'Thịt thăn heo',
              'batchNumber': 'LOT-01',
              'quantity': 2,
              'unit': 'kg',
              'status': 'near_expiry',
            },
          ],
          'lowStockAlerts': [
            {'ingredientId': 'ing2', 'name': 'Gạo ST25', 'unit': 'kg', 'currentStock': 3, 'minStockAlert': 10},
          ],
        },
      });
      expect(alerts.totalCount, 2);
      expect(alerts.lowStockAlerts.single.currentStock, 3);

      final txs = KitchenInventoryMapper.transactions({
        'success': true,
        'data': [
          {
            '_id': 'tx1',
            'type': 'export',
            'ingredientId': 'ing1',
            'ingredientName': 'Thịt thăn heo',
            'quantity': 2.5,
            'unit': 'kg',
            'lotAllocations': [
              {'inventoryId': 'lot1', 'batchNumber': 'LOT-20261203-01', 'quantity': 2.5, 'unit': 'kg'},
            ],
          },
        ],
      });
      expect(txs.single.lotAllocations.single.inventoryId, 'lot1');
    });

    test('đọc thực đơn tuần (cả items[] và legacy), món ăn và serialize ngày', () {
      final menus = KitchenMenuMapper.menus({
        'success': true,
        'data': [
          {
            '_id': 'm1',
            'classroomId': 'c1',
            'className': 'Lớp Mầm 1',
            'weekNumber': 49,
            'schoolYear': '2026-2027',
            'status': 'draft',
            'days': [
              {
                'dayOfWeek': 'monday',
                'breakfast': {
                  'items': [
                    {'dishId': 'd1', 'dishName': 'Phở gà', 'calories': 250},
                  ],
                  'calories': 250,
                },
                'morningSnack': {'dishId': 'd2', 'dishName': 'Sữa tươi', 'calories': 120},
                'lunch': {
                  'mainDishes': [
                    {'dishId': 'd3', 'dishName': 'Thịt kho trứng', 'calories': 320},
                  ],
                  'soupDish': {'dishId': 'd4', 'dishName': 'Canh rau ngót'},
                },
                'afternoonSnack': {
                  'items': [
                    {'dishId': 'd5', 'dishName': 'Cháo thịt bằm', 'calories': 200},
                  ],
                },
                'totalCalories': 890,
              },
            ],
          },
        ],
      });
      expect(menus.single.days.single.breakfast.summaryText, 'Phở gà');
      expect(menus.single.days.single.morningSnack.summaryText, 'Sữa tươi');
      expect(menus.single.days.single.lunch.soupDishes.single.dishName, 'Canh rau ngót');
      expect(menus.single.days.single.isCompleteForSubmit, isTrue);

      final serialized = KitchenMenuMapper.serializeDays(menus.single.days);
      expect(serialized.single['dayOfWeek'], 'monday');

      final dishes = KitchenMenuMapper.dishes({
        'success': true,
        'data': [
          {
            '_id': 'd3',
            'name': 'Thịt kho trứng',
            'category': 'main_course',
            'calories': 320,
            'allergens': ['egg'],
          },
        ],
      });
      expect(dishes.single.allergens, ['egg']);
      expect(KitchenAllergenCatalog.label('egg'), 'Trứng');
    });
  });
}
