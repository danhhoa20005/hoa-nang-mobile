import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../domain/entities/care_entities.dart';
import '../bloc/parent_care_bloc.dart';
import '../widgets/parent_care_timeline.dart';

/// Tab Sổ bé (`/parent/care`, P02): [HnPageHeading], thẻ chọn bé, thanh đo mức cập nhật (**Lucian #472**),
/// thẻ nhật ký nhóm trắng ([HnGroupedCard]) và cảnh báo sức khỏe/lưu ý riêng (**Lucian #072**).
class ParentCareBookPage extends StatelessWidget {
  const ParentCareBookPage({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => sl<ParentCareBloc>(), child: const ParentCareBookView());
}

/// Nội dung trang Sổ bé (tách riêng để dễ kiểm thử với MockBloc).
class ParentCareBookView extends StatefulWidget {
  const ParentCareBookView({super.key});

  @override
  State<ParentCareBookView> createState() => _ParentCareBookViewState();
}

class _ParentCareBookViewState extends State<ParentCareBookView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncChild(context.read<ChildSelectorBloc>().state.selected);
    });
  }

  void _syncChild(StudentSummary? child) {
    if (child == null) return;
    context.read<ParentCareBloc>().add(ParentCareStudentChanged(studentId: child.id, classroomId: child.classroomId));
  }

  Future<void> _refresh() async {
    final bloc = context.read<ParentCareBloc>()..add(const ParentCareRefreshed());
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  Future<void> _pickDate(String? currentKey) async {
    final t = SchoolTime.now();
    final picked = await pickAppDate(
      context,
      initial: SchoolTime.parseDateKey(currentKey) ?? DateTime(t.year, t.month, t.day),
      first: DateTime(t.year - 1),
      last: DateTime(t.year, t.month, t.day),
    );
    if (picked != null && mounted) {
      context.read<ParentCareBloc>().add(ParentCareFilterChanged(SchoolTime.dateKey(picked)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    return MultiBlocListener(
      listeners: [
        BlocListener<ChildSelectorBloc, ChildSelectorState>(
          listenWhen: (a, b) => a.selectedId != b.selectedId || a.selected?.classroomId != b.selected?.classroomId,
          listener: (_, s) => _syncChild(s.selected),
        ),
        BlocListener<ParentCareBloc, ParentCareState>(
          listenWhen: (a, b) =>
              a.status == LoadStatus.refreshing && b.status == LoadStatus.success && b.failure != null,
          listener: (ctx, s) =>
              ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(failureMessage(ctx.l10n, s.failure!)))),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.dailyCareParentTitle)),
        body: BlocBuilder<ChildSelectorBloc, ChildSelectorState>(
          builder: (context, childState) {
            final child = childState.selected;
            if (childState.status == LoadStatus.loading && child == null) {
              return const Padding(padding: AppSpacing.page, child: AppSkeleton());
            }
            if (childState.status == LoadStatus.failure && child == null && childState.failure != null) {
              return AppErrorState(
                failure: childState.failure!,
                onRetry: () => context.read<ChildSelectorBloc>().add(const ChildSelectorRefreshed()),
              );
            }
            if (child == null) {
              return AppEmptyState(title: l10n.dailyCareNoChildSelected, icon: Icons.child_care_outlined);
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xs),
                  child: HnContextSelectorCard(
                    leading: AppAvatar(name: child.fullName, size: 38),
                    title: child.fullName,
                    subtitle: child.className.isNotEmpty ? child.className : null,
                    semanticLabel: childState.hasMultiple ? l10n.studentsSwitchChild : child.fullName,
                    onTap: childState.hasMultiple ? () => showChildPicker(context) : null,
                  ),
                ),
                BlocSelector<ParentCareBloc, ParentCareState, String?>(
                  selector: (s) => s.filterDateKey,
                  builder: (ctx, key) => CareDateFilterStrip(
                    selectedDateKey: key,
                    onSelected: (k) => ctx.read<ParentCareBloc>().add(ParentCareFilterChanged(k)),
                    onPickDate: () => _pickDate(key),
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: BlocBuilder<ParentCareBloc, ParentCareState>(
                    builder: (context, state) => AsyncContent(
                      status: state.status,
                      failure: state.failure,
                      onRetry: () => context.read<ParentCareBloc>().add(const ParentCareRefreshed()),
                      onRefresh: _refresh,
                      emptyTitle: l10n.dailyCareEmptyTitle,
                      emptyMessage: l10n.dailyCareEmptyMessage,
                      emptyIcon: Icons.menu_book_outlined,
                      emptyIllustrationAsset: AppAssets.illustrationEmptyCare,
                      lastUpdated: state.lastUpdated,
                      builder: (_) => _CareBookList(child: child, state: state),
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

class _CareBookList extends StatelessWidget {
  const _CareBookList({required this.child, required this.state});

  final StudentSummary child;
  final ParentCareState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final days = state.visibleDays;
    void retry() => context.read<ParentCareBloc>().add(const ParentCareRefreshed());

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.lastUpdated != null) ...[
            LastUpdatedLabel(time: state.lastUpdated),
            const SizedBox(height: AppSpacing.xs),
          ],
          if (child.classroomId == null || child.classroomId!.isEmpty) ...[
            LucianInlineAlert(
              title: l10n.dailyCareParentTitle,
              message: l10n.dailyCareNoClass,
              tone: LucianAlertTone.info,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          for (final err in [
            if (state.classFailure != null) (l10n.dailyCareClassSourceError, state.classFailure!),
            if (state.personalFailure != null) (l10n.dailyCarePersonalSourceError, state.personalFailure!),
          ]) ...[
            LucianInlineAlert(
              title: err.$1,
              message: failureMessage(l10n, err.$2),
              tone: LucianAlertTone.danger,
              action: TextButton(onPressed: retry, child: Text(l10n.commonRetry)),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (days.isNotEmpty) ...[_buildMeter(context, days.first), const SizedBox(height: AppSpacing.md)],
          if (days.isEmpty && state.filterDateKey != null)
            AppEmptyState(
              title: l10n.dailyCareEmptyFiltered,
              icon: Icons.event_busy_outlined,
              action: AppButton(
                label: l10n.dailyCareClearFilter,
                variant: AppButtonVariant.tonal,
                expand: false,
                onPressed: () => context.read<ParentCareBloc>().add(const ParentCareFilterChanged(null)),
              ),
            )
          else
            for (final day in days) ...[_buildDay(context, day, locale), const SizedBox(height: AppSpacing.sm)],
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              l10n.dailyCareMediaNotice,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeter(BuildContext context, CareDay day) {
    final l10n = context.l10n;
    final act = context.activityColors;
    final c = day.classReport?.content;
    final p = day.personal?.content;
    bool ok(String? a, String? b) => (a?.trim().isNotEmpty ?? false) || (b?.trim().isNotEmpty ?? false);
    final entries = [
      (l10n.dailyCareMeals, ok(c?.meals, p?.meals), act.meal.foreground),
      (l10n.dailyCareSleep, ok(c?.sleep, p?.sleep), act.sleep.foreground),
      (l10n.dailyCareActivities, ok(c?.activities, p?.activities), act.learning.foreground),
      (l10n.dailyCareHealth, ok(c?.health, p?.health), act.care.foreground),
    ];
    final done = entries.where((e) => e.$2).length;
    return LucianSegmentedMeter(
      title: l10n.dailyCareTodayProgressTitle,
      summaryText: l10n.dailyCareSectionsFraction(done),
      segments: [
        for (final (label, has, color) in entries)
          if (has) LucianMeterSegment(label: label, value: 1, valueText: l10n.commonRecordedShort, color: color),
        if (done < 4)
          LucianMeterSegment(
            label: l10n.dailyCareNotRecorded,
            value: (4 - done).toDouble(),
            valueText: l10n.dailyCareSectionsRemaining(4 - done),
            color: Theme.of(context).colorScheme.outlineVariant,
            isRemainder: true,
          ),
      ],
    );
  }

  Widget _buildDay(BuildContext context, CareDay day, String locale) {
    final l = context.l10n;
    final date = SchoolTime.parseDateKey(day.dateKey);
    final header = date == null ? day.dateKey : '${Formatters.weekdayDate(date, locale)} · ${date.year}';
    final cls = day.classReport;
    final per = day.personal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.xs),
          child: Semantics(header: true, child: Text(header, style: Theme.of(context).textTheme.titleSmall)),
        ),
        if (cls != null) ...[
          _reportCard(
            context,
            l.dailyCareClassReport,
            cls.content,
            cls.recordedByName,
            cls.sentAt,
            locale,
            cls.className,
          ),
          if (day.privateNote != null) ...[
            const SizedBox(height: AppSpacing.xs),
            LucianInlineAlert(
              title: l.dailyCarePrivateNote,
              message: day.privateNote!.note,
              tone: LucianAlertTone.info,
              icon: Icons.favorite_outline_rounded,
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
        ],
        if (per != null)
          _reportCard(context, l.dailyCarePersonalReport, per.content, per.recordedByName, per.sentAt, locale),
      ],
    );
  }

  Widget _reportCard(
    BuildContext context,
    String title,
    CareContent content,
    String recordedBy,
    DateTime? sentAt,
    String locale, [
    String badge = '',
  ]) {
    final l = context.l10n;
    final act = context.activityColors;
    final meta = [
      if (recordedBy.isNotEmpty) l.dailyCareRecordedBy(recordedBy),
      if (sentAt != null) l.dailyCareSentAt(Formatters.time(sentAt, locale)),
    ];
    final rows = [
      (l.dailyCareMeals, content.meals, AppAssets.careMeal, Icons.restaurant_rounded, act.meal),
      (l.dailyCareSleep, content.sleep, AppAssets.careSleep, Icons.bedtime_rounded, act.sleep),
      (l.dailyCareActivities, content.activities, AppAssets.careActivity, Icons.palette_rounded, act.learning),
      (l.dailyCareHealth, content.health, AppAssets.careHealth, Icons.health_and_safety_rounded, act.care),
    ];

    return HnGroupedCard(
      children: [
        HnGroupedRow(
          title: title,
          subtitle: meta.isNotEmpty ? meta.join(' · ') : null,
          trailing: badge.isNotEmpty ? AppStatusChip(label: badge, tone: StatusTone.primary, dense: true) : null,
        ),
        for (final (label, val, asset, icon, tone) in rows)
          if (val.trim().isNotEmpty)
            HnGroupedRow(
              title: label,
              subtitle: val.trim(),
              imageAsset: asset,
              icon: icon,
              tintContainer: tone.container,
              tintForeground: tone.foreground,
            ),
      ],
    );
  }
}
