import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/create_class_announcement_usecase.dart';
import '../../domain/usecases/get_class_announcements_usecase.dart';
import '../bloc/class_announcement/class_announcement_bloc.dart';
import '../bloc/class_announcement/class_announcement_event.dart';
import '../forms/class_announcements_form.dart';

/// Trang Danh sách Thông báo lớp học (Route Entry Point).
///
/// Chỉ chịu trách nhiệm cung cấp [ClassAnnouncementBloc], phát sự kiện tải thông báo
/// và bọc [ClassAnnouncementsForm] trong [Scaffold].
class ClassAnnouncementsPage extends StatelessWidget {
  const ClassAnnouncementsPage({
    super.key,
    this.classroomId,
    this.className,
    this.canCreate = false,
  });

  final String? classroomId;
  final String? className;
  final bool canCreate;

  @override
  Widget build(BuildContext context) {
    final title = className != null && className!.trim().isNotEmpty
        ? 'Thông báo — $className'
        : 'Thông báo lớp học';

    return BlocProvider<ClassAnnouncementBloc>(
      create: (context) => ClassAnnouncementBloc(
        getClassAnnouncementsUseCase: context
            .read<GetClassAnnouncementsUseCase>(),
        createClassAnnouncementUseCase: context
            .read<CreateClassAnnouncementUseCase>(),
        initialClassroomId: classroomId,
      )..add(ClassAnnouncementsRequested(classroomId: classroomId)),
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SafeArea(
          child: ClassAnnouncementsForm(
            classroomId: classroomId,
            className: className,
            canCreate: canCreate,
          ),
        ),
      ),
    );
  }
}
