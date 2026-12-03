import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_morph_action_button.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../bloc/guard_gate_pickup_bloc.dart';
import 'guard_gate_log_sheet.dart';

/// Phân đoạn 2 của Tab 2 (**G10** + **G12** entry): Tìm kiếm học sinh (`GET /guard/students` với SĐT/CCCD
/// chỉ hiển thị 4 số cuối + phân trang `"Tải thêm"`), ghi nhận 1 chạm bé **đến cổng** (`direction: 'arrival'` cứng)
/// và lối mở **G12 Nhật ký cổng** đầy đủ.
class GuardArrivalTab extends StatefulWidget {
  const GuardArrivalTab({super.key, required this.state});

  final GuardGatePickupState state;

  @override
  State<GuardArrivalTab> createState() => _GuardArrivalTabState();
}

class _GuardArrivalTabState extends State<GuardArrivalTab> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<GuardGatePickupBloc>();
    final theme = Theme.of(context);
    final state = widget.state;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
      children: [
        AppSearchBar(
          controller: _searchCtrl,
          hint: 'Tìm tên bé, mã học sinh hoặc mã thẻ...',
          onChanged: (q) => bloc.add(GuardGateStudentSearchChanged(q)),
        ),
        const SizedBox(height: AppSpacing.xs),
        const LucianInlineAlert(
          tone: LucianAlertTone.info,
          title: 'Quy tắc ghi nhận qua cổng',
          message: 'Tại đây bảo vệ chỉ ghi nhận bé ĐẾN cổng. Trả trẻ rời trường thực hiện ở mục Đón trả lớp.',
        ),
        const AppSectionHeader(title: 'Tra cứu học sinh & người đón'),
        if (state.studentsLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (state.students.isEmpty && (state.searchQuery.trim().isNotEmpty || _searchCtrl.text.trim().isNotEmpty))
          AppFilterEmptyState(
            title: 'Không tìm thấy học sinh phù hợp',
            message: 'Kiểm tra lại tên bé, mã học sinh hoặc xóa bộ lọc tìm kiếm.',
            clearLabel: 'Xóa bộ lọc',
            onClearFilter: () {
              _searchCtrl.clear();
              bloc.add(const GuardGateStudentSearchChanged(''));
            },
          )
        else if (state.students.isEmpty)
          const AppCard(child: Text('Chưa có danh sách học sinh để tra cứu.'))
        else ...[
          for (final student in state.students) ...[
            _StudentArrivalCard(
              student: student,
              busy: state.isSubmitting,
              onRecordArrival: () =>
                  bloc.add(GuardGateArrivalRecorded(studentId: student.id, studentName: student.fullName)),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          if (state.studentsHasMore) ...[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: 'Tải thêm',
              icon: Icons.expand_more_rounded,
              variant: AppButtonVariant.outlined,
              loading: state.studentsLoadingMore,
              onPressed: state.studentsLoadingMore
                  ? null
                  : () => bloc.add(GuardGateStudentSearchChanged(state.searchQuery, loadMore: true)),
            ),
          ],
        ],
        AppSectionHeader(
          title: 'Nhật ký cổng hôm nay (${state.gateEvents.length})',
          actionLabel: 'Nhật ký cổng',
          onAction: () => showGuardGateLogSheet(context, initialDateKey: state.dateKey),
        ),
        if (state.gateEvents.isEmpty)
          const AppCard(child: Text('Chưa có lượt qua cổng nào trong ngày hôm nay.'))
        else
          for (final evt in state.gateEvents) ...[
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: AppCardHeader(
                title: Text(evt.studentName, style: theme.textTheme.titleSmall),
                subtitle: Text(
                  [
                    if (evt.studentCode.isNotEmpty) evt.studentCode,
                    if (evt.className.isNotEmpty) evt.className,
                    if (evt.occurredAt != null) Formatters.time(evt.occurredAt),
                    if (evt.recordedByName.isNotEmpty) evt.recordedByName,
                  ].join(' · '),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                trailing: AppStatusChip(
                  label: evt.isArrival ? 'Đến cổng' : 'Ra cổng',
                  tone: evt.isArrival ? StatusTone.info : StatusTone.success,
                  dense: true,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }
}

class _StudentArrivalCard extends StatelessWidget {
  const _StudentArrivalCard({required this.student, required this.busy, required this.onRecordArrival});

  final GuardStudentSummary student;
  final bool busy;
  final VoidCallback onRecordArrival;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(student.fullName, style: theme.textTheme.titleSmall),
            subtitle: Text(
              [
                if (student.studentCode.isNotEmpty) student.studentCode,
                if (student.className.isNotEmpty) student.className,
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          if (student.emergencyPhoneLast4.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Liên hệ khẩn cấp: ${student.emergencyContactName}'
              '${student.emergencyContactRelation.isEmpty ? '' : ' (${student.emergencyContactRelation})'}'
              ' · ***${student.emergencyPhoneLast4}',
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (student.authorizedPickers.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: 4,
              children: [
                for (final picker in student.authorizedPickers)
                  AppStatusChip(
                    label: [
                      picker.fullName,
                      if (picker.phoneLast4.isNotEmpty) '***${picker.phoneLast4}',
                      if (picker.identityCardLast4.isNotEmpty) 'CCCD ***${picker.identityCardLast4}',
                    ].join(' · '),
                    tone: StatusTone.neutral,
                    dense: true,
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          LucianMorphActionButton(
            label: 'Ghi nhận bé đến cổng',
            icon: Icons.login_rounded,
            phase: busy ? LucianActionButtonPhase.busy : LucianActionButtonPhase.idle,
            onPressed: busy ? null : onRecordArrival,
          ),
        ],
      ),
    );
  }
}
