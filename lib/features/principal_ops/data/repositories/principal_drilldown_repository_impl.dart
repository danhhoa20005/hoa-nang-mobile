import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/principal_drilldown_entities.dart';
import '../../domain/entities/principal_module_drilldown_entities.dart';
import '../../domain/entities/principal_operations_entities.dart';
import '../../domain/repositories/principal_drilldown_repository.dart';
import '../mappers/principal_drilldown_mapper.dart';
import '../mappers/principal_module_drilldown_mapper.dart';
import '../mappers/principal_operations_mapper.dart';

/// Triển khai [PrincipalDrilldownRepository] gọi trực tiếp các endpoint SaaS có sẵn.
class PrincipalDrilldownRepositoryImpl implements PrincipalDrilldownRepository {
  PrincipalDrilldownRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<Result<WeeklyMenuDetail>> getMenuDetail(String menuId) => guardResult(() async {
    final body = await _client.get(ApiEndpoints.menu(menuId));
    return PrincipalDrilldownMapper.menuDetailFromJson(requireDataMap(body));
  });

  @override
  Future<Result<List<PrincipalDecisionRecord>>> getPrincipalDecisions({int limit = 50}) => guardResult(() async {
    final body = await _client.get(ApiEndpoints.principalDecisions, query: {'limit': limit});
    return requireDataList(body).map(PrincipalDrilldownMapper.decisionFromJson).toList(growable: false);
  });

  @override
  Future<Result<SecurityIncidentItem>> addIncidentInstruction({required String id, required String note}) =>
      guardResult(() async {
        final body = await _client.patch(ApiEndpoints.guardIncidentInstruction(id), body: {'note': note});
        return PrincipalOperationsMapper.securityIncidentFromJson(requireDataMap(body));
      });

  @override
  Future<Result<ClassAttendanceReport>> getClassAttendanceReport({required String classroomId, String? date}) =>
      guardResult(() async {
        final body = await _client.get(
          ApiEndpoints.classReport(classroomId),
          query: {if (date != null && date.isNotEmpty) 'date': date},
        );
        return PrincipalDrilldownMapper.classAttendanceFromJson(requireDataMap(body), classroomId: classroomId);
      });

  @override
  Future<Result<HrStaffingSnapshot>> getHrStaffingSnapshot({String? date}) => guardResult(() async {
    final body = await _client.get(ApiEndpoints.hrStaffing, query: {if (date != null && date.isNotEmpty) 'date': date});
    return PrincipalDrilldownMapper.hrStaffingFromJson(requireDataMap(body));
  });

  @override
  Future<Result<DailyTimekeepingSummary>> getDailyTimekeeping({String? date}) => guardResult(() async {
    final body = await _client.get(
      ApiEndpoints.timekeepingDaily,
      query: {if (date != null && date.isNotEmpty) 'date': date},
    );
    return PrincipalDrilldownMapper.dailyTimekeepingFromJson(requireDataMap(body));
  });

  @override
  Future<Result<FinanceDebtsReport>> getFinanceDebts({String? period, int limit = 50}) => guardResult(() async {
    final body = await _client.get(
      ApiEndpoints.financeDebts,
      query: {'limit': limit, if (period != null && period.isNotEmpty) 'period': period},
    );
    return PrincipalModuleDrilldownMapper.financeDebtsFromBody(body);
  });

  @override
  Future<Result<List<MealServingOperationItem>>> getMealServingOperations({String? date}) => guardResult(() async {
    final body = await _client.get(
      ApiEndpoints.mealServingsOperations,
      query: {if (date != null && date.isNotEmpty) 'date': date},
    );
    return requireDataList(body).map(PrincipalModuleDrilldownMapper.servingOperationFromJson).toList(growable: false);
  });

  @override
  Future<Result<KitchenReconciliationReport>> getKitchenReconciliation({String? date}) => guardResult(() async {
    final body = await _client.get(
      ApiEndpoints.mealServingsReconciliation,
      query: {if (date != null && date.isNotEmpty) 'date': date},
    );
    return PrincipalModuleDrilldownMapper.reconciliationFromJson(requireDataMap(body));
  });

  @override
  Future<Result<InventoryAlertsReport>> getInventoryAlerts() => guardResult(() async {
    final body = await _client.get(ApiEndpoints.nutritionInventoryAlerts);
    return PrincipalModuleDrilldownMapper.inventoryAlertsFromJson(requireDataMap(body));
  });

  @override
  Future<Result<List<SavedReportSummary>>> getSavedReports({String? reportType, int limit = 30}) =>
      guardResult(() async {
        final body = await _client.get(
          ApiEndpoints.reports,
          query: {'limit': limit, if (reportType != null && reportType.isNotEmpty) 'reportType': reportType},
        );
        return requireDataList(body)
            .map(PrincipalModuleDrilldownMapper.savedReportSummaryFromJson)
            .toList(growable: false);
      });

  @override
  Future<Result<SavedReportDetail>> getSavedReportDetail(String id) => guardResult(() async {
    final body = await _client.get(ApiEndpoints.report(id));
    return PrincipalModuleDrilldownMapper.savedReportDetailFromJson(requireDataMap(body));
  });

  @override
  Future<Result<List<SentInternalDirective>>> getInternalAnnouncements({int page = 1}) => guardResult(() async {
    final body = await _client.get(ApiEndpoints.hrInternal, query: {'announcementPage': page});
    return PrincipalModuleDrilldownMapper.sentDirectivesFromJson(requireDataMap(body));
  });

  @override
  Future<Result<DirectiveReceiptsReport>> getAnnouncementReceipts(String id) => guardResult(() async {
    final body = await _client.get(ApiEndpoints.hrInternalAnnouncementReceipts(id));
    return PrincipalModuleDrilldownMapper.directiveReceiptsFromJson(requireDataMap(body));
  });
}
