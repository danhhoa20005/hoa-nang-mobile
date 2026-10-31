import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/tuition_invoice.dart';
import '../../domain/usecases/get_invoice_adjustments_usecase.dart';
import '../../domain/usecases/get_invoice_payments_usecase.dart';
import '../../domain/usecases/get_payment_receipt_usecase.dart';
import '../../domain/usecases/get_student_tuition_usecase.dart';
import '../bloc/tuition_bloc.dart';
import '../bloc/tuition_event.dart';
import '../forms/invoice_detail_form.dart';

/// Trang chi tiết hóa đơn học phí (`Page` — khởi tạo [TuitionBloc] và bọc [InvoiceDetailForm]).
class InvoiceDetailPage extends StatelessWidget {
  const InvoiceDetailPage({super.key, required this.invoice});

  final TuitionInvoice invoice;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TuitionBloc>(
      create: (context) => TuitionBloc(
        getStudentTuitionUseCase: context.read<GetStudentTuitionUseCase>(),
        getInvoicePaymentsUseCase: context.read<GetInvoicePaymentsUseCase>(),
        getInvoiceAdjustmentsUseCase: context
            .read<GetInvoiceAdjustmentsUseCase>(),
        getPaymentReceiptUseCase: context.read<GetPaymentReceiptUseCase>(),
      )..add(InvoiceDetailRequested(invoice.id)),
      child: Scaffold(
        appBar: AppBar(title: Text('Hóa đơn kỳ ${invoice.period}')),
        body: SafeArea(child: InvoiceDetailForm(invoice: invoice)),
      ),
    );
  }
}
