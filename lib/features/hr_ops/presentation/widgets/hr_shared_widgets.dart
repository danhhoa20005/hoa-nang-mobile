import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_card_grid.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/hr_payroll_comms_entities.dart';

/// Đọc ID tài khoản đang đăng nhập một cách an toàn (trả `null` trong widget test độc lập).
String? readCurrentUserId(BuildContext context) {
  try {
    return context.select<AuthBloc, String?>((b) => b.state.session?.user.id);
  } on ProviderNotFoundException {
    return null;
  }
}

/// Hiển thị popup toast chuẩn Lucian khi BLoC phát thông điệp thành công hoặc lỗi thao tác.
void showHrFeedbackToast(BuildContext context, {String? message, Failure? failure}) {
  if (failure != null) {
    showLucianPopupToast(context, message: failureMessage(context.l10n, failure), tone: LucianToastTone.error);
  } else if (message != null && message.isNotEmpty) {
    showLucianPopupToast(context, message: message, tone: LucianToastTone.success);
  }
}

/// Dữ liệu 1 ô KPI ngắn gọn dùng trên các màn hình HR.
class HrKpiItem {
  const HrKpiItem({required this.label, required this.value, required this.icon, this.tone = StatusTone.primary});

  final String label;
  final String value;
  final IconData icon;
  final StatusTone tone;
}

/// Lưới KPI đồng đều chiều cao chuẩn Facebook trên [HnCardGrid] (tự gập 1 cột ở 320dp/200%).
class HrKpiGrid extends StatelessWidget {
  const HrKpiGrid({super.key, required this.items});

  final List<HrKpiItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final isWide = MediaQuery.sizeOf(context).width >= 600;
    return HnCardGrid(
      columns: isWide ? items.length.clamp(2, 4) : 2,
      compactColumns: 1,
      compactWidth: 290,
      compactTextScale: 1.65,
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      expandLastOrphan: true,
      children: [for (final item in items) _HrKpiTile(item: item)],
    );
  }
}

class _HrKpiTile extends StatelessWidget {
  const _HrKpiTile({required this.item});

  final HrKpiItem item;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = AppStatusChip.toneColors(context, item.tone);
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: bg, borderRadius: AppRadius.input),
            child: Icon(item.icon, size: 20, color: fg),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.value,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  item.label,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bộ chọn kỳ tháng/năm cho bảng lương & bảng công HR.
class HrMonthSelector extends StatelessWidget {
  const HrMonthSelector({super.key, required this.month, required this.onChanged});

  final HrPayrollMonth month;
  final ValueChanged<HrPayrollMonth> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Tháng trước',
            onPressed: () => onChanged(month.previous()),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: Text(
              month.displayLabel,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          IconButton(
            tooltip: 'Tháng sau',
            onPressed: () => onChanged(month.next()),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}

/// Dòng thông tin gọn kèm biểu tượng dùng chung trong các thẻ nghiệp vụ HR.
class HrInfoLine extends StatelessWidget {
  const HrInfoLine({super.key, required this.label, required this.value, this.icon});

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(icon, size: 15, color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(width: 6),
          ],
          SizedBox(
            width: 108,
            child: Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          Expanded(
            child: Text(value, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

/// Ánh xạ trạng thái nghiệp vụ HR sang nhãn tiếng Việt & sắc độ WCAG AA.
abstract final class HrStatusDisplay {
  static (String, StatusTone) employeeStatus(String status) => switch (status) {
    'active' => ('Đang làm việc', StatusTone.success),
    'on_leave' => ('Tạm nghỉ', StatusTone.warning),
    'resigned' => ('Đã nghỉ việc', StatusTone.neutral),
    _ => ('Không xác định', StatusTone.neutral),
  };

  static (String, StatusTone) accountStatus(String status) => switch (status) {
    'active' => ('Hoạt động', StatusTone.success),
    'suspended' => ('Tạm ngưng', StatusTone.warning),
    'inactive' => ('Đã vô hiệu hóa', StatusTone.danger),
    _ => ('Không xác định', StatusTone.neutral),
  };

  static (String, StatusTone) payrollStatus(String status) => switch (status) {
    'draft' => ('Bản nháp', StatusTone.neutral),
    'reviewed' => ('Đã đối soát', StatusTone.warning),
    'confirmed' => ('Đã xác nhận', StatusTone.info),
    'paid' => ('Đã chi trả', StatusTone.success),
    _ => ('Không xác định', StatusTone.neutral),
  };

  static (String, StatusTone) leaveStatus(String status) => switch (status) {
    'pending' => ('Chờ HT duyệt', StatusTone.warning),
    'approved' => ('Đã duyệt', StatusTone.success),
    'rejected' => ('Từ chối', StatusTone.danger),
    'cancelled' => ('Đã hủy', StatusTone.neutral),
    _ => ('Không xác định', StatusTone.neutral),
  };

  static String leaveTypeLabel(String type) => switch (type.toLowerCase().trim()) {
    'annual' => 'Nghỉ phép năm',
    'sick' => 'Nghỉ ốm',
    'maternity' => 'Nghỉ thai sản',
    'personal' => 'Việc riêng',
    'unpaid' => 'Nghỉ không lương',
    'compensatory' => 'Nghỉ bù',
    _ => 'Khác',
  };

  /// Dịch mã loại đơn điều chỉnh chấm công sang tiếng Việt rõ nghĩa.
  static String adjustmentTypeLabel(String type) => switch (type.toUpperCase().trim()) {
    'MISSING_CHECK_IN' => 'Thiếu giờ vào',
    'MISSING_CHECK_OUT' => 'Thiếu giờ ra',
    'LATE_CHECK_IN' => 'Đi muộn',
    'EARLY_CHECK_OUT' => 'Về sớm',
    'ATTENDANCE_CORRECTION' => 'Điều chỉnh chấm công',
    'LATE_JUSTIFICATION' => 'Giải trình đi muộn',
    'DEVICE_FAILURE' => 'Lỗi máy chấm công',
    'COMPENSATION' => 'Chấm công bù',
    'MANUAL_ADJUSTMENT' => 'Điều chỉnh công',
    _ => 'Điều chỉnh công',
  };

  /// Dịch nguồn chấm công (`biometric` / `manual` / `correction` / `merged`) sang tiếng Việt.
  static String timekeepingSourceLabel(String source) => switch (source.toLowerCase().trim()) {
    'biometric' => 'Máy chấm công',
    'manual' => 'Thủ công',
    'correction' => 'Điều chỉnh',
    'merged' => 'Tổng hợp',
    _ => 'Chưa xác định',
  };

  /// Nhãn ngắn ngày trong tuần theo quy ước JS/backend (`0 = CN`, `1 = T2` ... `6 = T7`).
  static String weekdayShortLabel(int weekday) => switch (weekday) {
    0 => 'CN',
    1 => 'T2',
    2 => 'T3',
    3 => 'T4',
    4 => 'T5',
    5 => 'T6',
    6 => 'T7',
    _ => '—',
  };

  /// Định dạng tổng số phút công thành chuỗi dễ đọc (`8g 15p` / `30 phút`).
  static String minutesLabel(int? minutes) {
    if (minutes == null || minutes <= 0) return '—';
    final hours = minutes ~/ 60;
    final rem = minutes % 60;
    if (hours == 0) return '$rem phút';
    if (rem == 0) return '${hours}g';
    return '${hours}g ${rem}p';
  }

  /// Dịch danh mục nhật ký kiểm toán HR sang tiếng Việt.
  static String auditCategoryLabel(String category) => switch (category.toLowerCase().trim()) {
    'profile' => 'Hồ sơ nhân sự',
    'payroll' => 'Lương',
    'timekeeping' => 'Chấm công',
    'staffing' => 'Phân công',
    'leave' => 'Nghỉ phép',
    'accounts' => 'Tài khoản',
    'internal' => 'Thông báo nội bộ',
    'audit' => 'Nhật ký',
    _ => category,
  };

  /// Dịch loại thao tác kiểm toán (`read` / `change` / `export` / `blocked`).
  static String auditOperationLabel(String operation) => switch (operation.toLowerCase().trim()) {
    'read' => 'Truy cập xem',
    'change' => 'Thay đổi dữ liệu',
    'export' => 'Xuất dữ liệu',
    'blocked' => 'Bị chặn quyền',
    _ => operation,
  };

  static (String, StatusTone) deviceStatus(String status) => switch (status) {
    'ONLINE' => ('Trực tuyến', StatusTone.success),
    'OFFLINE' => ('Ngoại tuyến', StatusTone.danger),
    'AUTH_FAILED' => ('Lỗi xác thực', StatusTone.danger),
    'ERROR' => ('Lỗi kết nối', StatusTone.warning),
    _ => ('Chưa kiểm tra', StatusTone.neutral),
  };

  static (String, StatusTone) timesheetStatus(String status) => switch (status) {
    'confirmed' => ('Đã xác nhận', StatusTone.success),
    'disputed' => ('Cần điều chỉnh', StatusTone.danger),
    _ => ('Chờ NV xác nhận', StatusTone.warning),
  };

  /// Dịch mã hành động lịch sử biến động hồ sơ nhân sự sang tiêu đề, nhãn chip ngắn và tông màu.
  static (String, String, StatusTone) employeeHistoryAction(String action) => switch (action.toUpperCase().trim()) {
    'EMPLOYEE_CREATED' => ('Khởi tạo hồ sơ', 'Tạo mới', StatusTone.success),
    'EMPLOYEE_UPDATED' => ('Cập nhật hồ sơ', 'Cập nhật', StatusTone.info),
    'EMPLOYEE_RESIGNED' => ('Đánh dấu nghỉ việc', 'Nghỉ việc', StatusTone.warning),
    _ => (action.isEmpty ? 'Biến động hồ sơ' : action, 'Cập nhật', StatusTone.info),
  };

  /// Dịch mã nguồn ghi nhận kiểm toán (`security` / `payroll` / `employee_history`...) sang tiếng Việt.
  static String auditSourceLabel(String source) => switch (source.toLowerCase().trim()) {
    'security' => 'Bảo mật & phân quyền',
    'payroll' => 'Bảng lương',
    'employee_history' => 'Biến động hồ sơ',
    'timekeeping' => 'Chấm công',
    'leave' => 'Nghỉ phép',
    'staffing' => 'Phân công lớp & ca',
    'accounts' => 'Tài khoản nội bộ',
    'internal' => 'Truyền thông nội bộ',
    '' => 'Hệ thống HR',
    _ => source,
  };

  /// Dịch loại đối tượng ánh xạ máy chấm công (`EMPLOYEE` / `STUDENT`) sang tiếng Việt.
  static String biometricSubjectLabel(String subjectType) => switch (subjectType.toUpperCase().trim()) {
    'STUDENT' => 'Học sinh',
    'EMPLOYEE' => 'Nhân sự',
    _ => 'Nhân sự',
  };
}

/// Alias ngắn đồng bộ tên cho helper nhãn trạng thái HR.
typedef HrStatusLabels = HrStatusDisplay;
