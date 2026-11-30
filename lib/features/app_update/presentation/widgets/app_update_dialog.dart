import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../bloc/app_update_bloc.dart';

/// Lắng nghe [AppUpdateBloc] ở cấp ứng dụng để tự động mở hộp thoại cập nhật
/// khi có bản mới và hiện SnackBar phản hồi cho lần kiểm tra thủ công.
class AppUpdateListener extends StatefulWidget {
  const AppUpdateListener({super.key, required this.navigatorKey, required this.child});

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  State<AppUpdateListener> createState() => _AppUpdateListenerState();
}

class _AppUpdateListenerState extends State<AppUpdateListener> {
  bool _dialogOpen = false;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AppUpdateBloc, AppUpdateState>(
          listenWhen: (a, b) => a.promptSeq != b.promptSeq && b.release != null,
          listener: (context, _) => _openDialog(context),
        ),
        BlocListener<AppUpdateBloc, AppUpdateState>(
          listenWhen: (a, b) => a.feedbackSeq != b.feedbackSeq && !_dialogOpen,
          listener: (context, state) => _showManualFeedback(state),
        ),
      ],
      child: widget.child,
    );
  }

  Future<void> _openDialog(BuildContext context) async {
    if (_dialogOpen) return;
    final navContext = widget.navigatorKey.currentContext;
    if (navContext == null || !navContext.mounted) return;
    final bloc = context.read<AppUpdateBloc>();
    _dialogOpen = true;
    try {
      await showAppUpdateDialog(navContext, bloc: bloc);
    } finally {
      _dialogOpen = false;
    }
  }

  void _showManualFeedback(AppUpdateState state) {
    final navContext = widget.navigatorKey.currentContext;
    if (navContext == null || !navContext.mounted) return;
    final l10n = navContext.l10n;
    final messenger = ScaffoldMessenger.maybeOf(navContext);
    if (messenger == null) return;
    final text = switch (state.status) {
      AppUpdateStatus.upToDate => l10n.updateUpToDateSnack(state.currentVersion.label),
      AppUpdateStatus.failure when state.failure != null => failureMessage(l10n, state.failure!),
      _ => null,
    };
    if (text == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}

/// Mở hộp thoại hiển thị chi tiết phiên bản mới, tiến trình tải APK và tùy chọn cài đặt.
Future<void> showAppUpdateDialog(BuildContext context, {required AppUpdateBloc bloc}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => BlocProvider<AppUpdateBloc>.value(value: bloc, child: const AppUpdateDialog()),
  );
}

/// Hộp thoại cập nhật phiên bản mới từ GitHub Releases (tách riêng cho widget test).
class AppUpdateDialog extends StatelessWidget {
  const AppUpdateDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return BlocBuilder<AppUpdateBloc, AppUpdateState>(
      builder: (context, state) {
        final release = state.release;
        if (release == null) {
          return AlertDialog(
            title: Text(l10n.updateDialogTitle),
            actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonClose))],
          );
        }
        final bloc = context.read<AppUpdateBloc>();
        final percent = (state.progress * 100).round().clamp(0, 100);
        final isBusy = state.isDownloading || state.status == AppUpdateStatus.installing;
        final notes = release.releaseNotes.isNotEmpty ? release.releaseNotes : l10n.updateReleaseNotesEmpty;

        return PopScope(
          canPop: !isBusy,
          child: AlertDialog(
            icon: Icon(Icons.system_update_rounded, color: theme.colorScheme.primary, size: 32),
            title: Text(l10n.updateDialogTitle),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppStatusChip(
                      label: l10n.updateVersionCompare(state.currentVersion.label, release.tagName),
                      tone: StatusTone.primary,
                      icon: Icons.new_releases_outlined,
                      dense: true,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xxs,
                      children: [
                        if (release.apkSizeBytes > 0)
                          Text(
                            l10n.updateFileSize(_formatBytes(release.apkSizeBytes)),
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        if (release.expectedSha256 != null)
                          AppStatusChip(
                            label: l10n.updateSha256Verified,
                            tone: StatusTone.success,
                            icon: Icons.verified_user_outlined,
                            dense: true,
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(l10n.updateReleaseNotesTitle, style: theme.textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.xxs),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text(notes, style: theme.textTheme.bodySmall),
                    ),
                    if (!state.supportsDirectApkInstall) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.updateIosHint,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                    if (state.isDownloading) ...[
                      const SizedBox(height: AppSpacing.md),
                      LinearProgressIndicator(value: state.progress > 0 ? state.progress : null),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(l10n.updateDownloadingProgress(percent), style: theme.textTheme.labelMedium),
                    ] else if (state.status == AppUpdateStatus.installing) ...[
                      const SizedBox(height: AppSpacing.md),
                      const LinearProgressIndicator(),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(l10n.updateInstalling, style: theme.textTheme.labelMedium),
                    ],
                    if (state.status == AppUpdateStatus.failure && state.failure != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        failureMessage(l10n, state.failure!),
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              if (state.isDownloading)
                TextButton(
                  onPressed: () => bloc.add(const AppUpdateDownloadCancelled()),
                  child: Text(l10n.updateCancelDownload),
                )
              else ...[
                TextButton(
                  onPressed: isBusy
                      ? null
                      : () {
                          bloc.add(const AppUpdateVersionSkipped());
                          Navigator.of(context).pop();
                        },
                  child: Text(l10n.updateSkipVersion),
                ),
                TextButton(onPressed: isBusy ? null : () => Navigator.of(context).pop(), child: Text(l10n.updateLater)),
                if (state.canDirectInstall)
                  AppButton(
                    label: l10n.updateDownloadAndInstall,
                    icon: Icons.download_rounded,
                    expand: false,
                    loading: isBusy,
                    onPressed: () => bloc.add(const AppUpdateDownloadRequested()),
                  )
                else
                  AppButton(
                    label: l10n.updateOpenGitHub,
                    icon: Icons.open_in_new_rounded,
                    expand: false,
                    onPressed: () => bloc.add(const AppUpdateOpenReleaseRequested()),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }

  static String _formatBytes(int bytes) {
    final mb = bytes / (1024 * 1024);
    return mb >= 1 ? '${mb.toStringAsFixed(1)} MB' : '${(bytes / 1024).round()} KB';
  }
}
