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

  /// Dịch nhóm đề xuất mua sắm (`food`/`ingredients`, `equipment`, `supplies`, `cleaning`, `other`...).
  static String procurementCategory(String raw) => switch (raw.toLowerCase().trim()) {
    'food' || 'ingredients' => 'Thực phẩm',
    'equipment' => 'Thiết bị',
    'supplies' => 'Vật tư',
    'cleaning' => 'Vệ sinh',
    'stationery' => 'Văn phòng phẩm',
    'toy' => 'Đồ chơi giáo dục',
    'furniture' => 'Nội thất lớp học',
    'it' => 'Thiết bị CNTT',
    'other' => 'Khác',
    _ => 'Khác',
  };

  /// Dịch loại đề xuất nhà bếp.
  static String kitchenRequestType(String raw) => switch (raw.toLowerCase().trim()) {
    'ingredient_purchase' => 'Mua nguyên liệu',
    'equipment_repair' => 'Sửa thiết bị bếp',
    'equipment_new' => 'Mua thiết bị mới',
    'special_diet' => 'Chế độ ăn đặc biệt',
    'cleaning_supplies' => 'Vật tư vệ sinh',
    _ => 'Đề xuất bếp',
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

  /// Dịch mức ưu tiên / độ khẩn (`low`, `normal`, `medium`, `high`, `urgent`, `critical`).
  static (String, StatusTone) priorityBadge(String raw) => switch (raw.toLowerCase().trim()) {
    'critical' || 'urgent' => ('Khẩn cấp', StatusTone.danger),
    'high' => ('Ưu tiên cao', StatusTone.warning),
    'low' => ('Thấp', StatusTone.neutral),
    _ => ('Bình thường', StatusTone.info),
  };

  /// Dịch thứ trong tuần cho thực đơn.
  static String dayOfWeek(String raw) => switch (raw.toLowerCase().trim()) {
    'monday' => 'Thứ 2',
    'tuesday' => 'Thứ 3',
    'wednesday' => 'Thứ 4',
    'thursday' => 'Thứ 5',
    'friday' => 'Thứ 6',
    'saturday' => 'Thứ 7',
    'sunday' => 'Chủ nhật',
    _ => raw,
  };

  /// Dịch buổi ăn / loại bữa.
  static String mealType(String raw) => switch (raw.toLowerCase().trim()) {
    'breakfast' => 'Bữa sáng',
    'morning_snack' || 'morningsnack' => 'Phụ sáng',
    'lunch' => 'Bữa trưa',
    'afternoon_snack' || 'afternoonsnack' => 'Phụ chiều',
    _ => raw,
  };

  /// Dịch tên vai trò hiển thị trong chỉ đạo nội bộ và nhật ký.
  static String roleLabel(String raw) => switch (raw.toLowerCase().trim()) {
    'principal' => 'Ban Giám hiệu',
    'vice_principal' => 'Phó Hiệu trưởng',
    'teacher' => 'Giáo viên',
    'chef' || 'kitchen' => 'Bếp / Dinh dưỡng',
    'accountant' => 'Kế toán',
    'hr' => 'Nhân sự',
    'guard' || 'security' => 'Bảo vệ',
    'admin' => 'Quản trị',
    'system' => 'Hệ thống',
    _ => raw,
  };

  /// Dịch phân loại nhật ký kiểm toán HR sang tiếng Việt.
  static String auditCategory(String raw) => switch (raw.toLowerCase().trim()) {
    'leave' => 'Nghỉ phép',
    'payroll' => 'Bảng lương',
    'timekeeping' || 'attendance' => 'Chấm công',
    'employee' || 'staff' || 'hr' => 'Nhân sự',
    'contract' => 'Hợp đồng',
    'shift' => 'Ca trực',
    'security' => 'An ninh',
    'announcement' => 'Thông báo',
    'system' || 'audit' => 'Hệ thống',
    '' => 'Khác',
    _ => raw,
  };

  /// Dịch nguồn thao tác nhật ký kiểm toán HR sang tiếng Việt.
  static String auditSource(String raw) => switch (raw.toLowerCase().trim()) {
    '' || 'system' => 'Hệ thống',
    'mobile' => 'Ứng dụng di động',
    'web' => 'Cổng quản trị web',
    'api' => 'Kết nối API',
    'cron' || 'scheduler' => 'Tác vụ định kỳ',
    'device' => 'Thiết bị chấm công',
    _ => raw,
  };

  /// Dịch loại quyết định trong lịch sử phê duyệt (`PR12`).
  static String decisionType(String raw) => switch (raw.toLowerCase().trim()) {
    'payroll' => 'Lương',
    'leave' => 'Nghỉ phép',
    'expense' => 'Chi vận hành',
    'refund' => 'Hoàn phí',
    'profile' => 'Hồ sơ',
    'recruitment' => 'Nhân sự',
    _ => 'Khác',
  };

  /// Dịch tên trường hồ sơ học sinh khi phụ huynh đề nghị cập nhật.
  static String profileField(String raw) => switch (raw.trim()) {
    'fullName' => 'Họ tên học sinh',
    'birthDate' => 'Ngày sinh',
    'gender' => 'Giới tính',
    'address' => 'Địa chỉ liên hệ',
    'allergies' => 'Dị ứng thực phẩm',
    'disease' => 'Tiền sử bệnh lý',
    'bloodType' => 'Nhóm máu',
    'parentName' => 'Họ tên phụ huynh',
    'parentPhone' => 'SĐT phụ huynh',
    'emergencyContact' => 'Liên hệ khẩn cấp',
    'authorizedPickups' => 'Người đón ủy quyền',
    _ => raw,
  };

  /// Dịch loại báo cáo lưu trữ (`PR13`).
  static String reportType(String raw) => switch (raw.toLowerCase().trim()) {
    'finance' => 'Tài chính',
    'attendance' => 'Điểm danh',
    'academic' => 'Chuyên môn',
    'student' => 'Học sinh',
    'hr' => 'Nhân sự',
    'class' => 'Lớp học',
    _ => 'Tổng hợp',
  };

  /// Dịch loại thông báo nội bộ (`PR15`).
  static String directiveCategory(String raw) => switch (raw.toLowerCase().trim()) {
    'directive' => 'Chỉ đạo',
    'meeting' => 'Lịch họp',
    'shift' => 'Ca trực',
    _ => 'Thông báo chung',
  };

  /// Dịch trạng thái điểm danh chi tiết của học sinh (`PR08`).
  static (String, StatusTone) attendanceStatus(String raw) => switch (raw.toLowerCase().trim()) {
    'present' => ('Có mặt', StatusTone.success),
    'late' => ('Đi muộn', StatusTone.info),
    'absent_permission' => ('Nghỉ có phép', StatusTone.warning),
    'absent' => ('Vắng không phép', StatusTone.danger),
    _ => ('Chưa điểm danh', StatusTone.neutral),
  };
}
