import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/accounting_detail_entities.dart';
import '../entities/tuition_ops_entities.dart';

/// Hợp đồng đọc bổ trợ cho drill-down Kế toán (`AC03` Hồ sơ học phí trẻ, `AC04` Lịch sử điều chỉnh,
/// `AC12` Kho báo cáo định kỳ đã lưu).
///
/// NOTE: Tách riêng khỏi `AccountingOpsRepository` để giữ quy mô class gọn và không phình God Class.
abstract interface class AccountingDetailRepository {
  /// Lịch sử hóa đơn học phí đa kỳ của 1 học sinh (`GET /finance/tuition/student/:studentId`).
  /// SECURITY: Chỉ chứa thông tin tối thiểu học sinh/lớp và số liệu học phí, không có dữ liệu sức khỏe/chăm sóc.
  Future<Result<List<AccountantInvoice>>> getStudentTuition(String studentId, {Cancellation? cancellation});

  /// Nhật ký điều chỉnh miễn giảm / phụ thu / hoàn phí của 1 hóa đơn (`GET /finance/tuition/:id/adjustments`).
  Future<Result<List<InvoiceAdjustmentRecord>>> getInvoiceAdjustments(String invoiceId, {Cancellation? cancellation});

  /// Danh sách báo cáo định kỳ đã lưu (`GET /reports`).
  Future<Result<List<SavedPeriodicReport>>> getSavedReports({
    String? reportType,
    String? period,
    int limit = 20,
    Cancellation? cancellation,
  });

  /// Chi tiết một báo cáo định kỳ đã lưu (`GET /reports/:id`).
  Future<Result<SavedPeriodicReport>> getSavedReportDetail(String reportId, {Cancellation? cancellation});
}
