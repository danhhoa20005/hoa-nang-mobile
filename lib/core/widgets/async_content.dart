import 'package:flutter/material.dart';

import '../bloc/load_status.dart';
import '../errors/failure.dart';
import '../formatting/formatters.dart';
import '../localization/l10n.dart';
import '../theme/app_tokens.dart';
import 'app_skeleton.dart';
import 'app_states.dart';

/// Khung hiển thị dữ liệu bất đồng bộ theo [LoadStatus] chuẩn.
///
/// Bao gồm pull-to-refresh, skeleton, empty, error (giữ dữ liệu cũ khi lỗi
/// refresh) và nhãn thời điểm cập nhật.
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
  final Widget? skeleton;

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
      LoadStatus.failure when failure != null => _scrollable(AppErrorState(failure: failure!, onRetry: onRetry)),
      _ => builder(context),
    };
    final content = AnimatedSwitcher(
      duration: MediaQuery.of(context).disableAnimations ? Duration.zero : AppDurations.medium,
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

/// Nhãn "Cập nhật lúc HH:mm" giúp phân biệt dữ liệu cũ/mới.
class LastUpdatedLabel extends StatelessWidget {
  const LastUpdatedLabel({super.key, required this.time, this.color});

  final DateTime? time;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (time == null) return const SizedBox.shrink();
    return Text(
      context.l10n.commonUpdatedAt(Formatters.time(time)),
      style: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(color: color ?? Theme.of(context).colorScheme.onSurfaceVariant),
    );
  }
}
