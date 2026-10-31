import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_invoice_adjustments_usecase.dart';
import '../../domain/usecases/get_invoice_payments_usecase.dart';
import '../../domain/usecases/get_student_tuition_usecase.dart';
import '../bloc/tuition_bloc.dart';
import '../bloc/tuition_event.dart';
import '../forms/student_tuition_form.dart';

/// Trang tra cứu học phí theo học sinh (`Page` — khởi tạo [TuitionBloc] và bọc [StudentTuitionForm]).
class StudentTuitionPage extends StatelessWidget {
  const StudentTuitionPage({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  final String studentId;
  final String studentName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TuitionBloc>(
      create: (context) => TuitionBloc(
        getStudentTuitionUseCase: context.read<GetStudentTuitionUseCase>(),
        getInvoicePaymentsUseCase: context.read<GetInvoicePaymentsUseCase>(),
        getInvoiceAdjustmentsUseCase: context
            .read<GetInvoiceAdjustmentsUseCase>(),
      )..add(StudentTuitionRequested(studentId)),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            studentName.isNotEmpty ? 'Học phí — $studentName' : 'Học phí',
          ),
        ),
        body: SafeArea(
          child: StudentTuitionForm(
            studentId: studentId,
            studentName: studentName,
          ),
        ),
      ),
    );
  }
}
