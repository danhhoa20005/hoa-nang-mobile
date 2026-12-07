import 'package:flutter/material.dart';

import '../localization/l10n.dart';
import '../network/network_info.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Banner mất kết nối hiển thị trên đầu shell.
///
/// NOTE: Chỉ là tín hiệu thiết bị (connectivity_plus); không chặn thao tác —
/// request thật vẫn quyết định thành công/thất bại.
class AppOfflineBanner extends StatelessWidget {
  const AppOfflineBanner({super.key, required this.networkInfo});

  final NetworkInfo networkInfo;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: networkInfo.onStatusChanged,
      initialData: true,
      builder: (context, snapshot) {
        final online = snapshot.data ?? true;
        final reducedMotion = MediaQuery.disableAnimationsOf(context);
        return AnimatedSize(
          duration: reducedMotion ? Duration.zero : AppDurations.medium,
          child: online
              ? const SizedBox(width: double.infinity)
              : Semantics(
                  liveRegion: true,
                  child: Container(
                    width: double.infinity,
                    color: context.semantic.warningContainer,
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                        child: Row(
                          children: [
                            Icon(Icons.wifi_off_rounded, size: AppSizes.iconSm, color: context.semantic.warning),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                context.l10n.commonOffline,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: context.semantic.warning,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}
