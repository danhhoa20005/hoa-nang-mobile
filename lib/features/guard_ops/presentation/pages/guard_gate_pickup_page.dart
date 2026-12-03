import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../bloc/guard_gate_pickup_bloc.dart';
import '../widgets/guard_arrival_tab.dart';
import '../widgets/guard_pickup_roster_tab.dart';
import '../widgets/guard_qr_otp_tab.dart';

/// Tab 2 (`/guard/gate`) — **Cổng đón trẻ, QR & OTP**.
class GuardGatePickupPage extends StatelessWidget {
  const GuardGatePickupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<GuardGatePickupBloc>()..add(const GuardGateStarted()),
      child: const GuardGatePickupView(),
    );
  }
}

class GuardGatePickupView extends StatelessWidget {
  const GuardGatePickupView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return BlocListener<GuardGatePickupBloc, GuardGatePickupState>(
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
        body: BlocBuilder<GuardGatePickupBloc, GuardGatePickupState>(
          builder: (context, state) {
            return Column(
              children: [
                const HnManagementTopBar(title: 'Cổng đón trẻ & QR', showBrandLogo: false),
                Padding(
                  padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xs),
                  child: HnSegmentedTabs<GuardGateSegment>(
                    selected: state.segment,
                    onChanged: (seg) => context.read<GuardGatePickupBloc>().add(GuardGateSegmentChanged(seg)),
                    options: const [
                      HnSegmentOption(value: GuardGateSegment.classroomRoster, label: 'Đón trả lớp'),
                      HnSegmentOption(value: GuardGateSegment.gateArrival, label: 'Đến cổng'),
                      HnSegmentOption(value: GuardGateSegment.qrAndOtp, label: 'QR & OTP'),
                    ],
                  ),
                ),
                Expanded(
                  child: AsyncContent(
                    status: state.status,
                    failure: state.failure,
                    lastUpdated: state.lastUpdated,
                    onRetry: () => context.read<GuardGatePickupBloc>().add(const GuardGateStarted()),
                    onRefresh: () async {
                      final bloc = context.read<GuardGatePickupBloc>()..add(const GuardGateRefreshed());
                      await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                    },
                    builder: (_) => switch (state.segment) {
                      GuardGateSegment.classroomRoster => GuardPickupRosterTab(state: state),
                      GuardGateSegment.gateArrival => GuardArrivalTab(state: state),
                      GuardGateSegment.qrAndOtp => GuardQrOtpTab(state: state),
                    },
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
