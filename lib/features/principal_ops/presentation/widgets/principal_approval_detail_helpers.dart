import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/principal_approval_entities.dart';
import '../../domain/entities/principal_operations_entities.dart';
import 'principal_approval_detail_sheet.dart';
import 'principal_approval_labels.dart';
import 'principal_menu_detail_sheet.dart';

/// Bộ hàm mở sheet chi tiết theo từng loại hồ sơ phê duyệt (`PR03`).
abstract final class PrincipalApprovalDetailSheets {
  static Future<void> payroll(
    BuildContext context, {
    required PayrollApprovalItem item,
    required bool isSelf,
    required bool busy,
    required VoidCallback onConfirm,
    required VoidCallback onReopen,
  }) => showPrincipalApprovalDetailSheet(
    context,
    title: 'Phiếu lương · ${item.employeeName}',
    subtitle: 'Mã NV: ${item.employeeCode} · Kỳ ${item.month}/${item.year}',
    statusChip: AppStatusChip(
      label: isSelf ? 'Tự lập' : PrincipalApprovalLabels.payrollStatus(item.status),
      tone: isSelf ? StatusTone.danger : (item.status == 'reviewed' ? StatusTone.warning : StatusTone.success),
      dense: true,
    ),
    rows: [
      ('Phòng ban', item.departmentName.isEmpty ? 'Chưa phân bộ phận' : item.departmentName),
      ('Vai trò tính lương', PrincipalApprovalLabels.roleLabel(item.payrollRole)),
      ('Ngày công thực tế', '${item.actualWorkDays}/${item.standardWorkDays} công'),
      ('Trạng thái hiện tại', PrincipalApprovalLabels.payrollStatus(item.status)),
    ],
    maskedGrossSalary: item.grossSalary,
    maskedNetSalary: item.netSalary,
    footerWarning: isSelf ? 'Bạn không thể tự duyệt phiếu lương của chính mình.' : null,
    approveLabel: item.status == 'reviewed' ? 'Xác nhận duyệt lương' : 'Mở lại phiếu lương',
    onApprove: item.status == 'reviewed' ? ((busy || isSelf) ? null : onConfirm) : (busy ? null : onReopen),
  );

  static Future<void> expense(
    BuildContext context, {
    required OperatingExpenseApprovalItem item,
    required bool isSelf,
    required bool busy,
    required VoidCallback onApprove,
    required VoidCallback onReject,
  }) => showPrincipalApprovalDetailSheet(
    context,
    title: 'Đề xuất chi · ${item.payee}',
    subtitle: 'Người lập: ${item.requestedByName}',
    statusChip: AppStatusChip(label: Formatters.money(item.amount), tone: StatusTone.warning, dense: true),
    rows: [
      ('Nhóm chi', PrincipalApprovalLabels.operatingExpenseCategory(item.category)),
      ('Số tiền đề nghị', Formatters.money(item.amount)),
      ('Nội dung chi', item.description),
      if (item.createdAt != null) ('Ngày lập', Formatters.dateTime(item.createdAt)),
    ],
    footerWarning: isSelf ? 'Người lập không được tự duyệt đề xuất của mình.' : null,
    onApprove: (busy || isSelf) ? null : onApprove,
    onReject: (busy || isSelf) ? null : onReject,
  );

  static Future<void> refund(
    BuildContext context, {
    required RefundApprovalItem item,
    required bool isSelf,
    required bool busy,
    required VoidCallback onApprove,
    required VoidCallback onReject,
  }) => showPrincipalApprovalDetailSheet(
    context,
    title: 'Hoàn học phí · ${item.studentName}',
    subtitle: '${item.className} · Kỳ ${item.period}',
    statusChip: AppStatusChip(label: Formatters.money(item.amount), tone: StatusTone.info, dense: true),
    rows: [
      ('Số tiền hoàn', Formatters.money(item.amount)),
      ('Lý do hoàn phí', item.reason),
      ('Người đề nghị', item.requestedByName),
      if (item.invoiceId.isNotEmpty) ('Mã hóa đơn', item.invoiceId),
      if (item.createdAt != null) ('Ngày tạo', Formatters.dateTime(item.createdAt)),
    ],
    footerWarning: isSelf ? 'Người lập không được tự duyệt yêu cầu của mình.' : null,
    approveLabel: 'Duyệt hoàn phí',
    onApprove: (busy || isSelf) ? null : onApprove,
    onReject: (busy || isSelf) ? null : onReject,
  );

  static Future<void> staffLeave(
    BuildContext context, {
    required StaffLeaveApprovalItem item,
    required bool busy,
    required VoidCallback onApprove,
    required VoidCallback onReject,
  }) => showPrincipalApprovalDetailSheet(
    context,
    title: 'Đơn nghỉ phép · ${item.employeeName}',
    subtitle: '${item.employeeCode} · ${item.departmentName}',
    statusChip: AppStatusChip(
      label: PrincipalApprovalLabels.staffLeaveType(item.leaveType),
      tone: StatusTone.info,
      dense: true,
    ),
    rows: [
      ('Thời gian nghỉ', '${Formatters.date(item.startDate)} → ${Formatters.date(item.endDate)}'),
      ('Số ngày nghỉ', '${item.totalDays} ngày'),
      ('Lý do', item.reason),
    ],
    approveLabel: 'Duyệt nghỉ',
    onApprove: busy ? null : onApprove,
    onReject: busy ? null : onReject,
  );

  static Future<void> correction(
    BuildContext context, {
    required TimekeepingCorrectionItem item,
    required bool isSelf,
    required bool busy,
    required VoidCallback onApprove,
    required VoidCallback onReject,
  }) => showPrincipalApprovalDetailSheet(
    context,
    title: 'Bổ sung chấm công · ${item.employeeName}',
    subtitle: PrincipalApprovalLabels.adjustmentType(item.adjustmentType),
    statusChip: AppStatusChip(label: 'Phiên bản v${item.version}', tone: StatusTone.neutral, dense: true),
    rows: [
      ('Ngày công', Formatters.date(item.workDate)),
      ('Giờ đề nghị', item.requestedTime),
      ('Lý do điều chỉnh', item.reason),
    ],
    footerWarning: isSelf ? 'Không thể tự duyệt phiếu bổ sung chấm công của mình.' : null,
    onApprove: (busy || isSelf) ? null : onApprove,
    onReject: (busy || isSelf) ? null : onReject,
  );

  static Future<void> menu(
    BuildContext context, {
    required WeeklyMenuApprovalItem item,
    required bool isSelf,
    required bool busy,
    required VoidCallback onApprove,
    required VoidCallback onReturn,
  }) => showPrincipalMenuDetailSheet(
    context,
    item: item,
    isSelf: isSelf,
    busy: busy,
    onApprove: onApprove,
    onReturn: onReturn,
  );

  static Future<void> kitchenRequest(
    BuildContext context, {
    required KitchenRequestApprovalItem item,
    required bool busy,
    required VoidCallback onApprove,
    required VoidCallback onReject,
  }) {
    final (prioLabel, prioTone) = PrincipalApprovalLabels.priorityBadge(item.priority);
    return showPrincipalApprovalDetailSheet(
      context,
      title: '${item.requestCode} · ${item.title}',
      subtitle: 'Người lập: ${item.requestedByName}',
      statusChip: AppStatusChip(label: prioLabel, tone: prioTone, dense: true),
      rows: [
        ('Loại đề xuất', PrincipalApprovalLabels.kitchenRequestType(item.requestType)),
        ('Tổng dự toán', Formatters.money(item.totalEstimatedCost)),
        if (item.neededByDate != null) ('Cần trước ngày', Formatters.date(item.neededByDate)),
        if (item.createdAt != null) ('Ngày tạo', Formatters.dateTime(item.createdAt)),
      ],
      lineItems: item.items,
      approveLabel: 'Duyệt đề xuất',
      onApprove: busy ? null : onApprove,
      onReject: busy ? null : onReject,
    );
  }

  static Future<void> procurement(
    BuildContext context, {
    required ProcurementRequestApprovalItem item,
    required bool busy,
    required VoidCallback onApprove,
    required VoidCallback onReject,
  }) {
    final (urgLabel, urgTone) = PrincipalApprovalLabels.priorityBadge(item.urgency);
    return showPrincipalApprovalDetailSheet(
      context,
      title: '${PrincipalApprovalLabels.procurementCategory(item.category)} · ${item.requesterName}',
      subtitle: item.requesterDepartment,
      statusChip: AppStatusChip(label: urgLabel, tone: urgTone, dense: true),
      rows: [
        ('Tổng dự toán', Formatters.money(item.totalEstimatedCost)),
        ('Lý do mua sắm', item.reason),
        if (item.neededByDate != null) ('Cần trước ngày', Formatters.date(item.neededByDate)),
        if (item.createdAt != null) ('Ngày tạo', Formatters.dateTime(item.createdAt)),
      ],
      lineItems: item.items,
      approveLabel: 'Duyệt mua sắm',
      onApprove: busy ? null : onApprove,
      onReject: busy ? null : onReject,
    );
  }

  static Future<void> studentLeave(
    BuildContext context, {
    required StudentLeaveItem item,
    required bool busy,
    required VoidCallback onApprove,
    required VoidCallback onReject,
  }) => showPrincipalApprovalDetailSheet(
    context,
    title: 'Đơn nghỉ HS · ${item.studentName}',
    subtitle: '${item.className} · PH: ${item.requesterName}',
    rows: [
      ('Thời gian nghỉ', '${Formatters.dateKeyDisplay(item.startDate)} → ${Formatters.dateKeyDisplay(item.endDate)}'),
      ('Lý do', item.reason),
      if (item.reviewNote.isNotEmpty) ('Ghi chú duyệt', item.reviewNote),
    ],
    approveLabel: 'Duyệt đơn',
    onApprove: (busy || item.status != 'pending') ? null : onApprove,
    onReject: (busy || item.status != 'pending') ? null : onReject,
  );

  static Future<void> profileChange(
    BuildContext context, {
    required ProfileChangeRequestItem item,
    required bool busy,
    required VoidCallback onApprove,
    required VoidCallback onReject,
  }) => showPrincipalApprovalDetailSheet(
    context,
    title: 'Cập nhật hồ sơ · ${item.studentName}',
    subtitle: '${item.className} · PH: ${item.requesterName}',
    rows: [
      if (item.createdAt != null) ('Ngày gửi', Formatters.dateTime(item.createdAt)),
      if (item.reviewNote.isNotEmpty) ('Ghi chú duyệt', item.reviewNote),
    ],
    profileChanges: item.changes.isNotEmpty
        ? item.changes
        : {for (final f in item.changedFields) f: 'Đề nghị cập nhật'},
    approveLabel: 'Duyệt cập nhật',
    onApprove: (busy || item.status != 'pending') ? null : onApprove,
    onReject: (busy || item.status != 'pending') ? null : onReject,
  );
}
