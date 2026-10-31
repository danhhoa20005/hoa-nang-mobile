import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_student_detail_usecase.dart';
import '../../domain/usecases/get_student_transfer_history_usecase.dart';
import '../../domain/usecases/update_student_teacher_note_usecase.dart';
import '../bloc/student_detail/student_detail_bloc.dart';
import '../bloc/student_detail/student_detail_event.dart';
import '../forms/student_detail_form.dart';

/// Trang Hồ sơ chi tiết học sinh (`Page` — chỉ khởi tạo [StudentDetailBloc] và bọc [StudentDetailForm]).
class StudentDetailPage extends StatelessWidget {
  const StudentDetailPage({
    super.key,
    required this.studentId,
    this.studentName,
    this.canEditTeacherNote = false,
  });

  final String studentId;
  final String? studentName;
  final bool canEditTeacherNote;

  @override
  Widget build(BuildContext context) {
    final title = (studentName != null && studentName!.isNotEmpty)
        ? 'Hồ sơ: $studentName'
        : 'Hồ sơ học sinh';

    return BlocProvider<StudentDetailBloc>(
      create: (context) => StudentDetailBloc(
        getStudentDetailUseCase: context.read<GetStudentDetailUseCase>(),
        getStudentTransferHistoryUseCase: context
            .read<GetStudentTransferHistoryUseCase>(),
        updateStudentTeacherNoteUseCase: context
            .read<UpdateStudentTeacherNoteUseCase>(),
      )..add(StudentDetailRequested(studentId)),
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SafeArea(
          child: StudentDetailForm(
            studentId: studentId,
            canEditTeacherNote: canEditTeacherNote,
          ),
        ),
      ),
    );
  }
}
