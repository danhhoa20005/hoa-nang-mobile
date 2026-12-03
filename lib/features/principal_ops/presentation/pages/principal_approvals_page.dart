import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_dialogs.dart';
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

class PrincipalApprovalsView extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return BlocConsumer<PrincipalApprovalsBloc, PrincipalApprovalsState>(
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
                          HnPageHeading(
                            eyebrow: isVicePrincipal ? 'PHÓ HIỆU TRƯỞNG · CHUYÊN MÔN' : 'BAN GIÁM ĐỐC · PHÊ DUYỆT',
                            title: isVicePrincipal ? 'Phê duyệt Chuyên môn & Bán trú' : 'Phê duyệt toàn trường',
                            subtitle: isVicePrincipal
                                ? 'Duyệt thực đơn tuần, đơn nghỉ phép và phản hồi hồ sơ phụ huynh.'
                                : 'Xác nhận bảng lương, chi vận hành, hoàn học phí, nhân sự và bếp ăn.',
                          ),
                          _buildPendingStatStrip(context, state),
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

  Widget _buildPendingStatStrip(BuildContext context, PrincipalApprovalsState state) {
    final sem = context.semantic;
    if (isVicePrincipal) {
      final leaveCount = state.staffLeaves.length + state.studentLeaves.where((e) => e.status == 'pending').length;
      final parentCount =
          state.parentFeedbacks.where((e) => e.status != 'closed').length +
          state.profileChanges.where((e) => e.status == 'pending').length;
      return HnStatStrip(
        items: [
          HnStatItem(
            label: 'Thực đơn',
            value: '${state.menus.length}',
            accentColor: state.menus.isNotEmpty ? sem.warning : sem.success,
          ),
          HnStatItem(label: 'Nghỉ phép', value: '$leaveCount', accentColor: leaveCount > 0 ? sem.warning : sem.success),
          HnStatItem(label: 'PH & HS', value: '$parentCount', accentColor: parentCount > 0 ? sem.info : sem.success),
        ],
      );
    }

    return switch (state.principalSegment) {
      PrincipalApprovalSegment.finance => HnStatStrip(
        items: [
          HnStatItem(
            label: 'Bảng lương',
            value: '${state.payrolls.where((p) => p.status == 'reviewed').length}',
            accentColor: sem.warning,
          ),
          HnStatItem(
            label: 'Chi vận hành',
            value: '${state.operatingExpenses.where((e) => e.status == 'pending').length}',
            accentColor: sem.danger,
          ),
          HnStatItem(
            label: 'Hoàn phí',
            value: '${state.refunds.where((r) => r.status == 'pending').length}',
            accentColor: sem.info,
          ),
        ],
      ),
      PrincipalApprovalSegment.hr => HnStatStrip(
        items: [
          HnStatItem(label: 'Nghỉ phép', value: '${state.staffLeaves.length}', accentColor: sem.warning),
          HnStatItem(label: 'Chấm công', value: '${state.timekeepingCorrections.length}', accentColor: sem.info),
          HnStatItem(
            label: 'Tổng chờ',
            value: '${state.staffLeaves.length + state.timekeepingCorrections.length}',
            accentColor: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
      PrincipalApprovalSegment.kitchen => HnStatStrip(
        items: [
          HnStatItem(label: 'Thực đơn', value: '${state.menus.length}', accentColor: sem.success),
          HnStatItem(label: 'Đề xuất bếp', value: '${state.kitchenRequests.length}', accentColor: sem.warning),
          HnStatItem(label: 'Mua sắm', value: '${state.procurementRequests.length}', accentColor: sem.info),
        ],
      ),
    };
  }

  Widget _buildBody(BuildContext context, PrincipalApprovalsState state, bool busy) {
    if (isVicePrincipal) {
      return switch (state.vpSegment) {
        VicePrincipalApprovalSegment.menus => ApprovalKitchenProcurementSection(
          currentUserId: currentUserId,
          busy: busy,
          menus: state.menus,
          showRequests: false,
          onReviewMenu: (item, ok) => ApprovalActionDialogs.reviewMenu(context, item, ok),
        ),
        VicePrincipalApprovalSegment.leaves => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ApprovalHrSection(
              currentUserId: currentUserId,
              busy: busy,
              staffLeaves: state.staffLeaves,
              corrections: const [],
              showCorrections: false,
              onReviewLeave: (item, ok) => ApprovalActionDialogs.reviewStaffLeave(context, item, ok),
            ),
            StudentLeaveListSection(
              items: state.studentLeaves,
              busy: busy,
              onReview: (item, ok) => ApprovalActionDialogs.reviewVpStudentLeave(context, item, ok),
            ),
          ],
        ),
        VicePrincipalApprovalSegment.parents => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ParentFeedbackListSection(
              items: state.parentFeedbacks,
              busy: busy,
              onRespond: (item) => ApprovalActionDialogs.respondVpFeedback(context, item),
            ),
            ProfileChangeListSection(
              items: state.profileChanges,
              busy: busy,
              onReview: (item, ok) => ApprovalActionDialogs.reviewVpProfile(context, item, ok),
            ),
          ],
        ),
      };
    }

    return switch (state.principalSegment) {
      PrincipalApprovalSegment.finance => ApprovalFinanceSection(
        month: state.month,
        currentUserId: currentUserId,
        currentEmployeeCode: currentEmployeeCode,
        busy: busy,
        payrolls: state.payrolls,
        operatingExpenses: state.operatingExpenses,
        refunds: state.refunds,
        periodInfo: state.accountingPeriod,
        onMonthChanged: (m) => context.read<PrincipalApprovalsBloc>().add(ApprovalsMonthChanged(m)),
        onTogglePeriod: (close) => ApprovalActionDialogs.togglePeriod(context, close),
        onConfirmPayroll: (item) => ApprovalActionDialogs.confirmPayroll(context, item),
        onReopenPayroll: (item) => ApprovalActionDialogs.reopenPayroll(context, item),
        onReviewExpense: (item, ok) => ApprovalActionDialogs.reviewExpense(context, item, ok),
        onReviewRefund: (item, ok) => ApprovalActionDialogs.reviewRefund(context, item, ok),
      ),
      PrincipalApprovalSegment.hr => ApprovalHrSection(
        currentUserId: currentUserId,
        busy: busy,
        staffLeaves: state.staffLeaves,
        corrections: state.timekeepingCorrections,
        onReviewLeave: (item, ok) => ApprovalActionDialogs.reviewStaffLeave(context, item, ok),
        onReviewCorrection: (item, ok) => ApprovalActionDialogs.reviewCorrection(context, item, ok),
      ),
      PrincipalApprovalSegment.kitchen => ApprovalKitchenProcurementSection(
        currentUserId: currentUserId,
        busy: busy,
        menus: state.menus,
        kitchenRequests: state.kitchenRequests,
        procurementRequests: state.procurementRequests,
        onReviewMenu: (item, ok) => ApprovalActionDialogs.reviewMenu(context, item, ok),
        onReviewKitchenRequest: (item, ok) => ApprovalActionDialogs.reviewKitchenReq(context, item, ok),
        onReviewProcurementRequest: (item, ok) => ApprovalActionDialogs.reviewProcurementReq(context, item, ok),
      ),
    };
  }
}
