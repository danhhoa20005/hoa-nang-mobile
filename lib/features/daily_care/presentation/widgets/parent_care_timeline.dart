import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../students/domain/entities/student.dart';
import '../bloc/parent_care_bloc.dart';
import 'care_content_card.dart';

/// Thanh chip lọc 7 ngày gần nhất / chọn ngày / "Tất cả".
class CareDateFilterStrip extends StatelessWidget {
  const CareDateFilterStrip({
    super.key,
    required this.selectedDateKey,
    required this.onSelected,
    required this.onPickDate,
  });

  final String? selectedDateKey;
  final ValueChanged<String?> onSelected;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = SchoolTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final recentDays = List.generate(7, (i) => today.subtract(Duration(days: i)));
    final recentKeys = recentDays.map(SchoolTime.dateKey).toSet();
    final customDate = selectedDateKey != null && !recentKeys.contains(selectedDateKey)
        ? SchoolTime.parseDateKey(selectedDateKey)
        : null;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
      child: Row(
        children: [
          AppFilterChip(
            label: l10n.dailyCareFilterAll,
            selected: selectedDateKey == null,
            onSelected: (_) => onSelected(null),
          ),
          const SizedBox(width: AppSpacing.xs),
          ActionChip(
            avatar: const Icon(Icons.calendar_today_outlined, size: AppSizes.iconSm),
            label: Text(customDate == null ? l10n.dailyCarePickDate : Formatters.date(customDate)),
            materialTapTargetSize: MaterialTapTargetSize.padded,
            onPressed: onPickDate,
          ),
          for (var i = 0; i < recentDays.length; i++) ...[
            const SizedBox(width: AppSpacing.xs),
            Builder(
              builder: (_) {
                final day = recentDays[i];
                final key = SchoolTime.dateKey(day);
                final label = switch (i) {
                  0 => l10n.commonToday,
                  1 => l10n.dailyCareYesterday,
                  _ => '${day.day.toString().padLeft(2, '0')}/${day.month.toString().padLeft(2, '0')}',
                };
                return AppFilterChip(
                  label: label,
                  selected: selectedDateKey == key,
                  onSelected: (v) => onSelected(v ? key : null),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

/// Timeline gộp sổ lớp + nhật ký riêng theo ngày, hiện lỗi từng nguồn độc lập.
class ParentCareTimeline extends StatelessWidget {
  const ParentCareTimeline({super.key, required this.child, required this.state});

  final StudentSummary child;
  final ParentCareState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final days = state.visibleDays;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      children: [
        if (state.lastUpdated != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: LastUpdatedLabel(time: state.lastUpdated),
          ),
        if (child.classroomId == null || child.classroomId!.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _NoticeBanner(message: l10n.dailyCareNoClass),
          ),
        if (state.classFailure != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _SourceErrorCard(
              title: l10n.dailyCareClassSourceError,
              failure: state.classFailure!,
              onRetry: () => context.read<ParentCareBloc>().add(const ParentCareRefreshed()),
            ),
          ),
        if (state.personalFailure != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _SourceErrorCard(
              title: l10n.dailyCarePersonalSourceError,
              failure: state.personalFailure!,
              onRetry: () => context.read<ParentCareBloc>().add(const ParentCareRefreshed()),
            ),
          ),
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
          for (final day in days) ...[
            _CareDayHeader(dateKey: day.dateKey, locale: locale),
            if (day.classReport != null) ...[
              CareContentCard(
                title: l10n.dailyCareClassReport,
                subtitle: day.classReport!.className,
                content: day.classReport!.content,
                tone: StatusTone.primary,
                headerIcon: Icons.groups_outlined,
                recordedByName: day.classReport!.recordedByName,
                sentAt: day.classReport!.sentAt,
                footer: day.privateNote == null ? null : CarePrivateNoteBox(note: day.privateNote!),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            if (day.personal != null) ...[
              CareContentCard(
                title: l10n.dailyCarePersonalReport,
                content: day.personal!.content,
                tone: StatusTone.info,
                headerIcon: Icons.child_care_outlined,
                recordedByName: day.personal!.recordedByName,
                sentAt: day.personal!.sentAt,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs),
          child: Text(
            l10n.dailyCareMediaNotice,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _CareDayHeader extends StatelessWidget {
  const _CareDayHeader({required this.dateKey, required this.locale});

  final String dateKey;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final date = SchoolTime.parseDateKey(dateKey);
    final label = date == null ? dateKey : '${Formatters.weekdayDate(date, locale)} (${Formatters.date(date)})';
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.xs),
      child: Semantics(header: true, child: Text(label, style: Theme.of(context).textTheme.titleSmall)),
    );
  }
}

class _SourceErrorCard extends StatelessWidget {
  const _SourceErrorCard({required this.title, required this.failure, required this.onRetry});

  final String title;
  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: context.semantic.dangerContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xxs),
          AppErrorState(failure: failure, compact: true, onRetry: onRetry),
        ],
      ),
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(color: semantic.infoContainer, borderRadius: AppRadius.input),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: AppSizes.iconSm, color: semantic.info),
          const SizedBox(width: AppSpacing.xs),
          Expanded(child: Text(message, style: Theme.of(context).textTheme.bodySmall)),
        ],
      ),
    );
  }
}
