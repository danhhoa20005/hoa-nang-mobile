import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../attendance/presentation/widgets/attendance_record_tile.dart';
import '../../../attendance/presentation/widgets/attendance_tally_grid.dart';
import '../../../students/domain/entities/student.dart';
import '../bloc/student_detail_bloc.dart';

/// Cảnh báo dị ứng / bệnh nền nổi bật đặt ngay đầu hồ sơ để giáo viên không bỏ sót.
class StudentHealthAlertCard extends StatelessWidget {
  const StudentHealthAlertCard({super.key, required this.detail});

  final StudentDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    if (!detail.hasHealthAlert) {
      return AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: [
            Icon(Icons.verified_user_outlined, color: semantic.success),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(l10n.classroomsNoHealthAlert, style: theme.textTheme.bodyMedium)),
          ],
        ),
      );
    }
    return Semantics(
      label: l10n.classroomsHealthAlertTitle,
      child: AppCard(
        color: semantic.dangerContainer,
        padding: AppSpacing.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: semantic.danger),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    l10n.classroomsHealthAlertTitle,
                    style: theme.textTheme.titleSmall?.copyWith(color: semantic.danger, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            if (detail.allergies.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.classroomsAllergiesLabel,
                style: theme.textTheme.labelMedium?.copyWith(color: semantic.danger, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                children: [
                  for (final item in detail.allergies)
                    AppStatusChip(label: item, tone: StatusTone.danger, icon: Icons.no_food_outlined, dense: true),
                ],
              ),
            ],
            if (detail.diseaseNote.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${l10n.classroomsDiseaseLabel}: ${detail.diseaseNote}',
                style: theme.textTheme.bodyMedium?.copyWith(color: semantic.danger),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Thông tin hồ sơ cơ bản & liên hệ khẩn cấp của học sinh.
class StudentBasicInfoCard extends StatelessWidget {
  const StudentBasicInfoCard({super.key, required this.detail});

  final StudentDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = detail.summary;
    final emergency = [
      if (detail.emergencyContactName.isNotEmpty) detail.emergencyContactName,
      if (detail.emergencyContactPhone.isNotEmpty) detail.emergencyContactPhone,
    ].join(' · ');
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        children: [
          if (s.studentCode.isNotEmpty)
            InfoRow(icon: Icons.badge_outlined, label: l10n.classroomsStudentCode, value: s.studentCode),
          if (s.className.isNotEmpty)
            InfoRow(icon: Icons.groups_outlined, label: l10n.classroomsClassName, value: s.className),
          InfoRow(icon: Icons.cake_outlined, label: l10n.classroomsBirthDate, value: Formatters.date(s.birthDate)),
          if (s.gender.isNotEmpty)
            InfoRow(icon: Icons.wc_outlined, label: l10n.classroomsGender, value: _genderLabel(context, s.gender)),
          if (detail.bloodType.isNotEmpty)
            InfoRow(icon: Icons.bloodtype_outlined, label: l10n.classroomsBloodType, value: detail.bloodType),
          if (detail.address.isNotEmpty)
            InfoRow(icon: Icons.home_outlined, label: l10n.classroomsAddress, value: detail.address),
          if (emergency.isNotEmpty)
            InfoRow(icon: Icons.emergency_outlined, label: l10n.classroomsEmergencyContact, value: emergency),
          if (detail.notes.isNotEmpty)
            InfoRow(icon: Icons.sticky_note_2_outlined, label: l10n.commonNote, value: detail.notes),
        ],
      ),
    );
  }

  String _genderLabel(BuildContext context, String raw) {
    final l10n = context.l10n;
    return switch (raw.toLowerCase()) {
      'male' || 'nam' => l10n.classroomsGenderMale,
      'female' || 'nữ' || 'nu' => l10n.classroomsGenderFemale,
      _ => raw,
    };
  }
}

/// Danh sách người được phép đón trẻ và số điện thoại liên hệ.
class StudentPickersSection extends StatelessWidget {
  const StudentPickersSection({super.key, required this.pickers});

  final List<AuthorizedPicker> pickers;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (pickers.isEmpty) {
      return AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Text(l10n.classroomsNoPickers, style: Theme.of(context).textTheme.bodyMedium),
      );
    }
    return Column(
      children: [
        for (final picker in pickers)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  AppAvatar(name: picker.fullName, size: AppSizes.avatarSm),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(picker.fullName, style: Theme.of(context).textTheme.titleSmall),
                        if (picker.relationship.isNotEmpty)
                          Text(
                            PreschoolEnums.pickerRelationLabel(picker.relationship),
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                          ),
                        if (picker.phone.isNotEmpty) Text(picker.phone, style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  const Icon(Icons.verified_outlined, size: AppSizes.iconSm),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Tăng trưởng (chiều cao/cân nặng) và lịch sử tiêm chủng.
class StudentHealthRecordsSection extends StatelessWidget {
  const StudentHealthRecordsSection({super.key, required this.detail});

  final StudentDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final growthNewest = detail.growthRecords.reversed.toList(growable: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.classroomsGrowthTitle),
        if (growthNewest.isEmpty)
          AppCard(padding: const EdgeInsets.all(AppSpacing.sm), child: Text(l10n.classroomsNoGrowth))
        else
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              children: [
                for (final g in growthNewest.take(6))
                  InfoRow(
                    icon: Icons.monitor_weight_outlined,
                    label: Formatters.date(g.date),
                    value: _formatGrowth(context, g),
                  ),
              ],
            ),
          ),
        AppSectionHeader(title: l10n.classroomsVaccinationsTitle),
        if (detail.vaccinations.isEmpty)
          AppCard(padding: const EdgeInsets.all(AppSpacing.sm), child: Text(l10n.classroomsNoVaccinations))
        else
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final v in detail.vaccinations) ...[
                  InfoRow(icon: Icons.vaccines_outlined, label: v.name, value: Formatters.date(v.date)),
                  if (v.note.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(left: AppSpacing.xl, bottom: AppSpacing.xs),
                      child: Text(
                        v.note,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  String _formatGrowth(BuildContext context, GrowthRecord g) {
    final parts = [
      if (g.heightCm != null) '${g.heightCm!.toStringAsFixed(1)} cm',
      if (g.weightKg != null) '${g.weightKg!.toStringAsFixed(1)} kg',
      if (g.note.isNotEmpty) g.note,
    ];
    return parts.isEmpty ? context.l10n.commonNotAvailable : parts.join(' · ');
  }
}

/// Lịch sử điểm danh 30 ngày gần nhất với xử lý lỗi độc lập.
class StudentAttendanceHistorySection extends StatelessWidget {
  const StudentAttendanceHistorySection({super.key, required this.state, required this.onRetry});

  final StudentDetailState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (state.attendanceStatus) {
      LoadStatus.initial || LoadStatus.loading => const AppSkeleton(itemCount: 2, lines: 2, showAvatar: false),
      LoadStatus.failure when state.attendanceFailure != null => AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: AppErrorState(failure: state.attendanceFailure!, compact: true, onRetry: onRetry),
      ),
      LoadStatus.empty => AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Text(l10n.classroomsNoAttendance30d),
      ),
      _ => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AttendanceTallyGrid(tally: state.attendanceTally),
          const SizedBox(height: AppSpacing.sm),
          for (final record in state.attendanceRecords)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: AttendanceRecordTile(record: record),
            ),
        ],
      ),
    };
  }
}
