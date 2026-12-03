import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../../../core/utils/idempotency.dart';
import '../../domain/entities/principal_approval_entities.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import '../mappers/principal_approval_mapper.dart';
import '../mappers/principal_dashboard_mapper.dart';

/// Nguồn dữ liệu từ xa cho Tổng quan (Tab 1) và Trung tâm Phê duyệt (Tab 2).
class PrincipalCoreRemoteSource {
  PrincipalCoreRemoteSource(this._client);

  final ApiClient _client;

  static String extractMsg(Object? body, String fallback) {
    final map = requireMap(body);
    final m = map.str('message');
    return (m != null && m.isNotEmpty) ? m : fallback;
  }

  Future<Result<ExecutiveSummary>> getExecutiveSummary({String? month}) => guardResult(() async {
    final body = await _client.get(ApiEndpoints.executiveSummary, query: {'month': month});
    return PrincipalDashboardMapper.executiveSummaryFromJson(requireDataMap(body));
  });

  Future<Result<PrincipalWorkCounts>> getPrincipalWork() => guardResult(() async {
    final body = await _client.get(ApiEndpoints.principalWork);
    return PrincipalDashboardMapper.principalWorkFromJson(requireDataMap(body));
  });

  Future<Result<PrincipalAlerts>> getPrincipalAlerts() => guardResult(() async {
    final body = await _client.get(ApiEndpoints.principalAlerts);
    return PrincipalDashboardMapper.principalAlertsFromJson(requireDataMap(body));
  });

  Future<Result<EmergencyModeInfo?>> getActiveEmergencyMode() => guardResult(() async {
    final body = await _client.get(ApiEndpoints.guardEmergencyMode);
    return PrincipalDashboardMapper.emergencyModeFromBody(body);
  });

  Future<Result<String>> resolveEmergencyMode({required String id, required String resolutionNote}) =>
      guardResult(() async {
        final body = await _client.patch(
          ApiEndpoints.guardEmergencyModeResolve(id),
          body: {'resolutionNote': resolutionNote},
        );
        return extractMsg(body, 'Đã kết thúc chế độ khẩn cấp');
      });

  Future<Result<String>> sendInternalAnnouncement({
    required String category,
    required String priority,
    required String title,
    required String message,
    required List<String> roles,
    String location = '',
    DateTime? eventAt,
  }) => guardResult(() async {
    final body = await _client.post(
      ApiEndpoints.hrInternalAnnouncements,
      body: {
        'category': category,
        'priority': priority,
        'title': title,
        'message': message,
        'roles': roles,
        'requestId': generateIdempotencyKey(),
        if (location.isNotEmpty) 'location': location,
        if (eventAt != null) 'eventAt': eventAt.toUtc().toIso8601String(),
      },
    );
    return extractMsg(body, 'Đã gửi thông báo nội bộ');
  });

  Future<Result<List<PayrollApprovalItem>>> getPayrolls({required int month, required int year}) =>
      guardResult(() async {
        final body = await _client.get(ApiEndpoints.hrPayroll, query: {'month': month, 'year': year});
        return requireDataMap(
          body,
        ).objList('payrolls').map(PrincipalApprovalMapper.payrollFromJson).toList(growable: false);
      });

  Future<Result<String>> confirmPayroll(String id) => guardResult(() async {
    final body = await _client.patch(ApiEndpoints.hrPayrollStatus(id), body: {'status': 'confirmed'});
    return extractMsg(body, 'Đã xác nhận bảng lương');
  });

  Future<Result<String>> reopenPayroll({required String id, required String reason}) => guardResult(() async {
    final body = await _client.patch(ApiEndpoints.hrPayrollReopen(id), body: {'reason': reason});
    return extractMsg(body, 'Đã mở lại phiếu lương');
  });

  Future<Result<List<OperatingExpenseApprovalItem>>> getOperatingExpenseRequests() => guardResult(() async {
    final body = await _client.get(ApiEndpoints.operatingExpenseRequests, query: {'status': 'active'});
    return requireDataList(body).map(PrincipalApprovalMapper.operatingExpenseFromJson).toList(growable: false);
  });

  Future<Result<String>> reviewOperatingExpense({
    required String id,
    required String decision,
    required String reviewNote,
  }) => guardResult(() async {
    final body = await _client.patch(
      ApiEndpoints.operatingExpenseRequestReview(id),
      body: {'decision': decision, 'reviewNote': reviewNote},
    );
    return extractMsg(body, decision == 'approved' ? 'Đã duyệt đề nghị chi' : 'Đã từ chối đề nghị chi');
  });

  Future<Result<List<RefundApprovalItem>>> getRefundRequests() => guardResult(() async {
    final body = await _client.get(ApiEndpoints.refundRequests);
    return requireDataList(body).map(PrincipalApprovalMapper.refundFromJson).toList(growable: false);
  });

  Future<Result<String>> reviewRefundRequest({
    required String id,
    required String decision,
    required String reviewNote,
  }) => guardResult(() async {
    final body = await _client.patch(
      ApiEndpoints.refundRequestReview(id),
      body: {'decision': decision, 'reviewNote': reviewNote},
    );
    return extractMsg(
      body,
      decision == 'approved' ? 'Đã duyệt yêu cầu hoàn học phí' : 'Đã từ chối yêu cầu hoàn học phí',
    );
  });

  Future<Result<AccountingPeriodInfo>> getAccountingPeriod(String month) => guardResult(() async {
    final body = await _client.get(ApiEndpoints.accountingPeriod(month));
    return PrincipalApprovalMapper.accountingPeriodFromJson(requireDataMap(body));
  });

  Future<Result<String>> closeAccountingPeriod({required String month, required String reason}) =>
      guardResult(() async {
        final body = await _client.post(ApiEndpoints.accountingPeriodClose(month), body: {'reason': reason});
        return extractMsg(body, 'Đã chốt kỳ kế toán');
      });

  Future<Result<String>> reopenAccountingPeriod({required String month, required String reason}) =>
      guardResult(() async {
        final body = await _client.post(ApiEndpoints.accountingPeriodReopen(month), body: {'reason': reason});
        return extractMsg(body, 'Đã mở lại kỳ kế toán');
      });

  Future<Result<List<StaffLeaveApprovalItem>>> getStaffLeaveRequests({String status = 'pending'}) =>
      guardResult(() async {
        final body = await _client.get(ApiEndpoints.staffLeaveRequests, query: {'status': status});
        return requireDataList(body).map(PrincipalApprovalMapper.staffLeaveFromJson).toList(growable: false);
      });

  Future<Result<String>> reviewStaffLeave({required String id, required bool approved, String rejectionReason = ''}) =>
      guardResult(() async {
        final body = await _client.patch(
          ApiEndpoints.staffLeaveRequestReview(id),
          body: {'approved': approved, if (!approved) 'rejectionReason': rejectionReason},
        );
        return extractMsg(body, approved ? 'Đã duyệt đơn nghỉ phép' : 'Đã từ chối đơn nghỉ phép');
      });

  Future<Result<List<TimekeepingCorrectionItem>>> getPendingTimekeepingCorrections() => guardResult(() async {
    final body = await _client.get(ApiEndpoints.timekeepingCorrectionsPending);
    return requireDataList(body).map(PrincipalApprovalMapper.timekeepingCorrectionFromJson).toList(growable: false);
  });

  Future<Result<String>> approveTimekeepingCorrection({
    required String id,
    required int version,
    String reviewNote = '',
  }) => guardResult(() async {
    final body = await _client.patch(
      ApiEndpoints.timekeepingCorrectionApprove(id),
      body: {'version': version, 'reviewNote': reviewNote},
    );
    return extractMsg(body, 'Đã duyệt bổ sung chấm công');
  });

  Future<Result<String>> rejectTimekeepingCorrection({
    required String id,
    required int version,
    required String reviewNote,
  }) => guardResult(() async {
    final body = await _client.patch(
      ApiEndpoints.timekeepingCorrectionReject(id),
      body: {'version': version, 'reviewNote': reviewNote},
    );
    return extractMsg(body, 'Đã từ chối bổ sung chấm công');
  });

  Future<Result<List<WeeklyMenuApprovalItem>>> getPendingMenus() => guardResult(() async {
    final body = await _client.get(ApiEndpoints.menus, query: {'status': 'pending_approval'});
    return requireDataList(body).map(PrincipalApprovalMapper.weeklyMenuFromJson).toList(growable: false);
  });

  Future<Result<String>> approveMenu({required String id, String note = ''}) => guardResult(() async {
    final body = await _client.post(ApiEndpoints.menuApprove(id), body: {'note': note});
    return extractMsg(body, 'Đã phê duyệt và công bố thực đơn');
  });

  Future<Result<String>> returnMenu({required String id, required String reason}) => guardResult(() async {
    final body = await _client.post(ApiEndpoints.menuReturn(id), body: {'reason': reason});
    return extractMsg(body, 'Đã trả thực đơn về bản nháp');
  });

  Future<Result<List<KitchenRequestApprovalItem>>> getKitchenRequests({String status = 'pending'}) =>
      guardResult(() async {
        final body = await _client.get(ApiEndpoints.nutritionRequests, query: {'status': status});
        return requireDataList(body).map(PrincipalApprovalMapper.kitchenRequestFromJson).toList(growable: false);
      });

  Future<Result<String>> reviewKitchenRequest({
    required String id,
    required String status,
    String approvalNotes = '',
  }) => guardResult(() async {
    final body = await _client.put(
      ApiEndpoints.nutritionRequestApprove(id),
      body: {'status': status, 'approvalNotes': approvalNotes},
    );
    return extractMsg(body, status == 'approved' ? 'Đã duyệt đề xuất bếp' : 'Đã từ chối đề xuất bếp');
  });

  Future<Result<List<ProcurementRequestApprovalItem>>> getProcurementRequests() => guardResult(() async {
    final body = await _client.get(ApiEndpoints.procurementRequests);
    return requireDataList(body)
        .map(PrincipalApprovalMapper.procurementRequestFromJson)
        .where((e) => e.status == 'pending' || e.status == 'approved_l1')
        .toList(growable: false);
  });

  Future<Result<String>> reviewProcurementRequest({
    required String id,
    required String status,
    String rejectionReason = '',
  }) => guardResult(() async {
    final body = await _client.put(
      ApiEndpoints.procurementRequestApprove(id),
      body: status == 'rejected' ? {'status': 'rejected', 'rejectionReason': rejectionReason} : {'level': 2},
    );
    return extractMsg(body, status == 'rejected' ? 'Đã từ chối đề xuất mua sắm' : 'Đã phê duyệt đề xuất mua sắm');
  });
}
