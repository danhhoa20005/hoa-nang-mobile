import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../../classrooms/presentation/widgets/class_switcher.dart';
import '../../domain/entities/pickup_entities.dart';
import '../bloc/teacher_pickup_bloc.dart';
import '../widgets/handover_verification_sheet.dart';
import '../widgets/pickup_record_card.dart';
import '../widgets/teacher_pickup_otp_sheet.dart';
import '../widgets/teacher_roster_list.dart';

/// Màn bàn giao trả trẻ của giáo viên (`/teacher/pickups`).
///
/// SECURITY: TUYỆT ĐỐI KHÔNG optimistic update; chỉ đổi trạng thái trẻ sau khi
/// server xác nhận thành công và tải lại roster.
class TeacherPickupPage extends StatelessWidget {
  const TeacherPickupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<TeacherPickupBloc>(), child: const TeacherPickupView());
  }
}

/// Nội dung màn trả trẻ của giáo viên (tách riêng để kiểm thử bằng MockBloc).
class TeacherPickupView extends StatefulWidget {
  const TeacherPickupView({super.key});

  @override
  State<TeacherPickupView> createState() => _TeacherPickupViewState();
}

class _TeacherPickupViewState extends State<TeacherPickupView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final selected = context.read<ClassSelectorBloc>().state.selectedId;
      if (selected != null) context.read<TeacherPickupBloc>().add(TeacherPickupClassChanged(selected));
    });
  }

  Future<void> _refresh() async {
    final bloc = context.read<TeacherPickupBloc>();
    bloc.add(const TeacherPickupRefreshed());
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  Future<void> _startHandover(PickupRosterItem item) async {
    final request = await showHandoverVerificationSheet(context, item: item);
    if (request != null && mounted) {
      context.read<TeacherPickupBloc>().add(TeacherPickupHandoverSubmitted(request));
    }
  }

  Future<void> _confirmAbsentException(TeacherHandoverRequest req, String? serverMessage) async {
    final l10n = context.l10n;
    final ok = await showAppConfirmDialog(
      context,
      title: l10n.pickupsAbsentConfirmTitle,
      message: (serverMessage != null && serverMessage.trim().isNotEmpty)
          ? serverMessage
          : l10n.pickupsAbsentConfirmMessage(req.studentName),
      confirmLabel: l10n.pickupsAbsentConfirmAction,
      destructive: true,
    );
    if (!mounted) return;
    final bloc = context.read<TeacherPickupBloc>();
    if (ok) {
      bloc.add(TeacherPickupHandoverSubmitted(req.copyWith(forceAbsentHandover: true)));
    } else {
      bloc.add(const TeacherPickupAbsentConfirmationDismissed());
    }
  }

  Future<void> _startUndo(PickupRosterItem item) async {
    final pickupId = item.confirmedPickupId;
    if (pickupId == null || pickupId.isEmpty) return;
    final l10n = context.l10n;
    final reason = await showAppReasonDialog(
      context,
      title: l10n.pickupsUndoTitle,
      message: l10n.pickupsUndoMessage,
      label: l10n.pickupsUndoReasonLabel,
      confirmLabel: l10n.pickupsUndoAction,
      required: true,
    );
    if (reason != null && mounted) {
      context.read<TeacherPickupBloc>().add(TeacherPickupUndoRequested(pickupId: pickupId, reason: reason));
    }
  }

  Future<void> _openOtpVerification() async {
    final verified = await showTeacherPickupOtpSheet(context);
    if (verified != null && mounted) {
      context.read<TeacherPickupBloc>().add(const TeacherPickupRefreshed());
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.pickupsOtpVerifiedSuccess)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<ClassSelectorBloc, ClassSelectorState>(
          listenWhen: (a, b) => a.selectedId != b.selectedId,
          listener: (_, state) {
            if (state.selectedId != null) {
              context.read<TeacherPickupBloc>().add(TeacherPickupClassChanged(state.selectedId!));
            }
          },
        ),
        BlocListener<TeacherPickupBloc, TeacherPickupState>(
          listenWhen: (a, b) => a.pendingAbsentRequest != b.pendingAbsentRequest && b.pendingAbsentRequest != null,
          listener: (_, state) => _confirmAbsentException(state.pendingAbsentRequest!, state.absentConflictMessage),
        ),
        BlocListener<TeacherPickupBloc, TeacherPickupState>(
          listenWhen: (a, b) =>
              a.status == LoadStatus.refreshing && b.status == LoadStatus.success && b.failure != null,
          listener: (ctx, state) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(
                content: Text(pickupFailureMessage(ctx.l10n, state.failure!)),
                backgroundColor: Theme.of(ctx).colorScheme.error,
              ),
            );
          },
        ),
        BlocListener<TeacherPickupBloc, TeacherPickupState>(
          listenWhen: (a, b) => a.actionStatus != b.actionStatus,
          listener: (ctx, state) {
            if (state.actionStatus == SubmitStatus.success) {
              ScaffoldMessenger.of(
                ctx,
              ).showSnackBar(SnackBar(content: Text(state.actionMessage ?? ctx.l10n.pickupsHandoverSuccess)));
            } else if (state.actionStatus == SubmitStatus.failure && state.actionFailure != null) {
              final serverMsg = state.actionFailure!.message?.trim() ?? '';
              final msg = state.needsVerificationReload
                  ? ctx.l10n.pickupsUnknownOutcomeMessage
                  : state.conflictReloaded
                  ? (serverMsg.isNotEmpty
                        ? '$serverMsg\n${ctx.l10n.pickupsConflictReloaded}'
                        : ctx.l10n.pickupsConflictReloaded)
                  : pickupFailureMessage(ctx.l10n, state.actionFailure!);
              ScaffoldMessenger.of(ctx).showSnackBar(
                SnackBar(
                  content: Text(msg),
                  backgroundColor: Theme.of(ctx).colorScheme.error,
                  action: state.needsVerificationReload
                      ? SnackBarAction(
                          label: ctx.l10n.pickupsReloadCheck,
                          textColor: Theme.of(ctx).colorScheme.onError,
                          onPressed: () => ctx.read<TeacherPickupBloc>().add(const TeacherPickupRefreshed()),
                        )
                      : null,
                ),
              );
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.pickupsTeacherTitle),
          actions: [
            IconButton(
              tooltip: l10n.pickupsOtpTitle,
              icon: const Icon(Icons.pin_outlined),
              onPressed: _openOtpVerification,
            ),
          ],
        ),
        body: BlocBuilder<ClassSelectorBloc, ClassSelectorState>(
          builder: (context, classState) {
            final classroom = classState.selected;
            if (classState.status == LoadStatus.loading && classroom == null) {
              return const Padding(padding: AppSpacing.page, child: AppSkeleton());
            }
            if (classState.status == LoadStatus.failure && classroom == null && classState.failure != null) {
              return AppErrorState(
                failure: classState.failure!,
                onRetry: () => context.read<ClassSelectorBloc>().add(const ClassSelectorRefreshed()),
              );
            }
            if (classroom == null) {
              return AppEmptyState(title: l10n.pickupsNoClassAssigned, icon: Icons.groups_outlined);
            }
            return BlocBuilder<TeacherPickupBloc, TeacherPickupState>(
              builder: (context, state) {
                final busy = state.actionStatus == SubmitStatus.submitting;
                return Column(
                  children: [
                    // UX (HN-KI04): Tách bộ chọn lớp xuống thanh riêng dưới AppBar để tiêu đề
                    // "Bàn giao trả trẻ" và nút OTP không bị ép cắt chữ ở 320dp / font 200%.
                    const Padding(
                      padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 0),
                      child: Align(alignment: Alignment.centerLeft, child: ClassSwitcher(maxWidth: null)),
                    ),
                    if (busy) const LinearProgressIndicator(minHeight: 3),
                    Expanded(
                      child: AsyncContent(
                        status: state.status,
                        failure: state.failure,
                        onRetry: () => context.read<TeacherPickupBloc>().add(const TeacherPickupRefreshed()),
                        onRefresh: _refresh,
                        emptyTitle: l10n.pickupsRosterEmpty,
                        emptyIcon: Icons.directions_walk_outlined,
                        lastUpdated: state.lastUpdated,
                        builder: (_) =>
                            TeacherRosterList(state: state, busy: busy, onHandover: _startHandover, onUndo: _startUndo),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
