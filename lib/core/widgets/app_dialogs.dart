import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../localization/l10n.dart';

/// Hộp thoại xác nhận chuẩn. Trả true khi người dùng xác nhận.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  bool destructive = false,
}) async {
  final l10n = context.l10n;
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l10n.commonCancel)),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: Theme.of(ctx).colorScheme.error,
                  foregroundColor: Theme.of(ctx).colorScheme.onError,
                )
              : null,
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(confirmLabel ?? l10n.commonConfirm),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Hộp thoại nhập lý do (bắt buộc), dùng cho hoàn tác bàn giao, hủy lịch...
Future<String?> showAppReasonDialog(
  BuildContext context, {
  required String title,
  required String label,
  String? message,
  String? confirmLabel,
  bool required = true,
  int maxLength = 500,
}) {
  return showDialog<String>(
    context: context,
    builder: (ctx) => _ReasonDialog(
      title: title,
      label: label,
      message: message,
      confirmLabel: confirmLabel,
      required: required,
      maxLength: maxLength,
    ),
  );
}

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({
    required this.title,
    required this.label,
    required this.required,
    required this.maxLength,
    this.message,
    this.confirmLabel,
  });

  final String title;
  final String label;
  final String? message;
  final String? confirmLabel;
  final bool required;
  final int maxLength;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.message != null) ...[Text(widget.message!), const SizedBox(height: AppSpacing.sm)],
            TextField(
              controller: _controller,
              autofocus: true,
              maxLength: widget.maxLength,
              maxLines: 3,
              minLines: 1,
              decoration: InputDecoration(labelText: widget.label),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
        FilledButton(
          onPressed: widget.required && _controller.text.trim().isEmpty
              ? null
              : () => Navigator.of(context).pop(_controller.text.trim()),
          child: Text(widget.confirmLabel ?? l10n.commonConfirm),
        ),
      ],
    );
  }
}

/// Bottom sheet chuẩn (bo góc trên 24, có drag handle, an toàn bàn phím & 200% font).
Future<T?> showAppBottomSheet<T>(BuildContext context, {required WidgetBuilder builder, bool scrollControlled = true}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: scrollControlled,
    useSafeArea: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.9),
        child: builder(ctx),
      ),
    ),
  );
}

/// Bảo vệ biểu mẫu khi người dùng quay lại lúc có thay đổi chưa lưu.
class FormGuardScope extends StatelessWidget {
  const FormGuardScope({super.key, required this.isDirty, required this.child, this.title, this.message});

  final bool isDirty;
  final Widget child;
  final String? title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isDirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || !isDirty) return;
        final l10n = context.l10n;
        final discard = await showAppConfirmDialog(
          context,
          title: title ?? l10n.commonDiscardTitle,
          message: message ?? l10n.commonDiscardMessage,
          confirmLabel: l10n.commonDiscard,
          destructive: true,
        );
        if (discard && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: child,
    );
  }
}
