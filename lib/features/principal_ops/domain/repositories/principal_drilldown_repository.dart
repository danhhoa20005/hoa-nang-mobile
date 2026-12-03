import '../../../../core/result/result.dart';
import '../entities/principal_drilldown_entities.dart';
import '../entities/principal_module_drilldown_entities.dart';
import '../entities/principal_operations_entities.dart';

/// Hợp đồng truy cập dữ liệu chuyên sâu & tra cứu chỉ đọc cho Ban Giám hiệu (`PR03`, `PR07`–`PR13`, `PR15`).
///
/// Tách riêng khỏi `PrincipalOpsRepository` nhằm tránh phình God Class và giữ ranh giới
/// rõ ràng giữa luồng duyệt chính với các lớp tra cứu drill-down.
abstract interface class PrincipalDrilldownRepository {
  /// Chi tiết thực đơn tuần (`GET /nutrition/menus/:id`) để xem trước khi duyệt.
  Future<Result<WeeklyMenuDetail>> getMenuDetail(String menuId);

  /// Lịch sử quyết định phê duyệt chỉ đọc (`GET /reports/principal-decisions`).
  Future<Result<List<PrincipalDecisionRecord>>> getPrincipalDecisions({int limit = 50});

  /// Ghi thêm chỉ đạo quản lý cho sự cố an ninh (`PATCH /guard/incidents/:id/management-instruction`).
  Future<Result<SecurityIncidentItem>> addIncidentInstruction({required String id, required String note});

  /// Báo cáo điểm danh chi tiết từng học sinh của một lớp (`GET /reports/class/:classroomId`).
  Future<Result<ClassAttendanceReport>> getClassAttendanceReport({required String classroomId, String? date});

  /// Tổng hợp phân công đứng lớp và ca trực trong ngày (`GET /hr/staffing`).
  Future<Result<HrStaffingSnapshot>> getHrStaffingSnapshot({String? date});

  /// Bảng chấm công hằng ngày toàn trường (`GET /timekeeping/daily`).
  Future<Result<DailyTimekeepingSummary>> getDailyTimekeeping({String? date});

  /// Danh sách công nợ học phí toàn trường chỉ đọc (`GET /finance/debts`).
  Future<Result<FinanceDebtsReport>> getFinanceDebts({String? period, int limit = 50});

  /// Tiến độ nấu/giao/nhận suất ăn từng lớp (`GET /nutrition/servings/operations`).
  Future<Result<List<MealServingOperationItem>>> getMealServingOperations({String? date});

  /// Đối chiếu suất ăn cuối ngày & kiểm thực (`GET /nutrition/servings/reconciliation`).
  Future<Result<KitchenReconciliationReport>> getKitchenReconciliation({String? date});

  /// Cảnh báo kho thực phẩm cận hạn / hết hạn / tồn thấp (`GET /nutrition/inventory/alerts`).
  Future<Result<InventoryAlertsReport>> getInventoryAlerts();

  /// Danh sách báo cáo định kỳ đã lưu (`GET /reports`).
  Future<Result<List<SavedReportSummary>>> getSavedReports({String? reportType, int limit = 30});

  /// Chi tiết một bản lưu báo cáo định kỳ (`GET /reports/:id`).
  Future<Result<SavedReportDetail>> getSavedReportDetail(String id);

  /// Danh sách chỉ đạo nội bộ đã phát hành (`GET /hr/internal`).
  Future<Result<List<SentInternalDirective>>> getInternalAnnouncements({int page = 1});

  /// Biên nhận đọc của một chỉ đạo nội bộ (`GET /hr/internal/announcements/:id/receipts`).
  Future<Result<DirectiveReceiptsReport>> getAnnouncementReceipts(String id);
}
