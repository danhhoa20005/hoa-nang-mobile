import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_empty_view.dart';
import '../../../../shared/widgets/app_error_view.dart';
import '../../../../shared/widgets/app_loading_view.dart';
import '../bloc/leave_request/leave_request_bloc.dart';
import '../bloc/leave_request/leave_request_event.dart';
import '../bloc/leave_request/leave_request_state.dart';
import '../widgets/leave_request_card.dart';

/// Biểu mẫu và bố cục màn hình Danh sách đơn xin nghỉ học.
///
/// Cho phép lọc đơn xin nghỉ theo trạng thái (`Tất cả`, `Chờ duyệt`, `Đã duyệt`, `Từ chối`),
/// xem danh sách các [LeaveRequestCard] và mở màn hình tạo đơn xin nghỉ mới.
class LeaveRequestListForm extends StatelessWidget {
  const LeaveRequestListForm({super.key, this.studentId, this.studentName});

  /// Mã định danh học sinh (nếu đang lọc theo 1 con).
  final String? studentId;

  /// Họ tên học sinh.
  final String? studentName;

  static const List<(String?, String)> _filters = [
    (null, 'Tất cả'),
    ('pending', 'Chờ duyệt'),
    ('approved', 'Đã duyệt'),
    ('rejected', 'Từ chối'),
  ];

  Future<void> _openCreateLeaveRequest(
    BuildContext context,
    String? currentStatusFilter,
  ) async {
    final targetStudentId = studentId ?? '';
    if (targetStudentId.trim().isEmpty) return;
    final created = await Navigator.of(context).pushNamed(
      AppRoutes.createLeaveRequest,
      arguments: {
        'studentId': targetStudentId,
        'studentName': studentName ?? 'Học sinh',
      },
    );
    if (created == true && context.mounted) {
      context.read<LeaveRequestBloc>().add(
        LeaveRequestsLoaded(
          studentId: studentId,
          statusFilter: currentStatusFilter,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LeaveRequestBloc, LeaveRequestState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if ((studentId ?? '').trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  0,
                ),
                child: ElevatedButton.icon(
                  onPressed: () =>
                      _openCreateLeaveRequest(context, state.statusFilter),
                  icon: const Icon(Icons.note_add_outlined),
                  label: const Text('Gửi đơn xin nghỉ học mới'),
                ),
              ),
            _buildStatusFilterBar(context, state.statusFilter),
            Expanded(child: _buildBody(context, state)),
          ],
        );
      },
    );
  }

  Widget _buildStatusFilterBar(BuildContext context, String? activeFilter) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          for (final (code, label) in _filters)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: ChoiceChip(
                label: Text(label),
                selected: activeFilter == code,
                selectedColor: AppColors.primaryLight,
                onSelected: (_) {
                  context.read<LeaveRequestBloc>().add(
                    LeaveRequestStatusFilterChanged(code),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, LeaveRequestState state) {
    return switch (state.loadStatus) {
      LeaveRequestLoadStatus.initial || LeaveRequestLoadStatus.loading =>
        const AppLoadingView(message: 'Đang tải danh sách đơn xin nghỉ...'),
      LeaveRequestLoadStatus.failure => AppErrorView(
        message: state.errorMessage ?? 'Không thể tải danh sách đơn xin nghỉ.',
        onRetry: () => context.read<LeaveRequestBloc>().add(
          LeaveRequestsLoaded(
            studentId: studentId,
            statusFilter: state.statusFilter,
          ),
        ),
      ),
      LeaveRequestLoadStatus.empty => const AppEmptyView(
        title: 'Chưa có đơn xin nghỉ học',
        subtitle: 'Các đơn xin nghỉ đã gửi sẽ được hiển thị tại đây.',
        icon: Icons.assignment_outlined,
      ),
      LeaveRequestLoadStatus.success => RefreshIndicator(
        onRefresh: () async {
          context.read<LeaveRequestBloc>().add(
            LeaveRequestsLoaded(
              studentId: studentId,
              statusFilter: state.statusFilter,
            ),
          );
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: state.requests.length,
          itemBuilder: (context, index) {
            return LeaveRequestCard(leaveRequest: state.requests[index]);
          },
        ),
      ),
    };
  }
}
