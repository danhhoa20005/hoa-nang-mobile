import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_slide_confirm.dart';
import '../../domain/entities/principal_approval_entities.dart';
import '../../domain/entities/principal_operations_entities.dart';
import '../bloc/principal_approvals_bloc.dart';

/// Hộp thoại xác nhận / nhập lý do cho mọi thao tác phê duyệt Ban Giám hiệu.
abstract final class ApprovalActionDialogs {
  static Future<void> confirmPayroll(BuildContext context, PayrollApprovalItem item) async {
    final ok = await showAppConfirmDialog(
      context,
      title: 'Xác nhận bảng lương?',
      message: 'Xác nhận chốt bảng lương cho ${item.employeeName} tháng ${item.month}/${item.year}.',
      confirmLabel: 'Xác nhận duyệt',
    );
    if (ok && context.mounted) context.read<PrincipalApprovalsBloc>().add(PayrollConfirmed(item.id));
  }

  static Future<void> reopenPayroll(BuildContext context, PayrollApprovalItem item) async {
    final reason = await showAppReasonDialog(
      context,
      title: 'Mở lại phiếu lương',
      label: 'Lý do mở lại (tối thiểu 10 ký tự) *',
      message: '${item.employeeName} (${item.month}/${item.year})',
      confirmLabel: 'Mở lại phiếu',
    );
    if (reason != null && reason.trim().isNotEmpty && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(PayrollReopened(id: item.id, reason: reason.trim()));
    }
  }

  /// Xác nhận đóng / mở lại kỳ kế toán kèm thanh trượt **Lucian #462** ([LucianSlideConfirm]).
  static Future<void> togglePeriod(BuildContext context, bool close) async {
    final reason = await showAppBottomSheet<String>(context, builder: (_) => _AccountingPeriodSlideSheet(close: close));
    if (reason != null && reason.trim().length >= 10 && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(AccountingPeriodToggled(close: close, reason: reason.trim()));
    }
  }

  static Future<void> reviewExpense(BuildContext context, OperatingExpenseApprovalItem item, bool approve) async {
    final note = await _confirmOrReason(
      context,
      approve: approve,
      confirmTitle: 'Phê duyệt đề xuất chi?',
      confirmMessage: 'Duyệt chi cho ${item.payee}?',
      rejectTitle: 'Từ chối đề xuất chi',
      rejectLabel: 'Lý do từ chối (tối thiểu 5 ký tự) *',
      rejectSubject: item.payee,
    );
    if (note != null && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(
        OperatingExpenseReviewed(id: item.id, decision: approve ? 'approved' : 'rejected', reviewNote: note),
      );
    }
  }

  static Future<void> reviewRefund(BuildContext context, RefundApprovalItem item, bool approve) async {
    final note = await _confirmOrReason(
      context,
      approve: approve,
      confirmTitle: 'Duyệt hoàn học phí?',
      confirmMessage: 'Xác nhận duyệt hoàn học phí cho bé ${item.studentName}?',
      rejectTitle: 'Từ chối hoàn học phí',
      rejectLabel: 'Lý do từ chối (tối thiểu 5 ký tự) *',
      rejectSubject: item.studentName,
    );
    if (note != null && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(
        RefundRequestReviewed(id: item.id, decision: approve ? 'approved' : 'rejected', reviewNote: note),
      );
    }
  }

  static Future<void> reviewStaffLeave(BuildContext context, StaffLeaveApprovalItem item, bool approve) async {
    final reason = await _confirmOrReason(
      context,
      approve: approve,
      confirmTitle: 'Duyệt đơn nghỉ phép?',
      confirmMessage: 'Duyệt đơn nghỉ ${item.totalDays} ngày của ${item.employeeName}?',
      rejectTitle: 'Từ chối đơn nghỉ phép',
      rejectLabel: 'Lý do từ chối (tối thiểu 5 ký tự) *',
      rejectSubject: item.employeeName,
    );
    if (reason != null && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(
        StaffLeaveReviewed(id: item.id, approved: approve, rejectionReason: reason),
      );
    }
  }

  static Future<void> reviewCorrection(BuildContext context, TimekeepingCorrectionItem item, bool approve) async {
    final note = await _confirmOrReason(
      context,
      approve: approve,
      confirmTitle: 'Duyệt bổ sung chấm công?',
      confirmMessage: 'Duyệt đơn của ${item.employeeName} lúc ${item.requestedTime}?',
      rejectTitle: 'Từ chối bổ sung chấm công',
      rejectLabel: 'Lý do từ chối *',
      rejectSubject: item.employeeName,
    );
    if (note != null && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(
        TimekeepingCorrectionReviewed(id: item.id, version: item.version, approved: approve, reviewNote: note),
      );
    }
  }

  static Future<void> reviewMenu(BuildContext context, WeeklyMenuApprovalItem item, bool approve) async {
    final note = await _confirmOrReason(
      context,
      approve: approve,
      confirmTitle: 'Duyệt & công bố thực đơn?',
      confirmMessage: 'Công bố thực đơn tuần ${item.weekNumber} lớp ${item.className}?',
      rejectTitle: 'Trả lại thực đơn chỉnh sửa',
      rejectLabel: 'Lý do trả lại *',
      rejectSubject: 'Tuần ${item.weekNumber} · ${item.className}',
    );
    if (note != null && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(MenuReviewed(id: item.id, approved: approve, noteOrReason: note));
    }
  }

  static Future<void> reviewKitchenReq(BuildContext context, KitchenRequestApprovalItem item, bool approve) async {
    final note = await _confirmOrReason(
      context,
      approve: approve,
      confirmTitle: 'Duyệt đề xuất bếp?',
      confirmMessage: '${item.requestCode}: ${item.title}',
      rejectTitle: 'Từ chối đề xuất bếp',
      rejectLabel: 'Ghi chú từ chối *',
      rejectSubject: item.title,
    );
    if (note != null && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(
        KitchenRequestReviewed(id: item.id, status: approve ? 'approved' : 'rejected', notes: note),
      );
    }
  }

  static Future<void> reviewProcurementReq(
    BuildContext context,
    ProcurementRequestApprovalItem item,
    bool approve,
  ) async {
    final reason = await _confirmOrReason(
      context,
      approve: approve,
      confirmTitle: 'Duyệt đề xuất mua sắm?',
      confirmMessage: '${item.requesterName} · ${item.reason}',
      rejectTitle: 'Từ chối đề xuất mua sắm',
      rejectLabel: 'Lý do từ chối *',
      rejectSubject: item.requesterName,
    );
    if (reason != null && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(
        ProcurementRequestReviewed(id: item.id, status: approve ? 'approved' : 'rejected', rejectionReason: reason),
      );
    }
  }

  static Future<void> reviewVpStudentLeave(BuildContext context, StudentLeaveItem item, bool approve) async {
    final note = await _confirmOrReason(
      context,
      approve: approve,
      confirmTitle: 'Duyệt đơn nghỉ học sinh?',
      confirmMessage: 'Bé ${item.studentName} (${item.className})',
      rejectTitle: 'Từ chối đơn nghỉ học sinh',
      rejectLabel: 'Ghi chú phản hồi',
      rejectSubject: item.studentName,
    );
    if (note != null && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(
        VpStudentLeaveReviewed(id: item.id, decision: approve ? 'approved' : 'rejected', reviewNote: note),
      );
    }
  }

  static Future<void> respondVpFeedback(BuildContext context, ParentFeedbackItem item) async {
    final reply = await showAppReasonDialog(
      context,
      title: 'Phản hồi góp ý phụ huynh',
      label: 'Nội dung phản hồi (tối thiểu 3 ký tự) *',
      message: '${item.studentName}: ${item.subject}',
      confirmLabel: 'Gửi phản hồi',
    );
    if (reply != null && reply.trim().isNotEmpty && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(VpFeedbackResponded(id: item.id, response: reply.trim()));
    }
  }

  static Future<void> reviewVpProfile(BuildContext context, ProfileChangeRequestItem item, bool approve) async {
    final note = await _confirmOrReason(
      context,
      approve: approve,
      confirmTitle: 'Duyệt cập nhật hồ sơ bé?',
      confirmMessage: 'Áp dụng thay đổi cho bé ${item.studentName}?',
      rejectTitle: 'Từ chối yêu cầu đổi hồ sơ',
      rejectLabel: 'Lý do từ chối *',
      rejectSubject: item.studentName,
    );
    if (note != null && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(
        VpProfileChangeReviewed(id: item.id, decision: approve ? 'approved' : 'rejected', reviewNote: note),
      );
    }
  }

  static Future<String?> _confirmOrReason(
    BuildContext context, {
    required bool approve,
    required String confirmTitle,
    required String confirmMessage,
    required String rejectTitle,
    required String rejectLabel,
    required String rejectSubject,
  }) async {
    if (approve) {
      final ok = await showAppConfirmDialog(
        context,
        title: confirmTitle,
        message: confirmMessage,
        confirmLabel: 'Phê duyệt',
      );
      return ok ? '' : null;
    }
    final res = await showAppReasonDialog(
      context,
      title: rejectTitle,
      label: rejectLabel,
      message: rejectSubject,
      confirmLabel: 'Từ chối',
    );
    return res?.trim();
  }
}

class _AccountingPeriodSlideSheet extends StatefulWidget {
  const _AccountingPeriodSlideSheet({required this.close});

  final bool close;

  @override
  State<_AccountingPeriodSlideSheet> createState() => _AccountingPeriodSlideSheetState();
}

class _AccountingPeriodSlideSheetState extends State<_AccountingPeriodSlideSheet> {
  final _reasonCtrl = TextEditingController();
  bool _canSlide = false;

  @override
  void initState() {
    super.initState();
    _reasonCtrl.addListener(_syncValidity);
  }

  void _syncValidity() {
    final next = _reasonCtrl.text.trim().length >= 10;
    if (next != _canSlide) setState(() => _canSlide = next);
  }

  @override
  void dispose() {
    _reasonCtrl
      ..removeListener(_syncValidity)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final close = widget.close;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              close ? 'Chốt & khóa kỳ kế toán' : 'Mở lại kỳ kế toán',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.sm),
            LucianInlineAlert(
              tone: close ? LucianAlertTone.warning : LucianAlertTone.danger,
              icon: close ? Icons.lock_outline_rounded : Icons.lock_open_rounded,
              title: close ? 'Thao tác khóa sổ tài chính' : 'Thao tác mở lại sổ đã chốt',
              message: close
                  ? 'Sau khi khóa kỳ, kế toán sẽ không thể ghi nhận thu/chi, điều chỉnh hóa đơn hay đối soát mới trong tháng này.'
                  : 'Mở lại kỳ cho phép điều chỉnh chứng từ đã khóa và sẽ được ghi nhận vào nhật ký kiểm toán.',
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              label: 'Căn cứ / lý do (tối thiểu 10 ký tự) *',
              controller: _reasonCtrl,
              maxLines: 3,
              hint: close
                  ? 'VD: Đã hoàn tất đối soát quỹ và chốt bảng lương tháng'
                  : 'VD: Mở điều chỉnh hóa đơn sai lệch',
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              _canSlide
                  ? 'Đã đủ căn cứ — kéo thanh trượt sang phải để xác nhận gửi máy chủ.'
                  : 'Nhập thêm ${10 - _reasonCtrl.text.trim().length} ký tự để mở khóa thanh trượt xác nhận.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.md),
            LucianSlideConfirm(
              label: close ? 'Trượt để chốt & khóa kỳ' : 'Trượt để mở lại kỳ kế toán',
              confirmedLabel: close ? 'Đã xác nhận khóa kỳ' : 'Đã xác nhận mở kỳ',
              destructive: !close,
              enabled: _canSlide,
              onConfirmed: () => Navigator.of(context).pop(_reasonCtrl.text.trim()),
            ),
          ],
        ),
      ),
    );
  }
}
