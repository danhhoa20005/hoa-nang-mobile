import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/features/principal_ops/data/mappers/principal_approval_mapper.dart';
import 'package:school_mobile/features/principal_ops/data/mappers/principal_dashboard_mapper.dart';
import 'package:school_mobile/features/principal_ops/data/mappers/principal_operations_mapper.dart';
import 'package:school_mobile/features/principal_ops/data/mappers/principal_report_mapper.dart';

void main() {
  group('PrincipalDashboardMapper', () {
    test('maps executive summary in principal mode with finance and payroll', () {
      final summary = PrincipalDashboardMapper.executiveSummaryFromJson({
        'workspaceMode': 'principal',
        'selectedMonth': '2026-12',
        'today': '2026-12-03',
        'actor': {
          'fullName': 'Cô Hiệu trưởng',
          'position': 'principal',
          'positionLabel': 'Hiệu trưởng',
          'campus': 'CS1',
        },
        'studentsAndAttendance': {
          'totalEnrolled': 120,
          'totalClassrooms': 6,
          'totalCapacity': 150,
          'occupancyRate': 80,
          'attendedToday': 110,
          'presentToday': 105,
          'lateToday': 5,
          'excusedAbsentToday': 6,
          'unexcusedAbsentToday': 4,
          'notCheckedInToday': 0,
          'pickedUpToday': 20,
          'atSchoolWaitingPickup': 90,
          'todayAttendanceRate': 92,
          'classesCompletedAttendance': 6,
          'classesWithDailyCare': 5,
        },
        'hrAndPayroll': {
          'totalStaff': 24,
          'activeStaffCount': 22,
          'checkedInStaffToday': 21,
          'lateStaffToday': 1,
          'shortageClassCount': 0,
          'missingTeacherTotal': 0,
          'pendingLeaveCount': 2,
          'payroll': {'totalNetSalary': 185000000, 'pendingApprovalCount': 3, 'pendingApprovalAmount': 28000000},
        },
        'finance': {
          'month': '2026-12',
          'period': '12-2026',
          'totalBilled': 450000000,
          'totalCollected': 380000000,
          'totalRemaining': 70000000,
          'overdueDebt': 12000000,
          'collectionRate': 84,
          'cashflow': {'tuitionIncome': 380000000, 'totalOutflow': 210000000, 'netCashflow': 170000000},
        },
        'boardingAndKitchen': {
          'activeMenuName': 'Thực đơn Tuần 49',
          'hasApprovedMenuToday': true,
          'plannedMealsToday': 110,
          'cookedMealsToday': 110,
          'deliveredMealsToday': 110,
          'receivedMealsToday': 110,
          'mealDiscrepanciesCount': 0,
          'sample24h': {'storedSamplesCount': 4, 'heldInspectionsCount': 0, 'isSample24hComplete': true},
          'allergyStudentCount': 3,
          'nearExpiryCount': 1,
        },
        'approvalsAndAlerts': {
          'executiveApprovals': [
            {'key': 'payroll', 'label': 'Duyệt Bảng lương tháng', 'count': 3, 'amount': 28000000, 'desc': 'Chờ chốt'},
          ],
          'academicCareApprovals': <Object?>[],
          'feedback': {'pendingCount': 2, 'monthlyTotal': 10},
          'security': {'openCount': 1, 'emergencyCount': 0},
        },
      });

      expect(summary.isVicePrincipalMode, isFalse);
      expect(summary.finance, isNotNull);
      expect(summary.finance!.totalCollected, 380000000);
      expect(summary.hr.payrollTotalNet, 185000000);
      expect(summary.executiveApprovals.single.count, 3);
      expect(summary.students.todayAttendanceRate, 92);
      expect(summary.boarding.isSample24hComplete, isTrue);
    });

    test('maps executive summary in vice_principal mode with null finance and payroll', () {
      final summary = PrincipalDashboardMapper.executiveSummaryFromJson({
        'workspaceMode': 'vice_principal',
        'selectedMonth': '2026-12',
        'today': '2026-12-03',
        'actor': {'fullName': 'Cô Phó HT', 'position': 'vice_principal', 'positionLabel': 'Phó Hiệu trưởng'},
        'studentsAndAttendance': {'totalEnrolled': 90, 'totalClassrooms': 4, 'attendedToday': 85},
        'hrAndPayroll': {'totalStaff': 18, 'activeStaffCount': 18, 'payroll': null},
        'finance': null,
        'boardingAndKitchen': {'activeMenuName': 'Tuần 49', 'plannedMealsToday': 85, 'cookedMealsToday': 85},
        'approvalsAndAlerts': {
          'executiveApprovals': <Object?>[],
          'academicCareApprovals': [
            {'key': 'leave', 'label': 'Duyệt nghỉ phép Giáo viên', 'count': 2},
          ],
        },
      });

      expect(summary.isVicePrincipalMode, isTrue);
      expect(summary.finance, isNull);
      expect(summary.hr.payrollTotalNet, isNull);
      expect(summary.executiveApprovals, isEmpty);
      expect(summary.academicCareApprovals.single.count, 2);
    });

    test('maps principal alerts and emergency mode (active and null)', () {
      final alerts = PrincipalDashboardMapper.principalAlertsFromJson({
        'date': '2026-12-03',
        'teacherAlerts': {'shortageCount': 1, 'missingTeacherTotal': 2, 'uncoveredShiftsCount': 1},
        'pickupAlerts': {'totalAtSchool': 15},
        'securityAlerts': {'openCount': 2, 'emergencyCount': 1, 'unacknowledgedCount': 1},
        'kitchenAlerts': {
          'nearExpiryCount': 3,
          'mealDiscrepanciesCount': 1,
          'heldInspectionsCount': 0,
          'pendingRequestsCount': 2,
        },
        'overdueAlerts': {
          'items': [
            {'id': 'o1', 'type': 'refund', 'typeLabel': 'Hoàn học phí', 'title': 'Hoàn 500k', 'daysOverdue': 4},
          ],
        },
      });
      expect(alerts.missingTeacherTotal, 2);
      expect(alerts.overdueItems.single.daysOverdue, 4);

      expect(PrincipalDashboardMapper.emergencyModeFromBody({'success': true, 'data': null}), isNull);
      final active = PrincipalDashboardMapper.emergencyModeFromBody({
        'success': true,
        'data': {
          '_id': 'em1',
          'level': 'fire',
          'title': 'Báo cháy khu B',
          'instructions': 'Sơ tán ra sân trước',
          'status': 'active',
          'activatedByName': 'Bảo vệ Minh',
        },
      });
      expect(active, isNotNull);
      expect(active!.isActive, isTrue);
      expect(active.title, 'Báo cháy khu B');
    });
  });

  group('PrincipalApprovalMapper', () {
    test('maps payroll with self-approval checks, opex, refund, period, and correction', () {
      final payroll = PrincipalApprovalMapper.payrollFromJson({
        '_id': 'p1',
        'employeeCode': 'HT001',
        'employeeName': 'Cô Lan',
        'employeeUserId': 'u-principal',
        'departmentName': 'BGH',
        'payrollRole': 'principal',
        'month': 12,
        'year': 2026,
        'grossSalary': 20000000,
        'netSalary': 18500000,
        'status': 'reviewed',
        'actualWorkDays': 26,
        'standardWorkDays': 26,
      });
      expect(payroll.isOwnPayroll(currentUserId: 'u-principal'), isTrue);
      expect(payroll.isOwnPayroll(currentUserId: 'other', currentEmployeeCode: 'ht001'), isTrue);
      expect(payroll.isOwnPayroll(currentUserId: 'other', currentEmployeeCode: 'GV002'), isFalse);

      final refund = PrincipalApprovalMapper.refundFromJson({
        '_id': 'r1',
        'invoiceId': 'inv1',
        'amount': 650000,
        'reason': 'Bé nghỉ ốm có phép 10 ngày',
        'status': 'pending',
        'requestedBy': 'u-acc',
        'requestedByName': 'Kế toán Hoa',
        'invoice': {'studentName': 'Bé An', 'className': 'Mầm 1', 'period': '12-2026'},
      });
      expect(refund.studentName, 'Bé An');
      expect(refund.amount, 650000);

      final period = PrincipalApprovalMapper.accountingPeriodFromJson({
        'month': '2026-11',
        'status': 'closed',
        'revision': 2,
        'sourceChanged': true,
        'history': [
          {'action': 'closed', 'actorName': 'Hiệu trưởng', 'reason': 'Đối soát khớp cuối tháng'},
        ],
      });
      expect(period.isClosed, isTrue);
      expect(period.sourceChanged, isTrue);
      expect(period.lastActorName, 'Hiệu trưởng');

      final corr = PrincipalApprovalMapper.timekeepingCorrectionFromJson({
        '_id': 'tc1',
        'userId': {
          '_id': 'u-teacher',
          'username': 'gv1',
          'profile': {'fullName': 'Cô Mai'},
        },
        'adjustmentType': 'MISSING_CHECK_IN',
        'requestedTime': '07:35',
        'reason': 'Quên chấm vân tay',
        'status': 'PENDING',
        'version': 3,
      });
      expect(corr.userId, 'u-teacher');
      expect(corr.employeeName, 'Cô Mai');
      expect(corr.version, 3);
      expect(corr.isSelfRequested('u-teacher'), isTrue);
    });
  });

  group('PrincipalOperationsMapper & PrincipalReportMapper', () {
    test('maps classroom, profile change, guard dashboard, incident, and reports', () {
      final cls = PrincipalOperationsMapper.classroomFromJson({
        '_id': 'c1',
        'name': 'Chồi 1',
        'ageGroup': '4-5',
        'schoolYear': '2026-2027',
        'maxSize': 25,
        'statistics': {'currentStudents': 22},
        'homeroomTeacherId': 't1',
        'teachers': [
          {'teacherId': 't1', 'teacherName': 'Cô Hương', 'role': 'homeroom'},
        ],
      });
      expect(cls.homeroomTeacherName, 'Cô Hương');
      expect(cls.currentStudents, 22);

      final inc = PrincipalOperationsMapper.securityIncidentFromJson({
        '_id': 'inc1',
        'incidentDate': '2026-12-03',
        'category': 'unauthorized_person',
        'severity': 'serious',
        'location': 'Cổng chính',
        'description': 'Người lạ xin đón bé',
        'status': 'open',
        'reportedByName': 'Bảo vệ Sơn',
      });
      expect(inc.needsAcknowledgement, isTrue);
      expect(inc.canClose, isFalse);

      final acc = PrincipalReportMapper.accountingSummaryFromJson({
        'month': '2026-12',
        'period': '12-2026',
        'invoicePeriod': {
          'count': 100,
          'billed': 400000000,
          'paidToDate': 350000000,
          'remaining': 50000000,
          'overdue': 10000000,
          'byClass': <Object?>[],
        },
        'payrollPeriod': {'count': 20, 'totalNet': 160000000},
        'cashFlow': {
          'tuitionIncome': 350000000,
          'payrollOutflow': 160000000,
          'operatingOutflow': 30000000,
          'purchaseOutflow': 20000000,
          'tuitionRefundOutflow': 2000000,
          'recordedNet': 138000000,
        },
      });
      expect(acc.recordedNet, 138000000);
      expect(acc.payrollTotalNet, 160000000);

      final servings = PrincipalReportMapper.dailyServingsFromJson({
        'dateKey': '2026-12-03',
        'totalEnrolledStudents': 120,
        'totalStudentsPresent': 108,
        'totalAbsentStudents': 10,
        'totalUnmarkedStudents': 2,
        'totalRecommendedServings': 108,
        'classBreakdown': [
          {
            'className': 'Mầm 1',
            'totalEnrolledStudents': 20,
            'actualPresentStudents': 18,
            'recommendedServings': 18,
            'attendanceComplete': true,
          },
        ],
      });
      expect(servings.totalRecommendedServings, 108);
      expect(servings.classBreakdown.single.attendanceComplete, isTrue);
    });
  });
}
