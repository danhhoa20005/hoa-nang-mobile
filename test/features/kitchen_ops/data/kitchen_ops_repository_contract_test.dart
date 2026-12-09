import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/features/kitchen_ops/data/repositories/kitchen_ops_repository_impl.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_menu_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_ops_resource_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_safety_entities.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient api;
  late KitchenOpsRepositoryImpl repo;

  setUp(() {
    api = _MockApiClient();
    repo = KitchenOpsRepositoryImpl(api);
  });

  group('KitchenOpsRepositoryImpl — Bếp hôm nay, Thực đơn tuần & Món ăn (/nutrition/*)', () {
    test('getDailyServingPlan, getServingOperations, recordCooked, recordDelivered, reconciliation & close', () async {
      when(
        () => api.get(
          '/nutrition/servings/daily',
          query: {'date': '2026-12-08'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {
            'dateKey': '2026-12-08',
            'totalEnrolledStudents': 40,
            'totalStudentsPresent': 38,
            'totalRecommendedServings': 38,
            'classBreakdown': [
              {'classroomId': 'c1', 'className': 'Mầm 1', 'actualPresentStudents': 20, 'recommendedServings': 20},
            ],
          },
        },
      );
      final plan = await repo.getDailyServingPlan(dateKey: '2026-12-08');
      expect(plan.isSuccess, isTrue);

      when(
        () => api.get(
          '/nutrition/servings/operations',
          query: {'date': '2026-12-08'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'classroomId': 'c1', 'className': 'Mầm 1', 'cookedCount': 20, 'deliveredCount': 20, 'status': 'delivered'},
          ],
        },
      );
      final ops = await repo.getServingOperations(dateKey: '2026-12-08');
      expect(ops.valueOrNull?.length, 1);

      when(
        () => api.put(
          '/nutrition/servings/operations/c1/cooked',
          body: {'date': '2026-12-08', 'count': 20, 'note': 'Đủ suất'},
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'classroomId': 'c1', 'className': 'Mầm 1', 'cookedCount': 20, 'status': 'cooked'},
        },
      );
      final cooked = await repo.recordCooked(classroomId: 'c1', dateKey: '2026-12-08', count: 20, note: ' Đủ suất ');
      expect(cooked.valueOrNull?.cookedCount, 20);

      when(
        () => api.put(
          '/nutrition/servings/operations/c1/delivered',
          body: {'date': '2026-12-08', 'count': 20, 'note': 'Đã giao'},
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'classroomId': 'c1', 'className': 'Mầm 1', 'deliveredCount': 20, 'status': 'delivered'},
        },
      );
      final delivered = await repo.recordDelivered(
        classroomId: 'c1',
        dateKey: '2026-12-08',
        count: 20,
        note: ' Đã giao ',
      );
      expect(delivered.valueOrNull?.deliveredCount, 20);

      when(
        () => api.get(
          '/nutrition/servings/reconciliation',
          query: {'date': '2026-12-08'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'dateKey': '2026-12-08', 'totalCooked': 38, 'totalDelivered': 38, 'totalReceived': 38},
        },
      );
      expect((await repo.getReconciliation(dateKey: '2026-12-08')).isSuccess, isTrue);

      when(
        () => api.post(
          '/nutrition/servings/reconciliation/close',
          body: {'date': '2026-12-08', 'leftoverCookedCount': 1, 'disposedCookedCount': 1, 'note': 'Chốt ca'},
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'dateKey': '2026-12-08', 'leftoverCookedCount': 1, 'disposedCookedCount': 1, 'status': 'closed'},
        },
      );
      final closed = await repo.closeReconciliation(
        dateKey: '2026-12-08',
        leftoverCookedCount: 1,
        disposedCookedCount: 1,
        note: ' Chốt ca ',
      );
      expect(closed.isSuccess, isTrue);
    });

    test('classrooms, dietaryAlerts, menus CRUD/checkAllergies/clone/submit & dishes CRUD', () async {
      when(() => api.get('/nutrition/classrooms', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'c1', 'name': 'Mầm 1', 'studentCount': 20},
          ],
        },
      );
      expect((await repo.getKitchenClassrooms()).valueOrNull?.single.id, 'c1');

      when(() => api.get('/nutrition/classrooms/c1/dietary-alerts', cancellation: any(named: 'cancellation')))
          .thenAnswer(
            (_) async => {
              'classroomName': 'Mầm 1',
              'count': 1,
              'blockedAllergens': ['Tôm'],
              'data': [
                {
                  'studentId': 's1',
                  'studentName': 'Bé An',
                  'allergies': ['Tôm'],
                },
              ],
            },
          );
      final alerts = await repo.getClassroomDietaryAlerts(classroomId: 'c1');
      expect(alerts.valueOrNull?.count, 1);

      const sampleDays = [
        KitchenMenuDay(
          dayOfWeek: 'monday',
          breakfast: KitchenMenuMeal(
            items: [KitchenMenuMealItem(dishId: 'd1', dishName: 'Cháo gà')],
          ),
          lunch: KitchenMenuLunch(
            mainDishes: [KitchenMenuMealItem(dishName: 'Thịt kho trứng')],
            soupDishes: [KitchenMenuMealItem(dishName: 'Canh bí đỏ')],
          ),
        ),
      ];

      when(
        () => api.get(
          '/nutrition/menus',
          query: {'classroomId': 'c1'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'm1', 'classroomId': 'c1', 'weekNumber': 10, 'status': 'draft', 'days': const <Object?>[]},
          ],
        },
      );
      expect((await repo.getMenus(classroomId: 'c1')).valueOrNull?.single.id, 'm1');

      when(() => api.post('/nutrition/menus', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'm1', 'classroomId': 'c1', 'status': 'draft', 'days': const <Object?>[]},
        },
      );
      final created = await repo.createMenu(
        classroomId: 'c1',
        startDateKey: '2026-12-07',
        days: sampleDays,
        medicalNotes: ' Không tôm ',
        allergensExcluded: const ['Tôm'],
      );
      expect(created.valueOrNull?.id, 'm1');

      when(() => api.put('/nutrition/menus/m1', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'm1', 'classroomId': 'c1', 'status': 'draft', 'days': const <Object?>[]},
        },
      );
      expect(
        (await repo.updateMenu(
          menuId: 'm1',
          days: sampleDays,
          dietaryType: 'allergy_free',
          medicalNotes: 'Lưu ý',
        )).isSuccess,
        isTrue,
      );

      when(() => api.post('/nutrition/menus/check-allergies', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'warnings': [
            {'studentId': 's1', 'studentName': 'Bé An', 'allergenMatched': 'Tôm', 'dishName': 'Cháo tôm'},
          ],
        },
      );
      final warnings = await repo.checkMenuAllergies(classroomId: 'c1', days: sampleDays);
      expect(warnings.valueOrNull?.single.allergenMatched, 'Tôm');

      when(() => api.post('/nutrition/menus/clone', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'm2', 'classroomId': 'c2', 'weekNumber': 11, 'status': 'draft'},
        },
      );
      final cloned = await repo.cloneMenu(
        sourceMenuId: 'm1',
        targetClassroomId: 'c2',
        targetWeekNumber: 11,
        targetSchoolYear: '2026-2027',
        targetStartDateKey: '2026-12-14',
        targetEndDateKey: '2026-12-18',
      );
      expect(cloned.valueOrNull?.id, 'm2');

      when(() => api.post('/nutrition/menus/m1/submit', body: {'note': 'Trình duyệt'})).thenAnswer(
        (_) async => {
          'data': {'_id': 'm1', 'status': 'pending_approval'},
        },
      );
      expect((await repo.submitMenu(menuId: 'm1', note: ' Trình duyệt ')).valueOrNull?.status, 'pending_approval');

      when(
        () => api.get(
          '/nutrition/dishes',
          query: {'search': 'Cháo', 'category': 'breakfast'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {
              '_id': 'd1',
              'name': 'Cháo gà',
              'category': 'breakfast',
              'calories': 210,
              'ingredients': [
                {'ingredientId': 'ing1', 'ingredientName': 'Gạo tẻ', 'quantity': 40, 'unit': 'g'},
              ],
            },
          ],
        },
      );
      expect((await repo.getDishes(search: 'Cháo', category: 'breakfast')).valueOrNull?.single.name, 'Cháo gà');

      when(() => api.post('/nutrition/dishes', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'd2', 'name': 'Canh bí đỏ', 'category': 'soup'},
        },
      );
      expect((await repo.createDish(name: ' Canh bí đỏ ', category: 'soup', calories: 95)).valueOrNull?.id, 'd2');

      when(() => api.put('/nutrition/dishes/d2', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'd2', 'name': 'Canh bí đỏ thịt bằm', 'category': 'soup'},
        },
      );
      expect(
        (await repo.updateDish(dishId: 'd2', name: 'Canh bí đỏ thịt bằm', category: 'soup')).valueOrNull?.name,
        'Canh bí đỏ thịt bằm',
      );

      when(() => api.delete('/nutrition/dishes/d2')).thenAnswer((_) async => {'message': 'Đã xóa món'});
      expect((await repo.deleteDish(dishId: 'd2')).isSuccess, isTrue);
    });
  });

  group('KitchenOpsRepositoryImpl — ATTP 3 bước, Lưu mẫu 24h, Kho FEFO & Mua sắm', () {
    test('ATTP 3 bước & Lưu mẫu thức ăn 24h chuẩn hóa mã mẫu in hoa và nhiệt độ bảo quản', () async {
      when(
        () => api.get(
          '/nutrition/safety/day',
          query: {'date': '2026-12-08'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'date': '2026-12-08', 'meals': const <String, Object?>{}},
        },
      );
      expect((await repo.getSafetyDay(dateKey: '2026-12-08')).isSuccess, isTrue);

      when(() => api.get('/nutrition/food-inspections', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'ins1', 'mealType': 'lunch', 'status': 'passed'},
          ],
        },
      );
      expect((await repo.getFoodInspections()).valueOrNull?.length, 1);

      when(
        () => api.put(
          '/nutrition/safety/lunch/steps/1',
          body: {
            'date': '2026-12-08',
            'checks': {'sourceVerified': true, 'packagingPassed': true, 'sensoryPassed': true},
            'note': 'Đạt',
          },
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'_id': 'ins1', 'mealType': 'lunch', 'status': 'passed'},
        },
      );
      final step1 = await repo.recordSafetyStep(
        dateKey: '2026-12-08',
        mealType: KitchenMealSlot.lunch,
        step: 1,
        checks: const SafetyStep1Check(sourceVerified: true, packagingPassed: true, sensoryPassed: true).toChecksJson(),
        note: ' Đạt ',
      );
      expect(step1.isSuccess, isTrue);

      when(() => api.get('/nutrition/food-samples', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'fs1', 'sampleCode': 'LM-01', 'dishName': 'Thịt kho', 'sampleWeightGram': 150},
          ],
        },
      );
      expect((await repo.getFoodSamples()).valueOrNull?.single.sampleCode, 'LM-01');

      when(() => api.post('/nutrition/food-samples', body: any(named: 'body'))).thenAnswer((inv) async {
        final body = inv.namedArguments[#body]! as Map<String, Object?>;
        expect(body['sampleCode'], 'LM-02');
        expect((body['dishCategory']! as String).isNotEmpty, isTrue);
        return {
          'data': {'_id': 'fs2', 'sampleCode': 'LM-02', 'dishName': 'Canh bí', 'sampleWeightGram': 180},
        };
      });
      final createdSample = await repo.createFoodSample(
        sampleCode: ' lm-02 ',
        mealDateKey: '2026-12-08',
        mealType: KitchenMealSlot.lunch,
        dishName: ' Canh bí ',
        sampleWeightGram: 180,
        storageTemperature: 4.5,
        storageFridge: 'Tủ lưu mẫu số 1',
      );
      expect(createdSample.valueOrNull?.id, 'fs2');

      when(() => api.put('/nutrition/food-samples/fs2/dispose', body: {'status': 'disposed_normal', 'notes': 'Đủ 24h'}))
          .thenAnswer(
            (_) async => {
              'data': {'_id': 'fs2', 'sampleCode': 'LM-02', 'status': 'disposed_normal'},
            },
          );
      expect(
        (await repo.disposeFoodSample(sampleId: 'fs2', status: 'disposed_normal', notes: ' Đủ 24h ')).isSuccess,
        isTrue,
      );
    });

    test('Kho thực phẩm FEFO, hoàn nhập rawAndSafe=true, đề xuất bếp, mua sắm, NCC & bảo trì thiết bị', () async {
      when(() => api.get('/nutrition/ingredients', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'ing1', 'name': 'Thịt heo sạch', 'unit': 'kg', 'standardPrice': 140000},
          ],
        },
      );
      expect((await repo.getIngredients()).valueOrNull?.single.standardPrice, 140000);

      when(() => api.post('/nutrition/ingredients', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'ing2', 'name': 'Cá hồi', 'category': 'seafood', 'unit': 'kg'},
        },
      );
      expect((await repo.createIngredient(name: ' Cá hồi ', category: 'seafood', unit: 'kg')).valueOrNull?.id, 'ing2');

      when(() => api.get('/nutrition/inventory', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {
              '_id': 'lot1',
              'ingredientId': {'_id': 'ing1', 'name': 'Thịt heo sạch', 'unit': 'kg'},
              'batchNumber': 'LOT-2026-01',
              'quantity': 12.5,
              'costPerUnit': 140000,
              'status': 'available',
            },
          ],
        },
      );
      expect((await repo.getInventory()).valueOrNull?.single.ingredientName, 'Thịt heo sạch');

      when(() => api.get('/nutrition/inventory/alerts', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': {
            'expiredItems': const <Object?>[],
            'expiringItems': [
              {'_id': 'lot1', 'ingredientName': 'Sữa tươi', 'quantity': 5, 'status': 'near_expiry'},
            ],
            'lowStockAlerts': [
              {'ingredientId': 'ing1', 'name': 'Gạo ST25', 'currentStock': 2, 'minStockAlert': 10, 'unit': 'kg'},
            ],
          },
        },
      );
      final invAlerts = await repo.getInventoryAlerts();
      expect(invAlerts.valueOrNull?.expiringItems.length, 1);
      expect(invAlerts.valueOrNull?.lowStockAlerts.length, 1);

      when(
        () => api.get(
          '/nutrition/inventory/transactions',
          query: {'type': 'export', 'startDate': '2026-12-01', 'endDate': '2026-12-08'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {
              '_id': 'tx1',
              'type': 'export',
              'ingredientId': 'ing1',
              'quantity': 5,
              'totalAmount': 700000,
              'lotAllocations': [
                {'inventoryId': 'lot1', 'batchNumber': 'LOT-01', 'quantity': 5, 'unit': 'kg'},
              ],
            },
          ],
        },
      );
      final txs = await repo.getInventoryTransactions(type: 'export', startDate: '2026-12-01', endDate: '2026-12-08');
      expect(txs.valueOrNull?.single.lotAllocations.length, 1);

      when(() => api.post('/nutrition/inventory/import', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'lot2', 'ingredientId': 'ing1', 'quantity': 10, 'costPerUnit': 135000},
        },
      );
      expect(
        (await repo.importInventory(
          ingredientId: 'ing1',
          quantity: 10,
          unit: 'kg',
          costPerUnit: 135000,
          expiryDateKey: '2026-12-15',
          supplierName: 'NCC Thực phẩm Xanh',
          storageLocation: 'Kho mát 1',
          supplierId: 'sup1',
          batchNumber: 'BATCH-09',
        )).valueOrNull?.id,
        'lot2',
      );

      when(() => api.post('/nutrition/inventory/export', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'tx2', 'type': 'export', 'quantity': 4},
        },
      );
      expect(
        (await repo.exportInventoryFefo(
          ingredientId: 'ing1',
          quantity: 4,
          mealDateKey: '2026-12-08',
          reason: 'Nấu bữa trưa',
        )).valueOrNull?.id,
        'tx2',
      );

      when(() => api.post('/nutrition/inventory/lot2/return', body: any(named: 'body'))).thenAnswer((inv) async {
        final body = inv.namedArguments[#body]! as Map<String, Object?>;
        expect(body['rawAndSafe'], isTrue);
        return {
          'data': {'_id': 'lot2', 'quantity': 11},
        };
      });
      expect(
        (await repo.returnInventoryLot(
          lotId: 'lot2',
          quantity: 1,
          sourceExportTransactionId: 'tx2',
          reason: 'Chưa sơ chế',
        )).isSuccess,
        isTrue,
      );

      when(() => api.post('/nutrition/inventory/lot2/dispose', body: {'reason': 'Hết hạn'})).thenAnswer(
        (_) async => {
          'data': {'_id': 'lot2', 'quantity': 0, 'status': 'disposed'},
        },
      );
      expect((await repo.disposeInventoryLot(lotId: 'lot2', reason: ' Hết hạn ')).isSuccess, isTrue);

      // Resources: requests, procurement, suppliers, equipment & maintenance
      when(() => api.get('/nutrition/requests', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {
              '_id': 'kr1',
              'requestCode': 'YC-01',
              'requestType': 'ingredient_purchase',
              'title': 'Mua rau củ tuần 2',
              'totalEstimatedCost': 1200000,
              'items': [
                {'name': 'Bí đỏ', 'quantity': 15, 'unit': 'kg', 'estimatedCost': 300000},
              ],
            },
          ],
        },
      );
      final kReqs = await repo.getKitchenRequests();
      expect(kReqs.valueOrNull?.single.statusLabel.isNotEmpty, isTrue);
      expect(KitchenRequest.typeLabel('equipment_repair').isNotEmpty, isTrue);

      when(() => api.post('/nutrition/requests', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'kr2', 'requestCode': 'YC-02', 'title': 'Sửa tủ đông', 'status': 'approved'},
        },
      );
      expect(
        (await repo.createKitchenRequest(
          requestCode: ' yc-02 ',
          requestType: 'equipment_repair',
          title: 'Sửa tủ đông',
          neededByDateKey: '2026-12-10',
          items: const [KitchenRequestItem(name: 'Gioăng cao su', quantity: 2, unit: 'bộ', estimatedCost: 450000)],
        )).valueOrNull?.requestCode,
        'YC-02',
      );

      when(() => api.get('/procurement/items', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'pi1', 'name': 'Nước rửa chén sinh học', 'category': 'cleaning', 'referencePrice': 65000},
          ],
        },
      );
      expect((await repo.getProcurementItems()).valueOrNull?.single.defaultUnitPrice, 65000);

      when(() => api.get('/procurement/requests', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {
              '_id': 'pr1',
              'category': 'cleaning',
              'reason': 'Bổ sung vật tư tháng 12',
              'status': 'approved_l1',
              'items': [
                {'itemId': 'pi1', 'itemName': 'Nước rửa chén', 'quantity': 10, 'unit': 'chai', 'estimatedPrice': 65000},
              ],
            },
          ],
        },
      );
      final pReqs = await repo.getProcurementRequests();
      expect(pReqs.valueOrNull?.single.statusLabel.isNotEmpty, isTrue);

      when(() => api.post('/procurement/requests', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'pr2', 'category': 'equipment', 'reason': 'Khay inox mới', 'status': 'purchased'},
        },
      );
      expect(
        (await repo.createProcurementRequest(
          category: 'equipment',
          reason: 'Khay inox mới',
          items: const [ProcurementRequestItem(itemId: 'pi1', itemName: 'Khay 5 ngăn', quantity: 20, unit: 'cái')],
        )).valueOrNull?.statusLabel.isNotEmpty,
        isTrue,
      );

      when(() => api.get('/nutrition/suppliers', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'sup1', 'name': 'Nông trại Xanh', 'code': 'NTX', 'phone': '0901234567', 'status': 'active'},
          ],
        },
      );
      final sups = await repo.getSuppliers();
      expect(sups.valueOrNull?.single.statusLabel.isNotEmpty, isTrue);

      when(() => api.post('/nutrition/suppliers', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'sup2', 'name': 'Sữa Việt', 'code': 'SV01', 'phone': '0909888777', 'status': 'suspended'},
        },
      );
      final sup2 = await repo.createSupplier(
        name: 'Sữa Việt',
        code: ' sv01 ',
        phone: '0909888777',
        email: 'contact@suaviet.vn',
      );
      expect(sup2.valueOrNull?.statusLabel.isNotEmpty, isTrue);

      when(() => api.get('/nutrition/equipment', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {
              '_id': 'eq1',
              'name': 'Tủ sấy bát UV',
              'code': 'TS-01',
              'category': 'sanitization',
              'condition': 'good',
              'maintenanceLogs': [
                {'description': 'Thay bóng UV', 'cost': 350000, 'technician': 'Anh Khoa'},
              ],
            },
          ],
        },
      );
      final eqs = await repo.getEquipments();
      expect(eqs.valueOrNull?.single.maintenanceLogs.single.cost, 350000);
      expect(KitchenEquipment.categoryLabel('sanitization').isNotEmpty, isTrue);
      expect(KitchenEquipment.conditionLabel('maintenance_needed').isNotEmpty, isTrue);

      when(() => api.post('/nutrition/equipment', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'eq2', 'name': 'Tủ đông 4 cánh', 'code': 'TD-02', 'category': 'cooling_freezer'},
        },
      );
      expect(
        (await repo.createEquipment(name: 'Tủ đông 4 cánh', code: 'td-02', category: 'cooling_freezer')).isSuccess,
        isTrue,
      );

      when(() => api.post('/nutrition/equipment/eq2/maintenance', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'eq2', 'name': 'Tủ đông 4 cánh', 'code': 'TD-02', 'condition': 'good'},
        },
      );
      expect(
        (await repo.logEquipmentMaintenance(
          equipmentId: 'eq2',
          description: 'Vệ sinh dàn lạnh',
          cost: 250000,
          newCondition: 'good',
        )).isSuccess,
        isTrue,
      );

      // Fail-closed khi costPerUnit trong kho bị âm/số lẻ
      when(() => api.get('/nutrition/inventory', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'lot-bad', 'costPerUnit': -500},
          ],
        },
      );
      expect((await repo.getInventory()).failureOrNull, isA<MalformedResponseFailure>());
    });
  });
}
