import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/create_parent_feedback_usecase.dart';
import '../bloc/parent_feedback/parent_feedback_bloc.dart';
import '../forms/create_parent_feedback_form.dart';

/// Trang tạo mới phản hồi của Phụ huynh gửi nhà trường (`CreateParentFeedbackPage`).
///
/// Tuân thủ `R07`: cấp [BlocProvider] cho [ParentFeedbackBloc] và bọc [CreateParentFeedbackForm].
class CreateParentFeedbackPage extends StatelessWidget {
  const CreateParentFeedbackPage({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  final String studentId;
  final String studentName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ParentFeedbackBloc>(
      create: (ctx) => ParentFeedbackBloc(
        createFeedbackUseCase: ctx.read<CreateParentFeedbackUseCase>(),
      ),
      child: Scaffold(
        appBar: AppBar(title: Text('Soạn góp ý — $studentName')),
        body: SafeArea(
          child: CreateParentFeedbackForm(
            studentId: studentId,
            studentName: studentName,
          ),
        ),
      ),
    );
  }
}
