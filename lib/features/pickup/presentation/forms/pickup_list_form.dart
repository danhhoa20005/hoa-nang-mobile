import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../domain/entities/pickup_record.dart';
import '../bloc/pickup_bloc.dart';
import '../bloc/pickup_event.dart';
import '../bloc/pickup_state.dart';
import '../widgets/pickup_confirm_sheet.dart';
import '../widgets/pickup_record_card.dart';

/// Biểu mẫu và danh sách quản lý lịch đón trẻ ([PickupListForm]).
///
/// Tái sử dụng [AppDateSelectorButton], [AppLoadingView], [AppErrorView], [AppEmptyView]
/// và [ConfirmActionDialog] từ `lib/shared/widgets/`.
class PickupListForm extends StatelessWidget {
  const PickupListForm({
    super.key,
    this.studentId,
    this.studentName,
    this.classroomId,
    this.className,
    this.canConfirm = false,
    this.pickers = const [],
  });

  final String? studentId;
  final String? studentName;
  final String? classroomId;
  final String? className;
  final bool canConfirm;
  final List<PickupPickerCandidate> pickers;

  void _reload(BuildContext context, [String? date]) =>
      context.read<PickupBloc>().add(
        PickupRecordsRequested(
          pickupDate: date,
          studentId: studentId,
          classroomId: classroomId,
        ),
      );

  Future<void> _openCreatePage(BuildContext context, PickupState state) async {
    if (studentId == null) return;
    final candidates = pickers.isNotEmpty ? pickers : state.availablePickers;
    final created = await Navigator.of(context).pushNamed(
      AppRoutes.createPickup,
      arguments: {
        'studentId': studentId!,
        'studentName': studentName ?? 'Học sinh',
        'pickers': candidates,
      },
    );
    if (created == true && context.mounted) _reload(context);
  }

  Future<void> _confirmCancel(BuildContext context, PickupRecord record) async {
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: 'Hủy lịch đón trẻ',
      message: 'Bạn có chắc muốn hủy lịch đón của ${record.pickerFullName}?',
      confirmLabel: 'Hủy lịch đón',
      isDanger: true,
    );
    if (!confirmed || !context.mounted) return;
    const reason = 'Phụ huynh chủ động hủy lịch đón trên ứng dụng.';
    context.read<PickupBloc>().add(
      PickupCancelRequested(pickupId: record.id, reason: reason),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PickupBloc, PickupState>(
      listenWhen: (prev, curr) =>
          prev.submissionStatus != curr.submissionStatus &&
          (curr.actionMessage != null || curr.errorMessage != null),
      listener: (context, state) {
        final msg = state.actionMessage ?? state.errorMessage;
        if (msg == null) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(msg)));
      },
      builder: (context, state) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Column(
          children: [
            Container(
              color: isDark ? AppColors.darkSurface : AppColors.surface,
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: AppDateSelectorButton(
                      dateKey: state.pickupDate,
                      prefixLabel: 'Ngày',
                      onDateSelected: (date) => _reload(context, date),
                    ),
                  ),
                  if (!canConfirm && studentId != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    ElevatedButton.icon(
                      onPressed: () => _openCreatePage(context, state),
                      icon: const Icon(Icons.add),
                      label: const Text('Đăng ký đón'),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(child: _buildBody(context, state)),
          ],
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, PickupState state) =>
      switch (state.loadStatus) {
        PickupLoadStatus.initial || PickupLoadStatus.loading =>
          const AppLoadingView(message: 'Đang tải danh sách đón trẻ...'),
        PickupLoadStatus.failure => AppErrorView(
          message: state.errorMessage ?? 'Không thể tải danh sách đón trẻ.',
          onRetry: () => _reload(context, state.pickupDate),
        ),
        PickupLoadStatus.empty => const AppEmptyView(
          title: 'Chưa có lịch đón trẻ trong ngày này',
          subtitle: 'Các lượt đăng ký đón học sinh sẽ hiển thị tại đây.',
          icon: Icons.directions_walk_outlined,
        ),
        PickupLoadStatus.success => RefreshIndicator(
          onRefresh: () async => _reload(context, state.pickupDate),
          child: ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: state.records.length,
            itemBuilder: (context, i) => _buildCard(context, state.records[i]),
          ),
        ),
      };

  Widget _buildCard(BuildContext context, PickupRecord record) =>
      PickupRecordCard(
        record: record,
        onCancel: !canConfirm && record.isScheduled
            ? () => _confirmCancel(context, record)
            : null,
        onConfirm: canConfirm && record.isScheduled
            ? () => PickupConfirmSheet.show(
                context,
                record: record,
                onConfirm: (note, photoOk, vehicleOk) =>
                    context.read<PickupBloc>().add(
                      PickupConfirmRequested(
                        pickupId: record.id,
                        confirmationNote: note,
                        photoCompared: photoOk,
                        vehicleCompared: vehicleOk,
                      ),
                    ),
              )
            : null,
      );
}
