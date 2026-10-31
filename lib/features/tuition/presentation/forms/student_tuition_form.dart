import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_empty_view.dart';
import '../../../../shared/widgets/app_error_view.dart';
import '../../../../shared/widgets/app_loading_view.dart';
import '../bloc/tuition_bloc.dart';
import '../bloc/tuition_event.dart';
import '../bloc/tuition_state.dart';
import '../widgets/invoice_card.dart';
import '../widgets/tuition_summary_banner.dart';

/// Biểu mẫu tra cứu danh sách hóa đơn học phí của học sinh ([StudentTuitionForm]).
class StudentTuitionForm extends StatelessWidget {
  const StudentTuitionForm({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  final String studentId;
  final String studentName;

  void _reload(BuildContext context) {
    context.read<TuitionBloc>().add(StudentTuitionRequested(studentId));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TuitionBloc, TuitionState>(
      builder: (context, state) {
        switch (state.loadStatus) {
          case TuitionLoadStatus.initial:
          case TuitionLoadStatus.loading:
            return const AppLoadingView(
              message: 'Đang tải thông tin học phí...',
            );
          case TuitionLoadStatus.failure:
            return AppErrorView(
              message: state.errorMessage ?? 'Không thể tải danh sách học phí.',
              onRetry: () => _reload(context),
            );
          case TuitionLoadStatus.empty:
            return AppEmptyView(
              title: 'Chưa có hóa đơn học phí',
              subtitle:
                  'Hiện chưa có dữ liệu hóa đơn học phí của $studentName.',
              icon: Icons.receipt_long_outlined,
              actionLabel: 'Làm mới',
              onAction: () => _reload(context),
            );
          case TuitionLoadStatus.success:
            return RefreshIndicator(
              onRefresh: () async => _reload(context),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  TuitionSummaryBanner(
                    totalAmount: state.totalAmountSum,
                    paidAmount: state.paidAmountSum,
                    remainingAmount: state.remainingAmountSum,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ...state.invoices.map(
                    (invoice) => InvoiceCard(
                      invoice: invoice,
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          AppRoutes.invoiceDetail,
                          arguments: invoice,
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
        }
      },
    );
  }
}
