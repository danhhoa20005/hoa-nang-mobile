import 'package:flutter/material.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/widgets/app_feedback_states.dart';

/// Kiểm tra lỗi ghi có cần biểu ngữ đối soát bền vững (không biến mất trong toast) hay không.
bool isAccountingWriteRecoveryFailure(Failure? failure) =>
    failure is TimeoutFailure || failure is NetworkFailure || failure is ConflictFailure;

/// Biểu ngữ khôi phục bền vững ở đầu màn hình khi thao tác ghi tài chính gặp timeout, mất mạng hoặc xung đột 409.
class AccountingWriteRecoveryBanner extends StatelessWidget {
  const AccountingWriteRecoveryBanner({super.key, required this.failure, required this.onReload});

  final Failure? failure;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    final err = failure;
    if (!isAccountingWriteRecoveryFailure(err)) return const SizedBox.shrink();

    if (err is ConflictFailure) {
      final detail = err.message?.trim();
      return AppConflictState(
        title: 'Dữ liệu đã thay đổi trên hệ thống',
        message: (detail != null && detail.isNotEmpty)
            ? detail
            : 'Chứng từ hoặc kỳ kế toán đã được cập nhật từ phiên khác. Hãy tải lại trạng thái mới nhất trước khi thao tác tiếp.',
        reloadLabel: 'Tải lại trạng thái',
        onReload: onReload,
      );
    }

    final detail = err?.message?.trim();
    return AppUnknownWriteState(
      title: 'Chưa rõ kết quả thao tác ghi',
      message: (detail != null && detail.isNotEmpty)
          ? '$detail Vui lòng tải lại trạng thái để kiểm tra trước khi gửi lại nhằm tránh ghi trùng.'
          : 'Kết nối bị gián đoạn hoặc hết thời gian chờ. Hệ thống có thể đã ghi nhận yêu cầu — hãy tải lại trạng thái trước khi thử lại.',
      reconcileLabel: 'Tải lại trạng thái',
      onReconcile: onReload,
    );
  }
}
