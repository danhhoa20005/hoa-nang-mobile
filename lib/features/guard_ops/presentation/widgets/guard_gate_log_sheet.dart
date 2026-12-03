import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../bloc/guard_gate_log_bloc.dart';

/// **G12 — Nhật ký cổng chỉ đọc** (`GET /guard/gate-events?date=...`).
///
/// SECURITY:
/// - Tuyệt đối chỉ đọc — KHÔNG có nút xóa, sửa hay thao tác ghi.
/// - Hiển thị đầy đủ toàn bộ lượt qua cổng trong ngày (không cắt `.take(20)`).
Future<void> showGuardGateLogSheet(BuildContext context, {GuardGateLogBloc? bloc, String? initialDateKey}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) {
      const body = _GuardGateLogBody();
      if (bloc != null) {
        return BlocProvider<GuardGateLogBloc>.value(value: bloc, child: body);
      }
      return BlocProvider<GuardGateLogBloc>(
        create: (_) => sl<GuardGateLogBloc>()..add(GuardGateLogLoaded(dateKey: initialDateKey)),
        child: body,
      );
    },
  );
}

class _GuardGateLogBody extends StatelessWidget {
  const _GuardGateLogBody();

  String _methodLabel(String method) => switch (method.toLowerCase()) {
    'qr' => 'Quét QR',
    'otp' => 'Mã OTP',
    'face' || 'hikvision' || 'biometric' => 'Thiết bị cổng',
    'pickup' => 'Bàn giao trẻ',
    _ => 'Thủ công',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bloc = context.read<GuardGateLogBloc>();
    final today = SchoolTime.now();

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.md),
      child: BlocBuilder<GuardGateLogBloc, GuardGateLogState>(
        builder: (context, state) {
          final selectedDate = SchoolTime.parseDateKey(state.dateKey) ?? today;
          final filtered = state.filteredEvents;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              AppCardHeader(
                title: Text('Nhật ký cổng', style: theme.textTheme.titleLarge),
                subtitle: Text(
                  'Lịch sử lượt học sinh đến cổng và bàn giao ra cổng theo ngày.',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                trailing: const AppStatusChip(
                  label: 'Chỉ đọc',
                  tone: StatusTone.neutral,
                  icon: Icons.lock_outline_rounded,
                  dense: true,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppDateSelector(
                date: selectedDate,
                last: today,
                onChanged: (d) => bloc.add(GuardGateLogLoaded(dateKey: SchoolTime.dateKey(d))),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  AppFilterChip(
                    label: 'Tất cả',
                    count: state.events.length,
                    selected: state.filter == GuardGateLogFilter.all,
                    onSelected: (_) => bloc.add(const GuardGateLogFilterChanged(GuardGateLogFilter.all)),
                  ),
                  AppFilterChip(
                    label: 'Đến cổng',
                    count: state.arrivalCount,
                    selected: state.filter == GuardGateLogFilter.arrival,
                    onSelected: (_) => bloc.add(const GuardGateLogFilterChanged(GuardGateLogFilter.arrival)),
                  ),
                  AppFilterChip(
                    label: 'Ra cổng',
                    count: state.departureCount,
                    selected: state.filter == GuardGateLogFilter.departure,
                    onSelected: (_) => bloc.add(const GuardGateLogFilterChanged(GuardGateLogFilter.departure)),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Flexible(
                child: _buildContent(context, state: state, filtered: filtered, bloc: bloc),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context, {
    required GuardGateLogState state,
    required List<GuardGateEvent> filtered,
    required GuardGateLogBloc bloc,
  }) {
    if (state.status == LoadStatus.loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.status == LoadStatus.failure && state.failure != null) {
      return AppErrorState(
        failure: state.failure!,
        onRetry: () => bloc.add(GuardGateLogLoaded(dateKey: state.dateKey)),
      );
    }
    if (state.events.isEmpty) {
      return const AppEmptyState(
        icon: Icons.history_rounded,
        title: 'Chưa có lượt qua cổng',
        message: 'Không có ghi nhận lượt đến cổng hay ra cổng trong ngày đang chọn.',
      );
    }
    if (filtered.isEmpty) {
      return AppFilterEmptyState(
        title: 'Không có lượt phù hợp bộ lọc',
        message: 'Thử chọn lại bộ lọc để xem toàn bộ nhật ký cổng trong ngày.',
        clearLabel: 'Xóa bộ lọc',
        onClearFilter: () => bloc.add(const GuardGateLogFilterChanged(GuardGateLogFilter.all)),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      itemCount: filtered.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
      itemBuilder: (_, index) => _GateLogEventCard(event: filtered[index], methodLabel: _methodLabel),
    );
  }
}

class _GateLogEventCard extends StatelessWidget {
  const _GateLogEventCard({required this.event, required this.methodLabel});

  final GuardGateEvent event;
  final String Function(String method) methodLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(event.studentName, style: theme.textTheme.titleSmall),
            subtitle: Text(
              [
                if (event.studentCode.isNotEmpty) event.studentCode,
                if (event.className.isNotEmpty) event.className,
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(
              label: event.isArrival ? 'Đến cổng' : 'Ra cổng',
              tone: event.isArrival ? StatusTone.info : StatusTone.success,
              icon: event.isArrival ? Icons.login_rounded : Icons.logout_rounded,
              dense: true,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            [
              if (event.occurredAt != null) Formatters.time(event.occurredAt),
              methodLabel(event.method),
              if (event.recordedByName.isNotEmpty) 'Ghi nhận: ${event.recordedByName}',
            ].join(' · '),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          if (event.note.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('Ghi chú: ${event.note}', style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
