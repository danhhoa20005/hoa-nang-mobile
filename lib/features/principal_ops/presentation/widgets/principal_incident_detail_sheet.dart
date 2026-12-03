import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/principal_operations_entities.dart';
import '../../domain/repositories/principal_drilldown_repository.dart';
import '../../domain/repositories/principal_ops_repository.dart';
import '../bloc/principal_incident_detail_bloc.dart';
import 'principal_approval_labels.dart';
import 'principal_kpi_widgets.dart';

/// Mở bottom sheet chi tiết sự cố an ninh + dòng thời gian chỉ đạo quản lý (`PR07`).
///
/// Trả về `true` nếu có thao tác ghi thành công để màn hình cha tải lại danh sách.
Future<bool> showPrincipalIncidentDetailSheet(
  BuildContext context, {
  required SecurityIncidentItem incident,
  PrincipalIncidentDetailBloc? bloc,
}) async {
  final owned = bloc == null;
  final activeBloc =
      bloc ??
      PrincipalIncidentDetailBloc(
        initialIncident: incident,
        opsRepository: sl<PrincipalOpsRepository>(),
        drilldownRepository: sl<PrincipalDrilldownRepository>(),
      );
  final mutated = await showAppBottomSheet<bool>(
    context,
    builder: (_) => BlocProvider<PrincipalIncidentDetailBloc>.value(
      value: activeBloc,
      child: const _PrincipalIncidentDetailContent(),
    ),
  );
  final result = mutated ?? activeBloc.state.didMutate;
  if (owned) await activeBloc.close();
  return result;
}

class _PrincipalIncidentDetailContent extends StatelessWidget {
  const _PrincipalIncidentDetailContent();

  Future<void> _addInstruction(BuildContext context) async {
    final note = await showAppReasonDialog(
      context,
      title: 'Thêm chỉ đạo quản lý',
      label: 'Nội dung chỉ đạo xử lý *',
      message: 'Chỉ đạo sẽ được lưu vào nhật ký sự cố để tổ bảo vệ và Ban Giám hiệu theo dõi.',
      confirmLabel: 'Lưu chỉ đạo',
      maxLength: 1000,
    );
    if (note != null && note.trim().isNotEmpty && context.mounted) {
      context.read<PrincipalIncidentDetailBloc>().add(IncidentInstructionAdded(note.trim()));
    }
  }

  Future<void> _closeIncident(BuildContext context, SecurityIncidentItem item) async {
    final note = await showAppReasonDialog(
      context,
      title: 'Đóng sự cố an ninh',
      label: 'Kết quả xử lý sự cố *',
      message: item.location,
      confirmLabel: 'Xác nhận đóng',
      maxLength: 1000,
    );
    if (note != null && note.trim().isNotEmpty && context.mounted) {
      context.read<PrincipalIncidentDetailBloc>().add(IncidentDetailClosed(note.trim()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return BlocConsumer<PrincipalIncidentDetailBloc, PrincipalIncidentDetailState>(
      listenWhen: (a, b) => a.actionTick != b.actionTick,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success && state.feedbackMessage != null) {
          showLucianPopupToast(context, message: state.feedbackMessage!, tone: LucianToastTone.success);
        } else if (state.submitStatus == SubmitStatus.failure && state.submitFailure != null) {
          showLucianPopupToast(
            context,
            message: failureMessage(l10n, state.submitFailure!),
            tone: LucianToastTone.error,
          );
        }
      },
      builder: (context, state) {
        final item = state.incident;
        final busy = state.submitStatus == SubmitStatus.submitting;
        final (statusLabel, statusTone) = PrincipalApprovalLabels.securityIncidentStatus(item.status);
        final (sevLabel, sevTone) = switch (item.severity) {
          'emergency' => ('Khẩn cấp', StatusTone.danger),
          'serious' => ('Nghiêm trọng', StatusTone.warning),
          _ => ('Thông thường', StatusTone.neutral),
        };

        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Chi tiết sự cố an ninh',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                      tooltip: 'Đóng',
                      onPressed: () => Navigator.of(context).pop(state.didMutate),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    AppStatusChip(label: sevLabel, tone: sevTone, dense: true),
                    AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
                    AppStatusChip(
                      label: PrincipalApprovalLabels.securityIncidentCategory(item.category),
                      tone: StatusTone.info,
                      dense: true,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PrincipalKeyValueRow(label: 'Vị trí xảy ra', value: item.location),
                      PrincipalKeyValueRow(
                        label: 'Thời điểm xảy ra',
                        value: item.occurredAt != null
                            ? Formatters.dateTime(item.occurredAt)
                            : Formatters.dateKeyDisplay(item.incidentDate),
                      ),
                      PrincipalKeyValueRow(label: 'Người báo cáo', value: item.reportedByName),
                      if (item.studentName.isNotEmpty)
                        PrincipalKeyValueRow(label: 'Học sinh liên quan', value: item.studentName),
                      if (item.acknowledgedByName.isNotEmpty)
                        PrincipalKeyValueRow(
                          label: 'Tiếp nhận cảnh báo',
                          value:
                              '${item.acknowledgedByName}${item.acknowledgedAt != null ? ' · ${Formatters.dateTime(item.acknowledgedAt)}' : ''}',
                        ),
                      if (item.resolvedByName.isNotEmpty || item.resolvedAt != null)
                        PrincipalKeyValueRow(
                          label: 'Đóng sự cố',
                          value:
                              '${item.resolvedByName.isEmpty ? 'Ban Giám hiệu' : item.resolvedByName}${item.resolvedAt != null ? ' · ${Formatters.dateTime(item.resolvedAt)}' : ''}',
                        ),
                      const Divider(height: AppSpacing.md),
                      Text(
                        'Diễn biến sự cố',
                        style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(item.description, style: theme.textTheme.bodyMedium),
                      if (item.actionTaken.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Xử lý ban đầu tại cổng',
                          style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(item.actionTaken, style: theme.textTheme.bodyMedium),
                      ],
                      if (item.resolutionNote.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        LucianInlineAlert(
                          tone: LucianAlertTone.success,
                          icon: Icons.verified_outlined,
                          title: 'Kết quả xử lý khi đóng sự cố',
                          message: item.resolutionNote,
                        ),
                      ],
                    ],
                  ),
                ),
                AppSectionHeader(title: 'Chỉ đạo quản lý (${item.managementNotes.length})', topPadding: AppSpacing.md),
                if (item.managementNotes.isEmpty)
                  const PrincipalEmptyQueueCard(
                    message: 'Chưa có chỉ đạo quản lý nào cho sự cố này.',
                    icon: Icons.note_alt_outlined,
                  )
                else
                  for (final note in item.managementNotes) ...[
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.sm + 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${note.authorName} · ${PrincipalApprovalLabels.roleLabel(note.authorRole)}',
                                  style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              if (note.createdAt != null)
                                Text(
                                  Formatters.dateTime(note.createdAt),
                                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(note.note, style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    if (item.needsAcknowledgement)
                      AppButton(
                        label: 'Tiếp nhận cảnh báo',
                        icon: Icons.check_circle_outline_rounded,
                        variant: AppButtonVariant.primary,
                        loading: busy,
                        expand: false,
                        onPressed: busy
                            ? null
                            : () => context.read<PrincipalIncidentDetailBloc>().add(const IncidentDetailAcknowledged()),
                      ),
                    AppButton(
                      label: 'Thêm chỉ đạo quản lý',
                      icon: Icons.edit_note_rounded,
                      variant: AppButtonVariant.tonal,
                      loading: busy,
                      expand: false,
                      onPressed: busy ? null : () => _addInstruction(context),
                    ),
                    if (item.status != 'closed')
                      AppButton(
                        label: 'Đóng sự cố',
                        icon: Icons.task_alt_rounded,
                        variant: AppButtonVariant.outlined,
                        expand: false,
                        onPressed: (busy || !item.canClose) ? null : () => _closeIncident(context, item),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
