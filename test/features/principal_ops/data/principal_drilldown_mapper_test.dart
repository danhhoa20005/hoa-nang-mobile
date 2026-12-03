import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/features/principal_ops/data/mappers/principal_approval_mapper.dart';
import 'package:school_mobile/features/principal_ops/data/mappers/principal_dashboard_mapper.dart';
import 'package:school_mobile/features/principal_ops/data/mappers/principal_drilldown_mapper.dart';
import 'package:school_mobile/features/principal_ops/data/mappers/principal_module_drilldown_mapper.dart';
import 'package:school_mobile/features/principal_ops/data/mappers/principal_operations_mapper.dart';

void main() {
  group('Enriched PrincipalDashboardMapper (PR01, PR06, PR08–PR11)', () {
    test('retains blocks, byClass, HR shortages/leaves, and boarding arrays from executive-summary', () {
      final summary = PrincipalDashboardMapper.executiveSummaryFromJson({
        'workspaceMode': 'principal',
        'selectedMonth': '2026-12',
        'today': '2026-12-03',
        'actor': {'fullName': 'Cô Hiệu trưởng', 'positionLabel': 'Hiệu trưởng'},
        'studentsAndAttendance': {
          'totalEnrolled': 100,
          'totalClassrooms': 4,
          'attendedToday': 92,
          'blocks': {
            'nursery': {'label': 'Nhà trẻ', 'enrolled': 40, 'attendedToday': 36, 'rate': 90},
            'kindergarten': {'label': 'Mẫu giáo', 'enrolled': 60, 'attendedToday': 56, 'rate': 93},
          },
          'byClass': [
            {
              'classroomId': 'c1',
              'className': 'Mầm 1',
              'ageGroup': '3-4',
              'ageBucket': 'kindergarten',
              'homeroomTeacherName': 'Cô Mai',
              'enrolled': 25,
              'capacity': 28,
              'attendedToday': 23,
              'presentToday': 22,
              'lateToday': 1,
              'absentToday': 2,
              'notCheckedInToday': 0,
              'pickedUpToday': 4,
              'waitingPickupToday': 19,
              'allergyCount': 2,
              'attendanceRate': 92,
              'hasDailyCareToday': true,
            },
          ],
        },
        'hrAndPayroll': {
          'totalStaff': 20,
          'activeStaffCount': 19,
          'onLeaveStaffCount': 1,
          'shortageClassCount': 1,
          'missingTeacherTotal': 1,
          'pendingLeaveCount': 1,
          'teacherShortages': [
            {
              'classroomId': 'c1',
              'className': 'Mầm 1',
              'schoolYear': '2026-2027',
              'requiredTeachers': 2,
              'presentTeachers': 1,
              'missingTeachers': 1,
            },
          ],
          'pendingLeaves': [
            {
              '_id': 'lv1',
              'employeeName': 'Cô Lan',
              'leaveType': 'sick',
              'reason': 'Nghỉ khám bệnh',
              'startDate': '2026-12-04T00:00:00.000Z',
              'endDate': '2026-12-04T00:00:00.000Z',
            },
          ],
        },
        'boardingAndKitchen': {
          'activeMenuName': 'Tuần 49',
          'mealDiscrepanciesCount': 1,
          'mealDiscrepancies': [
            {'classroomId': 'c1', 'className': 'Mầm 1', 'type': 'discrepancy', 'message': 'Lệch 1 suất nhận tại lớp'},
          ],
          'allergyStudentCount': 1,
          'allergyStudents': [
            {
              'studentId': 'st1',
              'studentName': 'Bé Minh An',
              'className': 'Mầm 1',
              'allergens': ['Tôm', 'Sữa bò'],
            },
          ],
          'nearExpiryCount': 1,
          'nearExpiryItems': [
            {
              'ingredientName': 'Sữa tươi tiệt trùng',
              'status': 'near_expiry',
              'quantity': 12.5,
              'unit': 'lít',
              'lotNumber': 'LOT-09',
              'expiryDate': '2026-12-06T00:00:00.000Z',
            },
          ],
        },
      });

      expect(summary.students.nurseryBlock?.rate, 90);
      expect(summary.students.kindergartenBlock?.enrolled, 60);
      expect(summary.students.byClass.single.className, 'Mầm 1');
      expect(summary.students.byClass.single.allergyCount, 2);
      expect(summary.hr.onLeaveStaffCount, 1);
      expect(summary.hr.teacherShortages.single.missingTeachers, 1);
      expect(summary.hr.pendingLeaves.single.employeeName, 'Cô Lan');
      expect(summary.boarding.mealDiscrepancies.single.message, 'Lệch 1 suất nhận tại lớp');
      expect(summary.boarding.allergyStudents.single.allergens, ['Tôm', 'Sữa bò']);
      expect(summary.boarding.nearExpiryItems.single.quantity, 12.5);
    });

    test('retains all structured alert arrays from GET /reports/principal-alerts', () {
      final alerts = PrincipalDashboardMapper.principalAlertsFromJson({
        'date': '2026-12-03',
        'teacherAlerts': {
          'shortageCount': 1,
          'missingTeacherTotal': 1,
          'uncoveredShiftsCount': 1,
          'shortages': [
            {
              'classroomId': 'c1',
              'className': 'Chồi 1',
              'requiredTeachers': 2,
              'presentTeachers': 1,
              'missingTeachers': 1,
            },
          ],
          'uncoveredDuties': [
            {'shiftId': 'sh1', 'shiftType': 'Trực cổng sáng', 'employeeName': 'Cô Hoa', 'time': '06:45 - 07:30'},
          ],
        },
        'pickupAlerts': {
          'totalAtSchool': 4,
          'classes': [
            {
              'classroomId': 'c1',
              'className': 'Chồi 1',
              'totalEnrolled': 22,
              'atSchool': 4,
              'pickedUp': 18,
              'waitingStudents': [
                {'studentName': 'Bé Nam'},
                {'studentName': 'Bé Vy'},
              ],
            },
          ],
        },
        'securityAlerts': {
          'openCount': 1,
          'emergencyCount': 0,
          'unacknowledgedCount': 1,
          'incidents': [
            {
              '_id': 'inc-9',
              'incidentDate': '2026-12-03',
              'category': 'gate_issue',
              'severity': 'serious',
              'location': 'Cổng phụ',
              'description': 'Khóa từ bị kẹt',
              'status': 'open',
              'reportedByName': 'Bảo vệ Minh',
            },
          ],
        },
        'kitchenAlerts': {
          'nearExpiryCount': 1,
          'mealDiscrepanciesCount': 1,
          'heldInspectionsCount': 1,
          'pendingRequestsCount': 1,
          'nearExpiryItems': [
            {'ingredientName': 'Thịt bò', 'quantity': 4, 'unit': 'kg', 'status': 'near_expiry'},
          ],
          'mealDiscrepancies': [
            {'classroomId': 'c1', 'className': 'Chồi 1', 'type': 'discrepancy', 'message': 'Thiếu 1 suất khi giao'},
          ],
          'heldInspections': [
            {
              '_id': 'hi1',
              'mealType': 'lunch',
              'mealDateKey': '2026-12-03',
              'stage': 'held',
              'inspectorName': 'Cô Y tế',
            },
          ],
          'pendingRequests': [
            {'_id': 'kr1', 'requestType': 'ingredient', 'title': 'Mua rau bổ sung', 'priority': 'urgent'},
          ],
          'menuWarnings': [
            {
              'studentName': 'Bé An',
              'dishName': 'Canh tôm bí đỏ',
              'allergenMatched': 'Tôm',
              'dayOfWeek': 'wednesday',
              'mealType': 'lunch',
              'resolved': false,
            },
          ],
        },
        'overdueAlerts': {
          'items': [
            {
              'id': 'ov1',
              'type': 'refund',
              'typeLabel': 'Hoàn phí',
              'title': 'Hoàn học phí Bé An',
              'daysOverdue': 6,
              'createdAt': '2026-11-25T08:00:00.000Z',
              'dueDate': '2026-11-27T08:00:00.000Z',
            },
          ],
        },
      });

      expect(alerts.teacherShortages.single.className, 'Chồi 1');
      expect(alerts.uncoveredDuties.single.shiftType, 'Trực cổng sáng');
      expect(alerts.pickupClasses.single.waitingStudentNames, ['Bé Nam', 'Bé Vy']);
      expect(alerts.securityIncidents.single.location, 'Cổng phụ');
      expect(alerts.nearExpiryItems.single.ingredientName, 'Thịt bò');
      expect(alerts.mealDiscrepancies.single.message, 'Thiếu 1 suất khi giao');
      expect(alerts.heldInspections.single.mealType, 'lunch');
      expect(alerts.pendingKitchenRequests.single.priority, 'urgent');
      expect(alerts.menuWarnings.single.allergenMatched, 'Tôm');
      expect(alerts.overdueItems.single.createdAt, isNotNull);
      expect(alerts.overdueItems.single.dueDate, isNotNull);
    });
  });

  group('Enriched Approval & Operations Mappers (PR03, PR07)', () {
    test('maps kitchen & procurement request line items, profile changes map, and incident managementNotes', () {
      final kitchenReq = PrincipalApprovalMapper.kitchenRequestFromJson({
        '_id': 'kr-1',
        'requestedByName': 'Bếp trưởng Hùng',
        'priority': 'urgent',
        'neededByDate': '2026-12-05T00:00:00.000Z',
        'notes': 'Bổ sung rau sạch',
        'status': 'pending',
        'createdAt': '2026-12-03T07:30:00.000Z',
        'items': [
          {'itemName': 'Cải bó xôi', 'quantity': 8, 'unit': 'kg', 'estimatedCost': 240000, 'notes': 'Rau hữu cơ'},
        ],
      });
      expect(kitchenReq.items.single.name, 'Cải bó xôi');
      expect(kitchenReq.items.single.estimatedCost, 240000);
      expect(kitchenReq.items.single.notes, 'Rau hữu cơ');
      expect(kitchenReq.createdAt, isNotNull);

      final procReq = PrincipalApprovalMapper.procurementRequestFromJson({
        '_id': 'pr-1',
        'requesterName': 'Cô Lan',
        'requesterDepartment': 'Hành chính',
        'category': 'equipment',
        'reason': 'Mua quạt treo tường',
        'totalEstimatedCost': 2400000,
        'urgency': 'high',
        'status': 'pending',
        'neededByDate': '2026-12-08T00:00:00.000Z',
        'createdAt': '2026-12-02T09:00:00.000Z',
        'items': [
          {'name': 'Quạt Senko', 'quantity': 4, 'unit': 'chiếc', 'totalEstimated': 2400000},
        ],
      });
      expect(procReq.items.single.name, 'Quạt Senko');
      expect(procReq.items.single.estimatedCost, 2400000);
      expect(procReq.neededByDate, isNotNull);
      expect(procReq.createdAt, isNotNull);

      final profileChange = PrincipalOperationsMapper.profileChangeFromJson({
        '_id': 'pc-1',
        'studentName': 'Bé Minh Khôi',
        'className': 'Lá 1',
        'requesterName': 'Phụ huynh Anh Tuấn',
        'status': 'pending',
        'createdAt': '2026-12-03T08:15:00.000Z',
        'changes': {
          'address': '12 Nguyễn Huệ, Q1',
          'allergies': ['Đậu phộng', 'Hải sản'],
          'emergencyContact': {'name': 'Bà Nội', 'phone': '0909123456'},
        },
      });
      expect(profileChange.changes['address'], '12 Nguyễn Huệ, Q1');
      expect(profileChange.changes['allergies'], 'Đậu phộng, Hải sản');
      expect(profileChange.changes['emergencyContact'], contains('Bà Nội'));
      expect(profileChange.createdAt, isNotNull);

      final incident = PrincipalOperationsMapper.securityIncidentFromJson({
        '_id': 'inc-1',
        'incidentDate': '2026-12-03',
        'occurredAt': '2026-12-03T07:45:00.000Z',
        'category': 'unauthorized_person',
        'severity': 'serious',
        'location': 'Cổng chính',
        'description': 'Người lạ yêu cầu vào lớp',
        'actionTaken': 'Mời ra khu vực chờ và gọi phụ huynh xác minh',
        'studentName': 'Bé An Nhiên',
        'status': 'in_progress',
        'reportedByName': 'Bảo vệ Sơn',
        'acknowledgedByName': 'Cô Thảo',
        'acknowledgedAt': '2026-12-03T07:50:00.000Z',
        'resolvedByName': 'Cô Thảo',
        'resolvedAt': '2026-12-03T08:30:00.000Z',
        'managementNotes': [
          {
            'authorName': 'Cô Thảo',
            'authorRole': 'principal',
            'note': 'Yêu cầu lưu ảnh CCCD và thông báo giáo viên chủ nhiệm',
            'createdAt': '2026-12-03T07:55:00.000Z',
          },
        ],
      });
      expect(incident.occurredAt, isNotNull);
      expect(incident.actionTaken, contains('khu vực chờ'));
      expect(incident.studentName, 'Bé An Nhiên');
      expect(incident.resolvedByName, 'Cô Thảo');
      expect(incident.managementNotes.single.note, contains('CCCD'));
    });
  });

  group('PrincipalDrilldownMapper & PrincipalModuleDrilldownMapper', () {
    test('maps menu detail, decision history, class attendance, HR staffing, and daily timekeeping', () {
      final menu = PrincipalDrilldownMapper.menuDetailFromJson({
        '_id': 'm-1',
        'className': 'Khối Mầm',
        'schoolYear': '2026-2027',
        'weekNumber': 49,
        'status': 'pending_approval',
        'createdByName': 'Bếp trưởng Hùng',
        'medicalNotes': 'Giảm muối cho trẻ dưới 3 tuổi',
        'allergensExcluded': ['Đậu phộng'],
        'allergyWarnings': [
          {'studentName': 'Bé Bin', 'dishName': 'Cháo tôm', 'allergenMatched': 'Tôm', 'dayOfWeek': 'monday'},
        ],
        'days': [
          {
            'dayOfWeek': 'monday',
            'totalCalories': 920,
            'breakfast': {'dishName': 'Phở gà'},
            'morningSnack': {
              'items': [
                {'dishName': 'Sữa hạt óc chó'},
              ],
            },
            'lunch': {
              'mainDish': {'dishName': 'Cá hồi sốt cam'},
              'soupDish': {'dishName': 'Canh cải ngọt'},
              'desserts': [
                {'dishName': 'Cam sành'},
              ],
            },
            'afternoonSnack': {'dishName': 'Bánh flan'},
          },
        ],
      });
      expect(menu.days.single.breakfast, ['Phở gà']);
      expect(menu.days.single.morningSnack, ['Sữa hạt óc chó']);
      expect(menu.days.single.lunch, ['Cá hồi sốt cam', 'Canh cải ngọt', 'Cam sành']);
      expect(menu.days.single.totalCalories, 920);
      expect(menu.allergyWarnings.single.studentName, 'Bé Bin');
      expect(menu.allergensExcluded, ['Đậu phộng']);

      final decision = PrincipalDrilldownMapper.decisionFromJson({
        'id': 'dec-1',
        'type': 'payroll',
        'title': 'Xác nhận bảng lương 12/2026',
        'subject': 'Cô Lan',
        'actor': 'Cô Thảo',
        'status': 'approved',
        'at': '2026-12-03T10:00:00.000Z',
      });
      expect(decision.type, 'payroll');
      expect(decision.at, isNotNull);

      final clsAtt = PrincipalDrilldownMapper.classAttendanceFromJson({
        'className': 'Mầm 1',
        'totalStudents': 20,
        'present': 17,
        'late': 1,
        'absent': 1,
        'absentPermission': 1,
        'details': [
          {'studentId': 's1', 'studentName': 'Bé Nam', 'status': 'late', 'note': 'Kẹt xe'},
        ],
      }, classroomId: 'c1');
      expect(clsAtt.details.single.studentName, 'Bé Nam');
      expect(clsAtt.late, 1);

      final staffing = PrincipalDrilldownMapper.hrStaffingFromJson({
        'date': '2026-12-03',
        'summary': {'totalClassrooms': 6, 'teacherShortages': 1, 'uncoveredShifts': 1, 'activeReplacements': 1},
        'classrooms': [
          {'_id': 'c1', 'name': 'Mầm 1', 'requiredTeachers': 2, 'presentTeachers': 1, 'missingTeachers': 1},
        ],
        'teacherShortages': [
          {
            'classroomId': 'c1',
            'className': 'Mầm 1',
            'requiredTeachers': 2,
            'presentTeachers': 1,
            'missingTeachers': 1,
          },
        ],
        'duties': [
          {
            '_id': 'd1',
            'name': 'Trực sáng',
            'employeeName': 'Cô Hoa',
            'startTime': '06:45',
            'endTime': '07:30',
            'uncovered': true,
          },
          {'_id': 'd2', 'name': 'Trực trưa', 'employeeName': 'Cô Mai', 'uncovered': false},
        ],
        'replacements': [
          {
            '_id': 'r1',
            'absentEmployeeId': {'fullName': 'Cô Lan'},
            'replacementEmployeeId': {'fullName': 'Cô Hương'},
            'classroomId': {'name': 'Mầm 1'},
            'shiftId': {'name': 'Ca sáng'},
          },
        ],
      });
      expect(staffing.uncoveredDuties, hasLength(1));
      expect(staffing.replacements.single.replacementEmployeeName, 'Cô Hương');

      final tk = PrincipalDrilldownMapper.dailyTimekeepingFromJson({
        'date': '2026-12-03',
        'rows': [
          {
            'employeeId': 'e1',
            'employeeName': 'Cô Mai',
            'employeeCode': 'GV01',
            'role': 'teacher',
            'record': {'checkInTime': '2026-12-03T07:10:00.000Z', 'status': 'present', 'isLate': false},
          },
          {
            'employeeId': 'e2',
            'employeeName': 'Cô Hoa',
            'employeeCode': 'GV02',
            'role': 'teacher',
            'lateMinutes': 15,
            'record': {'checkInTime': '2026-12-03T07:45:00.000Z', 'status': 'late', 'isLate': true},
          },
          {
            'employeeId': 'e3',
            'employeeName': 'Cô Lan',
            'employeeCode': 'GV03',
            'role': 'teacher',
            'record': {'status': 'leave'},
          },
          {'employeeId': 'e4', 'employeeName': 'Anh Minh', 'employeeCode': 'BV01', 'role': 'guard', 'missing': true},
        ],
      });
      expect(tk.checkedInCount, 2);
      expect(tk.lateCount, 1);
      expect(tk.onLeaveCount, 1);
      expect(tk.missingCheckInCount, 1);
    });

    test(
      'maps finance debts, kitchen reconciliation, inventory alerts, saved reports, and sent directives/receipts',
      () {
        final debts = PrincipalModuleDrilldownMapper.financeDebtsFromBody({
          'success': true,
          'summary': {'invoices': 2, 'totalDebt': 8500000, 'overdueDebt': 4000000},
          'data': [
            {
              '_id': 'inv1',
              'studentName': 'Bé Minh',
              'className': 'Mầm 1',
              'period': '12-2026',
              'totalAmount': 5000000,
              'paidAmount': 1000000,
              'remainingAmount': 4000000,
              'status': 'partial',
              'overdue': true,
            },
          ],
        });
        expect(debts.totalInvoices, 2);
        expect(debts.overdueDebt, 4000000);
        expect(debts.items.single.overdue, isTrue);

        final recon = PrincipalModuleDrilldownMapper.reconciliationFromJson({
          'dateKey': '2026-12-03',
          'totals': {'planned': 110, 'cooked': 110, 'delivered': 109, 'received': 109},
          'hasVariance': true,
          'closing': null,
          'blockers': ['Còn 1 lớp chênh lệch 1 suất'],
          'rows': [
            {'classroomId': 'c1', 'className': 'Mầm 1', 'planned': 20, 'cooked': 20, 'delivered': 19, 'received': 19},
          ],
          'safety': [
            {'mealType': 'lunch', 'dishes': 4, 'ready': true, 'allergyConflicts': 0},
          ],
        });
        expect(recon.hasVariance, isTrue);
        expect(recon.rows.single.hasDiscrepancy, isTrue);
        expect(recon.safety.single.ready, isTrue);

        final inv = PrincipalModuleDrilldownMapper.inventoryAlertsFromJson({
          'expiredItems': [
            {'_id': 'e1', 'ingredientName': 'Sữa chua', 'quantity': 5, 'unit': 'hộp'},
          ],
          'expiringItems': [
            {
              '_id': 'e2',
              'ingredientId': {'name': 'Trứng gà', 'unit': 'quả'},
              'quantity': 30,
            },
          ],
          'lowStockAlerts': [
            {'ingredientId': 'i1', 'name': 'Gạo ST25', 'unit': 'kg', 'currentStock': 5, 'minStockAlert': 20},
          ],
        });
        expect(inv.totalAlerts, 3);
        expect(inv.expiringItems.single.ingredientName, 'Trứng gà');

        final detail = PrincipalModuleDrilldownMapper.savedReportDetailFromJson({
          '_id': 'rep-1',
          'reportType': 'academic',
          'period': 'monthly',
          'periodValue': '2026-11',
          'generatedByName': 'Cô Thảo',
          'status': 'published',
          'data': {
            'summary': {'attendanceRate': 94, 'totalStudents': 120},
            'classes': ['Mầm 1', 'Chồi 1'],
          },
        });
        expect(detail.summary.reportType, 'academic');
        expect(detail.metrics['summary.attendanceRate'], '94');
        expect(detail.metrics['classes'], '2 mục');

        final directives = PrincipalModuleDrilldownMapper.sentDirectivesFromJson({
          'announcements': [
            {
              '_id': 'ann-1',
              'category': 'meeting',
              'priority': 'urgent',
              'title': 'Họp giao ban tuần',
              'message': 'Có mặt đầy đủ',
              'targetRoles': ['teacher', 'chef'],
              'recipientIds': ['u1', 'u2', 'u3'],
              'location': 'Phòng họp A',
            },
          ],
        });
        expect(directives.single.recipientCount, 3);
        expect(directives.single.targetRoles, ['teacher', 'chef']);

        final receipts = PrincipalModuleDrilldownMapper.directiveReceiptsFromJson({
          'announcement': {'_id': 'ann-1', 'title': 'Họp giao ban tuần'},
          'total': 3,
          'readCount': 2,
          'unreadCount': 1,
          'readPercent': 67,
          'recipients': [
            {'userId': 'u1', 'fullName': 'Cô Mai', 'role': 'teacher', 'isRead': true, 'readAt': '2026-12-03T08:00:00Z'},
            {'userId': 'u2', 'fullName': 'Anh Hùng', 'role': 'chef', 'isRead': false},
          ],
        });
        expect(receipts.readPercent, 67);
        expect(receipts.recipients, hasLength(2));
        expect(receipts.recipients.first.isRead, isTrue);
      },
    );
  });
}
