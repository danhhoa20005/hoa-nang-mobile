part of 'tuition_list_bloc.dart';

final class TuitionListState extends Equatable {
  const TuitionListState({
    this.status = LoadStatus.initial,
    this.studentId,
    this.invoices = const [],
    this.selectedPeriod,
    this.statusFilter = TuitionStatusFilter.all,
    this.failure,
    this.lastUpdated,
  });

  final LoadStatus status;
  final String? studentId;
  final List<TuitionInvoice> invoices;
  final String? selectedPeriod;
  final TuitionStatusFilter statusFilter;
  final Failure? failure;
  final DateTime? lastUpdated;

  /// Chọn kỳ mặc định ưu tiên: kỳ quá hạn đầu tiên -> kỳ còn nợ đầu tiên -> kỳ mới nhất trong danh sách.
  static String? resolveDefaultPeriod(List<TuitionInvoice> invoices, [DateTime? now]) {
    for (final inv in invoices) {
      final p = inv.period.trim();
      if (p.isNotEmpty && inv.isOverdue(now)) return p;
    }
    for (final inv in invoices) {
      final p = inv.period.trim();
      if (p.isNotEmpty && inv.isOutstanding) return p;
    }
    for (final inv in invoices) {
      final p = inv.period.trim();
      if (p.isNotEmpty) return p;
    }
    return null;
  }

  /// Danh sách các kỳ học phí duy nhất theo thứ tự xuất hiện trong [invoices].
  List<String> get availablePeriods {
    final seen = <String>{};
    final result = <String>[];
    for (final inv in invoices) {
      final p = inv.period.trim();
      if (p.isNotEmpty && seen.add(p)) {
        result.add(p);
      }
    }
    return List<String>.unmodifiable(result);
  }

  /// Danh sách hóa đơn đã lọc theo [period] (`null` = tất cả kỳ).
  List<TuitionInvoice> periodInvoices(String? period) {
    final target = period?.trim();
    if (target == null || target.isEmpty) return invoices;
    return invoices.where((inv) => inv.period.trim() == target).toList(growable: false);
  }

  List<TuitionInvoice> get periodScopedInvoices => periodInvoices(selectedPeriod);

  /// Danh sách hóa đơn kết hợp lọc đồng thời cả [period] lẫn [filter].
  List<TuitionInvoice> filteredInvoicesFor({String? period, TuitionStatusFilter filter = TuitionStatusFilter.all}) {
    final scoped = periodInvoices(period);
    return switch (filter) {
      TuitionStatusFilter.all => scoped,
      TuitionStatusFilter.unpaid => scoped.where((i) => i.isOutstanding).toList(growable: false),
      TuitionStatusFilter.paid => scoped.where((i) => i.status == 'paid').toList(growable: false),
    };
  }

  List<TuitionInvoice> get filteredInvoices => filteredInvoicesFor(period: selectedPeriod, filter: statusFilter);

  int get totalAmount =>
      invoices.where((inv) => inv.status != 'cancelled').fold(0, (sum, inv) => sum + inv.totalAmount);

  int get totalPaid => invoices.where((inv) => inv.status != 'cancelled').fold(0, (sum, inv) => sum + inv.paidAmount);

  int get totalRemaining => invoices.fold(0, (sum, inv) => sum + inv.remainingAmount);

  int get unpaidCount => invoices.where((inv) => inv.isOutstanding).length;

  TuitionListState copyWith({
    LoadStatus? status,
    List<TuitionInvoice>? invoices,
    String? selectedPeriod,
    bool clearSelectedPeriod = false,
    TuitionStatusFilter? statusFilter,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
  }) {
    return TuitionListState(
      status: status ?? this.status,
      studentId: studentId,
      invoices: invoices ?? this.invoices,
      selectedPeriod: clearSelectedPeriod ? null : (selectedPeriod ?? this.selectedPeriod),
      statusFilter: statusFilter ?? this.statusFilter,
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [status, studentId, invoices, selectedPeriod, statusFilter, failure, lastUpdated];
}
