import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../bloc/guard_gate_pickup_bloc.dart';
import 'guard_pickup_sheets.dart';

/// Phân đoạn 1 của Tab 2: Chọn lớp (`GET /pickups/classrooms`), xem roster đón trả
/// (`GET /pickups/class-roster/:classroomId`), lịch đón (`GET /pickups`), xác nhận giao trẻ,
/// bàn giao trực tiếp và hoàn tác bàn giao.
class GuardPickupRosterTab extends StatefulWidget {
  const GuardPickupRosterTab({super.key, required this.state});

  final GuardGatePickupState state;

  @override
  State<GuardPickupRosterTab> createState() => _GuardPickupRosterTabState();
}

class _GuardPickupRosterTabState extends State<GuardPickupRosterTab> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchCtrl.clear();
    setState(() => _query = '');
  }

  bool _matchesRosterItem(GuardPickupRosterItem item, String needle) {
    if (needle.isEmpty) return true;
    return item.fullName.toLowerCase().contains(needle) ||
        item.className.toLowerCase().contains(needle) ||
        item.studentCode.toLowerCase().contains(needle) ||
        (item.scheduledPickup?.picker.fullName.toLowerCase().contains(needle) ?? false);
  }

  bool _matchesScheduled(GuardPickupRecord rec, String needle) {
    if (needle.isEmpty) return true;
    return rec.studentName.toLowerCase().contains(needle) ||
        rec.className.toLowerCase().contains(needle) ||
        rec.picker.fullName.toLowerCase().contains(needle);
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<GuardGatePickupBloc>();
    final theme = Theme.of(context);
    final state = widget.state;
    final roster = state.roster;
    final needle = _query.trim().toLowerCase();
    final scheduledOnly = state.scheduledPickups
        .where((p) => p.isScheduled && _matchesScheduled(p, needle))
        .toList(growable: false);
    final filteredItems = roster == null
        ? const <GuardPickupRosterItem>[]
        : roster.items.where((item) => _matchesRosterItem(item, needle)).toList(growable: false);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
      children: [
        if (state.classrooms.isEmpty)
          const AppCard(child: Text('Hiện chưa có lớp học hoạt động nào để theo dõi đón trả.'))
        else ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final cls in state.classrooms) ...[
                  AppFilterChip(
                    label: cls.name,
                    selected: cls.id == state.selectedClassroomId,
                    onSelected: (_) => bloc.add(GuardGateClassroomSelected(cls.id)),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (state.rosterLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (roster != null) ...[
            _RosterSummaryCard(roster: roster),
            if (roster.items.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              AppSearchBar(
                controller: _searchCtrl,
                hint: 'Tìm tên bé, mã học sinh hoặc lớp...',
                onChanged: (value) => setState(() => _query = value),
              ),
            ],
            if (scheduledOnly.isNotEmpty) ...[
              const AppSectionHeader(title: 'Lịch đón đăng ký trước'),
              for (final rec in scheduledOnly) ...[
                _ScheduledPickupCard(
                  record: rec,
                  busy: state.isSubmitting,
                  onConfirm: () => showGuardConfirmPickupSheet(context, bloc: bloc, record: rec),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
            ],
            AppSectionHeader(title: 'Danh sách học sinh (${filteredItems.length})'),
            if (roster.items.isEmpty)
              const AppCard(child: Text('Lớp chưa có học sinh đang theo học.'))
            else if (filteredItems.isEmpty)
              AppFilterEmptyState(
                title: 'Không tìm thấy học sinh phù hợp',
                message: 'Thử từ khóa khác hoặc xóa bộ lọc để xem toàn bộ danh sách lớp.',
                clearLabel: 'Xóa bộ lọc',
                onClearFilter: _clearSearch,
              )
            else
              for (final item in filteredItems) ...[
                _RosterStudentCard(item: item, busy: state.isSubmitting, bloc: bloc),
                const SizedBox(height: AppSpacing.xs),
              ],
          ] else
            AppCard(child: Text('Chọn một lớp để xem danh sách trả trẻ hôm nay.', style: theme.textTheme.bodyMedium)),
        ],
      ],
    );
  }
}

class _RosterSummaryCard extends StatelessWidget {
  const _RosterSummaryCard({required this.roster});

  final GuardPickupRoster roster;

  @override
  Widget build(BuildContext context) {
    final sem = context.semantic;
    return HnStatStrip(
      items: [
        HnStatItem(label: 'Có mặt', value: '${roster.presentCount}/${roster.totalStudents}', accentColor: sem.info),
        HnStatItem(label: 'Đã bàn giao', value: '${roster.departedCount}', accentColor: sem.success),
        HnStatItem(label: 'Chờ đón', value: '${roster.waitingCount}', accentColor: sem.warning),
      ],
    );
  }
}

class _ScheduledPickupCard extends StatelessWidget {
  const _ScheduledPickupCard({required this.record, required this.busy, required this.onConfirm});

  final GuardPickupRecord record;
  final bool busy;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(record.studentName, style: theme.textTheme.titleSmall),
            subtitle: Text(
              'Người đón: ${record.picker.fullName}'
              '${record.picker.relationship.isEmpty ? '' : ' (${record.picker.relationship})'}',
              style: theme.textTheme.bodySmall,
            ),
            trailing: AppStatusChip(
              label: record.expectedPickupTime.isNotEmpty ? record.expectedPickupTime : 'Chờ giao',
              tone: record.isOtp ? StatusTone.warning : StatusTone.info,
              dense: true,
            ),
          ),
          if (record.picker.vehiclePlate.isNotEmpty || record.picker.identityCardLast4.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              [
                if (record.picker.identityCardLast4.isNotEmpty) 'CCCD: ****${record.picker.identityCardLast4}',
                if (record.picker.vehiclePlate.isNotEmpty) 'Biển số: ${record.picker.vehiclePlate}',
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Xác nhận giao trẻ',
            icon: Icons.verified_user_outlined,
            loading: busy,
            onPressed: busy ? null : onConfirm,
          ),
        ],
      ),
    );
  }
}

class _RosterStudentCard extends StatelessWidget {
  const _RosterStudentCard({required this.item, required this.busy, required this.bloc});

  final GuardPickupRosterItem item;
  final bool busy;
  final GuardGatePickupBloc bloc;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusChip = item.departed
        ? const AppStatusChip(label: 'Đã bàn giao', tone: StatusTone.success, dense: true)
        : item.hasScheduledPickup
        ? const AppStatusChip(label: 'Đã đăng ký', tone: StatusTone.info, dense: true)
        : item.isAbsent
        ? const AppStatusChip(label: 'Vắng mặt', tone: StatusTone.neutral, dense: true)
        : const AppStatusChip(label: 'Đang ở trường', tone: StatusTone.warning, dense: true);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(item.fullName, style: theme.textTheme.titleSmall),
            subtitle: Text(
              item.studentCode.isEmpty ? item.className : '${item.studentCode} · ${item.className}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: statusChip,
          ),
          if (item.departed) ...[
            const SizedBox(height: 6),
            Text(
              'Đã giao cho ${item.departedPickerName.isEmpty ? 'phụ huynh' : item.departedPickerName}'
              '${item.departedAt == null ? '' : ' lúc ${Formatters.time(item.departedAt)}'}',
              style: theme.textTheme.bodySmall,
            ),
            if (item.canUndo) ...[
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'Hoàn tác bàn giao',
                icon: Icons.undo_rounded,
                variant: AppButtonVariant.outlined,
                loading: busy,
                onPressed: busy
                    ? null
                    : () async {
                        final reason = await showAppReasonDialog(
                          context,
                          title: 'Hoàn tác bàn giao trẻ',
                          label: 'Lý do hoàn tác *',
                          message: 'Hệ thống sẽ gửi thông báo đính chính tới phụ huynh của bé ${item.fullName}.',
                          confirmLabel: 'Hoàn tác',
                          required: true,
                        );
                        if (reason != null && reason.trim().isNotEmpty && context.mounted) {
                          bloc.add(GuardGateUndoHandoverSubmitted(pickupId: item.confirmedPickupId!, reason: reason));
                        }
                      },
              ),
            ],
          ] else ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                if (item.hasScheduledPickup)
                  AppButton(
                    label: 'Xác nhận giao trẻ',
                    icon: Icons.verified_user_outlined,
                    expand: false,
                    loading: busy,
                    onPressed: busy
                        ? null
                        : () => showGuardConfirmPickupSheet(
                            context,
                            bloc: bloc,
                            record: item.scheduledPickup!,
                            isStudentAbsent: item.isAbsent,
                          ),
                  ),
                AppButton(
                  label: 'Bàn giao trực tiếp',
                  icon: Icons.how_to_reg_rounded,
                  variant: item.hasScheduledPickup ? AppButtonVariant.outlined : AppButtonVariant.primary,
                  expand: false,
                  loading: busy,
                  onPressed: busy ? null : () => showGuardDirectHandoverSheet(context, bloc: bloc, item: item),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
