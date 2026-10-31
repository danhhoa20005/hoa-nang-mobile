import 'package:equatable/equatable.dart';

/// Tập hợp toàn bộ sự kiện của phân hệ Học phí chỉ đọc ([TuitionBloc]).
///
/// Mọi thao tác trên [StudentTuitionForm] và [InvoiceDetailForm] phải phát
/// sự kiện kế thừa từ lớp này vào [TuitionBloc].
sealed class TuitionEvent extends Equatable {
  const TuitionEvent();

  @override
  List<Object?> get props => [];
}

/// Sự kiện tải danh sách hóa đơn học phí theo học sinh.
///
/// - **Nguồn kích hoạt**: Khởi tạo [StudentTuitionPage], kéo làm mới trên [StudentTuitionForm]
///   hoặc khi phụ huynh đổi con đang xem.
/// - **Dữ liệu truyền vào**: [studentId] mã định danh học sinh liên kết.
/// - **Kết quả**: Tăng `requestGeneration`, xóa danh sách hóa đơn cũ nếu đổi học sinh,
///   gọi [GetStudentTuitionUseCase] và cập nhật [TuitionState.invoices].
final class StudentTuitionRequested extends TuitionEvent {
  const StudentTuitionRequested(this.studentId);

  /// Mã định danh học sinh cần tra cứu học phí.
  final String studentId;

  @override
  List<Object?> get props => [studentId];
}

/// Sự kiện tải chi tiết lịch sử đóng tiền và điều chỉnh của một hóa đơn.
///
/// - **Nguồn kích hoạt**: Mở [InvoiceDetailPage] hoặc nhấn thử lại trên [InvoiceDetailForm].
/// - **Dữ liệu truyền vào**: [invoiceId] mã định danh hóa đơn học phí.
/// - **Kết quả**: Gọi song song [GetInvoicePaymentsUseCase] và [GetInvoiceAdjustmentsUseCase]
///   với cơ chế chống ghi đè kết quả cũ qua `requestGeneration`.
final class InvoiceDetailRequested extends TuitionEvent {
  const InvoiceDetailRequested(this.invoiceId);

  /// Mã định danh hóa đơn học phí cần xem chi tiết giao dịch.
  final String invoiceId;

  @override
  List<Object?> get props => [invoiceId];
}

/// Sự kiện yêu cầu xem Biên lai thanh toán điện tử của một lần thu tiền.
///
/// - **Nguồn kích hoạt**: Phụ huynh chạm vào một dòng giao dịch trong `PaymentHistoryList`.
/// - **Dữ liệu truyền vào**: [paymentId] mã định danh giao dịch thanh toán.
/// - **Kết quả**: Gọi `GetPaymentReceiptUseCase` và cập nhật `TuitionState.activeReceipt`
///   để mở hộp thoại hiển thị biên lai chính thức.
final class PaymentReceiptRequested extends TuitionEvent {
  const PaymentReceiptRequested(this.paymentId);

  /// Mã định danh giao dịch thanh toán cần xuất biên lai.
  final String paymentId;

  @override
  List<Object?> get props => [paymentId];
}
