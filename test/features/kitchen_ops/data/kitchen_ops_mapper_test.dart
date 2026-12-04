import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/features/kitchen_ops/data/mappers/kitchen_daily_mapper.dart';
import 'package:school_mobile/features/kitchen_ops/data/mappers/kitchen_inventory_mapper.dart';
import 'package:school_mobile/features/kitchen_ops/data/mappers/kitchen_menu_mapper.dart';
import 'package:school_mobile/features/kitchen_ops/data/mappers/kitchen_safety_mapper.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_daily_entities.dart';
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

    test('đọc presentStudentIds, suất đặc biệt có mặt, mức độ dị ứng Việt hóa và đối soát đầy đủ (CH04/CH10)', () {
      final plan = KitchenDailyMapper.dailyServingPlan({
        'success': true,
        'data': {
          'dateKey': '2026-12-03',
          'totalRecommendedServings': 30,
          'classBreakdown': [
            {
              'classroomId': 'c1',
              'className': 'Lớp Mầm 1',
              'actualPresentStudents': 20,
              'unmarkedCount': 0,
              'recommendedServings': 20,
              'attendanceComplete': true,
              'presentStudentIds': ['s1', 's2', 's3'],
            },
            {
              'classroomId': 'c2',
              'className': 'Lớp Chồi 1',
              'actualPresentStudents': 10,
              'unmarkedCount': 2,
              'recommendedServings': 10,
              'attendanceComplete': false,
              'presentStudentIds': ['s4'],
            },
          ],
        },
      });
      expect(plan.confirmedServings, 20);
      expect(plan.projectedServings, 10);
      expect(plan.classBreakdown.first.presentStudentIds, ['s1', 's2', 's3']);

      const allergy = ClassroomAllergySummary(
        classroomId: 'c1',
        classroomName: 'Lớp Mầm 1',
        count: 2,
        alerts: [
          KitchenDietaryAlert(
            studentId: 's1',
            studentName: 'Bé A',
            allergies: [KitchenAllergyItem(allergen: 'egg', severity: 'severe', note: 'Không ăn trứng')],
          ),
          KitchenDietaryAlert(
            studentId: 's99',
            studentName: 'Bé B (nghỉ)',
            allergies: [KitchenAllergyItem(allergen: 'milk', severity: 'mild')],
          ),
        ],
      );
      expect(plan.classBreakdown.first.presentSpecialDietCount(allergy), 1);
      expect(KitchenAllergyItem.labelForSeverity('mild'), 'Nhẹ');
      expect(KitchenAllergyItem.labelForSeverity('moderate'), 'Trung bình');
      expect(KitchenAllergyItem.labelForSeverity('severe'), 'Nghiêm trọng');

      final rec = KitchenDailyMapper.reconciliation({
        'success': true,
        'data': {
          'dateKey': '2026-12-03',
          'rows': [
            {
              'classroomId': 'c1',
              'className': 'Lớp Mầm 1',
              'planned': 20,
              'cooked': 20,
              'delivered': 19,
              'received': 19,
              'cookedAt': '2026-12-03T03:00:00.000Z',
              'deliveredAt': '2026-12-03T04:00:00.000Z',
              'receivedAt': '2026-12-03T04:15:00.000Z',
              'notes': [
                {'action': 'delivered', 'note': '1 bé về sớm'},
              ],
            },
          ],
          'stockMovements': [
            {
              'ingredientId': 'ing1',
              'ingredientName': 'Gạo ST25',
              'unit': 'kg',
              'exported': 5,
              'returned': 0.5,
              'spoiled': 0,
              'adjusted': 0,
            },
          ],
          'safety': [
            {'mealType': 'lunch', 'dishes': 3, 'ready': true, 'allergyConflicts': 0},
          ],
          'totals': {'planned': 20, 'cooked': 20, 'delivered': 19, 'received': 19},
        },
      });
      expect(rec.rows.single.hasVariance, isTrue);
      expect(rec.rows.single.cookedAt, isNotNull);
      expect(rec.rows.single.notes.single.note, '1 bé về sớm');
      expect(rec.stockMovements.single.exported, 5);
      expect(rec.stockMovements.single.returned, 0.5);
    });

    test('đọc Dish.ingredients/ageGroup, InventoryLot.updatedAt và danh sách food-inspections (CH03/CH07/CH11)', () {
      final dish = KitchenMenuMapper.dish({
        '_id': 'd10',
        'name': 'Canh bí đỏ thịt bằm',
        'category': 'soup',
        'ageGroup': ['2-3', '3-4'],
        'calories': 0,
        'protein': 0,
        'fat': 0,
        'carbs': 0,
        'ingredients': [
          {'ingredientId': 'ing1', 'ingredientName': 'Bí đỏ', 'quantity': 50, 'unit': 'g'},
        ],
        'recipe': 'Nấu nhừ bí đỏ cùng thịt bằm.',
      });
      expect(dish.hasNutritionData, isFalse);
      expect(dish.ageGroup, ['2-3', '3-4']);
      expect(dish.ingredients.single.ingredientName, 'Bí đỏ');
      expect(dish.ingredients.single.quantity, 50);

      final lot = KitchenInventoryMapper.inventoryLot({
        '_id': 'lot2',
        'ingredientId': 'ing1',
        'ingredientName': 'Bí đỏ',
        'batchNumber': 'LOT-02',
        'quantity': 4,
        'unit': 'kg',
        'updatedAt': '2026-12-03T05:00:00.000Z',
      });
      expect(lot.updatedAt, DateTime.utc(2026, 12, 3, 5, 0));

      final inspections = KitchenSafetyMapper.inspections({
        'success': true,
        'data': [
          {
            '_id': 'fi1',
            'mealDateKey': '2026-12-03',
            'mealType': 'lunch',
            'stage': 'ready',
            'inspectorName': 'Bếp trưởng Lan',
            'notes': 'Đạt vệ sinh an toàn thực phẩm',
          },
        ],
      });
      expect(inspections.single.isReady, isTrue);
      expect(inspections.single.notes, contains('an toàn'));
    });

    test('F-25 P0-4: mapper ATTP không dựng giá trị an toàn giả khi thiếu trường từ server', () {
      final sample = KitchenSafetyMapper.foodSample({
        '_id': 'smp-missing-temp',
        'sampleCode': 'MAU-99',
        'mealType': 'lunch',
        'dishName': 'Canh chua cá',
      });
      expect(sample.storageTemperature, isNull);

      final lot = KitchenInventoryMapper.inventoryLot({
        '_id': 'lot-missing-status',
        'ingredientId': 'ing1',
        'ingredientName': 'Thịt bò',
        'batchNumber': 'LOT-99',
        'quantity': 3,
        'unit': 'kg',
      });
      expect(lot.status, 'unknown');

      final eq = KitchenInventoryMapper.equipment({'_id': 'eq-missing-cond', 'name': 'Tủ hấp cơm', 'code': 'TB-09'});
      expect(eq.condition, 'unknown');

      final plan = KitchenDailyMapper.dailyServingPlan({
        'success': true,
        'data': {
          'dateKey': '2026-12-03',
          'classBreakdown': [
            {'classroomId': 'c1', 'className': 'Lớp Mầm 1', 'actualPresentStudents': 15, 'recommendedServings': 15},
          ],
        },
      });
      expect(plan.classBreakdown.single.attendanceComplete, isFalse);
    });
  });
}
