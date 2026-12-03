import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../bloc/hr_staffing_bloc.dart';
import '../widgets/hr_classroom_staffing_tab.dart';
import '../widgets/hr_shared_widgets.dart';
import '../widgets/hr_shifts_replacements_tab.dart';
import '../widgets/hr_student_transfer_tab.dart';

/// Tab 2 (`/hr/staffing`) — Phân công giáo viên, ca trực/dạy thay & chuyển lớp học sinh.
class HrStaffingPage extends StatelessWidget {
  const HrStaffingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HrStaffingBloc>()..add(const HrStaffingStarted()),
      child: const HrStaffingView(),
    );
  }
}

/// Nội dung màn Tab 2 Phân công & Chuyển lớp (tách riêng để thuận tiện widget test).
class HrStaffingView extends StatelessWidget {
  const HrStaffingView({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrStaffingBloc>();

    return BlocListener<HrStaffingBloc, HrStaffingState>(
      listenWhen: (prev, curr) => prev.actionMessage != curr.actionMessage || prev.actionFailure != curr.actionFailure,
      listener: (context, state) {
        if (state.actionMessage != null || state.actionFailure != null) {
          showHrFeedbackToast(context, message: state.actionMessage, failure: state.actionFailure);
          bloc.add(const HrStaffingFeedbackCleared());
        }
      },
      child: Scaffold(
        body: Column(
          children: [
            const HnManagementTopBar(title: 'Phân công & Chuyển lớp', showBrandLogo: false),
            Expanded(
              child: BlocBuilder<HrStaffingBloc, HrStaffingState>(
                builder: (context, state) {
                  return AsyncContent(
                    status: state.status,
                    failure: state.failure,
                    onRetry: () => bloc.add(HrStaffingStarted(date: state.date)),
                    onRefresh: () async {
                      bloc.add(const HrStaffingRefreshed());
                      await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                    },
                    builder: (context) => _StaffingBody(state: state),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StaffingBody extends StatelessWidget {
  const _StaffingBody({required this.state});

  final HrStaffingState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrStaffingBloc>();
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xxs, gutter, AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const HnPageHeading(
                eyebrow: 'NHÂN SỰ · PHÂN CÔNG',
                title: 'Điều phối Phân công & Lớp học',
                subtitle: 'Gán GV chủ nhiệm, chia ca trực bếp/bảo vệ, dạy thay và chuyển lớp học sinh an toàn.',
              ),
              HnSegmentedTabs<HrStaffingSegment>(
                selected: state.segment,
                onChanged: (seg) => bloc.add(HrStaffingSegmentChanged(seg)),
                options: const [
                  HnSegmentOption(value: HrStaffingSegment.classrooms, label: 'Lớp & GV', icon: Icons.school_outlined),
                  HnSegmentOption(value: HrStaffingSegment.shifts, label: 'Ca & Thay', icon: Icons.schedule_outlined),
                  HnSegmentOption(
                    value: HrStaffingSegment.transfers,
                    label: 'Chuyển lớp',
                    icon: Icons.compare_arrows_rounded,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              switch (state.segment) {
                HrStaffingSegment.classrooms => HrClassroomStaffingTab(state: state),
                HrStaffingSegment.shifts => HrShiftsReplacementsTab(state: state),
                HrStaffingSegment.transfers => HrStudentTransferTab(state: state),
              },
            ],
          ),
        ),
      ),
    );
  }
}
