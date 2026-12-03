import 'package:flutter/material.dart';

import '../../../../core/widgets/app_status_chip.dart';

/// Các hàm ánh xạ nhãn tiếng Việt, icon và tông màu chuẩn cho trạng thái tài chính & bảng lương.
abstract final class AccountingStatusHelpers {
  static (String, StatusTone, IconData) payrollStatus(String status) => switch (status) {
    'draft' => ('Bản nháp', StatusTone.neutral, Icons.edit_note_rounded),
    'reviewed' => ('Chờ HT xác nhận', StatusTone.warning, Icons.hourglass_top_rounded),
    'confirmed' => ('Đã xác nhận', StatusTone.info, Icons.verified_outlined),
    'paid' => ('Đã chi lương', StatusTone.success, Icons.check_circle_outline_rounded),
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

  /// Parse chuỗi tiền VND (bỏ dấu chấm/phẩy/khoảng trắng) thành số nguyên không âm.
  static int? parseVnd(String raw) {
    final digits = raw.replaceAll(RegExp(r'[\s.,₫đ]'), '').trim();
    if (digits.isEmpty) return 0;
    final value = int.tryParse(digits);
    if (value == null || value < 0) return null;
    return value;
  }
}
