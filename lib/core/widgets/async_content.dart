// Lucian UX/UI Prompt #079 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#079

import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/gen/pure_l10n.dart';
import '../bloc/load_status.dart';
import '../errors/failure.dart';
import '../formatting/formatters.dart';
import '../localization/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'app_skeleton.dart';
import 'app_states.dart';

/// Khung hiển thị dữ liệu bất đồng bộ theo [LoadStatus] chuẩn.
///
/// Bao gồm pull-to-refresh, skeleton, empty, error (giữ dữ liệu cũ khi lỗi
/// refresh) và tùy chọn tự hiển thị [LastUpdatedLabel] qua [showLastUpdated].
class AsyncContent extends StatelessWidget {
  const AsyncContent({
    super.key,
    required this.status,
    required this.builder,
    required this.onRetry,
    this.failure,
    this.onRefresh,
    this.emptyTitle,
    this.emptyMessage,
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyIllustrationAsset,
    this.lastUpdated,
    this.showLastUpdated = false,
    this.skeleton,
  });

  final LoadStatus status;
  final Failure? failure;
  final WidgetBuilder builder;
  final VoidCallback onRetry;
  final Future<void> Function()? onRefresh;
  final String? emptyTitle;
  final String? emptyMessage;
  final IconData emptyIcon;
  final String? emptyIllustrationAsset;
  final DateTime? lastUpdated;

  /// Tự hiển thị [LastUpdatedLabel] phía trên [builder] khi có [lastUpdated].
  /// Mặc định `false` để tránh trùng lặp trên các màn hình đã tự đặt nhãn trong danh sách cuộn.
  final bool showLastUpdated;
  final Widget? skeleton;

  Widget _buildSuccessBody(BuildContext context) {
    final child = builder(context);
    if (!showLastUpdated || lastUpdated == null) return child;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 0),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: LastUpdatedLabel(time: lastUpdated),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final Widget body = switch (status) {
      LoadStatus.initial || LoadStatus.loading => _scrollable(skeleton ?? const AppSkeleton()),
      LoadStatus.empty => _scrollable(
        AppEmptyState(
          title: emptyTitle ?? l10n.commonEmptyTitle,
          message: emptyMessage,
          icon: emptyIcon,
          illustrationAsset: emptyIllustrationAsset,
        ),
      ),
      LoadStatus.failure => _scrollable(AppErrorState(failure: failure ?? const UnknownFailure(), onRetry: onRetry)),
      _ => _buildSuccessBody(context),
    };
    final reduced = MediaQuery.disableAnimationsOf(context);
    final content = AnimatedSwitcher(
      duration: reduced ? Duration.zero : const Duration(milliseconds: 420),
      switchInCurve: const Cubic(0.34, 1.32, 0.64, 1.0),
      switchOutCurve: const Cubic(0.2, 0.8, 0.2, 1.0),
      transitionBuilder: (child, animation) {
        if (reduced) return child;
        final slide = Tween<Offset>(begin: const Offset(0, 0.025), end: Offset.zero).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slide, child: child),
        );
      },
      child: KeyedSubtree(key: ValueKey(status == LoadStatus.refreshing ? LoadStatus.success : status), child: body),
    );
    if (onRefresh == null) return content;
    return RefreshIndicator(onRefresh: onRefresh!, child: content);
  }

  Widget _scrollable(Widget child) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight * 0.6),
        child: child,
      ),
    ),
  );
}

/// Nhãn "Cập nhật lúc HH:mm" kèm dấu hiệu dữ liệu có thể đã cũ khi vượt ngưỡng [staleThreshold] (HN-025).
class LastUpdatedLabel extends StatelessWidget {
  const LastUpdatedLabel({
    super.key,
    required this.time,
    this.color,
    this.now,
    this.staleThreshold = const Duration(minutes: 15),
    this.showStaleHint = true,
  });

  final DateTime? time;
  final Color? color;
  final DateTime? now;
  final Duration staleThreshold;
  final bool showStaleHint;

  @override
  Widget build(BuildContext context) {
    final timestamp = time;
    if (timestamp == null) return const SizedBox.shrink();
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final formattedTime = Formatters.time(timestamp);
    final baseText = l10n?.commonUpdatedAt(formattedTime) ?? PureL10n.pCoreUpdatedAt(formattedTime);
    final current = now ?? DateTime.now();
    final isStale = showStaleHint && current.difference(timestamp) > staleThreshold;
    final theme = Theme.of(context);
    final textColor = color ?? (isStale ? context.semantic.warning : theme.colorScheme.onSurfaceVariant);

    if (!isStale) {
      return Text(baseText, style: theme.textTheme.bodySmall?.copyWith(color: textColor));
    }
    final staleHint = l10n?.commonStaleShort ?? PureL10n.pCoreStaleShort();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: Icon(Icons.schedule_outlined, size: 14, color: textColor)),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            '$baseText · $staleHint',
            style: theme.textTheme.bodySmall?.copyWith(color: textColor, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
