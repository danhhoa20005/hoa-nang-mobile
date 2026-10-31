import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/create_teacher_evaluation_usecase.dart';
import '../../domain/usecases/get_evaluation_context_usecase.dart';
import '../bloc/teacher_evaluation/teacher_evaluation_bloc.dart';
import '../bloc/teacher_evaluation/teacher_evaluation_event.dart';
import '../forms/teacher_evaluation_form.dart';

/// Trang đánh giá giáo viên chủ nhiệm dành cho Phụ huynh (`TeacherEvaluationPage`).
///
/// Tuân thủ `R07`: cấp [BlocProvider] cho [TeacherEvaluationBloc] và bọc [TeacherEvaluationForm].
class TeacherEvaluationPage extends StatelessWidget {
  const TeacherEvaluationPage({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  final String studentId;
  final String studentName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TeacherEvaluationBloc>(
      create: (ctx) => TeacherEvaluationBloc(
        getContextUseCase: ctx.read<GetEvaluationContextUseCase>(),
        createEvaluationUseCase: ctx.read<CreateTeacherEvaluationUseCase>(),
      )..add(TeacherEvaluationContextRequested(studentId: studentId)),
      child: Scaffold(
        appBar: AppBar(title: Text('Đánh giá GVCN — $studentName')),
        body: SafeArea(
          child: TeacherEvaluationForm(
            studentId: studentId,
            studentName: studentName,
          ),
        ),
      ),
    );
  }
}
