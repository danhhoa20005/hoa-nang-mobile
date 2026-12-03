import '../../../../core/widgets/app_status_chip.dart';

/// Bộ ánh xạ nhãn tiếng Việt chuẩn hóa dùng chung cho phân hệ Hiệu trưởng / Phó Hiệu trưởng.
///
/// Đảm bảo không rò rỉ enum tiếng Anh từ API ra giao diện và đồng bộ từ vựng với Bảo vệ, HR & Kế toán.
abstract final class PrincipalApprovalLabels {
  /// Dịch loại đơn nghỉ phép nhân sự (`annual`, `sick`, `unpaid`, `maternity`, `personal`...).
  static String staffLeaveType(String raw) => switch (raw.toLowerCase().trim()) {
    'annual' => 'Nghỉ phép năm',
    'sick' => 'Nghỉ ốm',
    'unpaid' => 'Nghỉ không lương',
    'maternity' => 'Nghỉ thai sản',
    'personal' => 'Việc riêng',
    'compensatory' => 'Nghỉ bù',
    _ => 'Khác',
  };

  /// Dịch nhóm chi vận hành (`utilities`, `rent`, `maintenance`, `supplies`, `marketing`, `other`...).
  static String operatingExpenseCategory(String raw) => switch (raw.toLowerCase().trim()) {
    'utilities' => 'Điện nước & Tiện ích',
    'rent' => 'Mặt bằng',
    'maintenance' => 'Bảo trì & Sửa chữa',
    'supplies' => 'Vật tư & Văn phòng phẩm',
    'marketing' => 'Tuyển sinh & Truyền thông',
    'services' => 'Dịch vụ thuê ngoài',
    'equipment' => 'Thiết bị',
    'other' => 'Chi khác',
    _ => 'Chi khác',
  };

  /// Dịch nhóm đề xuất mua sắm (`food`/`ingredients`, `equipment`, `supplies`, `cleaning`, `other`).
  static String procurementCategory(String raw) => switch (raw.toLowerCase().trim()) {
    'food' || 'ingredients' => 'Thực phẩm',
    'equipment' => 'Thiết bị',
    'supplies' => 'Vật tư',
    'cleaning' => 'Vệ sinh',
    'other' => 'Khác',
    _ => 'Khác',
  };

  /// Dịch danh mục sự cố an ninh khớp 100% với phân hệ Bảo vệ (`guard_ops`).
  static String securityIncidentCategory(String raw) => switch (raw.toLowerCase().trim()) {
    'unauthorized_person' => 'Người lạ xâm nhập',
    'invalid_picker' => 'Người đón không hợp lệ',
    'child_safety' => 'An toàn trẻ',
    'accident' => 'Tai nạn / va chạm',
    'lost_property' => 'Thất lạc tài sản',
    'equipment' => 'Sự cố thiết bị',
    'fire' => 'Cháy / khói',
    'traffic' => 'Giao thông cổng trường',
    'other' => 'Sự cố khác',
    _ => 'Sự cố khác',
  };

  /// Dịch trạng thái sự cố an ninh (`open`, `in_progress`, `handed_over`, `closed`).
  static (String, StatusTone) securityIncidentStatus(String raw) => switch (raw.toLowerCase().trim()) {
    'open' => ('Mới ghi nhận', StatusTone.warning),
    'in_progress' => ('Đang xử lý', StatusTone.info),
    'handed_over' => ('Đã bàn giao', StatusTone.primary),
    'closed' => ('Đã đóng', StatusTone.success),
    _ => ('Không xác định', StatusTone.neutral),
  };

  /// Nhãn trạng thái bảng lương đồng bộ giữa HR, Kế toán và Hiệu trưởng.
  static String payrollStatus(String raw) => switch (raw.toLowerCase().trim()) {
    'draft' => 'Bản nháp',
    'reviewed' => 'Đã đối soát',
    'confirmed' => 'Đã xác nhận',
    'paid' => 'Đã chi trả',
    _ => 'Không xác định',
  };

  /// Dịch loại đơn điều chỉnh / bổ sung chấm công.
  static String adjustmentType(String raw) => switch (raw.toUpperCase().trim()) {
    'MISSING_CHECK_IN' => 'Thiếu giờ vào',
    'MISSING_CHECK_OUT' => 'Thiếu giờ ra',
    'LATE_CHECK_IN' => 'Đi muộn',
    'EARLY_CHECK_OUT' => 'Về sớm',
    'MANUAL_ADJUSTMENT' => 'Điều chỉnh công',
    _ => 'Điều chỉnh công',
  };
}
