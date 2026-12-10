import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_accordion.dart';
import '../../../../core/widgets/lucian_morph_bar_chart.dart';
import '../../../../core/widgets/lucian_period_control.dart';
import '../../domain/entities/principal_report_entities.dart';
import 'principal_kpi_widgets.dart';
import 'principal_report_detail_sheet.dart';

/// Báo cáo chất lượng lớp học (dùng cho cả Hiệu trưởng & Phó Hiệu trưởng) kết hợp **Lucian #047, #095, #044**.
class ReportsClassQualitySection extends StatelessWidget {
  const ReportsClassQualitySection({super.key, this.report});

  final ClassQualityReport? report;

  static String _formatMeanPercent(double value) {
    final rounded = value.roundToDouble();
    if ((value - rounded).abs() < 0.05) {
      return '${value.round()}%';
    }
    return '${value.toStringAsFixed(1)}%';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (report == null || report!.classes.isEmpty) {
      return PrincipalEmptyQueueCard(message: l10n.prinEmptyClassQuality);
    }
    final classes = report!.classes;
    final knownClasses = [
      for (final cls in classes)
        if (cls.resolvedAttendanceRate != null) cls,
    ];
    final double? avgRate = knownClasses.isEmpty
        ? null
        : knownClasses.fold<double>(0.0, (sum, c) => sum + c.resolvedAttendanceRate!) / knownClasses.length;
    final avgValueText = avgRate == null ? l10n.prinInsufficientDataShort : _formatMeanPercent(avgRate);
    final startDisplay = Formatters.dateKeyDisplay(report!.startDate);
    final endDisplay = Formatters.dateKeyDisplay(report!.endDate);
    final hasPartialMissingRates = knownClasses.length < classes.length;
    final includedDeltaText = hasPartialMissingRates
        ? l10n.prinClassesIncludedCount(knownClasses.length, classes.length)
        : l10n.prinCountClasses(classes.length);
    final attendanceCaption = hasPartialMissingRates
        ? l10n.prinAvgAttendanceBasisNote(knownClasses.length, classes.length, startDisplay, endDisplay)
        : l10n.prinAvgAttendanceCaption(startDisplay, endDisplay);

    final totalCare = classes.fold<int>(0, (sum, c) => sum + c.totalCareReports);
    final maxCare = classes.map((c) => c.totalCareReports).fold<int>(0, math.max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LucianPeriodControl(
          series: [
            LucianPeriodSeries(
              key: 'attendance',
              label: l10n.prinStatAttendanceRate,
              caption: attendanceCaption,
              valueText: avgValueText,
              deltaText: includedDeltaText,
              points: [for (final c in knownClasses) c.resolvedAttendanceRate! / 100.0],
            ),
            LucianPeriodSeries(
              key: 'care',
              label: l10n.prinCareLogSeriesLabel,
              caption: l10n.prinCareLogCaption,
              valueText: l10n.prinDaysCount(totalCare),
              deltaText: l10n.prinCountFlaggedNotes(classes.fold<int>(0, (s, c) => s + c.flaggedNotesCount)),
              points: [for (final c in classes) maxCare <= 0 ? 0.0 : (c.totalCareReports / maxCare)],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (knownClasses.isEmpty)
          AppNoticeBanner(tone: StatusTone.info, message: l10n.prinNoAttendanceRateBars)
        else
          LucianMorphBarChart(
            title: l10n.prinClassAttendanceChartTitle,
            summaryValueText: avgValueText,
            summaryDeltaText: hasPartialMissingRates ? includedDeltaText : null,
            bars: [
              for (final cls in knownClasses.take(7))
                LucianBarDatum(
                  shortLabel: cls.className.replaceFirst(l10n.prinClassPrefixStrip, ''),
                  fullLabel: cls.className,
                  value: cls.resolvedAttendanceRate!,
                  formattedValue: cls.attendanceRateLabel,
                  deltaText: l10n.prinCountChildren(cls.totalEnrolled),
                ),
            ],
          ),
        AppSectionHeader(title: l10n.prinClassQualityDetailHeader(classes.length), topPadding: AppSpacing.md),
        LucianAccordion(
          initialOpenIndex: 0,
          items: [
            for (final cls in classes)
              LucianAccordionItem(
                title: cls.className,
                subtitle: l10n.prinClassQualityRowSub(cls.totalEnrolled, cls.schoolDaysCount),
                trailingBadge: AppStatusChip(
                  label: cls.resolvedAttendanceRate == null ? l10n.prinInsufficientDataShort : cls.attendanceRateLabel,
                  tone: cls.resolvedAttendanceRate == null ? StatusTone.neutral : StatusTone.primary,
                  dense: true,
                ),
                body: Column(
                  children: [
                    PrincipalKeyValueRow(
                      label: l10n.prinPresentLateAbsentLabel,
                      value: '${cls.presentCount} / ${cls.lateCount} / ${cls.totalAbsent}',
                    ),
                    PrincipalKeyValueRow(
                      label: l10n.prinCareReportsRecordedLabel,
                      value: l10n.prinCareDaysAndFlags(cls.totalCareReports, cls.flaggedNotesCount),
                    ),
                    PrincipalKeyValueRow(
                      label: l10n.prinRespondParentTitle,
                      value: l10n.prinFeedbackTotalPending(cls.feedbackTotal, cls.feedbackPending),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Align(
                      alignment: Alignment.centerRight,
                      child: AppButton(
                        label: l10n.prinViewClassDetailBtn,
                        icon: Icons.visibility_outlined,
                        variant: AppButtonVariant.outlined,
                        expand: false,
                        onPressed: () => showPrincipalReportDetailSheet(
                          context,
                          title: l10n.prinClassQualitySheetTitle(cls.className),
                          subtitle: l10n.prinPeriodDateRange(
                            Formatters.dateKeyDisplay(report!.startDate),
                            Formatters.dateKeyDisplay(report!.endDate),
                          ),
                          badge: AppStatusChip(label: cls.attendanceRateLabel, tone: StatusTone.primary, dense: true),
                          rows: [
                            (l10n.prinFieldClassEnrollment, l10n.prinCountChildren(cls.totalEnrolled)),
                            (l10n.prinFieldAttendanceDays, l10n.prinDaysCount(cls.schoolDaysCount)),
                            (
                              l10n.prinPresentLateAbsentLabel,
                              '${cls.presentCount} / ${cls.lateCount} / ${cls.totalAbsent}',
                            ),
                            (l10n.prinCareReportsRecordedLabel, l10n.prinDaysCount(cls.totalCareReports)),
                            (l10n.prinFieldCareFlags, l10n.prinCountItems(cls.flaggedNotesCount)),
                            (
                              l10n.prinRespondParentTitle,
                              l10n.prinFeedbackTotalPending(cls.feedbackTotal, cls.feedbackPending),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Báo cáo vắng mặt học sinh (Phó Hiệu trưởng).
class ReportsAbsenceSection extends StatelessWidget {
  const ReportsAbsenceSection({super.key, this.report});

  final AbsenceReport? report;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (report == null) {
      return PrincipalEmptyQueueCard(message: l10n.prinEmptyAbsenceReport);
    }
    final sem = context.semantic;
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.prinAbsenceSummaryHeader, topPadding: AppSpacing.xs),
        HnStatStrip(
          items: [
            HnStatItem(label: l10n.prinUnexcusedShort, value: '${report!.totalAbsent}', accentColor: sem.danger),
            HnStatItem(label: l10n.prinExcusedShort, value: '${report!.totalPermitted}', accentColor: sem.warning),
            HnStatItem(label: l10n.statusLate, value: '${report!.totalLate}', accentColor: sem.info),
          ],
        ),
        AppSectionHeader(title: l10n.prinFrequentAbsencesHeader(report!.students.length), topPadding: AppSpacing.md),
        if (report!.students.isEmpty)
          PrincipalEmptyQueueCard(message: l10n.prinNoStudentAbsences)
        else
          HnGroupedCard(
            children: [
              for (final st in report!.students.take(25))
                HnGroupedRow(
                  title: '${st.studentName} · ${st.className}',
                  subtitle: l10n.prinStudentAbsenceRowSub(st.absent, st.permitted, st.late),
                  icon: Icons.event_busy_rounded,
                  tintContainer: wBg,
                  tintForeground: wFg,
                  trailing: AppStatusChip(
                    label: l10n.prinCountOccurrences(st.total),
                    tone: StatusTone.warning,
                    dense: true,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

/// Báo cáo suất ăn bán trú trong ngày (Phó Hiệu trưởng) kết hợp **Lucian #095**.
class ReportsDailyServingsSection extends StatelessWidget {
  const ReportsDailyServingsSection({super.key, this.report});

  final DailyServingsReport? report;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (report == null) {
      return PrincipalEmptyQueueCard(message: l10n.prinEmptyDailyServings);
    }
    final sem = context.semantic;
    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    final dateDisplay = Formatters.dateKeyDisplay(report!.dateKey);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.prinDailyServingsHeader(dateDisplay), topPadding: AppSpacing.xs),
        AppNoticeBanner(tone: StatusTone.info, message: l10n.prinDailyServingsBanner(dateDisplay)),
        const SizedBox(height: AppSpacing.sm),
        HnStatStrip(
          items: [
            HnStatItem(
              label: l10n.prinRecommendedServingsStat,
              value: '${report!.totalRecommendedServings}',
              accentColor: sem.success,
            ),
            HnStatItem(
              label: l10n.statusPresent,
              value: '${report!.totalPresent}/${report!.totalEnrolled}',
              accentColor: sem.info,
            ),
            HnStatItem(
              label: l10n.prinUnmarkedShort,
              value: '${report!.totalUnmarked}',
              accentColor: report!.totalUnmarked > 0 ? sem.warning : sem.success,
            ),
          ],
        ),
        if (report!.classBreakdown.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          LucianMorphBarChart(
            title: l10n.prinServingsByClassChartTitle,
            summaryValueText: l10n.prinCountServings(report!.totalRecommendedServings),
            bars: [
              for (final cls in report!.classBreakdown.take(7))
                LucianBarDatum(
                  shortLabel: cls.className.replaceFirst(l10n.prinClassPrefixStrip, ''),
                  fullLabel: cls.className,
                  value: cls.recommendedServings.toDouble(),
                  formattedValue: l10n.prinCountServings(cls.recommendedServings),
                  deltaText: l10n.prinRatioChildren(cls.present, cls.enrolled),
                ),
            ],
          ),
        ],
        AppSectionHeader(title: l10n.prinServingsBreakdownHeader, topPadding: AppSpacing.md),
        HnGroupedCard(
          children: [
            for (final cls in report!.classBreakdown)
              HnGroupedRow(
                title: cls.className,
                subtitle: l10n.prinClassServingRowSub(cls.present, cls.enrolled, cls.recommendedServings),
                icon: Icons.restaurant_menu_rounded,
                tintContainer: cls.attendanceComplete ? sBg : wBg,
                tintForeground: cls.attendanceComplete ? sFg : wFg,
                trailing: AppStatusChip(
                  label: cls.attendanceComplete ? l10n.prinAttendanceCompleteChip : l10n.prinIncompleteChip,
                  tone: cls.attendanceComplete ? StatusTone.success : StatusTone.warning,
                  dense: true,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
