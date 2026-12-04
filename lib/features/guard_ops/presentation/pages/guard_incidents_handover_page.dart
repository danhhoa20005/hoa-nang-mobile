import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/guard_safety_bloc.dart';
import '../widgets/guard_emergency_banner.dart';
import '../widgets/guard_gate_log_sheet.dart';
import '../widgets/guard_handovers_tab.dart';
import '../widgets/guard_incidents_tab.dart';
import '../widgets/guard_safety_sheets.dart';
import '../widgets/guard_security_access_gate.dart';

/// Tab 4 (`/guard/safety`) — **Sự cố an ninh, Bàn giao ca & Chế độ khẩn cấp**.
class GuardIncidentsHandoverPage extends StatelessWidget {
  const GuardIncidentsHandoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (isNonSecuritySupportStaffOf(context)) {
      return const GuardSecurityLockedScaffold(
        title: 'Sự cố & Bàn giao ca',
        featureDescription: 'sự cố an ninh, bàn giao ca và kích hoạt khẩn cấp',
      );
    }
    final userId = _readUserId(context);
    return BlocProvider(
      create: (_) => sl<GuardSafetyBloc>()..add(const GuardSafetyLoaded()),
      child: GuardIncidentsHandoverView(currentUserId: userId),
    );
  }

  static String _readUserId(BuildContext context) {
    try {
      return context.select<AuthBloc, String>((b) => b.state.session?.user.id ?? '');
    } on ProviderNotFoundException {
      return '';
    }
  }
}

class GuardIncidentsHandoverView extends StatelessWidget {
  const GuardIncidentsHandoverView({super.key, this.currentUserId = ''});

  final String currentUserId;

  @override
  Widget build(BuildContext context) {
    if (isNonSecuritySupportStaffOf(context)) {
      return const GuardSecurityLockedScaffold(
        title: 'Sự cố & Bàn giao ca',
        featureDescription: 'sự cố an ninh, bàn giao ca và kích hoạt khẩn cấp',
      );
    }
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return BlocListener<GuardSafetyBloc, GuardSafetyState>(
      listenWhen: (a, b) => a.submitStatus != b.submitStatus,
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
      child: Scaffold(
        body: BlocBuilder<GuardSafetyBloc, GuardSafetyState>(
          builder: (context, state) {
            return Column(
              children: [
                HnManagementTopBar(
                  title: 'Sự cố & Bàn giao ca',
                  showBrandLogo: false,
                  actions: [
                    HnTopBarIconButton(
                      icon: Icons.history_rounded,
                      tooltip: 'Nhật ký cổng',
                      semanticLabel: 'Nhật ký cổng',
                      onTap: () => showGuardGateLogSheet(context, initialDateKey: state.dateKey),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xs),
                  child: HnSegmentedTabs<GuardSafetySegment>(
                    selected: state.segment,
                    onChanged: (seg) => context.read<GuardSafetyBloc>().add(GuardSafetySegmentChanged(seg)),
                    options: const [
                      HnSegmentOption(value: GuardSafetySegment.incidents, label: 'Sự cố an ninh'),
                      HnSegmentOption(value: GuardSafetySegment.handovers, label: 'Bàn giao ca'),
                    ],
                  ),
                ),
                Expanded(
                  child: AsyncContent(
                    status: state.status,
                    failure: state.failure,
                    lastUpdated: state.lastUpdated,
                    showLastUpdated: true,
                    onRetry: () => context.read<GuardSafetyBloc>().add(const GuardSafetyLoaded()),
                    onRefresh: () async {
                      final bloc = context.read<GuardSafetyBloc>()..add(const GuardSafetyRefreshed());
                      await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                    },
                    builder: (_) => Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xl),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (state.activeEmergency != null && state.activeEmergency!.isActive)
                                GuardEmergencyBanner(emergency: state.activeEmergency!)
                              else
                                _EmergencyPanicCard(
                                  busy: state.isSubmitting,
                                  onActivate: () =>
                                      showGuardEmergencyActivateSheet(context, bloc: context.read<GuardSafetyBloc>()),
                                ),
                              const SizedBox(height: AppSpacing.md),
                              if (state.segment == GuardSafetySegment.incidents)
                                GuardIncidentsTab(state: state)
                              else
                                GuardHandoversTab(state: state, currentUserId: currentUserId),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EmergencyPanicCard extends StatelessWidget {
  const _EmergencyPanicCard({required this.busy, required this.onActivate});

  final bool busy;
  final VoidCallback onActivate;

  @override
  Widget build(BuildContext context) {
    return LucianInlineAlert(
      tone: LucianAlertTone.danger,
      icon: Icons.emergency_rounded,
      title: 'Chế độ xử lý khẩn cấp',
      message:
          '$kGuardOnSiteEmergencyNotice\n'
          'Phát cảnh báo khẩn cấp tức thời tới Ban Giám hiệu, giáo viên và tổ bảo vệ khi xảy ra nguy cơ an ninh, cháy nổ hoặc y tế.',
      action: AppButton(
        label: 'Kích hoạt chế độ khẩn cấp',
        icon: Icons.warning_amber_rounded,
        variant: AppButtonVariant.danger,
        loading: busy,
        onPressed: busy ? null : onActivate,
      ),
    );
  }
}
