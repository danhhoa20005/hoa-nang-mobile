import 'package:flutter/material.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';

/// Bọc `LucianApprovalCard` trong vùng chạm mở sheet chi tiết (`PR03`) kèm nút xem chi tiết đạt chuẩn `>= 48dp`
/// mà không can thiệp vào widget lõi `core/widgets/lucian_approval_card.dart`.
class PrincipalApprovalCardWrapper extends StatelessWidget {
  const PrincipalApprovalCardWrapper({super.key, required this.child, required this.onTapDetail, this.detailLabel});

  final Widget child;
  final VoidCallback onTapDetail;
  final String? detailLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(borderRadius: BorderRadius.circular(18), onTap: onTapDetail, child: child),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            style: TextButton.styleFrom(
              minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
              foregroundColor: scheme.primary,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            ),
            onPressed: onTapDetail,
            icon: const Icon(Icons.visibility_outlined, size: 17),
            label: Text(detailLabel ?? l10n.prinViewDetails, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }
}
