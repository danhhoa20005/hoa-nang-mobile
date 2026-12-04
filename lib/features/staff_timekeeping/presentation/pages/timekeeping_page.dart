import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/my_timekeeping_bloc.dart';
import '../widgets/correction_request_sheet.dart';
import '../widgets/timekeeping_lists.dart';

/// Màn hình chấm công cá nhân nhân sự (`/<role>/timekeeping`).
///
/// SECURITY: Backend (`schoolTimekeepingRoutes.js:76`) chặn vai trò `guard` tạo
/// đơn bổ sung chấm công (403) — ẩn FAB tạo đơn với `guard`.
class TimekeepingPage extends StatelessWidget {
  const TimekeepingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final role = context.select<AuthBloc, UserRole>((b) => b.state.role ?? UserRole.unsupported);
    return BlocProvider(
      create: (_) => sl<MyTimekeepingBloc>()..add(const MyTimekeepingLoaded()),
      child: TimekeepingView(canSubmitCorrection: role.canSubmitTimekeepingCorrection),
    );
  }
}

/// Nội dung chấm công cá nhân (tách riêng cho widget test).
class TimekeepingView extends StatefulWidget {
  const TimekeepingView({super.key, this.canSubmitCorrection = true});

  final bool canSubmitCorrection;

  @override
  State<TimekeepingView> createState() => _TimekeepingViewState();
}

class _TimekeepingViewState extends State<TimekeepingView> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<MyTimekeepingBloc, MyTimekeepingState>(
          listenWhen: (a, b) => a.submitStatus != b.submitStatus,
          listener: (context, state) {
            if (state.submitStatus == SubmitStatus.success) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.timekeepingCorrectionSubmitted)));
              setState(() => _tab = 1);
            } else if (state.submitStatus == SubmitStatus.failure && state.submitFailure != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.submitFailure!))));
            }
          },
        ),
        BlocListener<MyTimekeepingBloc, MyTimekeepingState>(
          listenWhen: (a, b) => b.failure != null && b.status == LoadStatus.success && a.failure != b.failure,
          listener: (context, state) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!))));
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.timekeepingTitle)),
        floatingActionButton: widget.canSubmitCorrection
            ? BlocSelector<MyTimekeepingBloc, MyTimekeepingState, bool>(
                selector: (s) => s.submitStatus == SubmitStatus.submitting,
                builder: (context, busy) {
                  return FloatingActionButton.extended(
                    onPressed: busy ? null : () => _openSheet(context),
                    icon: busy
                        ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.edit_calendar_outlined),
                    label: Text(l10n.timekeepingAddCorrection),
                  );
                },
              )
            : null,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
                child: HnSegmentedTabs<int>(
                  options: [
                    HnSegmentOption<int>(value: 0, label: l10n.timekeepingRecordsTab),
                    HnSegmentOption<int>(value: 1, label: l10n.timekeepingCorrectionsTab),
                  ],
                  selected: _tab,
                  onChanged: (next) => setState(() => _tab = next),
                ),
              ),
              Expanded(
                child: BlocBuilder<MyTimekeepingBloc, MyTimekeepingState>(
                  builder: (context, state) {
                    return AsyncContent(
                      status: state.status,
                      failure: state.failure,
                      lastUpdated: state.lastUpdated,
                      emptyTitle: _tab == 0 ? l10n.timekeepingEmptyRecords : l10n.timekeepingEmptyCorrections,
                      emptyIcon: Icons.access_time_outlined,
                      onRetry: () => context.read<MyTimekeepingBloc>().add(const MyTimekeepingLoaded()),
                      onRefresh: () async {
                        final bloc = context.read<MyTimekeepingBloc>()..add(const MyTimekeepingRefreshed());
                        await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                      },
                      builder: (context) {
                        final reduced = MediaQuery.disableAnimationsOf(context);
                        return AnimatedSwitcher(
                          duration: reduced ? Duration.zero : const Duration(milliseconds: 320),
                          switchInCurve: const Cubic(0.34, 1.22, 0.5, 1.0),
                          switchOutCurve: const Cubic(0.2, 0.8, 0.2, 1.0),
                          child: _tab == 0
                              ? TimekeepingRecordsList(
                                  key: const ValueKey('tk-records'),
                                  records: state.data.records,
                                  lastUpdated: state.lastUpdated,
                                )
                              : TimekeepingCorrectionsList(
                                  key: const ValueKey('tk-corrections'),
                                  corrections: state.data.corrections,
                                  lastUpdated: state.lastUpdated,
                                ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openSheet(BuildContext context) async {
    final bloc = context.read<MyTimekeepingBloc>();
    await showCorrectionRequestSheet(context, bloc: bloc);
  }
}
