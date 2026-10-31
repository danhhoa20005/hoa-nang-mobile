import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/save_class_care_report_usecase.dart';
import '../../domain/usecases/save_student_daily_report_usecase.dart';
import '../bloc/care_report/care_report_bloc.dart';
import '../forms/save_care_report_form.dart';

/// Trang Ghi nhận / Cập nhật Sổ chăm sóc dành cho Giáo viên (Route Entry Point).
///
/// Chỉ chịu trách nhiệm cung cấp [CareReportBloc] và bọc [SaveCareReportForm]
/// trong khung [Scaffold].
class SaveCareReportPage extends StatelessWidget {
  const SaveCareReportPage({
    super.key,
    required this.classroomId,
    required this.className,
    this.studentId,
    this.studentName,
  });

  final String classroomId;
  final String className;
  final String? studentId;
  final String? studentName;

  @override
  Widget build(BuildContext context) {
    final isPersonal = studentId != null && studentId!.trim().isNotEmpty;
    return BlocProvider<CareReportBloc>(
      create: (context) => CareReportBloc(
        saveStudentDailyReportUseCase: context
            .read<SaveStudentDailyReportUseCase>(),
        saveClassCareReportUseCase: context.read<SaveClassCareReportUseCase>(),
        initialStudentId: studentId,
        initialClassroomId: classroomId,
      ),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            isPersonal ? 'Ghi sổ chăm sóc cá nhân' : 'Ghi sổ chăm sóc lớp',
          ),
        ),
        body: SafeArea(
          child: SaveCareReportForm(
            classroomId: classroomId,
            className: className,
            studentId: studentId,
            studentName: studentName,
          ),
        ),
      ),
    );
  }
}
