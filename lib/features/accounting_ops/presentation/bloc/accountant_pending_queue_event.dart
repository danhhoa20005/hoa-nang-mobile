part of 'accountant_pending_queue_bloc.dart';

/// Sự kiện tải hàng đợi giao dịch cần xử lý (`AC05`) & cảnh báo tài chính (`AC10`).
sealed class AccountantPendingQueueEvent extends Equatable {
  const AccountantPendingQueueEvent();

  @override
  List<Object?> get props => const [];
}

final class AccountantPendingQueueLoaded extends AccountantPendingQueueEvent {
  const AccountantPendingQueueLoaded(this.month);

  final AccountingMonth month;

  @override
  List<Object?> get props => [month];
}
