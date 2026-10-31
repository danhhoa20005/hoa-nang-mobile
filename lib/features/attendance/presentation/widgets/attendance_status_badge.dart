import 'package:flutter/material.dart';
import '../../../../shared/widgets/app_status_badge.dart';

/// Nhãn màu hiển thị trạng thái điểm danh hoặc trạng thái đơn xin nghỉ học.
///
/// Tái sử dụng [AppStatusBadge] từ `lib/shared/widgets/` và tự động suy ra nhãn tiếng Việt.
class AttendanceStatusBadge extends StatelessWidget {
  const AttendanceStatusBadge({super.key, required this.status, this.label});

  /// Mã trạng thái gốc (`present`, `late`, `absent_permission`, `absent`, `pending`, `approved`, `rejected`).
  final String status;

  /// Nhãn tiếng Việt tùy chỉnh (nếu không truyền sẽ tự suy ra từ [status]).
  final String? label;

  @override
  Widget build(BuildContext context) {
    return AppStatusBadge.fromStatus(
      status: status,
      label: label ?? _defaultLabel(status),
    );
  }

  String _defaultLabel(String code) {
    return switch (code) {
      'present' => 'Có mặt',
      'approved' => 'Đã duyệt',
      'late' => 'Đi muộn',
      'pending' => 'Chờ duyệt',
      'absent_permission' => 'Nghỉ có phép',
      'absent' => 'Vắng không phép',
      'rejected' => 'Từ chối',
      _ => code,
    };
  }
}
