import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_class_care_reports_usecase.dart';
import '../../domain/usecases/get_student_daily_reports_usecase.dart';
import '../../domain/usecases/save_class_care_report_usecase.dart';
import '../../domain/usecases/save_student_daily_report_usecase.dart';
import '../bloc/care_report/care_report_bloc.dart';
import '../bloc/care_report/care_report_event.dart';
import '../forms/daily_care_form.dart';

/// Trang Sổ chăm sóc hằng ngày (Route Entry Point).
///
/// Chỉ chịu trách nhiệm khởi tạo [CareReportBloc], phát sự kiện tải dữ liệu ban đầu
/// và dựng khung [Scaffold] chứa [DailyCareForm].
class DailyCarePage extends StatelessWidget {
  const DailyCarePage({
    super.key,
    this.studentId,
    this.studentName,
    this.classroomId,
    this.className,
    this.canEdit = false,
  });

  final String? studentId;
  final String? studentName;
  final String? classroomId;
  final String? className;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final title = studentName != null && studentName!.trim().isNotEmpty
        ? 'Sổ chăm sóc — $studentName'
        : (className != null && className!.trim().isNotEmpty
              ? 'Sổ chăm sóc — $className'
              : 'Sổ chăm sóc hằng ngày');

    return BlocProvider<CareReportBloc>(
      create: (context) =>
          CareReportBloc(
            getStudentDailyReportsUseCase: context
                .read<GetStudentDailyReportsUseCase>(),
            getClassCareReportsUseCase: context
                .read<GetClassCareReportsUseCase>(),
            saveStudentDailyReportUseCase: context
                .read<SaveStudentDailyReportUseCase>(),
            saveClassCareReportUseCase: context
                .read<SaveClassCareReportUseCase>(),
            initialStudentId: studentId,
            initialClassroomId: classroomId,
          )..add(
            CareReportsRequested(
              studentId: studentId,
              classroomId: classroomId,
            ),
          ),
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SafeArea(
          child: DailyCareForm(
            studentId: studentId,
            studentName: studentName,
            classroomId: classroomId,
            className: className,
            canEdit: canEdit,
          ),
        ),
      ),
    );
  }
}
