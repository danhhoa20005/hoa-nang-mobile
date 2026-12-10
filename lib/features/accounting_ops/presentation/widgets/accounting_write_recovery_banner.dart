import 'package:flutter/material.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_feedback_states.dart';

/// Kiểm tra lỗi ghi có cần biểu ngữ đối soát bền vững (không biến mất trong toast) hay không.
bool isAccountingWriteRecoveryFailure(Failure? failure) =>
    failure is TimeoutFailure ||
    failure is NetworkFailure ||
    failure is ConflictFailure ||
    failure is MalformedResponseFailure;

/// Biểu ngữ khôi phục bền vững ở đầu màn hình khi thao tác ghi tài chính gặp timeout, mất mạng hoặc xung đột 409.
class AccountingWriteRecoveryBanner extends StatelessWidget {
  const AccountingWriteRecoveryBanner({super.key, required this.failure, required this.onReload});

  final Failure? failure;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    final err = failure;
    if (!isAccountingWriteRecoveryFailure(err)) return const SizedBox.shrink();
    final l10n = context.l10n;
    final detail = l10n.localeName.startsWith('vi') ? err?.message?.trim() : null;

    if (err is ConflictFailure) {
      return AppConflictState(
        title: l10n.acctConflictTitle,
        message: (detail != null && detail.isNotEmpty) ? detail : l10n.acctConflictFallback,
        reloadLabel: l10n.acctReloadStatus,
        onReload: onReload,
      );
    }

    return AppUnknownWriteState(
      title: l10n.acctUnknownWriteTitle,
      message: (detail != null && detail.isNotEmpty)
          ? l10n.acctUnknownWriteWithDetail(detail)
          : l10n.acctUnknownWriteFallback,
      reconcileLabel: l10n.acctReloadStatus,
      onReconcile: onReload,
    );
  }
}
