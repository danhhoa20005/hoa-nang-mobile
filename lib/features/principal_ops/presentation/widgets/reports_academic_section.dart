import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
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

  double _parseRate(String label) {
    final cleaned = label.replaceAll(RegExp(r'[^0-9.]'), '');
    return (double.tryParse(cleaned) ?? 0).clamp(0, 100);
  }

  @override
  Widget build(BuildContext context) {
    if (report == null || report!.classes.isEmpty) {
      return const PrincipalEmptyQueueCard(message: 'Chưa có dữ liệu chất lượng lớp học trong kỳ.');
    }
    final classes = report!.classes;
    final avgRate =
        classes.map((c) => _parseRate(c.attendanceRateLabel)).fold<double>(0, (a, b) => a + b) / classes.length;
    final totalCare = classes.fold<int>(0, (sum, c) => sum + c.totalCareReports);
    final maxCare = math.max(1, classes.map((c) => c.totalCareReports).fold<int>(0, math.max));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LucianPeriodControl(
          series: [
            LucianPeriodSeries(
              key: 'attendance',
              label: 'Chuyên cần',
              caption:
                  'Tỷ lệ đi học TB (${Formatters.dateKeyDisplay(report!.startDate)} – ${Formatters.dateKeyDisplay(report!.endDate)})',
              valueText: '${avgRate.round()}%',
              deltaText: '${classes.length} lớp',
              points: classes.map((c) => (_parseRate(c.attendanceRateLabel) / 100).clamp(0.08, 1.0)).toList(),
            ),
            LucianPeriodSeries(
              key: 'care',
              label: 'Sổ chăm sóc',
              caption: 'Tổng nhật ký chăm sóc đã ghi nhận',
              valueText: '$totalCare ngày',
              deltaText: '${classes.fold<int>(0, (s, c) => s + c.flaggedNotesCount)} lưu ý',
              points: classes.map((c) => (c.totalCareReports / maxCare).clamp(0.08, 1.0)).toList(),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        LucianMorphBarChart(
          title: 'So sánh chuyên cần từng lớp',
          summaryValueText: '${avgRate.round()}%',
          bars: [
            for (final cls in classes.take(7))
              LucianBarDatum(
                shortLabel: cls.className.replaceFirst('Lớp ', ''),
                fullLabel: cls.className,
                value: _parseRate(cls.attendanceRateLabel),
                formattedValue: cls.attendanceRateLabel,
                deltaText: '${cls.totalEnrolled} bé',
              ),
          ],
        ),
        AppSectionHeader(title: 'Chi tiết chất lượng theo lớp (${classes.length})', topPadding: AppSpacing.md),
        LucianAccordion(
          initialOpenIndex: 0,
          items: [
            for (final cls in classes)
              LucianAccordionItem(
                title: cls.className,
                subtitle: 'Sĩ số: ${cls.totalEnrolled} bé · ${cls.schoolDaysCount} ngày điểm danh',
                trailingBadge: AppStatusChip(label: cls.attendanceRateLabel, tone: StatusTone.primary, dense: true),
                body: Column(
                  children: [
                    PrincipalKeyValueRow(
                      label: 'Có mặt / Đi muộn / Vắng',
                      value: '${cls.presentCount} / ${cls.lateCount} / ${cls.totalAbsent}',
                    ),
                    PrincipalKeyValueRow(
                      label: 'Sổ chăm sóc đã ghi',
                      value: '${cls.totalCareReports} ngày (${cls.flaggedNotesCount} lưu ý)',
                    ),
                    PrincipalKeyValueRow(
                      label: 'Phản hồi phụ huynh',
                      value: '${cls.feedbackTotal} (${cls.feedbackPending} chờ xử lý)',
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Align(
                      alignment: Alignment.centerRight,
                      child: AppButton(
                        label: 'Xem chi tiết lớp',
                        icon: Icons.visibility_outlined,
                        variant: AppButtonVariant.outlined,
                        expand: false,
                        onPressed: () => showPrincipalReportDetailSheet(
                          context,
                          title: 'Chất lượng lớp ${cls.className}',
                          subtitle:
                              'Kỳ ${Formatters.dateKeyDisplay(report!.startDate)} – ${Formatters.dateKeyDisplay(report!.endDate)}',
                          badge: AppStatusChip(label: cls.attendanceRateLabel, tone: StatusTone.primary, dense: true),
                          rows: [
                            ('Sĩ số lớp', '${cls.totalEnrolled} bé'),
                            ('Số ngày điểm danh', '${cls.schoolDaysCount} ngày'),
                            ('Có mặt / Đi muộn / Vắng', '${cls.presentCount} / ${cls.lateCount} / ${cls.totalAbsent}'),
                            ('Sổ chăm sóc đã ghi', '${cls.totalCareReports} ngày'),
                            ('Lưu ý chăm sóc', '${cls.flaggedNotesCount} mục'),
                            ('Phản hồi phụ huynh', '${cls.feedbackTotal} (${cls.feedbackPending} chờ xử lý)'),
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
    if (report == null) {
      return const PrincipalEmptyQueueCard(message: 'Chưa có dữ liệu báo cáo vắng mặt học sinh.');
    }
    final sem = context.semantic;
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionHeader(title: 'Tổng hợp vắng mặt & đi muộn', topPadding: AppSpacing.xs),
        HnStatStrip(
          items: [
            HnStatItem(label: 'Không phép', value: '${report!.totalAbsent}', accentColor: sem.danger),
            HnStatItem(label: 'Có phép', value: '${report!.totalPermitted}', accentColor: sem.warning),
            HnStatItem(label: 'Đi muộn', value: '${report!.totalLate}', accentColor: sem.info),
          ],
        ),
        AppSectionHeader(title: 'Học sinh vắng / muộn nhiều (${report!.students.length})', topPadding: AppSpacing.md),
        if (report!.students.isEmpty)
          const PrincipalEmptyQueueCard(message: 'Không có học sinh vắng mặt hoặc đi muộn trong kỳ.')
        else
          HnGroupedCard(
            children: [
              for (final st in report!.students.take(25))
                HnGroupedRow(
                  title: '${st.studentName} · ${st.className}',
                  subtitle: 'Không phép: ${st.absent} · Có phép: ${st.permitted} · Muộn: ${st.late}',
                  icon: Icons.event_busy_rounded,
                  tintContainer: wBg,
                  tintForeground: wFg,
                  trailing: AppStatusChip(label: '${st.total} lượt', tone: StatusTone.warning, dense: true),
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
    if (report == null) {
      return const PrincipalEmptyQueueCard(message: 'Chưa có dữ liệu kế hoạch suất ăn hôm nay.');
    }
    final sem = context.semantic;
    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          title: 'Suất ăn ngày ${Formatters.dateKeyDisplay(report!.dateKey)}',
          topPadding: AppSpacing.xs,
        ),
        AppNoticeBanner(
          tone: StatusTone.info,
          message:
              'Đang hiển thị số liệu suất ăn ngày hôm nay (${Formatters.dateKeyDisplay(report!.dateKey)}) — độc lập với tháng báo cáo đang chọn.',
        ),
        const SizedBox(height: AppSpacing.sm),
        HnStatStrip(
          items: [
            HnStatItem(label: 'Suất đề xuất', value: '${report!.totalRecommendedServings}', accentColor: sem.success),
            HnStatItem(
              label: 'Có mặt',
              value: '${report!.totalPresent}/${report!.totalEnrolled}',
              accentColor: sem.info,
            ),
            HnStatItem(
              label: 'Chưa ĐD',
              value: '${report!.totalUnmarked}',
              accentColor: report!.totalUnmarked > 0 ? sem.warning : sem.success,
            ),
          ],
        ),
        if (report!.classBreakdown.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          LucianMorphBarChart(
            title: 'Suất ăn đề xuất theo lớp',
            summaryValueText: '${report!.totalRecommendedServings} suất',
            bars: [
              for (final cls in report!.classBreakdown.take(7))
                LucianBarDatum(
                  shortLabel: cls.className.replaceFirst('Lớp ', ''),
                  fullLabel: cls.className,
                  value: cls.recommendedServings.toDouble(),
                  formattedValue: '${cls.recommendedServings} suất',
                  deltaText: '${cls.present}/${cls.enrolled} bé',
                ),
            ],
          ),
        ],
        const AppSectionHeader(title: 'Phân bổ suất ăn từng lớp', topPadding: AppSpacing.md),
        HnGroupedCard(
          children: [
            for (final cls in report!.classBreakdown)
              HnGroupedRow(
                title: cls.className,
                subtitle: 'Có mặt: ${cls.present}/${cls.enrolled} · Suất đề xuất: ${cls.recommendedServings}',
                icon: Icons.restaurant_menu_rounded,
                tintContainer: cls.attendanceComplete ? sBg : wBg,
                tintForeground: cls.attendanceComplete ? sFg : wFg,
                trailing: AppStatusChip(
                  label: cls.attendanceComplete ? 'Đủ điểm danh' : 'Chưa xong',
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
