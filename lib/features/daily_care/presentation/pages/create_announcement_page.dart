import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/create_class_announcement_usecase.dart';
import '../bloc/class_announcement/class_announcement_bloc.dart';
import '../forms/create_announcement_form.dart';

/// Trang Tạo Thông báo lớp mới dành cho Giáo viên (Route Entry Point).
///
/// Chỉ chịu trách nhiệm khởi tạo [ClassAnnouncementBloc] và bọc
/// [CreateAnnouncementForm] trong [Scaffold].
class CreateAnnouncementPage extends StatelessWidget {
  const CreateAnnouncementPage({
    super.key,
    required this.classroomId,
    required this.className,
  });

  final String classroomId;
  final String className;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ClassAnnouncementBloc>(
      create: (context) => ClassAnnouncementBloc(
        createClassAnnouncementUseCase: context
            .read<CreateClassAnnouncementUseCase>(),
        initialClassroomId: classroomId,
      ),
      child: Scaffold(
        appBar: AppBar(title: const Text('Soạn thông báo lớp')),
        body: SafeArea(
          child: CreateAnnouncementForm(
            classroomId: classroomId,
            className: className,
          ),
        ),
      ),
    );
  }
}
