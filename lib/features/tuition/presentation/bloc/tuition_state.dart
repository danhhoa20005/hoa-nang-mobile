import 'package:equatable/equatable.dart';
import '../../domain/entities/invoice_adjustment.dart';
import '../../domain/entities/payment_receipt.dart';
import '../../domain/entities/payment_record.dart';
import '../../domain/entities/tuition_invoice.dart';

/// Trạng thái tải dữ liệu học phí và chi tiết hóa đơn.
enum TuitionLoadStatus { initial, loading, success, empty, failure }

/// Trạng thái bất biến của [TuitionBloc] phục vụ tra cứu học phí, lịch sử thanh toán và biên lai.
final class TuitionState extends Equatable {
  const TuitionState({
    this.loadStatus = TuitionLoadStatus.initial,
    this.detailStatus = TuitionLoadStatus.initial,
    this.activeStudentId,
    this.activeInvoiceId,
    this.invoices = const [],
    this.payments = const [],
    this.adjustments = const [],
    this.activeReceipt,
    this.isReceiptLoading = false,
    this.requestGeneration = 0,
    this.errorMessage,
  });

  /// Trạng thái tải danh sách hóa đơn theo học sinh.
  final TuitionLoadStatus loadStatus;

  /// Trạng thái tải lịch sử thanh toán và điều chỉnh của một hóa đơn.
  final TuitionLoadStatus detailStatus;

  /// Mã học sinh đang tra cứu (đảm bảo xóa dữ liệu cũ ngay khi đổi con).
  final String? activeStudentId;

  /// Mã hóa đơn đang xem chi tiết.
  final String? activeInvoiceId;

  /// Danh sách hóa đơn học phí của học sinh đang chọn.
  final List<TuitionInvoice> invoices;

  /// Danh sách các lần đóng tiền của hóa đơn đang xem.
  final List<PaymentRecord> payments;

  /// Danh sách các khoản điều chỉnh của hóa đơn đang xem.
  final List<InvoiceAdjustment> adjustments;

  /// Biên lai thanh toán điện tử đang được chọn xem chi tiết.
  final PaymentReceipt? activeReceipt;

  /// Cờ đang tải biên lai thanh toán.
  final bool isReceiptLoading;

  /// Bộ đếm thế hệ yêu cầu giúp bỏ qua phản hồi của truy vấn cũ đến muộn.
  final int requestGeneration;

  /// Thông báo lỗi tiếng Việt hiển thị cho phụ huynh.
  final String? errorMessage;

  /// Tổng số tiền phải đóng của tất cả hóa đơn hiệu lực.
  num get totalAmountSum => invoices
      .where((item) => item.status != 'cancelled')
      .fold<num>(0, (sum, item) => sum + item.totalAmount);

  /// Tổng số tiền đã đóng của tất cả hóa đơn hiệu lực.
  num get paidAmountSum => invoices
      .where((item) => item.status != 'cancelled')
      .fold<num>(0, (sum, item) => sum + item.paidAmount);

  /// Tổng số tiền còn nợ: tổng các khoản `max(0, totalAmount - paidAmount)`.
  num get remainingAmountSum => invoices
      .where((item) => item.status != 'cancelled')
      .fold<num>(0, (sum, item) => sum + item.remainingAmount);

  /// Tạo bản sao trạng thái mới với các trường được cập nhật.
  TuitionState copyWith({
    TuitionLoadStatus? loadStatus,
    TuitionLoadStatus? detailStatus,
    String? activeStudentId,
    String? activeInvoiceId,
    List<TuitionInvoice>? invoices,
    List<PaymentRecord>? payments,
    List<InvoiceAdjustment>? adjustments,
    PaymentReceipt? activeReceipt,
    bool clearReceipt = false,
    bool? isReceiptLoading,
    int? requestGeneration,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TuitionState(
      loadStatus: loadStatus ?? this.loadStatus,
      detailStatus: detailStatus ?? this.detailStatus,
      activeStudentId: activeStudentId ?? this.activeStudentId,
      activeInvoiceId: activeInvoiceId ?? this.activeInvoiceId,
      invoices: invoices ?? this.invoices,
      payments: payments ?? this.payments,
      adjustments: adjustments ?? this.adjustments,
      activeReceipt: clearReceipt
          ? null
          : (activeReceipt ?? this.activeReceipt),
      isReceiptLoading: isReceiptLoading ?? this.isReceiptLoading,
      requestGeneration: requestGeneration ?? this.requestGeneration,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    loadStatus,
    detailStatus,
    activeStudentId,
    activeInvoiceId,
    invoices,
    payments,
    adjustments,
    activeReceipt,
    isReceiptLoading,
    requestGeneration,
    errorMessage,
  ];
}
