import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/principal_report_entities.dart';

/// Các tab báo cáo cho Hiệu trưởng (đầy đủ 5 nhóm, gồm cả Vắng mặt & Suất ăn).
enum ExecutiveReportSegment { finance, quality, absence, servings, securityAudit }

/// Các tab báo cáo cho Phó Hiệu trưởng (ẩn hoàn toàn Tài chính/Kế toán/Nhật ký HR).
enum VicePrincipalReportSegment { quality, absence, servings }

sealed class PrincipalReportsEvent extends Equatable {
  const PrincipalReportsEvent();
  @override
  List<Object?> get props => [];
}

final class ReportsStarted extends PrincipalReportsEvent {
  const ReportsStarted({required this.isVicePrincipal, this.month});
  final bool isVicePrincipal;
  final String? month;
  @override
  List<Object?> get props => [isVicePrincipal, month];
}

final class ReportsRefreshed extends PrincipalReportsEvent {
  const ReportsRefreshed();
}

final class ReportsMonthChanged extends PrincipalReportsEvent {
  const ReportsMonthChanged(this.month);
  final String month;
  @override
  List<Object?> get props => [month];
}

final class ExecutiveReportSegmentChanged extends PrincipalReportsEvent {
  const ExecutiveReportSegmentChanged(this.segment);
  final ExecutiveReportSegment segment;
  @override
  List<Object?> get props => [segment];
}

final class VpReportSegmentChanged extends PrincipalReportsEvent {
  const VpReportSegmentChanged(this.segment);
  final VicePrincipalReportSegment segment;
  @override
  List<Object?> get props => [segment];
}

/// Trạng thái màn hình Báo cáo Ban Giám hiệu (`PR05`), ghi nhận lỗi tải từng phần trung thực.
class PrincipalReportsState extends Equatable {
  const PrincipalReportsState({
    this.status = LoadStatus.initial,
    this.isVicePrincipal = false,
    this.month = '',
    this.executiveSegment = ExecutiveReportSegment.finance,
    this.vpSegment = VicePrincipalReportSegment.quality,
    this.accountingSummary,
    this.financeReport,
    this.classQuality,
    this.guardReport,
    this.hrAudit = const [],
    this.absenceReport,
    this.dailyServings,
    this.failure,
    this.partialFailure,
    this.lastUpdated,
  });

  final LoadStatus status;
  final bool isVicePrincipal;
  final String month;
  final ExecutiveReportSegment executiveSegment;
  final VicePrincipalReportSegment vpSegment;
  final AccountingSummaryReport? accountingSummary;
  final FinancePeriodReport? financeReport;
  final ClassQualityReport? classQuality;
  final GuardSummaryReport? guardReport;
  final List<HrAuditEntry> hrAudit;
  final AbsenceReport? absenceReport;
  final DailyServingsReport? dailyServings;
  final Failure? failure;
  final Failure? partialFailure;
  final DateTime? lastUpdated;

  bool get isDailyServingsActive =>
      (isVicePrincipal && vpSegment == VicePrincipalReportSegment.servings) ||
      (!isVicePrincipal && executiveSegment == ExecutiveReportSegment.servings);

  PrincipalReportsState copyWith({
    LoadStatus? status,
    bool? isVicePrincipal,
    String? month,
    ExecutiveReportSegment? executiveSegment,
    VicePrincipalReportSegment? vpSegment,
    AccountingSummaryReport? accountingSummary,
    bool clearAccountingSummary = false,
    FinancePeriodReport? financeReport,
    bool clearFinanceReport = false,
    ClassQualityReport? classQuality,
    bool clearClassQuality = false,
    GuardSummaryReport? guardReport,
    bool clearGuardReport = false,
    List<HrAuditEntry>? hrAudit,
    AbsenceReport? absenceReport,
    bool clearAbsenceReport = false,
    DailyServingsReport? dailyServings,
    Failure? failure,
    bool clearFailure = false,
    Failure? partialFailure,
    bool clearPartialFailure = false,
    DateTime? lastUpdated,
  }) => PrincipalReportsState(
    status: status ?? this.status,
    isVicePrincipal: isVicePrincipal ?? this.isVicePrincipal,
    month: month ?? this.month,
    executiveSegment: executiveSegment ?? this.executiveSegment,
    vpSegment: vpSegment ?? this.vpSegment,
    accountingSummary: clearAccountingSummary ? null : (accountingSummary ?? this.accountingSummary),
    financeReport: clearFinanceReport ? null : (financeReport ?? this.financeReport),
    classQuality: clearClassQuality ? null : (classQuality ?? this.classQuality),
    guardReport: clearGuardReport ? null : (guardReport ?? this.guardReport),
    hrAudit: hrAudit ?? this.hrAudit,
    absenceReport: clearAbsenceReport ? null : (absenceReport ?? this.absenceReport),
    dailyServings: dailyServings ?? this.dailyServings,
    failure: clearFailure ? null : (failure ?? this.failure),
    partialFailure: clearPartialFailure ? null : (partialFailure ?? this.partialFailure),
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );

  @override
  List<Object?> get props => [
    status,
    isVicePrincipal,
    month,
    executiveSegment,
    vpSegment,
    accountingSummary,
    financeReport,
    classQuality,
    guardReport,
    hrAudit,
    absenceReport,
    dailyServings,
    failure,
    partialFailure,
    lastUpdated,
  ];
}
