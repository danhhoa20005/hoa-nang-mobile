import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_bell_button.dart';
import '../../../../core/widgets/lucian_rolling_metric.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import '../bloc/principal_dashboard_bloc.dart';
import '../widgets/internal_directive_sheet.dart';
import '../widgets/principal_dashboard_sections.dart';

/// Tab 1 (`/principal/home`) — Bảng điều khiển Tổng quan Ban Giám hiệu (Hiệu trưởng / Phó Hiệu trưởng).
class PrincipalHomePage extends StatelessWidget {
  const PrincipalHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PrincipalDashboardBloc>()..add(const PrincipalDashboardLoaded()),
      child: const PrincipalHomeView(),
    );
  }
}

/// Phần hiển thị chính tách khỏi DI để kiểm thử widget độc lập cho cả 2 chế độ `principal` & `vice_principal`.
class PrincipalHomeView extends StatelessWidget {
  const PrincipalHomeView({super.key});

  AuthUser? _readUser(BuildContext context) {
    try {
      return context.select<AuthBloc, AuthUser?>((b) => b.state.session?.user);
    } on ProviderNotFoundException {
      return null;
    }
  }

  Future<void> _confirmResolveEmergency(BuildContext context, String emergencyId) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Kết thúc chế độ khẩn cấp?',
      message: 'Xác nhận tình huống tại cổng trường đã an toàn để tắt cảnh báo khẩn cấp.',
      confirmLabel: 'Tiếp tục',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final note = await showAppReasonDialog(
      context,
      title: 'Kết quả xử lý tình huống khẩn cấp',
      label: 'Ghi chú kết quả xử lý *',
      confirmLabel: 'Xác nhận kết thúc',
    );
    if (note != null && note.trim().isNotEmpty && context.mounted) {
      context.read<PrincipalDashboardBloc>().add(EmergencyModeResolved(id: emergencyId, resolutionNote: note.trim()));
    }
  }

  int _pendingApprovalsCount(PrincipalDashboardState state, bool isVicePrincipal) {
    final counters = isVicePrincipal
        ? (state.summary?.academicCareApprovals ?? const <ApprovalCounterItem>[])
        : (state.summary?.executiveApprovals ?? const <ApprovalCounterItem>[]);
    if (counters.isNotEmpty) return counters.fold<int>(0, (sum, item) => sum + item.count);
    final work = state.workCounts;
    if (work != null) return isVicePrincipal ? work.totalVicePrincipal : work.totalExecutive;
    final hr = state.summary?.hr;
    if (hr == null) return 0;
    return hr.pendingLeaveCount + (isVicePrincipal ? 0 : (hr.payrollPendingCount ?? 0));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = _readUser(context);
    final hrInternalEnabled = isAnyTenantModuleEnabled(context, TenantModules.hrInternalAnyOf);
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<PrincipalDashboardBloc, PrincipalDashboardState>(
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
        final isVicePrincipal = (user?.isVicePrincipal ?? false) || (state.summary?.isVicePrincipalMode ?? false);
        final actorName = state.summary?.actorName.isNotEmpty == true
            ? state.summary!.actorName
            : (user?.displayName ?? 'Ban Giám hiệu');
        final pendingTotal = _pendingApprovalsCount(state, isVicePrincipal);
        final unreadAlerts = (state.alerts?.openSecurityIncidents ?? 0) + (state.alerts?.overdueItems.length ?? 0);
        final summary = state.summary;
        final headingSubtitle = isVicePrincipal
            ? 'Không gian Phó Hiệu trưởng — Chuyên môn & Bán trú'
            : '$actorName · ${summary?.campus.isNotEmpty == true ? summary!.campus : 'Hoa Nắng'}'
                  '${summary?.today.isNotEmpty == true ? ' · ${Formatters.dateKeyDisplay(summary!.today)}' : ''}';

        return Scaffold(
          body: Column(
            children: [
              HnManagementTopBar(
                actions: [
                  if (isTenantModuleEnabled(context, TenantModules.notifications))
                    LucianBellButton(
                      unreadCount: unreadAlerts,
                      tooltip: 'Thông báo hệ thống',
                      semanticLabel: 'Thông báo hệ thống',
                      onTap: () => context.push(NotificationsPaths.forRole(UserRole.principal)),
                    ),
                  if (hrInternalEnabled)
                    HnTopBarIconButton(
                      icon: Icons.campaign_outlined,
                      tooltip: 'Gửi chỉ đạo nội bộ',
                      onTap: () => showInternalDirectiveSheet(context, bloc: context.read<PrincipalDashboardBloc>()),
                    ),
                ],
              ),
              Expanded(
                child: AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  lastUpdated: state.lastUpdated,
                  onRetry: () => context.read<PrincipalDashboardBloc>().add(const PrincipalDashboardLoaded()),
                  onRefresh: () async {
                    final bloc = context.read<PrincipalDashboardBloc>()..add(const PrincipalDashboardRefreshed());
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
                            HnPageHeading(
                              eyebrow: isVicePrincipal
                                  ? 'BAN GIÁM ĐỐC · PHÓ HIỆU TRƯỞNG'
                                  : 'BAN GIÁM ĐỐC · HIỆU TRƯỞNG',
                              title: isVicePrincipal ? 'Chuyên môn & Bán trú' : 'Tổng quan điều hành',
                              subtitle: headingSubtitle,
                            ),
                            if (state.activeEmergency != null && state.activeEmergency!.isActive) ...[
                              EmergencyActiveBanner(
                                emergency: state.activeEmergency!,
                                busy: state.submitStatus == SubmitStatus.submitting,
                                onResolve: () => _confirmResolveEmergency(context, state.activeEmergency!.id),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                            ],
                            if (state.alerts != null) ...[
                              PrincipalUrgentRollingBanner(
                                alerts: state.alerts!,
                                isVicePrincipal: isVicePrincipal,
                                onOpenApprovals: () => context.go(AppPaths.principalApprovals),
                                onOpenOperations: () => context.go(AppPaths.principalOperations),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                            ],
                            if (summary != null) ...[
                              _buildHeroCard(context, summary, isVicePrincipal, isDark),
                              const SizedBox(height: AppSpacing.sm),
                              _buildStatStrip(context, summary, isVicePrincipal, pendingTotal),
                            ],
                            PrincipalApprovalsAndAlertsSection(
                              isVicePrincipal: isVicePrincipal,
                              summary: summary,
                              workCounts: state.workCounts,
                              alerts: state.alerts,
                              onOpenApprovals: () => context.go(AppPaths.principalApprovals),
                              onOpenOperations: () => context.go(AppPaths.principalOperations),
                            ),
                            const AppSectionHeader(title: 'Tác vụ điều hành nhanh', topPadding: AppSpacing.md),
                            PrincipalQuickActionsRow(
                              showInternalDirective: hrInternalEnabled,
                              pendingApprovalsCount: pendingTotal,
                              onOpenApprovals: () => context.go(AppPaths.principalApprovals),
                              onOpenOperations: () => context.go(AppPaths.principalOperations),
                              onOpenReports: () => context.go(AppPaths.principalReports),
                              onOpenTasks: () => context.push(StaffTasksPaths.forRole(UserRole.principal)),
                              onOpenClassAnnouncements: () => context.push(AnnouncementsPaths.principalList),
                              onOpenNotifications: () => context.push(NotificationsPaths.forRole(UserRole.principal)),
                              onSendDirective: () =>
                                  showInternalDirectiveSheet(context, bloc: context.read<PrincipalDashboardBloc>()),
                            ),
                            if (summary != null)
                              ExecutiveKpiOverviewSection(summary: summary, isVicePrincipal: isVicePrincipal),
                            if (isTenantModuleEnabled(context, TenantModules.timekeeping) ||
                                isTenantModuleEnabled(context, TenantModules.hr)) ...[
                              const AppSectionHeader(title: 'Tiện ích cá nhân', topPadding: AppSpacing.md),
                              HnGroupedCard(
                                children: [
                                  if (isTenantModuleEnabled(context, TenantModules.timekeeping))
                                    HnGroupedRow(
                                      title: 'Chấm công cá nhân',
                                      subtitle: 'Theo dõi lượt chấm công và bù công trong tháng',
                                      icon: Icons.fingerprint_rounded,
                                      showChevron: true,
                                      onTap: () =>
                                          context.push(StaffTimekeepingPaths.timekeepingFor(UserRole.principal)),
                                    ),
                                  if (isTenantModuleEnabled(context, TenantModules.hr)) ...[
                                    HnGroupedRow(
                                      title: 'Lịch phân công tuần',
                                      subtitle: 'Xem lịch công tác và ca trực đã phân công',
                                      icon: Icons.calendar_month_outlined,
                                      showChevron: true,
                                      onTap: () => context.push(StaffTimekeepingPaths.scheduleFor(UserRole.principal)),
                                    ),
                                    HnGroupedRow(
                                      title: 'Thông báo nội bộ',
                                      subtitle: 'Đọc bản tin và chỉ đạo nội bộ toàn trường',
                                      icon: Icons.campaign_outlined,
                                      showChevron: true,
                                      onTap: () =>
                                          context.push(StaffTimekeepingPaths.internalNoticesFor(UserRole.principal)),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                            if (state.lastUpdated != null) ...[
                              const SizedBox(height: AppSpacing.sm),
                              LastUpdatedLabel(time: state.lastUpdated),
                            ],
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

  Widget _buildHeroCard(BuildContext context, ExecutiveSummary summary, bool isVicePrincipal, bool isDark) {
    final st = summary.students;
    final boarding = summary.boarding;
    final headlineText = '${st.todayAttendanceRate}% · ${st.attendedToday}/${st.totalEnrolled} bé';
    final heroTitleColor = isDark ? const Color(0xFFECFDF3) : const Color(0xFF1D4F2B);

    return HnStatusHeroCard(
      tone: HnHeroTone.mint,
      eyebrow: isVicePrincipal ? 'CHUYÊN CẦN & BÁN TRÚ HÔM NAY' : 'VẬN HÀNH TOÀN TRƯỜNG HÔM NAY',
      headline: headlineText,
      headlineWidget: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: LucianRollingMetric(
          value: headlineText,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontSize: 22,
            height: 1.18,
            fontWeight: FontWeight.w800,
            color: heroTitleColor,
            letterSpacing: -0.45,
          ),
        ),
      ),
      subtitle: isVicePrincipal
          ? '${st.classesCompletedAttendance}/${st.totalClassrooms} lớp điểm danh xong · ${boarding.activeMenuName}'
          : 'Chờ đón: ${st.atSchoolWaitingPickup} bé · ${st.classesCompletedAttendance}/${st.totalClassrooms} lớp điểm danh xong',
      badge: AppStatusChip(dense: true, label: '${st.totalClassrooms} lớp', tone: StatusTone.success),
      mascotAsset: isVicePrincipal ? HoaNangKitAssets.mascotReading : HoaNangKitAssets.mascotCelebrate,
    );
  }

  Widget _buildStatStrip(BuildContext context, ExecutiveSummary summary, bool isVicePrincipal, int pendingTotal) {
    final sem = context.semantic;
    final st = summary.students;
    final fin = summary.finance;
    final boarding = summary.boarding;

    return HnStatStrip(
      items: [
        HnStatItem(label: 'Chuyên cần', value: '${st.todayAttendanceRate}%', accentColor: sem.success),
        HnStatItem(
          label: 'Chờ duyệt',
          value: '$pendingTotal',
          accentColor: pendingTotal > 0 ? sem.warning : sem.info,
          onTap: () => context.go(AppPaths.principalApprovals),
        ),
        if (!isVicePrincipal && fin != null)
          HnStatItem(
            label: 'Thực thu',
            value: '${fin.collectionRate}%',
            accentColor: Theme.of(context).colorScheme.primary,
            onTap: () => context.go(AppPaths.principalReports),
          )
        else
          HnStatItem(
            label: 'Suất ăn',
            value: '${boarding.cookedMealsToday}/${boarding.plannedMealsToday}',
            accentColor: sem.info,
          ),
      ],
    );
  }
}
