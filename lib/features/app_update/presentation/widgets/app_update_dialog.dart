import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_copy_button.dart';
import '../../domain/entities/app_release_info.dart';
import '../bloc/app_update_bloc.dart';

/// Hiển thị hộp thoại bản phát hành mới chuẩn Green & Sunshine kèm tải & cài đặt trực tiếp trên Android.
Future<void> showAppUpdateDialog(
  BuildContext context, {
  required AppReleaseInfo release,
  required String currentVersion,
  AppUpdateBloc? updateBloc,
  VoidCallback? onRemindLater,
}) {
  final resolvedBloc = updateBloc ?? _tryReadBloc(context);
  return showDialog<void>(
    context: context,
    builder: (dialogCtx) {
      final dialog = AppUpdateDialog(
        release: release,
        currentVersion: currentVersion,
        onRemindLater: onRemindLater == null
            ? null
            : () {
                onRemindLater();
                Navigator.of(dialogCtx).pop();
              },
        onClose: () => Navigator.of(dialogCtx).pop(),
      );
      if (resolvedBloc == null) return dialog;
      return BlocProvider<AppUpdateBloc>.value(value: resolvedBloc, child: dialog);
    },
  );
}

AppUpdateBloc? _tryReadBloc(BuildContext context) {
  try {
    return context.read<AppUpdateBloc>();
  } on ProviderNotFoundException {
    return null;
  }
}

class AppUpdateDialog extends StatelessWidget {
  const AppUpdateDialog({
    super.key,
    required this.release,
    required this.currentVersion,
    required this.onClose,
    this.onRemindLater,
  });

  final AppReleaseInfo release;
  final String currentVersion;
  final VoidCallback? onRemindLater;
  final VoidCallback onClose;

  static String _formatDisplayVersion(String raw) {
    final clean = AppReleaseInfo.normalizeVersion(raw);
    return clean.isEmpty ? raw : 'v$clean';
  }

  static String _formatMegabytes(int bytes) {
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final bloc = _tryReadBloc(context);
    if (bloc == null) {
      return _buildDialogContent(context, bloc: null, state: null);
    }
    return BlocBuilder<AppUpdateBloc, AppUpdateState>(
      bloc: bloc,
      builder: (ctx, state) => _buildDialogContent(ctx, bloc: bloc, state: state),
    );
  }

  Widget _buildDialogContent(BuildContext context, {required AppUpdateBloc? bloc, required AppUpdateState? state}) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final notesBg = isDark ? AppPalette.darkSurfaceSubtle : AppPalette.surfaceSubtle;
    final notesText = release.releaseNotes.trim().isEmpty
        ? l10n.settingsUpdateNoReleaseNotes
        : release.releaseNotes.trim();
    final canDirectInstall = bloc != null && (state?.supportsDirectInstall ?? false) && release.hasVerifiedDirectApk;
    final installStatus = state?.installStatus ?? AppUpdateInstallStatus.idle;
    final isBusy =
        canDirectInstall &&
        (installStatus == AppUpdateInstallStatus.downloading || installStatus == AppUpdateInstallStatus.verifying);

    return AlertDialog(
      icon: Icon(Icons.system_update_alt_rounded, color: scheme.primary, size: AppSizes.iconFeature),
      title: Text(l10n.settingsUpdateAvailableTitle),
      actionsOverflowButtonSpacing: AppSpacing.xs,
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.dialogMaxWidthPhone),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.settingsUpdateAvailableMessage, style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  AppStatusChip(
                    label: l10n.settingsUpdateCurrentBadge(_formatDisplayVersion(currentVersion)),
                    tone: StatusTone.neutral,
                    icon: Icons.smartphone_rounded,
                  ),
                  AppStatusChip(
                    label: l10n.settingsUpdateNewBadge(_formatDisplayVersion(release.version)),
                    tone: StatusTone.success,
                    icon: Icons.new_releases_outlined,
                  ),
                ],
              ),
              if (canDirectInstall && state != null) _buildInstallFeedback(context, state),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.settingsUpdateReleaseNotesLabel,
                style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: notesBg,
                  borderRadius: AppRadius.input,
                  border: Border.all(color: context.tactile.outlineSubtle, width: AppSizes.borderWidth),
                ),
                child: SelectableText(notesText, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurface)),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.settingsUpdateReleaseUrlLabel,
                style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      release.htmlUrl,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.primary, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  LucianCopyButton(text: release.htmlUrl),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: _buildActions(
        context,
        bloc: bloc,
        canDirectInstall: canDirectInstall,
        isBusy: isBusy,
        installStatus: installStatus,
      ),
    );
  }

  Widget _buildInstallFeedback(BuildContext context, AppUpdateState state) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    switch (state.installStatus) {
      case AppUpdateInstallStatus.idle:
        return const SizedBox.shrink();
      case AppUpdateInstallStatus.downloading:
        final percent = state.downloadPercent;
        final label = percent != null
            ? l10n.settingsUpdateDownloadingProgress(percent)
            : l10n.settingsUpdateDownloadingIndeterminate;
        final sizeDetail = state.downloadTotalBytes > 0
            ? '${_formatMegabytes(state.downloadReceivedBytes)} / ${_formatMegabytes(state.downloadTotalBytes)}'
            : _formatMegabytes(state.downloadReceivedBytes);
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(
                value: state.downloadProgress,
                minHeight: AppSpacing.xs,
                borderRadius: BorderRadius.circular(AppSpacing.xxs),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(label, style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
              if (state.downloadReceivedBytes > 0)
                Text(sizeDetail, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        );
      case AppUpdateInstallStatus.verifying:
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(minHeight: AppSpacing.xs, borderRadius: BorderRadius.circular(AppSpacing.xxs)),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.settingsUpdateVerifying,
                style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        );
      case AppUpdateInstallStatus.permissionRequired:
        return _buildStatusCallout(
          context,
          message: l10n.settingsUpdatePermissionRequired,
          tone: StatusTone.warning,
          icon: Icons.security_update_warning_rounded,
        );
      case AppUpdateInstallStatus.installerLaunched:
        return _buildStatusCallout(
          context,
          message: l10n.settingsUpdateInstallerLaunched,
          tone: StatusTone.success,
          icon: Icons.install_mobile_rounded,
        );
      case AppUpdateInstallStatus.cancelled:
        return _buildStatusCallout(
          context,
          message: l10n.settingsUpdateCancelled,
          tone: StatusTone.info,
          icon: Icons.info_outline_rounded,
        );
      case AppUpdateInstallStatus.failed:
        return _buildStatusCallout(
          context,
          message: l10n.settingsUpdateDownloadFailed,
          tone: StatusTone.danger,
          icon: Icons.error_outline_rounded,
        );
    }
  }

  Widget _buildStatusCallout(
    BuildContext context, {
    required String message,
    required StatusTone tone,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    final sem = context.semantic;
    final (fg, bg) = switch (tone) {
      StatusTone.success => (sem.success, sem.successContainer),
      StatusTone.warning => (sem.warning, sem.warningContainer),
      StatusTone.danger => (sem.danger, sem.dangerContainer),
      StatusTone.info || StatusTone.neutral || StatusTone.primary => (sem.info, sem.infoContainer),
    };
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: AppRadius.input,
          border: Border.all(color: fg.withValues(alpha: 0.55), width: AppSizes.borderWidth),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: fg, size: AppSizes.iconSm),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildActions(
    BuildContext context, {
    required AppUpdateBloc? bloc,
    required bool canDirectInstall,
    required bool isBusy,
    required AppUpdateInstallStatus installStatus,
  }) {
    final l10n = context.l10n;
    if (isBusy && bloc != null) {
      return [
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch)),
          onPressed: () => bloc.add(const AppUpdateInstallCancelled()),
          child: Text(l10n.settingsUpdateCancelDownload),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch)),
          onPressed: onClose,
          child: Text(l10n.commonClose),
        ),
      ];
    }

    if (canDirectInstall && bloc != null) {
      final primaryLabel = switch (installStatus) {
        AppUpdateInstallStatus.permissionRequired ||
        AppUpdateInstallStatus.installerLaunched => l10n.settingsUpdateInstallNowAction,
        AppUpdateInstallStatus.failed || AppUpdateInstallStatus.cancelled => l10n.settingsUpdateRetryAction,
        AppUpdateInstallStatus.idle ||
        AppUpdateInstallStatus.downloading ||
        AppUpdateInstallStatus.verifying => l10n.settingsUpdateNowAction,
      };
      return [
        if (installStatus == AppUpdateInstallStatus.permissionRequired)
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch)),
            onPressed: () => bloc.add(const AppUpdateInstallCancelled()),
            child: Text(l10n.settingsUpdateCancelDownload),
          )
        else if (onRemindLater != null)
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch)),
            onPressed: onRemindLater,
            child: Text(l10n.settingsUpdateRemindLater),
          )
        else
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch)),
            onPressed: onClose,
            child: Text(l10n.commonClose),
          ),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch)),
          onPressed: () => bloc.add(AppUpdateInstallRequested(release)),
          icon: const Icon(Icons.system_update_rounded),
          label: Text(primaryLabel),
        ),
      ];
    }

    return [
      if (onRemindLater != null)
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch)),
          onPressed: onRemindLater,
          child: Text(l10n.settingsUpdateRemindLater),
        ),
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch)),
        onPressed: onClose,
        child: Text(l10n.commonClose),
      ),
    ];
  }
}
