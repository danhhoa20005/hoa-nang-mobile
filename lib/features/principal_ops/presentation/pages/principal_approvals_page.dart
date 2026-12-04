import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/principal_approvals_bloc.dart';
import '../widgets/principal_approvals_body.dart';
import '../widgets/principal_approvals_recovery_and_filter.dart';
import '../widgets/principal_decision_history_sheet.dart';

/// Tab 2 (`/principal/approvals`) — Trung tâm Phê duyệt hợp nhất cho Hiệu trưởng & Phó Hiệu trưởng (`PR02`).
class PrincipalApprovalsPage extends StatelessWidget {
  const PrincipalApprovalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = _readAuthUser(context);
    final isVp = user?.isVicePrincipal ?? false;
    return BlocProvider(
      create: (_) => sl<PrincipalApprovalsBloc>()..add(ApprovalsStarted(isVicePrincipal: isVp)),
      child: PrincipalApprovalsView(
        isVicePrincipal: isVp,
        currentUserId: user?.id ?? '',
        currentEmployeeCode: user?.employeeCode ?? '',
      ),
    );
  }

  static AuthUser? _readAuthUser(BuildContext context) {
    try {
      return context.read<AuthBloc>().state.session?.user;
    } on ProviderNotFoundException {
      return null;
    }
  }
}

class PrincipalApprovalsView extends StatefulWidget {
  const PrincipalApprovalsView({
    super.key,
    required this.isVicePrincipal,
    required this.currentUserId,
    this.currentEmployeeCode = '',
  });

  final bool isVicePrincipal;
  final String currentUserId;
  final String currentEmployeeCode;

  @override
  State<PrincipalApprovalsView> createState() => _PrincipalApprovalsViewState();
}

class _PrincipalApprovalsViewState extends State<PrincipalApprovalsView> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  String _subFilter = 'all';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchCtrl.clear();
    setState(() {
      _query = '';
      _subFilter = 'all';
    });
  }

  String _badgeLabel(String base, int count) => count > 0 ? '$base ($count)' : base;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final isVp = widget.isVicePrincipal;

    return BlocConsumer<PrincipalApprovalsBloc, PrincipalApprovalsState>(
      listenWhen: (a, b) => a.actionTick != b.actionTick,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success && state.feedbackMessage != null) {
          showLucianPopupToast(context, message: state.feedbackMessage!, tone: LucianToastTone.success);
        } else if (state.submitStatus == SubmitStatus.failure &&
            state.submitFailure != null &&
            !isPrincipalWriteRecoveryFailure(state.submitFailure)) {
          showLucianPopupToast(
            context,
            message: failureMessage(l10n, state.submitFailure!),
            tone: LucianToastTone.error,
          );
        }
      },
      builder: (context, state) {
        final bloc = context.read<PrincipalApprovalsBloc>();
        final busy = state.submitStatus == SubmitStatus.submitting;
        final financeCount =
            state.payrolls.where((p) => p.status == 'reviewed').length +
            state.operatingExpenses.where((e) => e.status == 'pending').length +
            state.refunds.where((r) => r.status == 'pending').length;
        final hrCount = state.staffLeaves.length + state.timekeepingCorrections.length;
        final kitchenCount = state.menus.length + state.kitchenRequests.length + state.procurementRequests.length;
        final vpLeavesCount = state.staffLeaves.length + state.studentLeaves.where((e) => e.status == 'pending').length;
        final vpParentsCount =
            state.parentFeedbacks.where((e) => e.status != 'closed').length +
            state.profileChanges.where((e) => e.status == 'pending').length;

        return Scaffold(
          body: Column(
            children: [
              HnManagementTopBar(
                title: isVp ? l10n.prinVpApprovalsBarTitle : l10n.prinApprovalsBarTitle,
                showBrandLogo: false,
                actions: [
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                    ),
                    onPressed: () => showPrincipalDecisionHistorySheet(context, isVicePrincipal: isVp),
                    icon: const Icon(Icons.history_rounded, size: 18),
                    label: Text(l10n.prinDecisionHistoryBtn, style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              Expanded(
                child: AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  lastUpdated: state.lastUpdated,
                  showLastUpdated: true,
                  onRetry: () => bloc.add(ApprovalsStarted(isVicePrincipal: isVp, month: state.month)),
                  onRefresh: () async {
                    bloc.add(const ApprovalsRefreshed());
                    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                  },
                  builder: (context) => Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xxs, gutter, AppSpacing.xl),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (state.writeRecoveryFailure != null)
                              PrincipalWriteRecoveryBanner(
                                failure: state.writeRecoveryFailure,
                                onReload: () => bloc.add(const ApprovalsRefreshed()),
                              ),
                            HnPageHeading(
                              eyebrow: isVp ? l10n.prinVpApprovalsEyebrow : l10n.prinApprovalsEyebrow,
                              title: isVp ? l10n.prinVpApprovalsTitle : l10n.prinApprovalsTitle,
                              subtitle: isVp ? l10n.prinVpApprovalsSubtitle : l10n.prinApprovalsSubtitle,
                            ),
                            PrincipalApprovalsStatStrip(isVicePrincipal: isVp, state: state),
                            const SizedBox(height: AppSpacing.sm),
                            if (isVp)
                              HnSegmentedTabs<VicePrincipalApprovalSegment>(
                                selected: state.vpSegment,
                                onChanged: (seg) {
                                  setState(() => _subFilter = 'all');
                                  bloc.add(VicePrincipalSegmentChanged(seg));
                                },
                                options: [
                                  HnSegmentOption(
                                    value: VicePrincipalApprovalSegment.menus,
                                    label: _badgeLabel(l10n.prinTabMenus, state.menus.length),
                                  ),
                                  HnSegmentOption(
                                    value: VicePrincipalApprovalSegment.leaves,
                                    label: _badgeLabel(l10n.prinTabLeaves, vpLeavesCount),
                                  ),
                                  HnSegmentOption(
                                    value: VicePrincipalApprovalSegment.parents,
                                    label: _badgeLabel(l10n.prinTabParentsStudents, vpParentsCount),
                                  ),
                                ],
                              )
                            else
                              HnSegmentedTabs<PrincipalApprovalSegment>(
                                selected: state.principalSegment,
                                onChanged: (seg) {
                                  setState(() => _subFilter = 'all');
                                  bloc.add(PrincipalSegmentChanged(seg));
                                },
                                options: [
                                  HnSegmentOption(
                                    value: PrincipalApprovalSegment.finance,
                                    label: _badgeLabel(l10n.prinTabFinance, financeCount),
                                  ),
                                  HnSegmentOption(
                                    value: PrincipalApprovalSegment.hr,
                                    label: _badgeLabel(l10n.prinTabHr, hrCount),
                                  ),
                                  HnSegmentOption(
                                    value: PrincipalApprovalSegment.kitchen,
                                    label: _badgeLabel(l10n.prinTabKitchenProcurement, kitchenCount),
                                  ),
                                ],
                              ),
                            const SizedBox(height: AppSpacing.xs),
                            PrincipalApprovalsSubFilterBar(
                              isVicePrincipal: isVp,
                              state: state,
                              selected: _subFilter,
                              onChanged: (next) => setState(() => _subFilter = next),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            AppSearchBar(
                              controller: _searchCtrl,
                              hint: l10n.prinApprovalsSearchHint,
                              onChanged: (q) => setState(() => _query = q),
                            ),
                            if (state.partialFailure != null) ...[
                              const SizedBox(height: AppSpacing.sm),
                              AppNoticeBanner(
                                tone: StatusTone.warning,
                                title: l10n.prinApprovalQueueLoadError,
                                message: failureMessage(l10n, state.partialFailure!),
                                actionLabel: l10n.commonRetry,
                                onAction: () => bloc.add(const ApprovalsRefreshed()),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.sm),
                            PrincipalApprovalsBody(
                              isVicePrincipal: isVp,
                              currentUserId: widget.currentUserId,
                              currentEmployeeCode: widget.currentEmployeeCode,
                              state: state,
                              busy: busy,
                              query: _query,
                              subFilter: _subFilter,
                              onClearSearch: _clearSearch,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
