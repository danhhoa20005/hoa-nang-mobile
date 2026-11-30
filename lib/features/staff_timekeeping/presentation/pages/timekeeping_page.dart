import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/async_content.dart';
import '../bloc/my_timekeeping_bloc.dart';
import '../widgets/correction_request_sheet.dart';
import '../widgets/timekeeping_lists.dart';

/// Màn hình chấm công cá nhân giáo viên (`/teacher/timekeeping`).
class TimekeepingPage extends StatelessWidget {
  const TimekeepingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MyTimekeepingBloc>()..add(const MyTimekeepingLoaded()),
      child: const TimekeepingView(),
    );
  }
}

/// Nội dung chấm công cá nhân (tách riêng cho widget test).
class TimekeepingView extends StatefulWidget {
  const TimekeepingView({super.key});

  @override
  State<TimekeepingView> createState() => _TimekeepingViewState();
}

class _TimekeepingViewState extends State<TimekeepingView> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<MyTimekeepingBloc, MyTimekeepingState>(
      listenWhen: (a, b) =>
          (b.failure != null && b.status == LoadStatus.success && a.failure != b.failure) ||
          a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.timekeepingCorrectionSubmitted)));
          setState(() => _tab = 1);
        } else if (state.submitStatus == SubmitStatus.failure && state.submitFailure != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.submitFailure!))));
        } else if (state.failure != null && state.status == LoadStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!))));
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.timekeepingTitle)),
        floatingActionButton: BlocSelector<MyTimekeepingBloc, MyTimekeepingState, bool>(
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
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
                child: SegmentedButton<int>(
                  segments: [
                    ButtonSegment<int>(value: 0, label: Text(l10n.timekeepingRecordsTab)),
                    ButtonSegment<int>(value: 1, label: Text(l10n.timekeepingCorrectionsTab)),
                  ],
                  selected: {_tab},
                  onSelectionChanged: (v) {
                    if (v.isNotEmpty) setState(() => _tab = v.first);
                  },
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
                      builder: (context) => _tab == 0
                          ? TimekeepingRecordsList(records: state.data.records, lastUpdated: state.lastUpdated)
                          : TimekeepingCorrectionsList(
                              corrections: state.data.corrections,
                              lastUpdated: state.lastUpdated,
                            ),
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
