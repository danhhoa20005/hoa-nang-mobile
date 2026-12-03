part of 'accountant_quick_report_bloc.dart';

/// Sự kiện tải Báo cáo nhanh đa tháng & kho báo cáo định kỳ đã lưu (`AC12`).
sealed class AccountantQuickReportEvent extends Equatable {
  const AccountantQuickReportEvent();

  @override
  List<Object?> get props => const [];
}

final class AccountantQuickReportLoaded extends AccountantQuickReportEvent {
  const AccountantQuickReportLoaded(this.month);

  final AccountingMonth month;

  @override
  List<Object?> get props => [month];
}

final class AccountantSavedReportDetailLoaded extends AccountantQuickReportEvent {
  const AccountantSavedReportDetailLoaded(this.reportId);

  final String reportId;

  @override
  List<Object?> get props => [reportId];
}
