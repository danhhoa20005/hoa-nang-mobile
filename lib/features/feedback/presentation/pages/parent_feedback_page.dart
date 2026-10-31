import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_parent_feedbacks_usecase.dart';
import '../bloc/parent_feedback/parent_feedback_bloc.dart';
import '../bloc/parent_feedback/parent_feedback_event.dart';
import '../forms/parent_feedback_form.dart';

/// Trang danh sách phản hồi của Phụ huynh gửi nhà trường (`ParentFeedbackPage`).
///
/// Tuân thủ `R07`: cấp [BlocProvider] cho [ParentFeedbackBloc] và bọc [ParentFeedbackForm].
class ParentFeedbackPage extends StatelessWidget {
  const ParentFeedbackPage({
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
        getFeedbacksUseCase: ctx.read<GetParentFeedbacksUseCase>(),
      )..add(ParentFeedbacksRequested(studentId: studentId)),
      child: Scaffold(
        appBar: AppBar(title: Text('Góp ý nhà trường — $studentName')),
        body: SafeArea(
          child: ParentFeedbackForm(
            studentId: studentId,
            studentName: studentName,
          ),
        ),
      ),
    );
  }
}
