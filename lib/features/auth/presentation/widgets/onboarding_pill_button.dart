import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/theme/app_colors.dart';

/// Nút pill màu xanh lá nổi 3D chuẩn Duolingo (`Tiếp tục`), vùng chạm >= 56dp, hỗ trợ Light/Dark & 200% font.
class OnboardingGreenPillButton extends StatelessWidget {
  const OnboardingGreenPillButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tactile = context.tactile;
    return Semantics(
      button: true,
      label: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360, minHeight: 56),
        child: SizedBox(
          width: double.infinity,
          child: DecoratedBox(
            decoration: BoxDecoration(color: tactile.brandDepth, borderRadius: AppRadius.chip),
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
              child: DecoratedBox(
                decoration: BoxDecoration(color: tactile.brandFace, borderRadius: AppRadius.chip),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: AppRadius.chip,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onPressed,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: 13),
                      child: Center(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: tactile.onBrandFace,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
