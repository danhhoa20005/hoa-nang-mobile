import 'package:flutter/material.dart';

import '../../../../core/widgets/app_status_chip.dart';

/// Các hàm ánh xạ nhãn tiếng Việt, icon và tông màu chuẩn cho trạng thái tài chính & bảng lương.
abstract final class AccountingStatusHelpers {
  static (String, StatusTone, IconData) payrollStatus(String status) => switch (status) {
    'draft' => ('Bản nháp', StatusTone.neutral, Icons.edit_note_rounded),
    'reviewed' => ('Đã đối soát', StatusTone.warning, Icons.hourglass_top_rounded),
    'confirmed' => ('Đã xác nhận', StatusTone.info, Icons.verified_outlined),
    'paid' => ('Đã chi trả', StatusTone.success, Icons.check_circle_outline_rounded),
    _ => ('Không xác định', StatusTone.neutral, Icons.help_outline_rounded),
  };

  static (String, StatusTone, IconData) requestStatus(String status) => switch (status) {
    'pending' => ('Chờ duyệt', StatusTone.warning, Icons.hourglass_top_rounded),
    'approved' => ('Đã duyệt · Chờ chi', StatusTone.info, Icons.verified_outlined),
    'paid' => ('Đã chi trả', StatusTone.success, Icons.check_circle_outline_rounded),
    'rejected' => ('Từ chối', StatusTone.danger, Icons.block_rounded),
    _ => ('Không xác định', StatusTone.neutral, Icons.help_outline_rounded),
  };

  static (String, StatusTone, IconData) reconciliationStatus(String status) => switch (status) {
    'matched' => ('Khớp sổ', StatusTone.success, Icons.check_circle_outline_rounded),
    'difference' => ('Chênh lệch', StatusTone.danger, Icons.warning_amber_rounded),
    'stale' => ('Cần đối soát lại', StatusTone.warning, Icons.sync_problem_rounded),
    'needs_review' => ('Cần rà chứng từ', StatusTone.warning, Icons.fact_check_outlined),
    _ => ('Chưa đối soát', StatusTone.neutral, Icons.radio_button_unchecked_rounded),
  };

  static String paymentMethodLabel(String method) => switch (method) {
    'cash' => 'Tiền mặt',
    'bank_transfer' => 'Chuyển khoản / QR',
    'ewallet' => 'Ví điện tử',
    _ => 'Khác',
  };

  static String operatingCategoryLabel(String category) => switch (category) {
    'utilities' => 'Điện · Nước · Internet',
    'rent' => 'Thuê mặt bằng',
    'maintenance' => 'Sửa chữa · Bảo trì',
    'services' => 'Dịch vụ thuê ngoài',
    _ => 'Chi vận hành khác',
  };

  static String cashbookSourceLabel(String source) => switch (source) {
    'tuition' => 'Thu học phí',
    'tuition_refund' => 'Hoàn học phí',
    'purchase' => 'Chi mua sắm',
    'operating' => 'Chi vận hành',
    'payroll' => 'Chi trả lương',
    _ => 'Giao dịch khác',
  };

  static (String, StatusTone, IconData) adjustmentType(String type) => switch (type) {
    'discount' => ('Miễn giảm', StatusTone.success, Icons.discount_outlined),
    'surcharge' => ('Phụ thu', StatusTone.warning, Icons.add_circle_outline_rounded),
    'refund' => ('Hoàn phí', StatusTone.danger, Icons.currency_exchange_rounded),
    _ => ('Điều chỉnh', StatusTone.info, Icons.tune_rounded),
  };

  static String reportTypeLabel(String type) => switch (type) {
    'finance' => 'Tài chính',
    'hr' => 'Nhân sự & Lương',
    'attendance' => 'Chuyên cần',
    'student' => 'Học sinh',
    'class' => 'Lớp học',
    _ => type,
  };

  static String reportPeriodLabel(String period) => switch (period) {
    'daily' => 'Theo ngày',
    'weekly' => 'Theo tuần',
    'monthly' => 'Theo tháng',
    'quarterly' => 'Theo quý',
    'yearly' => 'Theo năm',
    _ => period,
  };

  static (String, StatusTone) periodActionLabel(String action) => switch (action) {
    'close' => ('Chốt khóa kỳ', StatusTone.danger),
    'reopen' => ('Mở lại kỳ', StatusTone.warning),
    _ => (action.isEmpty ? 'Cập nhật kỳ' : action, StatusTone.info),
  };

  /// Đảm bảo danh mục cảnh báo tài chính luôn hiển thị tiếng Việt, kể cả khi nhận mã enum tiếng Anh.
  static String alertCategoryLabel(String category) => switch (category.toLowerCase().trim()) {
    'overdue_debt' || 'debt' || 'tuition' => 'Công nợ học phí',
    'cashbook' || 'cashbook_issues' || 'voucher' => 'Chứng từ sổ quỹ',
    'reconciliation' || 'cashbook_reconciliation' => 'Đối soát quỹ cuối ngày',
    'period' || 'period_source_changed' => 'Kỳ kế toán',
    'payroll' || 'payroll_review' => 'Bảng lương tháng',
    'expenses' || 'procurement' => 'Chi phí & Mua sắm',
    '' => 'Cảnh báo tài chính',
    _ => category,
  };

  /// Dịch loại thao tác kiểm toán sang tiếng Việt (`read` / `change` / `export` / `blocked`).
  static String auditOperationLabel(String operation) => switch (operation.toLowerCase().trim()) {
    'read' => 'Truy cập xem',
    'change' => 'Thay đổi dữ liệu',
    'export' => 'Xuất dữ liệu',
    'blocked' => 'Bị chặn quyền',
    '' => 'Lương',
    _ => 'Lương',
  };

  /// Dịch mã vai trò người thực hiện trong nhật ký kiểm toán sang tiếng Việt.
  static String actorRoleLabel(String role) => switch (role.toLowerCase().trim()) {
    'admin' => 'Quản trị trường',
    'principal' => 'Ban Giám hiệu',
    'vice_principal' => 'Phó Hiệu trưởng',
    'accountant' || 'chief_accountant' => 'Kế toán',
    'hr' => 'Nhân sự (HR)',
    'teacher' => 'Giáo viên',
    'chef' => 'Bếp / Dinh dưỡng',
    'guard' => 'Bảo vệ / Hỗ trợ',
    '' => 'Hệ thống',
    _ => role,
  };

  /// Parse chuỗi tiền VND (bỏ dấu chấm/phẩy/khoảng trắng) thành số nguyên không âm.
  static int? parseVnd(String raw) {
    final digits = raw.replaceAll(RegExp(r'[\s.,₫đ]'), '').trim();
    if (digits.isEmpty) return 0;
    final value = int.tryParse(digits);
    if (value == null || value < 0) return null;
    return value;
  }
}
