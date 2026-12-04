import '../../../../core/errors/failure.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../../../core/utils/idempotency.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/hr_guards.dart';
import '../../domain/entities/hr_payroll_comms_entities.dart';
import '../mappers/hr_payroll_comms_mapper.dart';

/// Nguồn dữ liệu API cho bảng lương nháp, bảng công tháng, thông báo nội bộ & kiểm toán HR.
class HrPayrollCommsRemote {
  const HrPayrollCommsRemote(this._client);

  final ApiClient _client;

  Future<Result<HrPayrollReport>> getPayroll({required int month, required int year}) => guardResult(() async {
    final body = await _client.get(ApiEndpoints.hrPayroll, query: {'month': month, 'year': year});
    return HrPayrollCommsMapper.payrollReportFromJson(requireDataMap(body));
  });

  Future<Result<HrPayrollGenerateResult>> generateDraftPayroll({required int month, required int year}) =>
      guardResult(() async {
        final body = await _client.post(ApiEndpoints.hrPayrollGenerate, body: {'month': month, 'year': year});
        return HrPayrollCommsMapper.payrollGenerateFromJson(requireMap(body));
      });

  Future<Result<HrInternalOverview>> getInternalOverview() => guardResult(() async {
    final body = await _client.get(ApiEndpoints.hrInternal);
    return HrPayrollCommsMapper.internalOverviewFromJson(requireDataMap(body));
  });

  Future<Result<String>> sendInternalAnnouncement(InternalAnnouncementInput input) async {
    if (!HrAnnouncementGuard.isAllowedForHr(category: input.category, priority: input.priority)) {
      return Result.failure(ForbiddenFailure(message: PureL10n.pHrGuardRemoteAnnouncementForbidden()));
    }
    return guardResult(() async {
      final body = await _client.post(
        ApiEndpoints.hrInternalAnnouncements,
        body: <String, Object?>{
          'category': input.category,
          'priority': HrAnnouncementGuard.allowedPriority,
          'title': input.title.trim(),
          'message': input.message.trim(),
          'requestId': generateIdempotencyKey(),
          if (input.location.trim().isNotEmpty) 'location': input.location.trim(),
          if (input.eventAt != null) 'eventAt': input.eventAt!.toUtc().toIso8601String(),
          if (input.roles.isNotEmpty) 'roles': input.roles,
          if (input.employeeIds.isNotEmpty) 'employeeIds': input.employeeIds,
        },
      );
      return AppLocale.serverMessageOr(requireMap(body).str('message'), PureL10n.pHrAnnouncementSentFallback());
    });
  }

  Future<Result<String>> publishMonthlyTimesheet({required String employeeId, required String period}) =>
      guardResult(() async {
        final body = await _client.post(
          ApiEndpoints.hrInternalTimesheets,
          body: {'employeeId': employeeId, 'period': period},
        );
        return AppLocale.serverMessageOr(requireMap(body).str('message'), PureL10n.pHrTimesheetPublishedFallback());
      });

  Future<Result<List<HrAuditCategoryOption>>> getAuditOptions() => guardResult(() async {
    final body = await _client.get(ApiEndpoints.hrAuditOptions);
    return HrPayrollCommsMapper.auditOptionsFromJson(requireDataMap(body));
  });

  Future<Result<HrAuditPage>> getAuditLogs({String? category, int page = 1}) => guardResult(() async {
    final body = await _client.get(
      ApiEndpoints.hrAudit,
      query: {if (category != null && category.isNotEmpty) 'category': category, 'page': page},
    );
    return HrPayrollCommsMapper.auditPageFromJson(requireDataMap(body));
  });
}
