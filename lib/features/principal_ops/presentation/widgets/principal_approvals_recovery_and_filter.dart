import 'package:flutter/material.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../domain/entities/principal_approval_entities.dart';
import '../../domain/entities/principal_operations_entities.dart';
import '../bloc/principal_approvals_state.dart';
import 'principal_approval_labels.dart';

/// Kiểm tra lỗi thao tác phê duyệt có cần biểu ngữ đối soát bền vững hay không.
bool isPrincipalWriteRecoveryFailure(Failure? failure) =>
    failure is TimeoutFailure || failure is NetworkFailure || failure is ConflictFailure;

/// Biểu ngữ khôi phục bền vững ở đầu trang Phê duyệt khi gặp timeout, mất mạng hoặc xung đột 409.
class PrincipalWriteRecoveryBanner extends StatelessWidget {
  const PrincipalWriteRecoveryBanner({super.key, required this.failure, required this.onReload});

  final Failure? failure;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    final err = failure;
    if (!isPrincipalWriteRecoveryFailure(err)) return const SizedBox.shrink();

    if (err is ConflictFailure) {
      final detail = err.message?.trim();
      return AppConflictState(
        title: 'Hồ sơ đã thay đổi trên hệ thống',
        message: (detail != null && detail.isNotEmpty)
            ? detail
            : 'Phiếu phê duyệt hoặc kỳ kế toán đã được cập nhật từ phiên khác. Hãy tải lại trạng thái mới nhất để đối chiếu.',
        reloadLabel: 'Tải lại trạng thái',
        onReload: onReload,
      );
    }

    final detail = err?.message?.trim();
    return AppUnknownWriteState(
      title: 'Chưa rõ kết quả thao tác phê duyệt',
      message: (detail != null && detail.isNotEmpty)
          ? '$detail Vui lòng tải lại trạng thái trước khi thao tác lại để tránh duyệt trùng.'
          : 'Kết nối bị gián đoạn hoặc hết thời gian chờ. Hệ thống có thể đã xử lý yêu cầu — hãy tải lại trạng thái trước khi thử lại.',
      reconcileLabel: 'Tải lại trạng thái',
      onReconcile: onReload,
    );
  }
}

/// Bộ lọc tìm kiếm nhanh phía client cho các hàng đợi trong Trung tâm Phê duyệt (< 5 giây tìm hồ sơ).
abstract final class PrincipalApprovalsFilter {
  static bool _matches(String query, List<String> fields) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return fields.any((f) => f.toLowerCase().contains(q));
  }

  static List<PayrollApprovalItem> payrolls(List<PayrollApprovalItem> items, String query) => items
      .where((p) => _matches(query, [p.employeeName, p.employeeCode, p.departmentName, p.payrollRole]))
      .toList(growable: false);

  static List<OperatingExpenseApprovalItem> expenses(List<OperatingExpenseApprovalItem> items, String query) => items
      .where(
        (e) => _matches(query, [
          e.payee,
          e.requestedByName,
          e.description,
          e.category,
          PrincipalApprovalLabels.operatingExpenseCategory(e.category),
        ]),
      )
      .toList(growable: false);

  static List<RefundApprovalItem> refunds(List<RefundApprovalItem> items, String query) => items
      .where((r) => _matches(query, [r.studentName, r.className, r.requestedByName, r.reason, r.period]))
      .toList(growable: false);

  static List<StaffLeaveApprovalItem> staffLeaves(List<StaffLeaveApprovalItem> items, String query) => items
      .where(
        (l) => _matches(query, [
          l.employeeName,
          l.reason,
          l.leaveType,
          PrincipalApprovalLabels.staffLeaveType(l.leaveType),
        ]),
      )
      .toList(growable: false);

  static List<TimekeepingCorrectionItem> corrections(List<TimekeepingCorrectionItem> items, String query) => items
      .where(
        (c) => _matches(query, [
          c.employeeName,
          c.reason,
          c.adjustmentType,
          PrincipalApprovalLabels.adjustmentType(c.adjustmentType),
        ]),
      )
      .toList(growable: false);

  static List<WeeklyMenuApprovalItem> menus(List<WeeklyMenuApprovalItem> items, String query) => items
      .where((m) => _matches(query, [m.className, m.createdByName, m.schoolYear, 'tuần ${m.weekNumber}']))
      .toList(growable: false);

  static List<KitchenRequestApprovalItem> kitchenRequests(List<KitchenRequestApprovalItem> items, String query) =>
      items.where((k) => _matches(query, [k.requestCode, k.title, k.requestedByName])).toList(growable: false);

  static List<ProcurementRequestApprovalItem> procurements(List<ProcurementRequestApprovalItem> items, String query) =>
      items
          .where(
            (p) => _matches(query, [
              p.requesterName,
              p.requesterDepartment,
              p.reason,
              p.category,
              PrincipalApprovalLabels.procurementCategory(p.category),
            ]),
          )
          .toList(growable: false);

  static List<StudentLeaveItem> studentLeaves(List<StudentLeaveItem> items, String query) => items
      .where((s) => _matches(query, [s.studentName, s.className, s.requesterName, s.reason]))
      .toList(growable: false);

  static List<ParentFeedbackItem> parentFeedbacks(List<ParentFeedbackItem> items, String query) => items
      .where((f) => _matches(query, [f.studentName, f.className, f.parentName, f.subject, f.message]))
      .toList(growable: false);

  static List<ProfileChangeRequestItem> profileChanges(List<ProfileChangeRequestItem> items, String query) => items
      .where((p) => _matches(query, [p.studentName, p.className, p.requesterName, p.changedFields.join(' ')]))
      .toList(growable: false);
}

/// Dải thống kê số lượng hồ sơ chờ duyệt theo từng phân mục của Hiệu trưởng / Phó Hiệu trưởng.
class PrincipalApprovalsStatStrip extends StatelessWidget {
  const PrincipalApprovalsStatStrip({super.key, required this.isVicePrincipal, required this.state});

  final bool isVicePrincipal;
  final PrincipalApprovalsState state;

  @override
  Widget build(BuildContext context) {
    final sem = context.semantic;
    if (isVicePrincipal) {
      final leaveCount = state.staffLeaves.length + state.studentLeaves.where((e) => e.status == 'pending').length;
      final parentCount =
          state.parentFeedbacks.where((e) => e.status != 'closed').length +
          state.profileChanges.where((e) => e.status == 'pending').length;
      return HnStatStrip(
        items: [
          HnStatItem(
            label: 'Thực đơn',
            value: '${state.menus.length}',
            accentColor: state.menus.isNotEmpty ? sem.warning : sem.success,
          ),
          HnStatItem(label: 'Nghỉ phép', value: '$leaveCount', accentColor: leaveCount > 0 ? sem.warning : sem.success),
          HnStatItem(label: 'PH & HS', value: '$parentCount', accentColor: parentCount > 0 ? sem.info : sem.success),
        ],
      );
    }

    return switch (state.principalSegment) {
      PrincipalApprovalSegment.finance => HnStatStrip(
        items: [
          HnStatItem(
            label: 'Bảng lương',
            value: '${state.payrolls.where((p) => p.status == 'reviewed').length}',
            accentColor: sem.warning,
          ),
          HnStatItem(
            label: 'Chi vận hành',
            value: '${state.operatingExpenses.where((e) => e.status == 'pending').length}',
            accentColor: sem.danger,
          ),
          HnStatItem(
            label: 'Hoàn phí',
            value: '${state.refunds.where((r) => r.status == 'pending').length}',
            accentColor: sem.info,
          ),
        ],
      ),
      PrincipalApprovalSegment.hr => HnStatStrip(
        items: [
          HnStatItem(label: 'Nghỉ phép', value: '${state.staffLeaves.length}', accentColor: sem.warning),
          HnStatItem(label: 'Chấm công', value: '${state.timekeepingCorrections.length}', accentColor: sem.info),
          HnStatItem(
            label: 'Tổng chờ',
            value: '${state.staffLeaves.length + state.timekeepingCorrections.length}',
            accentColor: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
      PrincipalApprovalSegment.kitchen => HnStatStrip(
        items: [
          HnStatItem(label: 'Thực đơn', value: '${state.menus.length}', accentColor: sem.success),
          HnStatItem(label: 'Đề xuất bếp', value: '${state.kitchenRequests.length}', accentColor: sem.warning),
          HnStatItem(label: 'Mua sắm', value: '${state.procurementRequests.length}', accentColor: sem.info),
        ],
      ),
    };
  }
}

/// Dải chip lọc danh mục/độ ưu tiên trong từng phân mục của Trung tâm Phê duyệt (`PR02`).
class PrincipalApprovalsSubFilterBar extends StatelessWidget {
  const PrincipalApprovalsSubFilterBar({
    super.key,
    required this.isVicePrincipal,
    required this.state,
    required this.selected,
    required this.onChanged,
  });

  final bool isVicePrincipal;
  final PrincipalApprovalsState state;
  final String selected;
  final ValueChanged<String> onChanged;

  List<(String, String)> _options() {
    if (isVicePrincipal) {
      return switch (state.vpSegment) {
        VicePrincipalApprovalSegment.menus => const [('all', 'Tất cả'), ('urgent', 'Có dị ứng')],
        VicePrincipalApprovalSegment.leaves => const [
          ('all', 'Tất cả'),
          ('leave', 'Giáo viên'),
          ('student', 'Học sinh'),
        ],
        VicePrincipalApprovalSegment.parents => const [
          ('all', 'Tất cả'),
          ('feedback', 'Góp ý'),
          ('profile', 'Sửa hồ sơ'),
        ],
      };
    }
    return switch (state.principalSegment) {
      PrincipalApprovalSegment.finance => const [
        ('all', 'Tất cả'),
        ('payroll', 'Bảng lương'),
        ('expense', 'Chi vận hành'),
        ('refund', 'Hoàn phí'),
      ],
      PrincipalApprovalSegment.hr => const [('all', 'Tất cả'), ('leave', 'Nghỉ phép'), ('correction', 'Chấm công')],
      PrincipalApprovalSegment.kitchen => const [
        ('all', 'Tất cả'),
        ('menu', 'Thực đơn'),
        ('kitchen', 'Đề xuất bếp'),
        ('procurement', 'Mua sắm'),
        ('urgent', 'Ưu tiên / Dị ứng'),
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final opts = _options();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (key, label) in opts) ...[
            AppFilterChip(label: label, selected: selected == key, onSelected: (_) => onChanged(key)),
            const SizedBox(width: AppSpacing.xs),
          ],
        ],
      ),
    );
  }
}
