import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_students_usecase.dart';
import '../bloc/student_list/student_list_bloc.dart';
import '../bloc/student_list/student_list_event.dart';
import '../forms/student_list_form.dart';

/// Trang Danh sách học sinh (`Page` — chỉ khởi tạo [StudentListBloc] và bọc [StudentListForm]).
class StudentListPage extends StatelessWidget {
  const StudentListPage({
    super.key,
    this.classroomId,
    this.className,
    this.canEditTeacherNote = false,
  });

  final String? classroomId;
  final String? className;
  final bool canEditTeacherNote;

  @override
  Widget build(BuildContext context) {
    final title = (className != null && className!.isNotEmpty)
        ? 'Học sinh lớp $className'
        : 'Danh sách học sinh';

    return BlocProvider<StudentListBloc>(
      create: (context) => StudentListBloc(
        getStudentsUseCase: context.read<GetStudentsUseCase>(),
      )..add(StudentListRequested(classroomId: classroomId)),
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SafeArea(
          child: StudentListForm(
            classroomId: classroomId,
            canEditTeacherNote: canEditTeacherNote,
          ),
        ),
      ),
    );
  }
}
