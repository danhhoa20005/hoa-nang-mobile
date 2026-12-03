import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/principal_approvals_bloc.dart';
import '../widgets/approval_action_dialogs.dart';
import '../widgets/approval_finance_section.dart';
import '../widgets/approval_hr_section.dart';
import '../widgets/approval_kitchen_section.dart';
import '../widgets/approval_vice_principal_section.dart';
import '../widgets/principal_approvals_recovery_and_filter.dart';

/// Tab 2 (`/principal/approvals`) — Trung tâm Phê duyệt hợp nhất cho Hiệu trưởng & Phó Hiệu trưởng.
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

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchCtrl.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final isVicePrincipal = widget.isVicePrincipal;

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

        return Scaffold(
          body: Column(
            children: [
              HnManagementTopBar(
                title: isVicePrincipal ? 'Phê duyệt chuyên môn' : 'Trung tâm Phê duyệt',
                showBrandLogo: false,
              ),
              Expanded(
                child: AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  lastUpdated: state.lastUpdated,
                  onRetry: () => bloc.add(ApprovalsStarted(isVicePrincipal: isVicePrincipal, month: state.month)),
                  onRefresh: () async {
                    bloc.add(const ApprovalsRefreshed());
                    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                  },
                  builder: (context) => Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xxs, gutter, AppSpacing.xl),
                        children: [
                          if (state.writeRecoveryFailure != null)
                            PrincipalWriteRecoveryBanner(
                              failure: state.writeRecoveryFailure,
                              onReload: () => bloc.add(const ApprovalsRefreshed()),
                            ),
                          HnPageHeading(
                            eyebrow: isVicePrincipal ? 'PHÓ HIỆU TRƯỞNG · CHUYÊN MÔN' : 'BAN GIÁM ĐỐC · PHÊ DUYỆT',
                            title: isVicePrincipal ? 'Phê duyệt Chuyên môn & Bán trú' : 'Phê duyệt toàn trường',
                            subtitle: isVicePrincipal
                                ? 'Duyệt thực đơn tuần, đơn nghỉ phép và phản hồi hồ sơ phụ huynh.'
                                : 'Xác nhận bảng lương, chi vận hành, hoàn học phí, nhân sự và bếp ăn.',
                          ),
                          PrincipalApprovalsStatStrip(isVicePrincipal: isVicePrincipal, state: state),
                          const SizedBox(height: AppSpacing.sm),
                          if (isVicePrincipal)
                            HnSegmentedTabs<VicePrincipalApprovalSegment>(
                              selected: state.vpSegment,
                              onChanged: (seg) => bloc.add(VicePrincipalSegmentChanged(seg)),
                              options: const [
                                HnSegmentOption(value: VicePrincipalApprovalSegment.menus, label: 'Thực đơn'),
                                HnSegmentOption(value: VicePrincipalApprovalSegment.leaves, label: 'Nghỉ phép'),
                                HnSegmentOption(value: VicePrincipalApprovalSegment.parents, label: 'PH & HS'),
                              ],
                            )
                          else
                            HnSegmentedTabs<PrincipalApprovalSegment>(
                              selected: state.principalSegment,
                              onChanged: (seg) => bloc.add(PrincipalSegmentChanged(seg)),
                              options: const [
                                HnSegmentOption(value: PrincipalApprovalSegment.finance, label: 'Tài chính'),
                                HnSegmentOption(value: PrincipalApprovalSegment.hr, label: 'Nhân sự'),
                                HnSegmentOption(value: PrincipalApprovalSegment.kitchen, label: 'Bếp & Mua'),
                              ],
                            ),
                          const SizedBox(height: AppSpacing.sm),
                          AppSearchBar(
                            controller: _searchCtrl,
                            hint: 'Tìm theo tên nhân sự, học sinh, lớp hoặc nội dung...',
                            onChanged: (q) => setState(() => _query = q),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _buildBody(context, state, busy),
                        ],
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

  Widget _buildSearchEmptyState() => AppFilterEmptyState(
    title: 'Không tìm thấy hồ sơ phù hợp',
    message: 'Thử nhập từ khóa khác hoặc xóa bộ lọc tìm kiếm hiện tại.',
    clearLabel: 'Xóa bộ lọc',
    onClearFilter: _clearSearch,
  );

  Widget _buildBody(BuildContext context, PrincipalApprovalsState state, bool busy) {
    final hasQuery = _query.trim().isNotEmpty;
    if (widget.isVicePrincipal) {
      return switch (state.vpSegment) {
        VicePrincipalApprovalSegment.menus => _buildVpMenus(context, state, busy: busy, hasQuery: hasQuery),
        VicePrincipalApprovalSegment.leaves => _buildVpLeaves(context, state, busy: busy, hasQuery: hasQuery),
        VicePrincipalApprovalSegment.parents => _buildVpParents(context, state, busy: busy, hasQuery: hasQuery),
      };
    }

    return switch (state.principalSegment) {
      PrincipalApprovalSegment.finance => _buildFinance(context, state, busy: busy, hasQuery: hasQuery),
      PrincipalApprovalSegment.hr => _buildHr(context, state, busy: busy, hasQuery: hasQuery),
      PrincipalApprovalSegment.kitchen => _buildKitchen(context, state, busy: busy, hasQuery: hasQuery),
    };
  }

  Widget _buildVpMenus(
    BuildContext context,
    PrincipalApprovalsState state, {
    required bool busy,
    required bool hasQuery,
  }) {
    final menus = PrincipalApprovalsFilter.menus(state.menus, _query);
    if (hasQuery && menus.isEmpty) return _buildSearchEmptyState();
    return ApprovalKitchenProcurementSection(
      currentUserId: widget.currentUserId,
      busy: busy,
      menus: menus,
      showRequests: false,
      onReviewMenu: (item, ok) => ApprovalActionDialogs.reviewMenu(context, item, ok),
    );
  }

  Widget _buildVpLeaves(
    BuildContext context,
    PrincipalApprovalsState state, {
    required bool busy,
    required bool hasQuery,
  }) {
    final staffLeaves = PrincipalApprovalsFilter.staffLeaves(state.staffLeaves, _query);
    final studentLeaves = PrincipalApprovalsFilter.studentLeaves(state.studentLeaves, _query);
    if (hasQuery && staffLeaves.isEmpty && studentLeaves.isEmpty) return _buildSearchEmptyState();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApprovalHrSection(
          currentUserId: widget.currentUserId,
          busy: busy,
          staffLeaves: staffLeaves,
          corrections: const [],
          showCorrections: false,
          onReviewLeave: (item, ok) => ApprovalActionDialogs.reviewStaffLeave(context, item, ok),
        ),
        StudentLeaveListSection(
          items: studentLeaves,
          busy: busy,
          onReview: (item, ok) => ApprovalActionDialogs.reviewVpStudentLeave(context, item, ok),
        ),
      ],
    );
  }

  Widget _buildVpParents(
    BuildContext context,
    PrincipalApprovalsState state, {
    required bool busy,
    required bool hasQuery,
  }) {
    final feedbacks = PrincipalApprovalsFilter.parentFeedbacks(state.parentFeedbacks, _query);
    final profiles = PrincipalApprovalsFilter.profileChanges(state.profileChanges, _query);
    if (hasQuery && feedbacks.isEmpty && profiles.isEmpty) return _buildSearchEmptyState();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ParentFeedbackListSection(
          items: feedbacks,
          busy: busy,
          onRespond: (item) => ApprovalActionDialogs.respondVpFeedback(context, item),
        ),
        ProfileChangeListSection(
          items: profiles,
          busy: busy,
          onReview: (item, ok) => ApprovalActionDialogs.reviewVpProfile(context, item, ok),
        ),
      ],
    );
  }

  Widget _buildFinance(
    BuildContext context,
    PrincipalApprovalsState state, {
    required bool busy,
    required bool hasQuery,
  }) {
    final payrolls = PrincipalApprovalsFilter.payrolls(state.payrolls, _query);
    final expenses = PrincipalApprovalsFilter.expenses(state.operatingExpenses, _query);
    final refunds = PrincipalApprovalsFilter.refunds(state.refunds, _query);
    if (hasQuery && payrolls.isEmpty && expenses.isEmpty && refunds.isEmpty) return _buildSearchEmptyState();
    return ApprovalFinanceSection(
      month: state.month,
      currentUserId: widget.currentUserId,
      currentEmployeeCode: widget.currentEmployeeCode,
      busy: busy,
      payrolls: payrolls,
      operatingExpenses: expenses,
      refunds: refunds,
      periodInfo: state.accountingPeriod,
      onMonthChanged: (m) => context.read<PrincipalApprovalsBloc>().add(ApprovalsMonthChanged(m)),
      onTogglePeriod: (close) => ApprovalActionDialogs.togglePeriod(context, close),
      onConfirmPayroll: (item) => ApprovalActionDialogs.confirmPayroll(context, item),
      onReopenPayroll: (item) => ApprovalActionDialogs.reopenPayroll(context, item),
      onReviewExpense: (item, ok) => ApprovalActionDialogs.reviewExpense(context, item, ok),
      onReviewRefund: (item, ok) => ApprovalActionDialogs.reviewRefund(context, item, ok),
    );
  }

  Widget _buildHr(BuildContext context, PrincipalApprovalsState state, {required bool busy, required bool hasQuery}) {
    final leaves = PrincipalApprovalsFilter.staffLeaves(state.staffLeaves, _query);
    final corrections = PrincipalApprovalsFilter.corrections(state.timekeepingCorrections, _query);
    if (hasQuery && leaves.isEmpty && corrections.isEmpty) return _buildSearchEmptyState();
    return ApprovalHrSection(
      currentUserId: widget.currentUserId,
      busy: busy,
      staffLeaves: leaves,
      corrections: corrections,
      onReviewLeave: (item, ok) => ApprovalActionDialogs.reviewStaffLeave(context, item, ok),
      onReviewCorrection: (item, ok) => ApprovalActionDialogs.reviewCorrection(context, item, ok),
    );
  }

  Widget _buildKitchen(
    BuildContext context,
    PrincipalApprovalsState state, {
    required bool busy,
    required bool hasQuery,
  }) {
    final menus = PrincipalApprovalsFilter.menus(state.menus, _query);
    final kitchenReqs = PrincipalApprovalsFilter.kitchenRequests(state.kitchenRequests, _query);
    final procurements = PrincipalApprovalsFilter.procurements(state.procurementRequests, _query);
    if (hasQuery && menus.isEmpty && kitchenReqs.isEmpty && procurements.isEmpty) return _buildSearchEmptyState();
    return ApprovalKitchenProcurementSection(
      currentUserId: widget.currentUserId,
      busy: busy,
      menus: menus,
      kitchenRequests: kitchenReqs,
      procurementRequests: procurements,
      onReviewMenu: (item, ok) => ApprovalActionDialogs.reviewMenu(context, item, ok),
      onReviewKitchenRequest: (item, ok) => ApprovalActionDialogs.reviewKitchenReq(context, item, ok),
      onReviewProcurementRequest: (item, ok) => ApprovalActionDialogs.reviewProcurementReq(context, item, ok),
    );
  }
}
